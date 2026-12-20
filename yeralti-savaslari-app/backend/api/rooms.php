<?php
// ==========================================================
// Yeraltı Savaşları - Lobi & 6 Haneli Oda API'si
// Tüm işlemler Bearer token ile doğrulanır; oyuncu kimliği
// istekten değil token'dan alınır.
// ==========================================================

require_once __DIR__ . '/../config/database.php';

$db = (new Database())->getConnection();
$input = Database::getJsonInput();
$action = $_GET['action'] ?? $input['action'] ?? 'list_rooms';
$player = Database::requireAuth($db);
$playerId = (int)$player['id'];

// 1. Bekleyen Odaları Listele
if ($action === 'list_rooms') {
    $stmt = $db->query("
        SELECT
            r.id, r.room_name, r.mode, r.max_players, r.stage_number, r.status, r.created_at,
            p.username as host_name, p.player_tag as host_tag,
            (SELECT COUNT(*) FROM room_players rp WHERE rp.room_id = r.id) as current_players
        FROM rooms r
        JOIN players p ON r.host_player_id = p.id
        WHERE r.status = 'waiting'
        ORDER BY r.created_at DESC
        LIMIT 20
    ");
    Database::sendResponse(true, "Odalar listelendi.", $stmt->fetchAll());
}

// 2. Yeni Oda Oluştur (6 Haneli Kod ile)
if ($action === 'create_room') {
    $roomName = Database::sanitizeText($input['room_name'] ?? 'Volkanik Kazı Odası', 60, 'Volkanik Kazı Odası');
    $mode = in_array($input['mode'] ?? '', ['coop', 'battle_royale'], true) ? $input['mode'] : 'coop';
    $maxPlayers = max(2, min(4, (int)($input['max_players'] ?? 4)));
    $stageNumber = max(1, min(500, (int)($input['stage_number'] ?? 1)));
    $stageSeed = random_int(10000, 999999);

    $roomCode = '';
    $attempts = 0;
    do {
        $roomCode = (string)random_int(100000, 999999);
        $check = $db->prepare("SELECT id FROM rooms WHERE room_code = :code AND status != 'finished' LIMIT 1");
        $check->execute([':code' => $roomCode]);
        $attempts++;
    } while ($check->fetch() && $attempts < 20);

    $db->beginTransaction();
    try {
        $insertRoom = $db->prepare("
            INSERT INTO rooms (room_code, room_name, host_player_id, mode, max_players, stage_number, stage_seed, status)
            VALUES (:code, :name, :host, :mode, :max_p, :stage, :seed, 'waiting')
        ");
        $insertRoom->execute([
            ':code' => $roomCode,
            ':name' => $roomName,
            ':host' => $playerId,
            ':mode' => $mode,
            ':max_p' => $maxPlayers,
            ':stage' => $stageNumber,
            ':seed' => $stageSeed,
        ]);
        $roomId = (int)$db->lastInsertId();

        $insertMember = $db->prepare("
            INSERT INTO room_players (room_id, player_id, slot_index, is_ready, current_hp)
            VALUES (:r, :p, 0, 1, 100)
        ");
        $insertMember->execute([':r' => $roomId, ':p' => $playerId]);
        $db->commit();
    } catch (Throwable $e) {
        $db->rollBack();
        error_log("[YeraltiSavaslari CreateRoom] " . $e->getMessage());
        Database::sendResponse(false, "Oda oluşturulamadı.", null, 500);
    }

    Database::sendResponse(true, "Oda başarıyla oluşturuldu.", [
        "room_id" => $roomId,
        "room_code" => $roomCode,
        "stage_seed" => $stageSeed,
        "mode" => $mode
    ], 201);
}

// 3. 6 Haneli Oda Kodu ile Odaya Katıl
if ($action === 'join_room') {
    // 6 haneli kodun kaba kuvvetle denenmesini önler: oyuncu + IP başına 10 dakikada 20 deneme.
    Database::rateLimit($db, 'join_room_' . $playerId, 20, 600);
    $roomCode = trim((string)($input['room_code'] ?? ''));
    if (!preg_match('/^\d{6}$/', $roomCode)) {
        Database::sendResponse(false, "Geçersiz oda kodu.", null, 400);
    }

    $db->beginTransaction();
    try {
        // Satır kilidi: aynı anda gelen katılımlarda doluluk aşılmasın
        $findRoom = $db->prepare("SELECT * FROM rooms WHERE room_code = :code AND status = 'waiting' LIMIT 1 FOR UPDATE");
        $findRoom->execute([':code' => $roomCode]);
        $room = $findRoom->fetch();

        if (!$room) {
            $db->rollBack();
            Database::sendResponse(false, "Oda bulunamadı veya oyun çoktan başladı.", null, 404);
        }

        $roomId = (int)$room['id'];
        $countStmt = $db->prepare("SELECT COUNT(*) as count FROM room_players WHERE room_id = :r");
        $countStmt->execute([':r' => $roomId]);
        $currentCount = (int)$countStmt->fetch()['count'];

        if ($currentCount >= (int)$room['max_players']) {
            $db->rollBack();
            Database::sendResponse(false, "Oda tamamen dolu!", null, 400);
        }

        $insert = $db->prepare("
            INSERT INTO room_players (room_id, player_id, slot_index, is_ready, current_hp)
            VALUES (:r, :p, :slot, 0, 100)
            ON DUPLICATE KEY UPDATE is_ready = 0
        ");
        $insert->execute([':r' => $roomId, ':p' => $playerId, ':slot' => $currentCount]);
        $db->commit();
    } catch (Throwable $e) {
        if ($db->inTransaction()) { $db->rollBack(); }
        error_log("[YeraltiSavaslari JoinRoom] " . $e->getMessage());
        Database::sendResponse(false, "Odaya katılınamadı.", null, 500);
    }

    Database::sendResponse(true, "Odaya başarıyla katıldınız!", $room);
}

// 4. Lobi / Oda Detayı ve Madencileri Getir (yalnızca oda üyeleri)
if ($action === 'get_room_details') {
    $roomId = (int)($_GET['room_id'] ?? $input['room_id'] ?? 0);
    Database::requireRoomMember($db, $roomId, $playerId);

    $roomStmt = $db->prepare("SELECT * FROM rooms WHERE id = :id LIMIT 1");
    $roomStmt->execute([':id' => $roomId]);
    $room = $roomStmt->fetch();

    if (!$room) {
        Database::sendResponse(false, "Oda bulunamadı.", null, 404);
    }

    $membersStmt = $db->prepare("
        SELECT rp.*, p.player_tag, p.username, p.trophies, p.equipped_skin_id, p.unlocked_stage
        FROM room_players rp
        JOIN players p ON rp.player_id = p.id
        WHERE rp.room_id = :r
        ORDER BY rp.slot_index ASC
    ");
    $membersStmt->execute([':r' => $roomId]);
    $room['players'] = $membersStmt->fetchAll();

    Database::sendResponse(true, "Oda detayları getirildi.", $room);
}

// 5. Hazır Olma Durumunu Değiştir (yalnızca kendi durumu)
if ($action === 'toggle_ready') {
    $roomId = (int)($input['room_id'] ?? 0);
    Database::requireRoomMember($db, $roomId, $playerId);

    $stmt = $db->prepare("
        UPDATE room_players
        SET is_ready = NOT is_ready, last_ping = NOW()
        WHERE room_id = :r AND player_id = :p
    ");
    $stmt->execute([':r' => $roomId, ':p' => $playerId]);

    Database::sendResponse(true, "Hazır olma durumu güncellendi.");
}

// 6. Maçı Başlat (Sadece Kurucu)
if ($action === 'start_game') {
    $roomId = (int)($input['room_id'] ?? 0);

    $checkHost = $db->prepare("SELECT host_player_id FROM rooms WHERE id = :r LIMIT 1");
    $checkHost->execute([':r' => $roomId]);
    $host = $checkHost->fetch();

    if (!$host || (int)$host['host_player_id'] !== $playerId) {
        Database::sendResponse(false, "Sadece oda kurucusu maçı başlatabilir.", null, 403);
    }

    $update = $db->prepare("UPDATE rooms SET status = 'in_game' WHERE id = :r AND status = 'waiting'");
    $update->execute([':r' => $roomId]);

    Database::sendResponse(true, "Maç başlatıldı! 🌋");
}

Database::sendResponse(false, "Geçersiz istek.", null, 404);
