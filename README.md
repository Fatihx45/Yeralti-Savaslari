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
![Version](https://img.shields.io/badge/Sürüm-1.1.0+45-informational)

<img src="docs/screenshots/oynanis.jpg" alt="Oynanış" width="720">

</div>

## Oyun

Oyuncu yukarıdan görünen bir ızgarada ilerler. Blokları kırarak maden, hazine ve alet toplar, düşmanlarla savaşır, bölümü bitirince bir sonrakine geçer. Her kazı hamlesi enerji harcar; bloklar arasında düşmanlar, patlayıcı kutular (TNT) ve gizli mayınlar vardır. Kazıdan çıkan altın ve elmasla silah, alet ve zırh yükseltilir.

### Bir bölüm nasıl oynanır

1. Sol kolla yön seçilir, **KAZ / VUR** tuşu önündeki bloğa vurur. Blok kırılınca içinden altın, maden, mermi, enerji ya da alet çıkabilir.
2. **ATEŞ ET** tuşu elde tutulan silahla baktığınız yöne ateş eder; mermi sınırlıdır, kutulardan çıkar ya da mağazadan alınır.
3. Canınız ve enerjiniz üstteki çubuklarda görünür. Enerji zamanla yenilenir.
4. **ÇANTA** düğmesi envanteri açar. Dinamit (TNT) çevredeki blokları ve düşmanları patlatır.
5. Haritadaki tüm bloklar temizlenince bölüm biter ve bir sonrakine geçilir; her biyomun sonunda boss çıkar.
6. Canınız tükenirse ödüllü reklam izleyip canlanabilir ya da bölümü yeniden başlatabilirsiniz.

İlk açılışta kısa bir tanıtım (onboarding) ve oyun içi öğretici bölüm adımları gösterilir.

### Oyun modları

| Mod | Ayrıntı |
|---|---|
| **Kampanya** | 500 bölüm, 10 biyom. Her biyom 50 bölüm sürer ve sonunda boss vardır. Zorluk bölüm numarasıyla artar; bölüm yapılandırması `stage_config_model.dart` içindedir. |
| **Ekip kazısı** | Yapay zekâ madencilerden oluşan 1-10 kişilik takım. Madenciler uzmanlık alanına göre kazar, yön seçimi yakındaki değerli bloklara doğru ağırlıklıdır. Takım lobisinden kadro seçilir. |
| **Battle Royale** *(yakında)* | 2-10 oyuncu. Oda kurma, odaya katılma ve otomatik eşleşme. Önce kutu toplama (yağma) aşaması, süre dolunca serbest dövüş (deathmatch) başlar. Boş yerler yapay zekâ botlarıyla doldurulabilir. |
| **Görevler** | Kademeli görevler: önce 3 Kolay görev açılır; hepsinin ödülü alınınca Orta, sonra Zor, sonra Efsanevi kademe gelir. Efsanevi bitince Kolay'dan yeniden başlanır, her turda hedefler ve ödüller %50 artar. Ayrıca 7 günlük giriş serisi (altın ve elmas ödülleri). |
| **Sosyal** | Arkadaş ekleme (oyuncu adı + `#ETIKET`), istek kabul/ret, favoriler, günlük hediye gönderme/alma, odaya davet. Kod ve sunucu hazır; uygulamada "Arkadaş" ve "Çok Oyunculu" düğmeleri şimdilik "Yakında gelecek" gösterir. |

### Silahlar, aletler ve yükseltmeler

| Grup | İçerik |
|---|---|
| **Silahlar** | Tabanca, Tüfek, Pompalı, Lazer Silahı, Roketatar. Her biri satın alınır, kuşanılır ve yükseltilir; hasar ve ses efekti silaha göre değişir. |
| **Aletler** | Tornavida, Kürek, Kazma, Balta, Beyzbol Sopası, Elmas Kazma. Alet seviyesi bloğa verilen hasarı belirler; envanter slotları genişletilebilir. |
| **Atölye yükseltmeleri** | Kazma, Çekiç, Şans ve Enerji. Her biri 5 seviyeye kadar çıkar. |
| **Diğer** | Mermi paketleri, zırh (kalkan) yükseltmesi, prestij sıfırlaması, kostümler (skin). |

### Düşmanlar

Her biyomun kendi düşman kadrosu vardır: üç sıradan düşman, bir elit ve bir boss. Örneğin ilk biyomda Haydut Kazıcı, Maden Sıçanı, Kaya Böceği, Haydut Muhafız ve Kral Haydut; sonrakilerde Bakır Savaşçısı, Duman Ruhu, Demir Şövalye, Demir Dev Golem gibi düşmanlar çıkar. Can, hasar ve altın ödülü kademeli artar; boss'lar ek olarak elmas verir.

### Biyomlar

Kızıl Toprak Vadisi, Bakır Yamaçları, Kömür Galerileri, Demir Kemer, Zümrüt Mağaraları, Obsidyen Yarıkları, Ejder Damarı, Buzul Çekirdeği, Volkanik Uçurum, Titan'ın Kalbi.

### Ekonomi ve reklamlar

- Para birimleri: **altın** (kazı ve savaştan) ve **elmas** (boss, görev, günlük ödül).
- Google AdMob: geçiş reklamı (en az 3 dakika arayla) ve ödüllü reklam (ölünce canlanma, kaçırılan giriş serisini kurtarma). Zorunlu satın alma yoktur.
- İlerleme cihazda saklanır; çevrimiçi hesap sunucuda oyuncu profili ve eşleşme verisi için kullanılır.

### Ses, bildirim ve ayarlar

Efekt ve müzik sesi ayrı ayarlanır, titreşim açılıp kapatılır. Yerel bildirimler: enerji doldu, görev hatırlatıcısı. Uygulama Türkçe ve İngilizce çalışır, dil menüden değiştirilir.

### Ekran görüntüleri

<table>
  <tr>
    <td><img src="docs/screenshots/ana-menu.jpg" alt="Ana menü"></td>
    <td><img src="docs/screenshots/ekip-kazisi.jpg" alt="Ekip kazısı lobisi"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/magaza.jpg" alt="Mağaza ve cephanelik"></td>
    <td><img src="docs/screenshots/atolye.jpg" alt="Atölye ve güçlendirme"></td>
  </tr>
  <tr>
    <td colspan="2"><img src="docs/screenshots/kostum.jpg" alt="Kostümler"></td>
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
                           quests, daily_reward, cosmetics, profile,
                           settings, onboarding, tutorial, splash
  backend/                 PHP API, SQL şemaları, kurulum notları
  test/                    21 test dosyası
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
- Hız sınırlama (`api_rate_limit` tablosu) ve parametreli sorgular kullanılır. Oda koduyla katılma (10 dakikada 20 deneme) ve oyuncu araması (10 dakikada 60 arama) ayrıca sınırlıdır; 6 haneli kodun kaba kuvvetle denenmesi ve oyuncu listesinin taranması bu yolla önlenir.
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

`test/` altında 21 test dosyası vardır: oyun mantığı, bölüm yapılandırması, yükseltme ve mağaza, ekip kazısı, Battle Royale, çok oyunculu mantık, arkadaş sistemi, yerelleştirme, ses ve ekran testleri bulunur.

### Bağımlılıklar

`flutter_riverpod`, `google_mobile_ads`, `firebase_core`, `firebase_messaging`, `flutter_local_notifications`, `timezone`, `audioplayers`, `flutter_secure_storage`, `shared_preferences`, `http`, `google_fonts`. Sürümler için [pubspec.yaml](yeralti-savaslari-app/pubspec.yaml).

## Durum

- Hedef platform Android (`tr.com.olmeztech.yeraltisavaslari`). Dil: Türkçe ve İngilizce.
- Çok oyunculu mod ve arkadaş sistemi geliştirildi ama henüz oyuncuya açık değil; ana menüde "Yakında gelecek" görünür. Tek kişilik kampanya ve ekip kazısı oynanabilir.
- iOS, web, Windows, macOS ve Linux klasörleri Flutter iskeleti olarak durur, bu platformlar için yayın yapılmadı.

## Lisans

Tüm hakları saklıdır.

<div align="center"><sub>Ölmez Tech · Fatih</sub></div>
