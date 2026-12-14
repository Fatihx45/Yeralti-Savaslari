# Yeraltı Savaşları — cPanel API Canlıya Alma ve Play Store Uyumluluk Rehberi

Bu rehber, **Yeraltı Savaşları** uygulamasının cPanel PHP/MySQL API'sini güvenli ve Google Play Store politikalarına uygun şekilde canlıya almanız için adım adım hazırlanmıştır.

---

## 1. Hazır Backend Dosyaları

- `backend/database.sql` — 7 tablolu güncel MySQL şeması (`players`, `rooms`, `room_players`, `game_events`, `friends`, `matchmaking_queue`, `reports`)
- `backend/config/database.php` — PDO bağlantısı, `Bearer Token` kimlik doğrulama, girdi temizleme ve otomatik veri temizliği
- `backend/config/config.example.php` — Veritabanı şablon dosyası (sunucuda `config.local.php` olarak kaydedilir)
- `backend/config/.htaccess` — `config/` klasörüne dışarıdan doğrudan erişimi engeller
- `backend/api/auth.php` — Giriş/kayıt (token üretimi), profil güncelleme ve **hesap silme (`delete_account`)**
- `backend/api/rooms.php` — Oda kurma, listeleme ve katılma
- `backend/api/game_sync.php` — Canlı maç olay senkronizasyonu
- `backend/api/friends.php` — Arkadaş arama ve sosyal liste
- `backend/api/matchmaking.php` — Küresel eşleşme kuyruğu (`enqueue`, `poll`, `cancel`)
- `backend/api/report.php` — UGC oyuncu bildirim ucu (Play Store UGC uyumu)
- `backend/public/gizlilik-politikasi.html` — Play Console için hazır Gizlilik Politikası sayfası
- `backend/public/hesap-silme.html` — Play Console için hazır Hesap Silme web sayfası

---

## 2. Adım Adım cPanel Kurulumu

### Adım 1: Veritabanı Oluşturma
1. cPanel -> **MySQL® Veritabanı Sihirbazı**'nı açın.
2. Yeni bir veritabanı ve kullanıcı oluşturun, güçlü bir şifre belirleyin.
3. Kullanıcıya **Tüm Ayrıcalıklar (ALL PRIVILEGES)** verin.

### Adım 2: Tabloları İçe Aktarma (phpMyAdmin)
1. cPanel -> **phpMyAdmin** -> oluşturduğunuz veritabanını seçin.
2. **İçe Aktar (Import)** sekmesinden `backend/database.sql` dosyasını yükleyin.
3. 7 tablonun (`players`, `rooms`, `room_players`, `game_events`, `friends`, `matchmaking_queue`, `reports`) oluştuğunu doğrulayın.

### Adım 3: Dosyaları Yükleme ve Şifre Yapılandırması
1. cPanel -> **Dosya Yöneticisi** ile API subdomain klasörünüze (`api.yeraltisavaslari.olmeztech.com.tr`) gidin.
2. `backend/config/` ve `backend/api/` klasörlerini yükleyin (`.htaccess` gizli dosyasının da yüklendiğinden emin olun).
3. `config/config.example.php` dosyasını kopyalayıp adını **`config.local.php`** yapın ve kendi cPanel veritabanı bilgilerinizi girin.
   - **Önemli:** `config.local.php` dosyasını asla Git'e veya herkese açık ortama yüklemeyin.

### Adım 4: SSL (HTTPS) ve Canlı Test
1. cPanel -> **SSL/TLS Durumu** üzerinden AutoSSL'in aktif olduğunu doğrulayın.
2. Tarayıcıdan şu adrese gidin:
   `https://api.yeraltisavaslari.olmeztech.com.tr/api/auth.php`
3. Aşağıdaki JSON yanıtını görüyorsanız API çalışıyor demektir:
   ```json
   {
     "success": false,
     "message": "Geçersiz istek. 'action' parametresi bekleniyor.",
     "data": null
   }
   ```
4. Güvenlik kontrolü: `https://api.yeraltisavaslari.olmeztech.com.tr/config/config.local.php` adresine gittiğinizde **403 Forbidden** dönmelidir.

---

## 3. Google Play Store Uyumluluk Kontrol Listesi

1. **Gizlilik Politikası ve Hesap Silme Sayfaları:**
   - `backend/public/gizlilik-politikasi.html` ve `backend/public/hesap-silme.html` dosyalarını ana sitenize (örn. `https://olmeztech.com.tr/`) yükleyin.
   - Play Console -> **Uygulama içeriği -> Gizlilik politikası** ve **Veri güvenliği -> Hesap silme URL'si** alanlarına bu adresleri girin.
2. **Veri Güvenliği (Data Safety):**
   - Çevrimdışı sürümde (Multiplayer kapalıyken): Yalnızca **Google AdMob Reklam Kimliği** toplanır.
   - Online API açıldığında: Ek olarak **Kullanıcı adı / Oyuncu etiketi** ve **Oyun ilerlemesi** (TLS ile şifreli aktarım + silme talebi mevcut) beyan edilmelidir.
3. **Flutter Eşleştirmesi:**
   - `lib/core/config/app_config.dart` içindeki `cpanelBaseUrl` değeri `https://api.yeraltisavaslari.olmeztech.com.tr/api` olarak ayarlıdır.
   - `lib/core/network/cpanel_api_service.dart` tüm korumalı isteklerde `Authorization: Bearer <token>` başlığını otomatik gönderir.
