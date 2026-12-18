<?php
/**
 * Yeraltı Savaşları — Küresel Hızlı Eşleşme (Global Matchmaking) API
 * cPanel'de /api/matchmaking.php olarak yüklenir.
 *
 * Gerekli tablo:
 * CREATE TABLE IF NOT EXISTS global_match_rooms (
 *   id INT AUTO_INCREMENT PRIMARY KEY,
 *   room_code VARCHAR(8) NOT NULL,
 *   grid_seed INT NOT NULL,
 *   max_players INT DEFAULT 4,
 *   status ENUM('waiting','started','closed') DEFAULT 'waiting',
 *   created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
 * );
 * CREATE TABLE IF NOT EXISTS global_match_players (
 *   id INT AUTO_INCREMENT PRIMARY KEY,
 *   room_id INT NOT NULL,
 *   player_id INT NOT NULL,
 *   username VARCHAR(32) NOT NULL,
 *   country_code VARCHAR(8) DEFAULT 'TR',
 *   joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 *   UNIQUE KEY uniq_room_player (room_id, player_id)
 * );
 */

// Not: Bu dosya eski sürümdür; güncel akış api/matchmaking.php içindedir.
// Yine de dağıtılmışsa kimlik doğrulaması zorunludur.
require_once __DIR__ . '/config/database.php';

$pdo = (new Database())->getConnection();
$authPlayer = Database::requireAuth($pdo);
$authPlayerId = (int)$authPlayer['id'];

$action = $_GET['action'] ?? '';
$input = Database::getJsonInput();

function respond($success, $message, $data = null) {
    echo json_encode([
        'success' => $success,
        'message' => $message,
        'data' => $data,
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

if ($action === 'enqueue') {
    $playerId = $authPlayerId;
    $username = Database::sanitizeText($input['username'] ?? $authPlayer['username'], 32, 'Madenci');
    $country = substr(strtoupper(trim($input['country_code'] ?? 'TR')), 0, 4);
    $maxPlayers = max(2, min(10, intval($input['max_players'] ?? 4)));

    if ($playerId <= 0) respond(false, 'Geçersiz player_id');

    // Açık ve dolmamış küresel oda ara (son 2 dakika içinde açılmış)
    $stmt = $pdo->prepare("
        SELECT r.* FROM global_match_rooms r
        WHERE r.status = 'waiting'
          AND r.created_at >= NOW() - INTERVAL 2 MINUTE
          AND (SELECT COUNT(*) FROM global_match_players p WHERE p.room_id = r.id) < r.max_players
        ORDER BY r.id ASC
        LIMIT 1
    ");
    $stmt->execute();
    $room = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$room) {
        $roomCode = substr(str_shuffle('ABCDEFGHJKLMNPQRSTUVWXYZ23456789'), 0, 6);
        $gridSeed = random_int(10000, 999999);
        $ins = $pdo->prepare("INSERT INTO global_match_rooms (room_code, grid_seed, max_players, status) VALUES (?, ?, ?, 'waiting')");
        $ins->execute([$roomCode, $gridSeed, $maxPlayers]);
        $roomId = intval($pdo->lastInsertId());
        $room = ['id' => $roomId, 'room_code' => $roomCode, 'grid_seed' => $gridSeed, 'max_players' => $maxPlayers];
    }

    $add = $pdo->prepare("INSERT IGNORE INTO global_match_players (room_id, player_id, username, country_code) VALUES (?, ?, ?, ?)");
    $add->execute([$room['id'], $playerId, $username, $country]);

    $pStmt = $pdo->prepare("SELECT player_id, username, country_code FROM global_match_players WHERE room_id = ? ORDER BY id ASC");
    $pStmt->execute([$room['id']]);
    $players = $pStmt->fetchAll(PDO::FETCH_ASSOC);

    if (count($players) >= intval($room['max_players'])) {
        $pdo->prepare("UPDATE global_match_rooms SET status = 'started' WHERE id = ?")->execute([$room['id']]);
    }

    respond(true, 'Kuyruğa eklendi', [
        'room_id' => intval($room['id']),
        'room_code' => $room['room_code'],
        'grid_seed' => intval($room['grid_seed']),
        'players' => $players,
    ]);
}

if ($action === 'poll') {
    $roomId = intval($_GET['room_id'] ?? 0);
    if ($roomId <= 0) respond(false, 'Geçersiz room_id');

    $mStmt = $pdo->prepare("SELECT 1 FROM global_match_players WHERE room_id = ? AND player_id = ? LIMIT 1");
    $mStmt->execute([$roomId, $authPlayerId]);
    if (!$mStmt->fetch()) respond(false, 'Bu odanın üyesi değilsiniz.');

    $rStmt = $pdo->prepare("SELECT id, room_code, grid_seed, status FROM global_match_rooms WHERE id = ?");
    $rStmt->execute([$roomId]);
    $room = $rStmt->fetch(PDO::FETCH_ASSOC);
    if (!$room) respond(false, 'Oda bulunamadı');

    $pStmt = $pdo->prepare("SELECT player_id, username, country_code FROM global_match_players WHERE room_id = ? ORDER BY id ASC");
    $pStmt->execute([$roomId]);
    $players = $pStmt->fetchAll(PDO::FETCH_ASSOC);

    respond(true, 'OK', [
        'room_id' => intval($room['id']),
        'status' => $room['status'],
        'grid_seed' => intval($room['grid_seed']),
        'players' => $players,
    ]);
}

if ($action === 'leave') {
    $roomId = intval($input['room_id'] ?? 0);
    $playerId = $authPlayerId;
    if ($roomId > 0 && $playerId > 0) {
        $pdo->prepare("DELETE FROM global_match_players WHERE room_id = ? AND player_id = ?")->execute([$roomId, $playerId]);
    }
    respond(true, 'Kuyruktan çıkıldı');
}

respond(false, 'Bilinmeyen action');
