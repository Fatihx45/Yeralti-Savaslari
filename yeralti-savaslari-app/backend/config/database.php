<?php
// ==========================================================
// Yeraltı Savaşları - cPanel Veritabanı ve Güvenlik Çekirdeği
// ==========================================================

// Güvenlik ve JSON Başlıkları
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");
header("X-Content-Type-Options: nosniff");
header("X-Frame-Options: DENY");

// OPTIONS isteklerini hızlıca yanıtla (Preflight)
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

class Database {
    public $conn = null;

    private function loadConfig() {
        $localPath = __DIR__ . '/config.local.php';
        if (file_exists($localPath)) {
            $cfg = require $localPath;
            if (is_array($cfg)) {
                return $cfg;
            }
        }
        return [
            'host'     => getenv('DB_HOST') ?: 'localhost',
            'db_name'  => getenv('DB_NAME') ?: '',
            'username' => getenv('DB_USER') ?: '',
            'password' => getenv('DB_PASS') ?: '',
        ];
    }

    public function getConnection() {
        $this->conn = null;
        $cfg = $this->loadConfig();

        if (empty($cfg['db_name']) || empty($cfg['username'])) {
            self::sendResponse(false, "Sunucu veritabanı yapılandırması eksik.", null, 500);
        }

        try {
            $dsn = "mysql:host=" . $cfg['host'] . ";dbname=" . $cfg['db_name'] . ";charset=utf8mb4";
            $options = [
                PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES   => false,
            ];
            $this->conn = new PDO($dsn, $cfg['username'], $cfg['password'], $options);
        } catch (PDOException $exception) {
            error_log("[YeraltiSavaslari DB Error] " . $exception->getMessage());
            self::sendResponse(false, "Sunucu geçici olarak kullanılamıyor.", null, 500);
        }
        return $this->conn;
    }

    public static function getJsonInput() {
        $raw = file_get_contents("php://input");
        if (empty($raw)) return [];
        $data = json_decode($raw, true);
        return is_array($data) ? $data : [];
    }

    public static function getBearerToken() {
        $header = $_SERVER['HTTP_AUTHORIZATION']
            ?? $_SERVER['REDIRECT_HTTP_AUTHORIZATION']
            ?? '';
        if (preg_match('/Bearer\s+(\S+)/i', $header, $matches)) {
            return trim($matches[1]);
        }
        return '';
    }

    /**
     * Bearer token ile kimliği doğrulanmış oyuncuyu döndürür.
     * Geçersiz veya eksikse 401 döner ve çıkılır.
     */
    public static function requireAuth(PDO $db) {
        $token = self::getBearerToken();
        if (empty($token)) {
            self::sendResponse(false, "Yetkisiz istek. Oturum anahtarı gerekli.", null, 401);
        }

        $stmt = $db->prepare("SELECT * FROM players WHERE auth_token = :token LIMIT 1");
        $stmt->execute([':token' => $token]);
        $player = $stmt->fetch();

        if (!$player) {
            self::sendResponse(false, "Geçersiz veya süresi dolmuş oturum.", null, 401);
        }
        return $player;
    }

    /**
     * Kullanıcı adı / oda adı temizleme ve uzunluk kontrolü
     */
    public static function sanitizeText($text, $maxLen = 40, $fallback = 'Madenci') {
        $clean = trim(strip_tags((string)$text));
        $clean = preg_replace('/\s+/', ' ', $clean);
        if (mb_strlen($clean, 'UTF-8') > $maxLen) {
            $clean = mb_substr($clean, 0, $maxLen, 'UTF-8');
        }
        return empty($clean) ? $fallback : $clean;
    }

    /**
     * Eski oda ve olay kayıtlarını periyodik temizle (cPanel DB şişmesini önler)
     */
    public static function cleanupStaleData(PDO $db) {
        try {
            $db->exec("DELETE FROM game_events WHERE created_at < (NOW() - INTERVAL 6 HOUR)");
            $db->exec("UPDATE rooms SET status = 'finished' WHERE status != 'finished' AND created_at < (NOW() - INTERVAL 4 HOUR)");
            $db->exec("DELETE FROM matchmaking_queue WHERE created_at < (NOW() - INTERVAL 15 MINUTE)");
        } catch (Throwable $e) {
            error_log("[YeraltiSavaslari Cleanup] " . $e->getMessage());
        }
    }

    public static function sendResponse($success, $message, $data = null, $statusCode = 200) {
        http_response_code($statusCode);
        echo json_encode([
            "success"   => $success,
            "message"   => $message,
            "data"      => $data,
            "timestamp" => time()
        ], JSON_UNESCAPED_UNICODE);
        exit();
    }
}
