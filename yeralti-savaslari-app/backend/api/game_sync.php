<?php
// ==========================================================
// Yeraltı Savaşları - Canlı Maç Senkronizasyonu & Olay Kuyruğu API'si
// Tüm işlemler Bearer token ile doğrulanır ve yalnızca oda
// üyelerine açıktır; gönderen kimliği token'dan alınır.
// ==========================================================

require_once __DIR__ . '/../config/database.php';

$db = (new Database())->getConnection();
$input = Database::getJsonInput();
$action = $_GET['action'] ?? $input['action'] ?? 'sync';
$player = Database::requireAuth($db);
$playerId = (int)$player['id'];

// 1. Yeni Olay Gönder (Kutu Kırma, Mermi Ateşleme, Can Hasarı, Emoji)
if ($action === 'push_event') {
    $roomId = (int)($input['room_id'] ?? 0);
    $eventType = trim((string)($input['event_type'] ?? ''));
    Database::requireRoomMember($db, $roomId, $playerId);

    if ($eventType === '' || !preg_match('/^[a-z0-9_]{1,40}$/i', $eventType)) {
        Database::sendResponse(false, "Geçersiz olay türü.", null, 400);
    }

    $payload = is_array($input['payload'] ?? null)
        ? json_encode($input['payload'], JSON_UNESCAPED_UNICODE)
        : '{}';
    if ($payload === false || strlen($payload) > 2000) {
        Database::sendResponse(false, "Olay verisi geçersiz veya çok büyük.", null, 413);
    }

    $insert = $db->prepare("
        INSERT INTO game_events (room_id, sender_player_id, event_type, payload_json)
        VALUES (:r, :p, :type, :payload)
    ");
    $insert->execute([
        ':r' => $roomId,
        ':p' => $playerId,
        ':type' => $eventType,
        ':payload' => $payload,
    ]);

    Database::sendResponse(true, "Olay kaydedildi.", ["event_id" => $db->lastInsertId()]);
}

// 2. Yeni Olayları Çek (Polling Senkronizasyonu)
if ($action === 'fetch_events') {
    $roomId = (int)($_GET['room_id'] ?? $input['room_id'] ?? 0);
    $lastEventId = (int)($_GET['last_event_id'] ?? $input['last_event_id'] ?? 0);
    Database::requireRoomMember($db, $roomId, $playerId);

    $stmt = $db->prepare("
        SELECT id, sender_player_id, event_type, payload_json, created_at
        FROM game_events
        WHERE room_id = :r AND id > :last_id
        ORDER BY id ASC
        LIMIT 50
    ");
    $stmt->execute([':r' => $roomId, ':last_id' => $lastEventId]);

    $events = [];
    foreach ($stmt->fetchAll() as $row) {
        $events[] = [
            "id" => (int)$row['id'],
            "sender_player_id" => (int)$row['sender_player_id'],
            "event_type" => $row['event_type'],
            "payload" => json_decode($row['payload_json'], true) ?? $row['payload_json'],
            "created_at" => $row['created_at'],
        ];
    }

    Database::sendResponse(true, "Olaylar getirildi.", $events);
}

// 3. Canlı Oyuncu Can & Skor Güncelleme (yalnızca kendi kaydı)
if ($action === 'update_player_stats') {
    $roomId = (int)($input['room_id'] ?? 0);
    Database::requireRoomMember($db, $roomId, $playerId);

    $currentHp = max(0, min(1000, (int)($input['current_hp'] ?? 100)));
    $score = max(0, min(1000000, (int)($input['score'] ?? 0)));
    $isAlive = !empty($input['is_alive']) ? 1 : 0;

    $stmt = $db->prepare("
        UPDATE room_players
        SET current_hp = :hp, score = :score, is_alive = :alive, last_ping = NOW()
        WHERE room_id = :r AND player_id = :p
    ");
    $stmt->execute([
        ':hp' => $currentHp,
        ':score' => $score,
        ':alive' => $isAlive,
        ':r' => $roomId,
        ':p' => $playerId,
    ]);

    Database::sendResponse(true, "İstatistikler güncellendi.");
}

Database::sendResponse(false, "Geçersiz istek.", null, 404);
