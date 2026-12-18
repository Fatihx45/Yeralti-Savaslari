import 'dart:ui' show PlatformDispatcher;
import '../../features/mining/domain/models/tool_model.dart';
import '../../features/mining/domain/models/weapon_model.dart';

/// Kısa TR/EN seçici: `tx(isEn, 'Türkçe', 'English')`.
String tx(bool isEn, String tr, String en) => isEn ? en : tr;

/// Oyuncu kaydı henüz yokken (ilk açılış ekranları) cihaz dili.
bool get deviceIsEn => PlatformDispatcher.instance.locale.languageCode == 'en';

const Map<String, String> _biomeNamesEn = {
  'Kızıl Toprak Vadisi': 'Red Earth Valley',
  'Bakır Yamaçları': 'Copper Slopes',
  'Kömür Galerileri': 'Coal Galleries',
  'Demir Kemer': 'Iron Arch',
  'Zümrüt Mağaraları': 'Emerald Caves',
  'Obsidyen Yarıkları': 'Obsidian Rifts',
  'Ejder Damarı': 'Dragon Vein',
  'Buzul Çekirdeği': 'Glacier Core',
  'Volkanik Uçurum': 'Volcanic Abyss',
  "Titan'ın Kalbi": "Titan's Heart",
};

/// Biyom adını (kaynakta Türkçe) cihaz diline çevirir.
String biomeLabel(String tr, bool isEn) => isEn ? (_biomeNamesEn[tr] ?? tr) : tr;

String weaponName(WeaponType w, bool isEn) {
  if (!isEn) return w.displayName;
  switch (w) {
    case WeaponType.pistol:
      return 'Pistol';
    case WeaponType.rifle:
      return 'Rifle';
    case WeaponType.shotgun:
      return 'Shotgun';
    case WeaponType.laserGun:
      return 'Laser Gun';
    case WeaponType.rocketLauncher:
      return 'Rocket Launcher';
  }
}

String weaponDesc(WeaponType w, bool isEn) {
  if (!isEn) return w.description;
  switch (w) {
    case WeaponType.pistol:
      return 'Standard light weapon. Fast with basic damage.';
    case WeaponType.rifle:
      return 'Fast, effective ranged rifle. Good damage to enemies.';
    case WeaponType.shotgun:
      return 'Heavy spread damage! Shatters crates and enemies.';
    case WeaponType.laserGun:
      return 'High-tech energy weapon. Pierces heavy armor.';
    case WeaponType.rocketLauncher:
      return 'Massive blast! Huge damage and block destruction.';
  }
}

String toolName(ToolType t, bool isEn) {
  if (!isEn) return t.displayName;
  switch (t) {
    case ToolType.screwdriver:
      return 'Screwdriver';
    case ToolType.shovel:
      return 'Shovel';
    case ToolType.pickaxe:
      return 'Pickaxe';
    case ToolType.axe:
      return 'Axe';
    case ToolType.baseballBat:
      return 'Baseball Bat';
    case ToolType.diamondPick:
      return 'Diamond Pickaxe';
  }
}
