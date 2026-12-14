import 'package:flutter/material.dart';

/// Yeraltı Savaşları — "Kor ve Dövme Demir" Renk Sistemi
/// Kaynak: Koyu gri kaya, dövme çelik, çatlaklardan sızan lav.
class AppColors {
  AppColors._();

  // ==========================================
  // 1. Zemin ve Yüzeyler (Nötr Kömür)
  // ==========================================
  static const Color background = Color(0xFF0F1013);    // Ekran zemini
  static const Color hudPanel = Color(0xFF181A1F);      // HUD, uygulama çubuğu
  static const Color shopPanel = Color(0xFF1F2228);     // Kart yüzeyi
  static const Color panelBox = Color(0xFF292D35);      // İç kutu, çip, ikincil buton
  static const Color outline = Color(0xFF3A404A);       // Pasif kenarlık
  static const Color outlineStrong = Color(0xFF5A6270); // Seçilebilir kenarlık

  // ==========================================
  // 2. Vurgu ve Anlam Renkleri
  // ==========================================
  static const Color lavaOrange = Color(0xFFFF6A1F);    // Ana eylem (ekranda tek dolu buton)
  static const Color lavaDeep = Color(0xFFC73E0A);      // Basılı hal, degrade altı
  static const Color lavaFlame = Color(0xFFC73E0A);     // Geriye dönük uyumluluk -> lavaDeep
  static const Color lavaGlow = Color(0xFFFFA24D);      // Lav parıltısı, hedef çerçevesi, parçacık

  static const Color goldText = Color(0xFFF2B233);      // Para, altın, orta zorluk, enerji
  static const Color goldOre = Color(0xFFF2B233);       // Altın cevheri damarı
  static const Color cyanText = Color(0xFF4FD8E8);      // Elmas
  static const Color neonGreen = Color(0xFF4CCB78);     // Olumlu, dost, kolay zorluk, kuşanıldı
  static const Color neonGreenAccent = Color(0xFF4CCB78);
  static const Color badgeRed = Color(0xFFE5484D);      // Tehlike, düşman, can, uzman zorluk
  static const Color resetRed = Color(0xFFE5484D);      // Tehlike / sıfırla
  static const Color rarePurple = Color(0xFFA875E8);    // Yalnızca nadirlik (boss çekirdeği, efsane, kaos)

  // Üstündeki metin renkleri (yüksek kontrast >= 4.5:1)
  static const Color onLava = Color(0xFF1A0B02);
  static const Color onGold = Color(0xFF231703);
  static const Color onCyan = Color(0xFF042024);
  static const Color onGreen = Color(0xFF05210F);
  static const Color onPurple = Color(0xFF160826);

  // Dövme Çelik Tonları
  static const Color steelLight = Color(0xFFCFD8DC);
  static const Color steelGray = Color(0xFF8A929E);

  // ==========================================
  // 3. Metin Renkleri
  // ==========================================
  static const Color primaryText = Color(0xFFF4F1EC);
  static const Color secondaryText = Color(0xFFB4B0A8);
  static const Color disabledText = Color(0xFF6E6B66);

  // ==========================================
  // 4. Oyun Tahtası Sabitleri
  // ==========================================
  static const Color soilGround = Color(0xFF4A2417);    // Varsayılan biyom (Kızıl Toprak)
  static const Color tileFrame = Color(0xFF3A404A);     // Hücre kenarlığı
  static const Color tileRock = Color(0xFF4A4F58);      // Biyomdan bağımsız gri kaya
  static const Color rockHighlight = Color(0xFF6B727D); // Kaya üst kenar ışığı
  static const Color rockShadow = Color(0xFF2B2E35);    // Kaya alt kenar gölgesi
  static const Color ironBlock = Color(0xFF2F333A);     // Kırılmaz dövme demir blok
  static const Color ironRivet = Color(0xFF8A929E);     // Dövme demir perçin
  static const Color agedGold = Color(0xFF8A6A1F);      // Alternatif eskitme altın
  static const Color emptyTile = Color(0xFF08080A);     // Kazılmış boş tünel

  // ==========================================
  // 5. İlerleme ve Rozetler
  // ==========================================
  static const Color levelBarEmpty = Color(0xFF292D35);
  static const Color levelBarFill = Color(0xFFFF6A1F);
  static const Color progressFill = Color(0xFFF2B233);
  static const Color badgeGreen = Color(0xFF4CCB78);
}
