import '../../features/mining/domain/models/tool_model.dart';
import '../../features/mining/domain/models/weapon_model.dart';
import 'game_text.dart';

/// Oyun içi bildirim metinlerini (GameNotifier.lastMessage) ekranda gösterilecek
/// hale getirir: emojileri temizler, kaynak emojilerini kelimeye çevirir ve
/// İngilizce dilde metni çevirir. Oyun mantığı mesaj metnine bağlı değildir.
final RegExp _emoji = RegExp(
  r'[\u{1F000}-\u{1FAFF}\u{2190}-\u{21FF}\u{2300}-\u{23FF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}\u{200D}]',
  unicode: true,
);

String _cleanTr(String m) {
  m = m.replaceAllMapped(RegExp(r'(\d+) ?\u{1F7E1}', unicode: true), (x) => '${x[1]} Altın');
  m = m.replaceAllMapped(RegExp(r'(\d+) ?\u{1F48E}', unicode: true), (x) => '${x[1]} Elmas');
  m = m.replaceAllMapped(RegExp(r'(\d+) ?\u{1F52B}', unicode: true), (x) => '${x[1]} Mermi');
  m = m.replaceAll(_emoji, '');
  m = m
      .replaceAll(RegExp(r'\(\s+'), '(')
      .replaceAll(RegExp(r'\s+\)'), ')')
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(' !', '!')
      .trim();
  return m;
}

class _Rule {
  final RegExp re;
  final String en;
  _Rule(String pattern, this.en) : re = RegExp(pattern);
}

final List<_Rule> _rules = [
  _Rule(r"^(.+) YENİLDİ! \((.*)\)$", r'$1 defeated! ($2)'),
  _Rule(r"^(.+)'a (\d+) Hasar! \(Kalan Canı: (\d+)\)$", r'Hit $1 for $2 damage! ($3 HP left)'),
  _Rule(r'^Bölümdeki tüm canavarlar yenildi! Sonraki bölüme geçilsin mi\?$',
      'All monsters defeated! Advance to the next stage?'),
  _Rule(r'^Vurmak için en az 4 Enerji gerekli!$', 'You need at least 4 Energy to strike!'),
  _Rule(r'^(.+) ELENDİ! \(\+(\d+) Hasar\)$', r'$1 eliminated! (+$2 damage)'),
  _Rule(r"^(.+)'e (\d+) Hasar vurdunuz! \(Kalan Canı: (\d+)\)$", r'You hit $1 for $2 damage! ($3 HP left)'),
  _Rule(r'^(.+) Bulundu! \(Güç: \+(\d+)\)$', r'$1 found! (Power +$2)'),
  _Rule(r'^(.+) ile değiştirildi!$', r'Swapped for $1!'),
  _Rule(r'^\+(\d+) Can$', r'+$1 Health'),
  _Rule(r'^BÜYÜK CAN BULUNDU! \+(\d+) Can$', r'BIG HEALTH FOUND! +$1 Health'),
  _Rule(r'^\+(\d+) Can Bulundu! \(Can: (\d+)\)$', r'+$1 Health found! (Health: $2)'),
  _Rule(r'^TNT PATLADI! 3x3 Alan Temizlendi! \(\+1 Dinamit\)$',
      'TNT exploded! 3x3 area cleared! (+1 Dynamite)'),
  _Rule(r'^GİZLİ BOMBA! Canınız tükendi ve elendiniz!$',
      'HIDDEN BOMB! You ran out of health and were eliminated!'),
  _Rule(r'^GİZLİ BOMBA PATLADI! -30 CAN GİTTİ! \(Kalan Can: (\d+)\)$',
      r'HIDDEN BOMB EXPLODED! -30 HEALTH! (Health left: $1)'),
  _Rule(r'^Hazine Sandığı Bulundu! (.*)$', r'Treasure chest found! $1'),
  _Rule(r'^Zümrüt Damarı Bulundu! \+1 Zümrüt (.*)$', r'Emerald vein found! +1 Emerald $1'),
  _Rule(r'^TİTAN ÇEKİRDEĞİ KIRILDI! (.*)$', r'TITAN CORE SHATTERED! $1'),
  _Rule(r'^İksir Bulundu! \+30 Can (.*)$', r'Potion found! +30 Health $1'),
  _Rule(r'^Enerji Bulundu! (.*)$', r'Energy found! $1'),
  _Rule(r'^Bakır Madeni \(\+1 Bakır\)$', 'Copper ore (+1 Copper)'),
  _Rule(r'^Demir Madeni \(\+1 Demir\)$', 'Iron ore (+1 Iron)'),
  _Rule(r'^(\+\d+ Altın) Bulundu!$', r'$1 found!'),
  _Rule(r'^COMBO x(\d+)! \((.*)\)$', r'COMBO x$1! ($2)'),
  _Rule(r'^Tüm madenler satıldı! (.*)$', r'All ores sold! $1'),
  _Rule(r'^DİNAMİT PATLATILDI! (\+\d+ Altın) toplanıldı!$', r'DYNAMITE BLAST! $1 collected!'),
  _Rule(r'^Yetersiz Elmas! (\d+) Elmas gerekli\.$', r'Not enough Gems! $1 Gems needed.'),
  _Rule(r'^Görev Tamamlandı! (.*)$', r'Quest complete! $1'),
  _Rule(r'^OYUN BAŞLADI! Kutuları kır, alet ve can topla!$',
      'GAME ON! Break crates, collect tools and health!'),
  _Rule(r'^3 DAKİKA DOLDU! Bütün kutular kalktı! SERBEST DÖVÜŞ BAŞLADI!$',
      '3 MINUTES UP! All crates cleared! FREE-FOR-ALL BEGINS!'),
  _Rule(r'^(.+) KAZANDI! TEK HAYATTA KALAN!$', r'$1 WINS! LAST ONE STANDING!'),
  _Rule(r'^Oyun Berabere Bitti!$', 'The game ended in a draw!'),
  _Rule(r'^Süre Bitti! Oyun Berabere Kaldı!$', 'Time is up! The game is a draw!'),
  _Rule(r'^Tüm ayarlar, sesler ve bildirimler %100 aktif edildi!$',
      'All settings, sounds and notifications set to 100%!'),
  _Rule(r'^Başarım Kazanıldı! (.*)$', r'Achievement unlocked! $1'),
  _Rule(r'^Merminiz bitti! Kutulardan bulun veya Mağazadan mermi alın!$',
      'Out of ammo! Find some in crates or buy more at the shop!'),
  _Rule(r'^(.+) VURULUP YENİLDİ! \((.*)\)$', r'$1 shot down! ($2)'),
  _Rule(r"^(.+)'a (\d+) Mermi Hasarı! \(Kalan Can: (\d+)\)$", r'Shot $1 for $2 damage! ($3 HP left)'),
  _Rule(r'^Kutu/Blok mermiyle parçalandı!$', 'Crate/block shattered by a shot!'),
  _Rule(r'^Blok isabet aldı! \(-(\d+) Dayanıklılık\)$', r'Block hit! (-$1 durability)'),
  _Rule(r'^Mermi boşluğa gitti! \(Kalan Mermi: (\d+)\)$', r'Missed! (Ammo left: $1)'),
  _Rule(r'^Yeni bölüme geçildi! \+6 Mermi eklendi!$', 'Moved to the next stage! +6 Ammo added!'),
  _Rule(r'^Eşya envantere eklendi!$', 'Item added to inventory!'),
  _Rule(r'^Yetersiz Bakiye! \(Gereken: (.*)\)$', r'Not enough balance! (Needed: $1)'),
  _Rule(r'^(.+) satın alındı ve kuşandı! \((.*)\)$', r'$1 purchased and equipped! ($2)'),
  _Rule(r'^Aktif Silah: (.+)$', r'Active weapon: $1'),
  _Rule(r'^Yetersiz Altın! \((\d+) Altın gerekli\)$', r'Not enough Gold! ($1 Gold needed)'),
  _Rule(r'^\+(\d+) Mermi satın alındı! \(Toplam: (\d+)\)$', r'+$1 Ammo purchased! (Total: $2)'),
  _Rule(r'^Envanter genişletildi! Yeni Kapasite: (\d+) Yuva!$', r'Inventory expanded! New capacity: $1 slots!'),
  _Rule(r'^(.+) satın alındı ve envantere eklendi!$', r'$1 purchased and added to inventory!'),
  _Rule(r'^Çelik Zırh satın alındı! \(\+30 Max Can\)$', 'Steel Armor purchased! (+30 Max Health)'),
  _Rule(r'^Bu silah maksimum seviyede \(Seviye 5\)!$', 'This weapon is at max level (Level 5)!'),
  _Rule(r'^Bu alet maksimum seviyede \(Seviye 5\)!$', 'This tool is at max level (Level 5)!'),
  _Rule(r'^Yetersiz Maden veya Altın! Demircide gereksinimleri kontrol edin\.$',
      'Not enough ore or Gold! Check the forge requirements.'),
  _Rule(r"^(.+) Seviye (\d+)'e Yükseltildi! Hasar ve blok kırma gücü arttı!$",
      r'$1 upgraded to Level $2! Damage and block-breaking power increased!'),
  _Rule(r"^(.+) Seviye (\d+)'e Dövüldü! Kazma gücü arttı!$",
      r'$1 forged to Level $2! Digging power increased!'),
  _Rule(r'^(.+) size saldırdı! \(-(\d+) Can\)$', r'$1 attacked you! (-$2 Health)'),
  _Rule(r'^(.+) size ATEŞ ETTİ! \(-(\d+) Can\)$', r'$1 shot at you! (-$2 Health)'),
  _Rule(r'^\+(\d+) bonus altın eklendi!$', r'+$1 bonus Gold added!'),
  _Rule(r'^Mermi ve enerjin tamamen doldu!$', 'Ammo and energy fully restored!'),
  _Rule(r'^2x Bonus Aktif Edildi!$', '2x Bonus activated!'),
  _Rule(r'^Bu sarı blok sabittir, kırılamaz!$', 'This yellow block is solid and cannot be broken!'),
  _Rule(r'^Bölüm (\d+) Tamamlandı! Yeni bölüme geçildi\.$', r'Stage $1 complete! Moved to the new stage.'),
  _Rule(r'^Yetersiz altın!$', 'Not enough Gold!'),
  _Rule(r'^Yetersiz Altın! \((\d+) gerekli\)$', r'Not enough Gold! ($1 needed)'),
  _Rule(r'^Yetersiz Elmas! (\d+) gerekli\.$', r'Not enough Gems! $1 needed.'),
  _Rule(r'^(.+) Lv (\d+) yükseltildi!$', r'$1 upgraded to Lv $2!'),
  _Rule(r'^Satılacak maden bulunamadı!$', 'No ore to sell!'),
  _Rule(r'^Çantanızda Dinamit yok!$', 'You have no Dynamite in your bag!'),
  _Rule(r'^(\d+) Kişilik Battle Royale Başladı! Farklı köşelerde doğdunuz!$',
      r'$1-player Battle Royale started! You spawned in different corners!'),
  _Rule(r'^Canlandın! \(\+(\d+) Can\)$', r'Revived! (+$1 Health)'),
  _Rule(r'^Yeni Kostüm Kuşanıldı!$', 'New skin equipped!'),
  _Rule(r'^Tepki gönderildi!$', 'Reaction sent!'),
  _Rule(r'^Bölüm (\d+) Başladı! İyi kazılar!$', r'Stage $1 started! Happy digging!'),
  _Rule(r'^(\d+) Kişilik Ekip Kazısı Başladı! Birlikte kazın!$', r'$1-player team dig started! Dig together!'),
  _Rule(r'^SIFIRLANDI! Yeni Rütbe: (\d+)$', r'RESET! New rank: $1'),
  _Rule(r'^Mevcut bölümde kalındı\. Kalan madenleri kazabilirsiniz!$',
      'Staying in the current stage. You can mine the remaining ore!'),
  _Rule(r'^Eşya bırakıldı\.$', 'Item dropped.'),
  _Rule(r'^Tüm oyun ilerlemesi sıfırlandı!$', 'All game progress was reset!'),
  _Rule(r'^3 Saniye İçinde Başlıyor!$', 'Starting in 3 seconds!'),
  _Rule(r'^Maksimum envanter kapasitesine ulaşıldı \(12 Yuva\)!$',
      'Maximum inventory capacity reached (12 slots)!'),
  _Rule(r'^Canınız tükendi! Tur sona erdi\.$', 'You ran out of health! Round over.'),
  _Rule(r'^Kendinize arkadaşlık isteği gönderemezsiniz!$', 'You cannot send a friend request to yourself!'),
  _Rule(r'^Bu oyuncu zaten arkadaş listenizde!$', 'This player is already on your friends list!'),
  _Rule(r'^(.+) oyuncusuna arkadaşlık isteği gönderildi!$', r'Friend request sent to $1!'),
  _Rule(r'^(.+) arkadaş olarak eklendi!$', r'$1 was added as a friend!'),
  _Rule(r'^İstek reddedildi\.$', 'Request declined.'),
  _Rule(r'^Arkadaş listeden çıkarıldı\.$', 'Removed from your friends list.'),
  _Rule(r'^Bu arkadaşınıza bugün zaten hediye gönderdiniz!$', 'You already sent this friend a gift today!'),
  _Rule(r"^(.+)'a \+15 Enerji Hediyesi Gönderildi!$", r'Sent $1 a +15 Energy gift!'),
  _Rule(r"^(.+)'ın hediyesi alındı: \+15 Enerji, \+50 Altın!$", r"Received $1's gift: +15 Energy, +50 Gold!"),
  _Rule(r'^Mermi Paketi \(\+(\d+) Mermi\)$', r'Ammo Pack (+$1 Ammo)'),
  _Rule(r'^Kutunun altından (\d+) adet mermi çıktı! Alalım mı\?$', r'Found $1 rounds of ammo under the crate! Take it?'),
  _Rule(r'^Kutunun altından (.+) çıktı! Envantere ekleyelim mi\?$', r'Found $1 under the crate! Add it to your inventory?'),
  _Rule(r'^Nadir bir silah \((.+)\) bulundu! Teçhizata alalım mı\?$', r'Found a rare weapon ($1)! Equip it?'),
];

const Map<String, String> _enemyNames = {
  'Ateş Ruhu': 'Fire Spirit',
  'Bakır Kolos': 'Copper Colossus',
  'Bakır Muhafız': 'Copper Guard',
  'Bakır Savaşçısı': 'Copper Warrior',
  'Buz Golemi': 'Ice Golem',
  'Buz Muhafızı': 'Ice Guardian',
  'Buzul Titanı': 'Glacier Titan',
  'BÜYÜK TİTAN (FINAL BOSS)': 'GREAT TITAN (FINAL BOSS)',
  'Cehennem Tazısı': 'Hell Hound',
  'Demir Asker': 'Iron Soldier',
  'Demir Dev Golem': 'Giant Iron Golem',
  'Demir Şövalye': 'Iron Knight',
  'Donmuş Ruh': 'Frozen Spirit',
  'Duman Ruhu': 'Smoke Spirit',
  'Ejder Yavrusu': 'Dragon Whelp',
  'Gölge Hayaleti': 'Shadow Wraith',
  'Gölge İblisi': 'Shadow Fiend',
  'Haydut Kazıcı': 'Bandit Digger',
  'Haydut Muhafız': 'Bandit Guard',
  'Kadim Kızıl Ejder': 'Ancient Red Dragon',
  'Kaos İblisi': 'Chaos Fiend',
  'Karanlık Suikastçı': 'Dark Assassin',
  'Kaya Böceği': 'Rock Beetle',
  'Kral Haydut': 'Bandit King',
  'Kristal Timsah': 'Crystal Crocodile',
  'Kutup Kurdu': 'Polar Wolf',
  'Kömür Kraliçe Örümcek': 'Coal Queen Spider',
  'Kömür Yılanı': 'Coal Snake',
  'Kıyamet Gardiyanı': 'Doom Warden',
  'Lav Devi': 'Lava Giant',
  'Lav Lordu': 'Lava Lord',
  'Lav Şövalyesi': 'Lava Knight',
  'Maden Sıçanı': 'Mine Rat',
  'Maden Şefi': 'Mine Boss',
  'Magma Ejderi': 'Magma Drake',
  'Magma İfriti': 'Magma Efreet',
  'Mağara Yarasası': 'Cave Bat',
  'Metal Akrep': 'Metal Scorpion',
  'Obsidyen Beholder': 'Obsidian Beholder',
  'Obsidyen Örümcek': 'Obsidian Spider',
  'Obsidyen Şeytanı': 'Obsidian Demon',
  'Titan Komutanı': 'Titan Commander',
  'Titan Savaşçısı': 'Titan Warrior',
  'Volkan Tanrısı': 'Volcano God',
  'Zehirli Kristal Canavarı': 'Toxic Crystal Beast',
  'Zümrüt Büyücüsü': 'Emerald Sorcerer',
  'Zümrüt Elfi': 'Emerald Elf',
  'Zümrüt İmparatoriçesi': 'Emerald Empress',
  'Zırhlı Kertenkele': 'Armored Lizard',
  'Çelik Otomat': 'Steel Automaton',
};

const Map<String, String> _words = {
  'Altın': 'Gold',
  'Elmas': 'Gems',
  'Enerji': 'Energy',
  'Mermi': 'Ammo',
  'Zümrüt': 'Emerald',
  'Bakır': 'Copper',
  'Demir': 'Iron',
  'Dinamit': 'Dynamite',
  'Hasar': 'damage',
  'Çekiç': 'Hammer',
  'Şans': 'Luck',
};

String _translatePart(String tr) {
  for (final r in _rules) {
    final m = r.re.firstMatch(tr);
    if (m == null) continue;
    var out = r.en;
    for (int i = m.groupCount; i >= 1; i--) {
      out = out.replaceAll('\$$i', m.group(i) ?? '');
    }
    return out;
  }
  return tr;
}

/// [msg] GameNotifier'ın ürettiği ham mesajdır.
String localizeGameMessage(String msg, bool isEn) {
  final tr = _cleanTr(msg);
  if (!isEn) return tr;

  var out = tr.split(' | ').map(_translatePart).join(' | ');
  _enemyNames.forEach((k, v) => out = out.replaceAll(k, v));
  _words.forEach((k, v) => out = out.replaceAll(k, v));
  for (final w in WeaponType.values) {
    out = out.replaceAll(w.displayName, weaponName(w, true));
  }
  for (final t in ToolType.values) {
    out = out.replaceAll(t.displayName, toolName(t, true));
  }
  return out;
}
