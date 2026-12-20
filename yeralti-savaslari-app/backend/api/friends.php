<?php
// ==========================================================
// Yeraltı Savaşları - Arkadaşlık & Sosyal Sistem API'si
// Tüm işlemler Bearer token ile doğrulanır; oyuncu kimliği
// istekten değil token'dan alınır.
// ==========================================================

require_once __DIR__ . '/../config/database.php';

$db = (new Database())->getConnection();
$input = Database::getJsonInput();
$action = $_GET['action'] ?? $input['action'] ?? 'list_friends';
$player = Database::requireAuth($db);
$playerId = (int)$player['id'];

// 1. Arkadaş Listesini Getir (yalnızca kendi listesi)
if ($action === 'list_friends') {
    $stmt = $db->prepare("
        SELECT
            p.id, p.player_tag, p.username, p.trophies, p.unlocked_stage,
            p.equipped_skin_id, p.status, f.gift_available, f.status as friendship_status
        FROM friends f
        JOIN players p ON f.friend_id = p.id
        WHERE f.player_id = :player_id
        ORDER BY p.status ASC, p.trophies DESC
    ");
    $stmt->execute([':player_id' => $playerId]);
    Database::sendResponse(true, "Arkadaşlar listelendi.", $stmt->fetchAll());
}

// 2. #TAG ile Oyuncu Ara
if ($action === 'search_tag') {
    // Oyuncu listesinin toplu taranmasını önler: oyuncu + IP başına 10 dakikada 60 arama.
    Database::rateLimit($db, 'search_tag_' . $playerId, 60, 600);
    $query = trim((string)($_GET['tag'] ?? $input['tag'] ?? ''));
    if ($query === '') {
        Database::sendResponse(false, "Arama etiketi boş bırakılamaz.", null, 400);
    }
    if (mb_strlen($query, 'UTF-8') > 40) {
        Database::sendResponse(false, "Arama metni çok uzun.", null, 400);
    }

    if (!str_starts_with($query, '#') && ctype_digit($query)) {
        $query = '#' . $query;
    }

    // Kullanıcı adı araması: en az 3 karakter, LIKE joker karakterleri kaçırılır
    $like = '%' . addcslashes($query, '%_\\') . '%';
    $nameSearch = mb_strlen($query, 'UTF-8') >= 3;

    $sql = "SELECT id, player_tag, username, trophies, unlocked_stage, equipped_skin_id, status
            FROM players
            WHERE player_tag = :tag" . ($nameSearch ? " OR username LIKE :name" : "") . "
            LIMIT 10";
    $stmt = $db->prepare($sql);
    $params = [':tag' => $query];
    if ($nameSearch) {
        $params[':name'] = $like;
    }
    $stmt->execute($params);

    Database::sendResponse(true, "Arama tamamlandı.", $stmt->fetchAll());
}

// 3. Arkadaş Ekle (#TAG ile)
if ($action === 'add_friend') {
    $friendTag = trim((string)($input['friend_tag'] ?? ''));
    if ($friendTag === '') {
        Database::sendResponse(false, "Eksik parametreler.", null, 400);
    }

    $find = $db->prepare("SELECT id FROM players WHERE player_tag = :tag LIMIT 1");
    $find->execute([':tag' => $friendTag]);
    $target = $find->fetch();

    if (!$target) {
        Database::sendResponse(false, "Bu etikete sahip madenci bulunamadı.", null, 404);
    }

    $targetId = (int)$target['id'];
    if ($targetId === $playerId) {
        Database::sendResponse(false, "Kendinizi arkadaş olarak ekleyemezsiniz.", null, 400);
    }

    $insert = $db->prepare("INSERT IGNORE INTO friends (player_id, friend_id, status) VALUES (:p, :f, 'accepted')");
    $insert->execute([':p' => $playerId, ':f' => $targetId]);
    $insert->execute([':p' => $targetId, ':f' => $playerId]);

    Database::sendResponse(true, "Madenci arkadaş listenize eklendi! 👥");
}

// 4. Hediye Al (her arkadaşlık için yalnızca bir kez)
if ($action === 'claim_gift') {
    $friendId = (int)($input['friend_id'] ?? 0);
    if ($friendId <= 0) {
        Database::sendResponse(false, "Geçersiz arkadaş.", null, 400);
    }

    $stmt = $db->prepare("
        UPDATE friends SET gift_available = 0
        WHERE player_id = :p AND friend_id = :f AND gift_available = 1 AND status = 'accepted'
    ");
    $stmt->execute([':p' => $playerId, ':f' => $friendId]);

    if ($stmt->rowCount() < 1) {
        Database::sendResponse(false, "Alınacak hediye yok.", null, 409);
    }

    Database::sendResponse(true, "Hediye altın toplandı! (+50 Altın)", ["reward_gold" => 50]);
}

Database::sendResponse(false, "Geçersiz istek.", null, 404);
