<div align="center">

# Yeraltı Savaşları

**Izgara tabanlı madencilik, silahlı savaş ve çok oyunculu arena oyunu.**
500 bölüm, 10 biyom, Flutter istemcisi ve kendi PHP/MySQL sunucusu.

[Gizlilik politikası](yeralti-savaslari-web/gizlilik-politikasi.html) ·
[Backend kurulumu](yeralti-savaslari-app/backend/README_CPANEL_KURULUM.md)

![Flutter](https://img.shields.io/badge/Flutter-Dart_3.10-02569B?logo=flutter&logoColor=white)
![Riverpod](https://img.shields.io/badge/State-Riverpod_2.5-40c4ff)
![PHP](https://img.shields.io/badge/Backend-PHP_8-777BB4?logo=php&logoColor=white)
![MySQL](https://img.shields.io/badge/DB-MySQL-4479A1?logo=mysql&logoColor=white)
![Version](https://img.shields.io/badge/Sürüm-1.1.0+20-informational)

<img src="yeralti-savaslari-app/TANITIM%20FOTO%C4%9ERAFLARI/PLAY_STORE_HAZIR/01_oynanis_madencilik.png" alt="Oynanış" width="720">

</div>

## Oyun

Oyuncu bir ızgaradaki blokları kırarak maden, hazine ve alet toplar. Her kazı hamlesi enerji harcar; bloklar arasında düşmanlar, patlayıcı kutular (TNT) ve gizli mayınlar vardır. Kazıdan çıkan altın ve elmasla silah, alet ve zırh yükseltilir.

| Mod | Ayrıntı |
|---|---|
| **Kampanya** | 500 bölüm, 10 biyom. Her biyom 50 bölüm sürer ve sonunda boss vardır. Zorluk bölüm numarasıyla artar. |
| **Ekip kazısı** | Yapay zekâ madencilerden oluşan 1-10 kişilik takım. Madenciler uzmanlık alanına göre kazar, bot yön seçimi yakındaki değerli bloklara doğru ağırlıklıdır. |
| **Battle Royale** | 2-10 oyuncu. Oda kurma, odaya katılma ve otomatik eşleşme. Süre dolunca kutular kalkar ve serbest dövüş başlar. |
| **Günlük içerik** | Günlük madeni, 7 günlük giriş serisi, haftalık görevler, başarımlar. |
| **Ekonomi** | Atölyede alet ve silah yükseltme (5 seviye), silah mağazası, mermi sistemi, kozmetikler, ödüllü reklamla seri kurtarma. |

### Biyomlar

Kızıl Toprak Vadisi, Bakır Yamaçları, Kömür Galerileri, Demir Kemer, Zümrüt Mağaraları, Obsidyen Yarıkları, Ejder Damarı, Buzul Çekirdeği, Volkanik Uçurum, Titan'ın Kalbi.

### Ekran görüntüleri

<table>
  <tr>
    <td><img src="yeralti-savaslari-app/TANITIM%20FOTO%C4%9ERAFLARI/PLAY_STORE_HAZIR/02_ana_menu.png" alt="Ana menü"></td>
    <td><img src="yeralti-savaslari-app/TANITIM%20FOTO%C4%9ERAFLARI/PLAY_STORE_HAZIR/03_ekip_kazisi.png" alt="Ekip kazısı"></td>
  </tr>
  <tr>
    <td><img src="yeralti-savaslari-app/TANITIM%20FOTO%C4%9ERAFLARI/PLAY_STORE_HAZIR/04_silah_magazasi.png" alt="Silah mağazası"></td>
    <td><img src="yeralti-savaslari-app/TANITIM%20FOTO%C4%9ERAFLARI/PLAY_STORE_HAZIR/05_madenci_atolyesi.png" alt="Madenci atölyesi"></td>
  </tr>
</table>

## Mimari

İstemci, özellik başına klasör düzeniyle yazılmıştır. Her özellik kendi içinde `domain` (modeller, servisler), `application` (Riverpod notifier'ları) ve `presentation` (ekranlar, widget'lar) katmanlarına ayrılır. Izgara `CustomPainter` ile çizilir.

```mermaid
flowchart LR
    subgraph Istemci["Flutter istemcisi"]
        UI[presentation] --> App[application: Riverpod]
        App --> Dom[domain: modeller ve servisler]
        App --> Core[core: ses, reklam, bildirim, ağ, depolama]
    end
    Core -->|HTTPS / JSON| API
    Core --> FCM[Firebase Cloud Messaging]
    Core --> Ads[AdMob]
    subgraph Sunucu["PHP 8 REST API"]
        API[api/*.php] --> DB[(MySQL)]
    end
```

Çok oyunculu mod WebSocket kullanmaz. İstemci sunucuyu periyodik sorgular: lobide 1,2 saniyede bir, maç içinde 500 ms'de bir (`lib/core/config/app_config.dart`). Sunucu erişilemezse oyun çevrimdışı ve botlarla devam edebilir.

### Depo yapısı

```
yeralti-savaslari-app/     Flutter uygulaması
  lib/core/                tema, ses, reklam, bildirim, ağ istemcisi, yerelleştirme
  lib/features/            mining, battle_royale, ai_team, multiplayer, friends,
                           quests, daily_reward, daily_mine, cosmetics, profile,
                           settings, onboarding, tutorial, splash
  backend/                 PHP API, SQL şemaları, kurulum notları
  test/                    18 test dosyası
  scripts/                 yardımcı betikler (ses üretimi)
yeralti-savaslari-web/     tanıtım sayfası, gizlilik politikası, hesap silme, app-ads.txt
```

## Backend

`yeralti-savaslari-app/backend/` altında bağımlılıksız PHP 8 ve PDO ile yazılmış, cPanel barındırmada çalışan bir REST API vardır. Her uç nokta `action` parametresiyle çalışır.

| Dosya | İş |
|---|---|
| `api/auth.php` | Kayıt/giriş (`login_or_register`), profil güncelleme, hesap silme |
| `api/rooms.php` | Oda listesi, oluşturma, katılma, hazır durumu |
| `api/matchmaking.php` | Eşleşme kuyruğu |
| `api/game_sync.php` | Maç içi durum eşitleme |
| `api/friends.php` | Arkadaş listesi, istek, davet |
| `api/report.php` | Oyuncu şikayeti |

Güvenlik tarafında yapılanlar:

- Oturum belirteçleri veritabanında SHA-256 özeti olarak saklanır; eski düz metin belirteçler ilk girişte özete çevrilir.
- Oyuncu kimliği istekten değil belirteçten alınır; oda ve eşitleme işlemleri yalnızca oda üyelerine açıktır.
- Hız sınırlama (`api_rate_limit` tablosu) ve parametreli sorgular kullanılır.
- Veritabanı bilgileri koda yazılmaz, `DB_*` ortam değişkenlerinden okunur.

Kurulum için `backend/database.sql` ve `backend/matchmaking_tables.sql` dosyalarını içe aktarın, ortam değişkenlerini tanımlayın ve `lib/core/config/app_config.dart` içindeki `cpanelBaseUrl` değerini kendi adresinize çevirin. Adım adım anlatım: [README_CPANEL_KURULUM.md](yeralti-savaslari-app/backend/README_CPANEL_KURULUM.md), [API_CANLIYA_ALMA_REHBERI.md](yeralti-savaslari-app/API_CANLIYA_ALMA_REHBERI.md).

## Geliştirme

Gerekenler: Flutter SDK (Dart 3.10.4 veya üstü), Android Studio ya da VS Code.

```bash
git clone https://github.com/Fatihx45/Yeralti-Savaslari.git
cd Yeralti-Savaslari/yeralti-savaslari-app
flutter pub get
flutter analyze
flutter test
flutter run
```

Release derlemesi Android imza dosyası ister (`android/key.properties`, depoda yoktur):

```bash
flutter build appbundle --release
```

Reklam birimleri: debug ve profile derlemelerinde Google'ın test kimlikleri, yalnızca release derlemesinde gerçek kimlikler kullanılır (`lib/core/ads/ad_service.dart`). iOS için gerçek kimlikler henüz girilmemiştir.

### Testler

`test/` altında oyun mantığı, bölüm yapılandırması, yükseltme ve mağaza, ekip kazısı, Battle Royale, çok oyunculu mantık, arkadaş sistemi, yerelleştirme, ses ve ekran testleri bulunur.

### Bağımlılıklar

`flutter_riverpod`, `google_mobile_ads`, `firebase_core`, `firebase_messaging`, `flutter_local_notifications`, `timezone`, `audioplayers`, `flutter_secure_storage`, `shared_preferences`, `http`, `google_fonts`. Sürümler için [pubspec.yaml](yeralti-savaslari-app/pubspec.yaml).

## Durum

- Hedef platform Android (`tr.com.olmeztech.yeraltisavaslari`). Dil: Türkçe ve İngilizce.
- Arkadaş ekranı yazılmıştır, ana menüdeki girişi şimdilik "yakında" olarak kapalıdır.
- iOS, web, Windows, macOS ve Linux klasörleri Flutter iskeleti olarak durur, bu platformlar için yayın yapılmadı.

## Lisans

Tüm hakları saklıdır.

<div align="center"><sub>Ölmez Tech · Fatih</sub></div>
