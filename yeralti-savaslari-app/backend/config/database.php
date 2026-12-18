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

    /** Token'ın veritabanında saklanan hali (SHA-256, 64 karakter). */
    public static function hashToken($token) {
        return hash('sha256', (string)$token);
    }

    /**
     * Token ile oyuncuyu bulur. Token veritabanında hash olarak saklanır.
     * Eski düz metin kayıtlar bulunursa ilk kullanımda hash'e çevrilir.
     * 90 günden uzun süredir görülmeyen oturumlar geçersiz sayılır.
     */
    public static function findPlayerByToken(PDO $db, $token) {
        if (!is_string($token) || $token === '' || strlen($token) > 128) {
            return null;
        }
        $hash = self::hashToken($token);
        $stmt = $db->prepare("SELECT * FROM players WHERE auth_token = :h LIMIT 1");
        $stmt->execute([':h' => $hash]);
        $player = $stmt->fetch();

        if (!$player) {
            // Eski düz metin token (geçiş dönemi)
            $stmt = $db->prepare("SELECT * FROM players WHERE auth_token = :t LIMIT 1");
            $stmt->execute([':t' => $token]);
            $player = $stmt->fetch();
            if ($player) {
                $up = $db->prepare("UPDATE players SET auth_token = :h WHERE id = :id");
                $up->execute([':h' => $hash, ':id' => $player['id']]);
                $player['auth_token'] = $hash;
            }
        }

        if ($player && !empty($player['last_seen'])
            && strtotime($player['last_seen']) < time() - 90 * 86400) {
            return null;
        }
        return $player ?: null;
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

        $player = self::findPlayerByToken($db, $token);
        if (!$player) {
            self::sendResponse(false, "Geçersiz veya süresi dolmuş oturum.", null, 401);
        }
        unset($player['auth_token']);
        return $player;
    }

    /**
     * IP başına basit hız sınırı. Sınır aşılırsa 429 döner ve çıkılır.
     * Gerekli tablo ilk kullanımda otomatik oluşturulur.
     */
    public static function rateLimit(PDO $db, $bucket, $maxHits, $windowSeconds) {
        try {
            $db->exec("CREATE TABLE IF NOT EXISTS api_rate_limit (
                bucket_key CHAR(64) NOT NULL,
                window_start INT NOT NULL,
                hits INT NOT NULL DEFAULT 0,
                PRIMARY KEY (bucket_key, window_start)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

            $ip = $_SERVER['REMOTE_ADDR'] ?? 'unknown';
            $key = hash('sha256', $bucket . '|' . $ip);
            $window = (int)(floor(time() / $windowSeconds) * $windowSeconds);

            $db->prepare("DELETE FROM api_rate_limit WHERE window_start < :old")
               ->execute([':old' => time() - 2 * $windowSeconds - 86400]);

            $db->prepare("INSERT INTO api_rate_limit (bucket_key, window_start, hits) VALUES (:k, :w, 1)
                          ON DUPLICATE KEY UPDATE hits = hits + 1")
               ->execute([':k' => $key, ':w' => $window]);

            $stmt = $db->prepare("SELECT hits FROM api_rate_limit WHERE bucket_key = :k AND window_start = :w");
            $stmt->execute([':k' => $key, ':w' => $window]);
            $hits = (int)$stmt->fetchColumn();
        } catch (Throwable $e) {
            error_log("[YeraltiSavaslari RateLimit] " . $e->getMessage());
            return; // Hız sınırı çalışmazsa servisi durdurma
        }
        if ($hits > $maxHits) {
            self::sendResponse(false, "Çok fazla istek. Lütfen daha sonra tekrar deneyin.", null, 429);
        }
    }

    /**
     * Oyuncunun belirtilen odanın üyesi olduğunu doğrular; değilse 403 döner ve çıkılır.
     */
    public static function requireRoomMember(PDO $db, int $roomId, int $playerId) {
        if ($roomId <= 0) {
            self::sendResponse(false, "Geçersiz Oda ID.", null, 400);
        }
        $stmt = $db->prepare("SELECT 1 FROM room_players WHERE room_id = :r AND player_id = :p LIMIT 1");
        $stmt->execute([':r' => $roomId, ':p' => $playerId]);
        if (!$stmt->fetch()) {
            self::sendResponse(false, "Bu odanın üyesi değilsiniz.", null, 403);
        }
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
