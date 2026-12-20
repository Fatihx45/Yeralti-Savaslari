/// Oyun dengesi sabitleri. Değerler eskiden `game_notifier.dart` içinde
/// sihirli sayı olarak duruyordu; davranış değişmedi.
class GameBalance {
  GameBalance._();

  /// Deathmatch aşamasında oyuncu hasarı çarpanı (PvP ve blok hasarı).
  static const double deathmatchDamageMultiplier = 1.5;

  /// Her yükseltme satın alımında bir sonraki seviyenin maliyet çarpanı.
  static const double upgradeCostGrowth = 1.35;

  /// Patlama ile temizlenen ek bloklardan paylaşılan altın oranı.
  static const double splashGoldShare = 0.5;

  /// Canlanınca geri gelen can oranı ve en düşük can.
  static const double reviveHpFraction = 0.6;
  static const int reviveMinHp = 40;
}
