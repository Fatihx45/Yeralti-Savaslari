<div align="center">

# ⛏️ Yeraltı Savaşları (Underground Wars)

### *500 Katmanlı Prosedürel Madencilik, Gerçek Zamanlı Battle Royale & 9 Kişilik AI Takım Mücadelesi*

[![Version](https://img.shields.io/badge/Version-1.0.2%2B15-blueviolet?style=for-the-badge)](yeralti-savaslari-app/pubspec.yaml)
[![Flutter](https://img.shields.io/badge/Flutter-3.10+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.10.4+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Riverpod](https://img.shields.io/badge/State-Riverpod_2.5-40c4ff?style=for-the-badge)](https://riverpod.dev)
[![Firebase](https://img.shields.io/badge/Firebase-FCM_%26_Core-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![PHP](https://img.shields.io/badge/Backend-PHP_8.x-777BB4?style=for-the-badge&logo=php&logoColor=white)](https://php.net)
[![MySQL](https://img.shields.io/badge/Database-MySQL_8.x-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://mysql.com)
[![Tests](https://img.shields.io/badge/Test_Suites-18_Specs-2ea44f?style=for-the-badge)](yeralti-savaslari-app/test)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Windows-success?style=for-the-badge)]()

<p align="center">
  <b>Yeraltı Savaşları</b>; prosedürel 500 katmanlı maden dünyasında stratejik kazı yaptığınız, Titan boss'larla savaştığınız, <b>9 kişilik otonom AI madenci ekibi</b> yönettiğiniz ve özel PHP/MySQL REST mimarisi üzerinden <b>Battle Royale &amp; Co-op</b> çok oyunculu arenalarda rekabet ettiğiniz, uçtan uca tasarlanmış çapraz platform bir oyun ekosistemidir.
</p>

[🎮 Oyun Sistemleri](#-oyun-sistemleri) • [🏗️ Sistem Mimarisi](#️-sistem-mimarisi) • [📦 Monorepo Yapısı](#-monorepo-yapısı) • [🔌 Backend API](#-backend--api-referansı) • [🛠️ Teknoloji Yığını](#️-teknoloji-yığını) • [🚀 Kurulum & Derleme](#-kurulum--derleme) • [🧪 Test Altyapısı](#-test-altyapısı)

---

</div>

## 🎮 Oyun Sistemleri

| Sistem | Açıklama |
|---|---|
| **⛏️ 500 Katmanlı Prosedürel Madencilik** | 10 farklı biyom (Yüzey Toprağı → Kristal Mağaraları → Magma Odaları → Kadim Çekirdek), katmana bağlı sertlik eğrileri, patlayıcı gaz cepleri, lav sızıntıları, gizli hazine sandıkları ve `CustomPainter` tabanlı yüksek FPS ızgara render motoru. |
| **⚔️ Battle Royale & Co-op Çok Oyunculu** | 1v1 ve çok oyunculu arenalar, yükselen lav & daralan güvenli bölge mekaniği, canlı skor tablosu, envanter slot çubuğu, oda kurma/katılma ve otomatik matchmaking kuyruğu. |
| **🤖 9 Kişilik Otonom AI Madenci Takımı** | Kazıcı, Taşıyıcı, Koruyucu ve Kaşif rollerine sahip yapay zekâ ekibi ile eşzamanlı kazı otomasyonu, takım lobisi ve pasif kaynak üretimi. |
| **🔨 Demirhane (Forge) & Silah Dükkanı** | Kazmalar, matkaplar, lazer kazıcılar, plazma kesiciler, zırh setleri, oksijen tüpleri, dinamitler, maden radarları ve kademeli geliştirme ağaçları. |
| **📅 Canlı Operasyonlar & Sosyal Sistem** | Günlük Maden (`daily_mine`), Günlük Giriş Ödülleri (`daily_reward`), Görev Zincirleri (`quests`), Kostüm & Kozmetik Mağazası (`cosmetics`), Arkadaşlık & Oda Daveti (`friends`) ve Etkileşimli Öğretici (`tutorial` & `onboarding`). |
| **🔔 Bildirim & Gelir Altyapısı** | Firebase Cloud Messaging (FCM) push bildirimleri, `timezone` destekli zamanlanmış yerel bildirimler ve Google Mobile Ads (AdMob) entegrasyonu. |

---

## 🏗️ Sistem Mimarisi

Uygulama, **Feature-First Clean Architecture** prensiplerine göre katmanlandırılmıştır (`domain` → `application` → `presentation`). Durum yönetimi **Riverpod 2.5** ile reaktif olarak sağlanır; çok oyunculu senkronizasyon, eşleştirme ve sosyal özellikler **PHP 8 / MySQL 8** REST API üzerinden yürütülür.

```mermaid
flowchart LR
    subgraph Client["📱 Flutter İstemcisi (yeralti-savaslari-app)"]
        UI["Presentation Layer\n(Screens, Widgets, CustomPainter)"]
        State["Application Layer\n(Riverpod Notifiers & AI Engine)"]
        Domain["Domain Layer\n(Models & Stage Configs)"]
        Core["Core Services\n(Audio, AdMob, Local/Push Notifications, Prefs)"]
        UI --> State
        State --> Domain
        State --> Core
    end

    subgraph Cloud["☁️ Harici Servisler"]
        FCM["Firebase Cloud Messaging"]
        AdMob["Google Mobile Ads"]
    end

    subgraph Backend["⚙️ cPanel PHP 8 REST API"]
        Auth["auth.php"]
        Rooms["rooms.php"]
        Match["matchmaking.php"]
        Sync["game_sync.php"]
        Friends["friends.php"]
        Report["report.php"]
        DB[("MySQL 8.x\nVeritabanı")]
        Auth & Rooms & Match & Sync & Friends & Report --> DB
    end

    subgraph Web["🌐 Web Vitrini (yeralti-savaslari-web)"]
        Landing["index.html / Canvas FX\napp-ads.txt / Gizlilik Politikası"]
    end

    State <-->|HTTPS / JSON| Backend
    Core <--> FCM
    Core <--> AdMob
```

---

## 📦 Monorepo Yapısı

```plaintext
Yeralti-Savaslari/
├── 📱 yeralti-savaslari-app/            # Flutter Çapraz Platform Uygulaması (v1.0.2+15)
│   ├── lib/
│   │   ├── main.dart                    # Uygulama giriş noktası & ProviderScope
│   │   ├── core/                        # Tema, renk paleti, ses motoru, AdMob, ağ/API istemcisi
│   │   └── features/                    # 14 bağımsız özellik modülü (Feature-First)
│   │       ├── ai_team/                 # 9 kişilik AI madenci motoru ve lobi
│   │       ├── battle_royale/           # BR arayüzü, skor tablosu, geri sayım, sonuç diyaloğu
│   │       ├── cosmetics/               # Kostüm ve ekipman özelleştirme
│   │       ├── daily_mine/              # Günlük özel maden etkinliği
│   │       ├── daily_reward/            # Günlük giriş ödül serisi
│   │       ├── friends/                 # Arkadaş listesi, istekler ve oyun davetleri
│   │       ├── mining/                  # 500 katmanlı kazı ızgarası, Forge, Silah Dükkanı, Boss
│   │       ├── multiplayer/             # Oda kurma, katılma ve lobi yönetimi
│   │       ├── onboarding/              # İlk kullanım akışı
│   │       ├── profile/                 # Oyuncu profili ve istatistik kartları
│   │       ├── quests/                  # Günlük görev motoru
│   │       ├── settings/                # Ses, dil ve uygulama ayarları
│   │       ├── splash/                  # Lav parçacık animasyonlu açılış ekranı
│   │       └── tutorial/                # Etkileşimli oyun içi eğitim
│   ├── backend/                         # cPanel uyumlu PHP 8 + MySQL 8 API
│   │   ├── api/                         # auth, rooms, matchmaking, game_sync, friends, report
│   │   ├── config/                      # Veritabanı bağlantı yapılandırması
│   │   ├── database.sql                 # Ana veritabanı şeması
│   │   └── matchmaking_tables.sql       # Eşleştirme kuyruğu tabloları
│   ├── assets/                          # Görseller, ikonlar, SFX & BGM ses paketleri
│   ├── scripts/                         # Yardımcı araçlar (ör. generate_audio.py)
│   └── test/                            # 18 birim, widget ve entegrasyon test dosyası
│
├── 🌐 yeralti-savaslari-web/            # Statik Tanıtım Sitesi & Mağaza Uyumluluk Dosyaları
│   ├── index.html                       # Ana vitrin (Canvas parçacık motoru, galeri, biyomlar)
│   ├── gizlilik-politikasi.html         # Google Play / App Store gizlilik politikası
│   ├── app-ads.txt                      # AdMob yetkili satıcı doğrulaması
│   ├── robots.txt & sitemap.xml         # SEO yapılandırması
│   └── css/ js/ img/                    # Stil, etkileşim ve medya varlıkları
│
└── 📄 README.md                         # Proje ana dokümantasyonu
```

---

## 🔌 Backend & API Referansı

Çok oyunculu, eşleştirme ve sosyal özellikler `yeralti-savaslari-app/backend/` altındaki hafif ve cPanel uyumlu PHP REST servisleriyle çalışır:

| Endpoint | Sorumluluk |
|---|---|
| `api/auth.php` | Oyuncu kaydı, oturum açma ve kimlik doğrulama |
| `api/rooms.php` | Özel oda oluşturma, odaya katılma, hazır durumu ve lobi yönetimi |
| `api/matchmaking.php` | Otomatik rakip/takım eşleştirme kuyruğu |
| `api/game_sync.php` | Oyun içi konum, kazı ve skor durumu senkronizasyonu |
| `api/friends.php` | Arkadaş ekleme, istek onaylama ve oda daveti gönderme |
| `api/report.php` | Oyuncu şikayet ve moderasyon kayıtları |

### Sunucu Kurulumu
1. Sunucunuzda (cPanel / VPS) yeni bir **MySQL 8.x** veritabanı oluşturun.
2. `backend/database.sql` ve `backend/matchmaking_tables.sql` şemalarını içe aktarın.
3. `backend/api/` ve `backend/config/` dizinlerini sunucunuza yükleyip `config/database.php` bilgilerini güncelleyin.
4. Flutter tarafında `lib/core/network/cpanel_api_service.dart` içindeki temel API URL'sini kendi alan adınıza yönlendirin.
5. Ayrıntılı canlıya alma adımları için [API_CANLIYA_ALMA_REHBERI.md](yeralti-savaslari-app/API_CANLIYA_ALMA_REHBERI.md) ve [README_CPANEL_KURULUM.md](yeralti-savaslari-app/backend/README_CPANEL_KURULUM.md) dosyalarına bakın.

---

## 🛠️ Teknoloji Yığını

| Katman | Teknoloji | Sürüm / Detay |
|---|---|---|
| **UI & Oyun Motoru** | Flutter & Dart | Dart `^3.10.4`, CustomPainter 2D Render |
| **State Management** | `flutter_riverpod` | `^2.5.1` |
| **Ses Motoru** | `audioplayers` | `^6.0.0` (BGM + SFX kanal yönetimi) |
| **Bildirimler** | `firebase_messaging` + `flutter_local_notifications` | `^15.1.5` / `^18.0.1` + `timezone ^0.9.4` |
| **Gelir Modeli** | `google_mobile_ads` | `^5.2.0` (Banner, Geçiş & Ödüllü Reklam) |
| **Ağ & Yerel Depolama** | `http` + `shared_preferences` | `^1.2.0` / `^2.2.3` |
| **Tipografi** | `google_fonts` | `^6.2.1` |
| **Backend & DB** | PHP 8.x + MySQL 8.x | PDO tabanlı RESTful API |
| **Web Vitrini** | HTML5 / CSS3 / Vanilla JS | Sıfır bağımlılıklı, responsive statik site |

---

## 🚀 Kurulum & Derleme

### Ön Koşullar
- **Flutter SDK** (Dart `3.10.4+` ile uyumlu)
- **Android Studio** veya **VS Code** (Flutter & Dart eklentileri)
- Release derlemesi için Android imza yapılandırması (`android/key.properties` — repoya dahil edilmez)

### Hızlı Başlangıç

```bash
# 1. Depoyu klonlayın
git clone https://github.com/Fatihx45/Yeralti-Savaslari.git
cd Yeralti-Savaslari/yeralti-savaslari-app

# 2. Bağımlılıkları yükleyin
flutter pub get

# 3. Kod analizi ve testleri çalıştırın
flutter analyze
flutter test

# 4. Uygulamayı başlatın
flutter run
```

### Üretim (Release) Derlemeleri

```bash
# Android App Bundle (Google Play)
flutter build appbundle --release

# Android APK
flutter build apk --release

# Web
flutter build web --release
```

---

## 🧪 Test Altyapısı

Proje, oyun mekanikleri, ekonomi, çok oyunculu senkronizasyon, arkadaşlık ve yerelleştirme katmanlarını kapsayan **18 test paketi** içerir:

```bash
cd yeralti-savaslari-app
flutter test
```

<details>
<summary><b>📋 Tüm Test Paketlerini Görüntüle (18 Dosya)</b></summary>

- **Çekirdek Oyun & İlerleme:** `game_logic_test.dart`, `stage_config_test.dart`, `stage_select_test.dart`, `forge_upgrade_test.dart`, `weapon_and_shop_test.dart`
- **AI & Battle Royale:** `ai_team_mining_test.dart`, `battle_royale_test.dart`
- **Çok Oyunculu & Sosyal:** `multiplayer_logic_test.dart`, `multiplayer_friend_invite_test.dart`, `friends_system_test.dart`, `friends_and_multiplayer_test.dart`, `cpanel_backend_integration_test.dart`
- **UI, Ses & Sistem:** `audio_service_test.dart`, `localization_test.dart`, `profile_settings_test.dart`, `splash_screen_test.dart`, `refactored_modules_test.dart`, `widget_test.dart`

</details>

---

## 🌐 Web Tanıtım Sitesi

`yeralti-savaslari-web/` dizini, oyun için sıfır bağımlılıklı modern bir vitrin ve mağaza doğrulama altyapısı sunar:
- **Görsel Deneyim:** Canvas tabanlı kıvılcım/lav parçacık efektleri, biyom tanıtım kartları ve lightbox ekran görüntüsü galerisi.
- **Mağaza & SEO Hazırlığı:** `app-ads.txt`, `gizlilik-politikasi.html`, `sitemap.xml` ve `robots.txt` doğrudan barındırmaya hazırdır.

---

## 🤝 Katkıda Bulunma

1. Depoyu **Fork**'layın.
2. Yeni bir özellik dalı açın: `git checkout -b feat/yeni-ozellik`
3. Değişikliklerinizi test edip commit'leyin: `git commit -m "feat: yeni özellik eklendi"`
4. Dalınızı gönderin: `git push origin feat/yeni-ozellik`
5. Bir **Pull Request** oluşturun.

---

<div align="center">
  <sub>Geliştirici: <b>Fatihx45</b> • Yeraltı Savaşları © 2026</sub>
</div>
