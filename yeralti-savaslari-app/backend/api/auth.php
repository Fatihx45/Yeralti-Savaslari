<?php
// ==========================================================
// Yeraltı Savaşları - Kimlik Doğrulama, Profil & Hesap Silme API'si
// ==========================================================

require_once __DIR__ . '/../config/database.php';

$db = (new Database())->getConnection();
$input = Database::getJsonInput();
$action = $_GET['action'] ?? $input['action'] ?? '';

if (empty($action)) {
    Database::sendResponse(false, "Geçersiz istek. 'action' parametresi bekleniyor.", null, 400);
}

// 1. GİRİŞ VEYA YENİ KAYIT (Token Üretimi)
if ($action === 'login_or_register') {
    $username = Database::sanitizeText($input['username'] ?? 'Madenci', 32, 'Madenci');
    $playerTag = trim($input['player_tag'] ?? '');
    $existingToken = Database::getBearerToken();

    // Mevcut oturum token'ı ile giriş
    if (!empty($existingToken)) {
        $player = Database::findPlayerByToken($db, $existingToken);

        if ($player) {
            $update = $db->prepare("UPDATE players SET username = :username, status = 'online', last_seen = NOW() WHERE id = :id");
            $update->execute([':username' => $username, ':id' => $player['id']]);
            $player['username'] = $username;
            unset($player['auth_token']); // istemcide zaten var, tekrar dönmeyiz
            Database::sendResponse(true, "Giriş başarılı.", $player);
        }
    }

    // Yeni hesap açma: IP başına saatte en fazla 5
    Database::rateLimit($db, 'register', 5, 3600);

    // Yeni Oyuncu Kaydı, Benzersiz #TAG ve Güvenli Token Üretimi
    $generatedTag = '';
    $attempts = 0;
    do {
        $generatedTag = '#' . str_pad((string)random_int(1000, 9999), 4, '0', STR_PAD_LEFT);
        $checkStmt = $db->prepare("SELECT id FROM players WHERE player_tag = :tag LIMIT 1");
        $checkStmt->execute([':tag' => $generatedTag]);
        $attempts++;
    } while ($checkStmt->fetch() && $attempts < 25);

    $authToken = bin2hex(random_bytes(32));

    $insert = $db->prepare("
        INSERT INTO players (player_tag, username, auth_token, trophies, unlocked_stage, gold, gems, status, last_seen)
        VALUES (:tag, :username, :token, 100, 1, 150, 15, 'online', NOW())
    ");
    $insert->execute([
        ':tag'      => $generatedTag,
        ':username' => $username,
        ':token'    => Database::hashToken($authToken), // veritabanında yalnızca hash
    ]);

    $newId = (int)$db->lastInsertId();
    $stmt = $db->prepare("SELECT * FROM players WHERE id = :id LIMIT 1");
    $stmt->execute([':id' => $newId]);
    $newPlayer = $stmt->fetch();
    $newPlayer['auth_token'] = $authToken; // düz token yalnızca bu yanıtta, bir kez döner

    Database::sendResponse(true, "Yeni madenci kaydı oluşturuldu.", $newPlayer, 201);
}

// 2. PROFİL GÜNCELLEME (Bearer Token Zorunlu)
if ($action === 'update_profile') {
    $player = Database::requireAuth($db);

    // Sunucu oyun mantığını bilmediği için istemci değerlerine tam güvenmeyiz:
    // tek istekte olabilecek en yüksek artışa sınır koyarız, azalışa izin veririz.
    $clamp = function (string $key, int $max, int $maxIncrease) use ($input, $player): int {
        $current = (int)$player[$key];
        $wanted  = (int)($input[$key] ?? $current);
        return max(0, min($wanted, $current + $maxIncrease, $max));
    };
    $trophies = $clamp('trophies', 100000, 60);
    $stage    = max(1, $clamp('unlocked_stage', 500, 2));
    $gold     = $clamp('gold', 10000000, 5000);
    $gems     = $clamp('gems', 100000, 25);
    $skin     = Database::sanitizeText($input['equipped_skin_id'] ?? $player['equipped_skin_id'], 50, 'skin_miner_default');

    $stmt = $db->prepare("
        UPDATE players
        SET trophies = :trophies, unlocked_stage = :stage, gold = :gold, gems = :gems, equipped_skin_id = :skin, last_seen = NOW()
        WHERE id = :id
    ");
    $stmt->execute([
        ':trophies' => $trophies,
        ':stage'    => $stage,
        ':gold'     => $gold,
        ':gems'     => $gems,
        ':skin'     => $skin,
        ':id'       => (int)$player['id'],
    ]);

    Database::sendResponse(true, "Profil güncellendi.");
}

// 3. HESAP VE VERİ SİLME (Google Play Store Zorunlu Gereksinim)
if ($action === 'delete_account') {
    $player = Database::requireAuth($db);
    $pid = (int)$player['id'];

    $db->beginTransaction();
    try {
        $db->prepare("DELETE FROM matchmaking_queue WHERE player_id = :id")->execute([':id' => $pid]);
        $db->prepare("DELETE FROM room_players WHERE player_id = :id")->execute([':id' => $pid]);
        $db->prepare("DELETE FROM friends WHERE player_id = :id OR friend_id = :id2")->execute([':id' => $pid, ':id2' => $pid]);
        $db->prepare("DELETE FROM game_events WHERE sender_player_id = :id")->execute([':id' => $pid]);
        $db->prepare("DELETE FROM players WHERE id = :id")->execute([':id' => $pid]);
        $db->commit();
        Database::sendResponse(true, "Hesabınız ve ilişkili tüm sunucu verileriniz kalıcı olarak silindi.");
    } catch (Throwable $e) {
        $db->rollBack();
        error_log("[YeraltiSavaslari DeleteAccount] " . $e->getMessage());
        Database::sendResponse(false, "Hesap silinirken bir hata oluştu.", null, 500);
    }
}

Database::sendResponse(false, "Bilinmeyen istek.", null, 404);
