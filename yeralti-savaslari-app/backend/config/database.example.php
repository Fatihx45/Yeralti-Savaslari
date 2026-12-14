<?php
// Bu dosyayı database.php olarak kopyalayıp kendi cPanel bilgilerinizi girin.
// database.php dosyası .gitignore içinde olduğu için GitHub'a gönderilmez.
$host = 'localhost';
$dbname = 'VERITABANI_ADI';
$username = 'VERITABANI_KULLANICISI';
$password = 'YENI_GUCLU_SIFRE';

try {
    $pdo = new PDO(
        "mysql:host=$host;dbname=$dbname;charset=utf8mb4",
        $username,
        $password,
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
    );
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Veritabanı bağlantısı kurulamadı.']);
    exit;
}
