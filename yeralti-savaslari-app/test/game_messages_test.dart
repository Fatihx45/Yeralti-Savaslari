import 'package:derin_kazi/core/localization/game_messages.dart';
import 'package:flutter_test/flutter_test.dart';

// GameNotifier'ın ürettiği her mesaj şablonu İngilizce modda eksiksiz çevrilmeli.
// Yeni bir lastMessage eklendiğinde buraya örneği ve beklenen çıktı eklenmelidir.
const _cases = <String, String>{
  '+50 bonus altın eklendi!': '+50 bonus Gold added!',
  'Mermi ve enerjin tamamen doldu!': 'Ammo and energy fully restored!',
  '2x Bonus Aktif Edildi!': '2x Bonus activated!',
  'Bu sarı blok sabittir, kırılamaz!': 'This yellow block is solid and cannot be broken!',
  'Bölüm 5 Tamamlandı! Yeni bölüme geçildi.': 'Stage 5 complete! Moved to the new stage.',
  'Yetersiz altın!': 'Not enough Gold!',
  'Yetersiz Altın! (50 gerekli)': 'Not enough Gold! (50 needed)',
  'Yetersiz Elmas! 5 gerekli.': 'Not enough Gems! 5 needed.',
  'Çekiç Lv 3 yükseltildi!': 'Hammer upgraded to Lv 3!',
  'Satılacak maden bulunamadı!': 'No ore to sell!',
  'Çantanızda Dinamit yok!': 'You have no Dynamite in your bag!',
  '4 Kişilik Battle Royale Başladı! Farklı köşelerde doğdunuz!':
      '4-player Battle Royale started! You spawned in different corners!',
  'Canlandın! (+50 Can)': 'Revived! (+50 Health)',
  'Yeni Kostüm Kuşanıldı!': 'New skin equipped!',
  'Tepki gönderildi!': 'Reaction sent!',
  'Bölüm 3 Başladı! İyi kazılar!': 'Stage 3 started! Happy digging!',
  '3 Kişilik Ekip Kazısı Başladı! Birlikte kazın!': '3-player team dig started! Dig together!',
  'SIFIRLANDI! Yeni Rütbe: 2': 'RESET! New rank: 2',
  'Eşya bırakıldı.': 'Item dropped.',
  'Tüm oyun ilerlemesi sıfırlandı!': 'All game progress was reset!',
  '3 Saniye İçinde Başlıyor!': 'Starting in 3 seconds!',
  'Maksimum envanter kapasitesine ulaşıldı (12 Yuva)!': 'Maximum inventory capacity reached (12 slots)!',
  'Canınız tükendi! Tur sona erdi.': 'You ran out of health! Round over.',
  'Kendinize arkadaşlık isteği gönderemezsiniz!': 'You cannot send a friend request to yourself!',
  'Bu oyuncu zaten arkadaş listenizde!': 'This player is already on your friends list!',
  'Ali oyuncusuna arkadaşlık isteği gönderildi!': 'Friend request sent to Ali!',
  'Ali arkadaş olarak eklendi!': 'Ali was added as a friend!',
  'İstek reddedildi.': 'Request declined.',
  'Arkadaş listeden çıkarıldı.': 'Removed from your friends list.',
  'Bu arkadaşınıza bugün zaten hediye gönderdiniz!': 'You already sent this friend a gift today!',
  "Ali'a +15 Enerji Hediyesi Gönderildi!": 'Sent Ali a +15 Energy gift!',
  "Ali'ın hediyesi alındı: +15 Enerji, +50 Altın!": "Received Ali's gift: +15 Energy, +50 Gold!",
  'Kutunun altından 12 adet mermi çıktı! Alalım mı?': 'Found 12 rounds of ammo under the crate! Take it?',
  'Kutunun altından Kazma çıktı! Envantere ekleyelim mi?': 'Found Pickaxe under the crate! Add it to your inventory?',
  'Mermi Paketi (+10 Mermi)': 'Ammo Pack (+10 Ammo)',
  'Vurmak için en az 4 Enerji gerekli!': 'You need at least 4 Energy to strike!',
  'Hazine Sandığı Bulundu! +20 Altın +2 Elmas': 'Treasure chest found! +20 Gold +2 Gems',
  'Aktif Silah: Tabanca': 'Active weapon: Pistol',
};

void main() {
  group('localizeGameMessage', () {
    _cases.forEach((tr, en) {
      test(tr, () {
        expect(localizeGameMessage(tr, true), en);
        expect(localizeGameMessage(tr, false), tr);
      });
    });
  });
}
