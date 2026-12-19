# Yeraltı Savaşları: Google Play Yayın Rehberi

Uygulamayı Google Play Console'a yüklerken gereken bilgiler, form cevapları ve adımlar.

---

## 1. Temel uygulama bilgileri
- **Uygulama Adı:** Yeraltı Savaşları
- **Paket Adı (Application ID):** `tr.com.olmeztech.yeraltisavaslari`
- **Sürüm:** `pubspec.yaml` içindeki `version` alanı (`ad+kod`). Her yüklemede sürüm kodu artırılmalıdır.
- **İmza dosyası:** `android/app/upload-keystore.jks` (alias: `upload`)
- **İmza bilgileri:** `android/key.properties` içinde tutulur. Şifreler bu rehbere ya da git'e yazılmaz.
- **Üretilen Paket:** `build/app/outputs/bundle/release/app-release.aab` (Google Play App Bundle)

---

## 2. Mağaza görselleri

Projenin içinde hazır olarak bulunan materyaller:
1. **Özellik Grafiği (Feature Graphic - 1024x500):**
   - Yol: `TANITIM FOTOĞRAFLARI/PLAY_STORE_HAZIR/ozellik_grafigi_1024x500.png`
2. **Telefon Ekran Görüntüleri (Screenshots):**
   - Yol: `TANITIM FOTOĞRAFLARI/PLAY_STORE_HAZIR/01_…` ile `06_…` numaralı PNG dosyaları (gerçek uygulama ekranları).
3. **Tablet Ekran Görüntüleri (İsteğe bağlı):**
   - Şu an hazır dosya yok. Eskiden burada yapay üretim mockup'lar vardı; ekranlardaki metinler bozuk olduğu için kaldırıldı. Tablet ya da emülatörden gerçek ekran görüntüsü alınmalı.
4. **Uygulama Simgesi (App Icon - 512x512):**
   - 512x512 PNG formatında şeffaf olmayan logo.

---

## 3. Play Console formları

### A. Veri Güvenliği (Data Safety)
- **Uygulama veri topluyor mu?** -> **Evet.**
- **Hangi veriler toplanıyor?**
  - **Kullanıcı adı / kimlik:** Oyuncu adı ve oyuncu etiketi (çevrimiçi modlar, sunucuda saklanır).
  - **Uygulama etkinliği:** Kupa, açılan bölüm, altın/elmas, oda ve maç olayları (çevrimiçi modlar).
  - **Cihaz veya diğer kimlikler:** Reklam kimliği (Google AdMob).
  - Güncel liste için web sitesindeki gizlilik politikasına bakın; form o metinle tutarlı olmalıdır.
- **Veriler aktarılırken şifreleniyor mu?** -> **Evet** (HTTPS / TLS).
- **Kullanıcıların veri silme talebi için yöntem var mı?** -> **Evet** (e-posta ile talep; uygulama içinde silme düğmesi yok).

### B. İçerik Derecelendirmesi (IARC Anketi)
- **Kategori:** Oyun
- **Şiddet:** Hafif piksel / madencilik blok kazma (Kan, vahşet içermez).
- **Cinsellik / Korku:** Hayır.
- **Kumar / Bahis:** Hayır.
- *Sonuç Genellikle: PEGI 3 veya PEGI 7 (Her yaşa uygun)*.

### C. Hedef Kitle (Target Audience)
- **Yaş Grubu:** 13 yaş ve üzeri (veya tüm yaşlar seçilecekse COPPA/Aile politikalarına uygun AdMob etiketi). Tavsiye edilen: 13-17 ve 18+.

### D. Reklamlar
- **Uygulamanız reklam içeriyor mu?** -> **Evet, uygulamamda reklam var** (Google AdMob banner, geçiş ve ödüllü reklamlar).

### E. Gizlilik Politikası (Privacy Policy)
- Google Play bir gizlilik politikası URL'i zorunlu tutar.
- Adres: `https://yeraltisavaslari.olmeztech.com.tr/gizlilik-politikasi.html`

---

## 4. AAB yükleme adımları
1. **Google Play Console**'a giriş yapın (`play.google.com/console`).
2. Uygulamanızı seçin (veya "Uygulama Oluştur" deyin).
3. Sol menüden **Üretim (Production)** veya **Kapalı Test (Closed Testing)** seçeneğine gidin.
4. **Yeni Sürüm Oluştur (Create New Release)** butonuna tıklayın.
5. `yeralti-savaslari-app/build/app/outputs/bundle/release/app-release.aab` dosyasını sürükleyip yükleyin.
6. Sürüm adı ve kodu `pubspec.yaml`'daki değerden gelir.
7. Sürüm notlarına bu sürümde gerçekten değişenleri yazın.
8. Kaydedip incelemeye gönderin.
