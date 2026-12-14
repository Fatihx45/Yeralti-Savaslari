<?php
// ==========================================================
// Yeraltı Savaşları - UGC Şikayet / Bildirim API'si (Play Store Uyumlu)
// ==========================================================

require_once __DIR__ . '/../config/database.php';

$db = (new Database())->getConnection();
$input = Database::getJsonInput();
$player = Database::requireAuth($db);

$reportedId = (int)($input['reported_player_id'] ?? 0);
$reason     = Database::sanitizeText($input['reason'] ?? 'Uygunsuz davranış', 120, 'Uygunsuz davranış');
$details    = Database::sanitizeText($input['details'] ?? '', 500, '');

if ($reportedId <= 0 || $reportedId === (int)$player['id']) {
    Database::sendResponse(false, "Geçersiz bildirim hedefi.", null, 400);
}

$stmt = $db->prepare("
    INSERT INTO reports (reporter_player_id, reported_player_id, reason, details)
    VALUES (:reporter, :reported, :reason, :details)
");
$stmt->execute([
    ':reporter' => (int)$player['id'],
    ':reported' => $reportedId,
    ':reason'   => $reason,
    ':details'  => $details,
]);

Database::sendResponse(true, "Bildiriminiz alındı. İnceleme için teşekkürler.", null, 201);
