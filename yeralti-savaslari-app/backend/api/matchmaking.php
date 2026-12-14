<?php
// ==========================================================
// Yeraltı Savaşları - Küresel Hızlı Eşleşme (Matchmaking) API'si
// ==========================================================

require_once __DIR__ . '/../config/database.php';

$db = (new Database())->getConnection();
$input = Database::getJsonInput();
$action = $_GET['action'] ?? $input['action'] ?? '';
$player = Database::requireAuth($db);
$playerId = (int)$player['id'];

Database::cleanupStaleData($db);

// 1. Kuyruğa Katıl
if ($action === 'enqueue') {
    $username = Database::sanitizeText($input['username'] ?? $player['username'], 32, 'Madenci');
    $country  = Database::sanitizeText($input['country_code'] ?? 'TR', 8, 'TR');
    $maxP     = max(2, min(4, (int)($input['max_players'] ?? 4)));

    $stmt = $db->prepare("
        INSERT INTO matchmaking_queue (player_id, username, country_code, max_players, matched_room_id, created_at)
        VALUES (:pid, :uname, :cc, :maxp, NULL, NOW())
        ON DUPLICATE KEY UPDATE username = VALUES(username), country_code = VALUES(country_code), max_players = VALUES(max_players), matched_room_id = NULL, created_at = NOW()
    ");
    $stmt->execute([
        ':pid'   => $playerId,
        ':uname' => $username,
        ':cc'    => $country,
        ':maxp'  => $maxP,
    ]);

    Database::sendResponse(true, "Eşleşme kuyruğuna katıldınız.", [
        "status"    => "searching",
        "player_id" => $playerId,
    ]);
}

// 2. Kuyruk Durumu Kontrolü
if ($action === 'poll') {
    $stmt = $db->prepare("SELECT * FROM matchmaking_queue WHERE player_id = :pid LIMIT 1");
    $stmt->execute([':pid' => $playerId]);
    $row = $stmt->fetch();

    if (!$row) {
        Database::sendResponse(false, "Kuyruk kaydı bulunamadı.", null, 404);
    }

    Database::sendResponse(true, "Kuyruk durumu alındı.", [
        "status"          => $row['matched_room_id'] ? "matched" : "searching",
        "matched_room_id" => $row['matched_room_id'],
    ]);
}

// 3. Kuyruktan Çık
if ($action === 'cancel') {
    $db->prepare("DELETE FROM matchmaking_queue WHERE player_id = :pid")->execute([':pid' => $playerId]);
    Database::sendResponse(true, "Eşleşme iptal edildi.");
}

Database::sendResponse(false, "Bilinmeyen matchmaking isteği.", null, 404);
