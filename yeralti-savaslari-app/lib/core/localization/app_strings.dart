class AppStrings {
  static String tr(String key, {String lang = 'tr'}) {
    final isEn = lang.toLowerCase() == 'en';
    final dict = isEn ? _en : _tr;
    return dict[key] ?? _tr[key] ?? key;
  }

  static const Map<String, String> _tr = {
    // Ana Menü
    'play_game': 'Oyuna başla',
    'play_game_sub': 'Kaldığın Yer: Bölüm',
    'team_mining': 'Ekip kazısı (1-10 kişi)',
    'team_mining_sub': 'Bot madencilerle ortak kazı ve bonus',
    'multiplayer_coming_soon': 'Çok oyunculu',
    'multiplayer_sub': '2-10 kişilik Battle Royale',
    'quests_rewards': 'Görevler & ödüller',
    'quests_sub': 'Haftalık Görevler • Elmas & Altın Kazan',
    'weapon_shop': 'Silah & mermi mağazası',
    'weapon_shop_sub': 'Tabanca, Tüfek, Pompalı & Cephane Al',
    'forge_upgrade': 'Atölye & güçlendirme',
    'forge_sub': 'Kazma, Çekiç & Maden Güçlendirmeleri',
    'costumes': 'Kostümler',
    'friends': 'Arkadaşlar',
    'settings': 'Ayarlar',
    'profile': 'Profil',
    'captain': 'Kaptan',
    'stage': 'Bölüm',

    // Dil Seçimi
    'lang_switched': 'Dil değiştirildi: Türkçe',

    // Bilgilendirme Diyaloğu
    'coming_soon_title': 'Arkadaşlar',
    'coming_soon_badge': 'Yakında',
    'coming_soon_desc': 'Arkadaş sistemi henüz hazır değil. Hazır olduğunda burada arkadaş ekleyip birlikte oynayabileceksin.',
    'got_it': 'Anladım',

    // Oyun İçi HUD & Kontroller
    'dig_hit': 'KAZ / VUR',
    'fire': 'ATEŞ ET',
    'bag': 'ÇANTA',
    'shop': 'MAĞAZA',
    'reset': 'SIFIRLA',
    'hp': 'CAN',
    'energy': 'ENERJİ',
    'ammo': 'MERMİ',
    'depth': 'Derinlik',
    'boss_hp': 'BOSS CANI',

    // Diyaloglar
    'stage_completed': 'Bölüm tamamlandı',
    'next_stage': 'Sonraki bölüme geç',
    'item_found': 'Yeni eşya bulundu',
    'item_found_sub': 'Bu eşyayı envanterinize almak istiyor musunuz?',
    'take_it': 'Alalım',
    'leave': 'Bırak',

    // Çanta & Envanter
    'miner_backpack': 'Madenci çantası & envanter',
    'copper': 'Bakır',
    'iron': 'Demir',
    'emeralds': 'Zümrüt',
    'fossils': 'Fosil',
    'sell_all': 'Tümünü sat (altın dönüştür)',
    'inventory_full': 'Çanta Dolu',

    // Ayarlar
    'game_settings': 'Oyun ayarları',
    'activate_all_settings': 'Tüm ayarları aktifleştir (100% ses & efekt)',
    'all_settings_activated': 'Tüm sesler, titreşim ve bildirimler %100 aktif edildi',
    'audio_vibration': 'Ses & titreşim',
    'sfx_volume': 'Efekt Sesi (SFX)',
    'music_volume': 'Müzik Sesi',
    'vibration': 'Titreşim (Haptic Feedback)',
    'vibration_sub': 'Kutu kazma ve patlamalarda titreşir',
    'notifications': 'Bildirimler',
    'reminder_notif': 'Hatırlatma bildirimleri',
    'reminder_notif_sub': 'Günlük ödül ve oyuna dönüş hatırlatmaları',
    'language_region': 'Dil & bölge',
    'selected_language': 'Seçili Dil',
    'about': 'Hakkında',
    'game_version': 'Oyun Sürümü',
    'developer': 'Geliştirici',

    // Ekip Kazısı Lobisi
    'team_lobby_title': 'Ekip kazısı lobisi',
    'team_lobby_sub': '1-10 kişilik ekip kazısı',
    'team_capacity': 'Takım kapasitesi:',
    'team_bonus': 'Takım tamamlama bonusu:',
    'lobby_miners_ready': 'Lobideki madenciler (hazır):',
    'invite_friend_id': 'Arkadaş çağır (ID)',
    'invite_to_slot': '+ ID ile Arkadaşını Bu Slota Çağır',
    'start_team_mining': 'Kişilik ekip kazısını başlat',

    // Profil & Başarımlar
    'miner_profile': 'Madenci profili',
    'player_tag': 'Oyuncu ID',
    'trophies': 'Kupa',
    'total_broken_tiles': 'Toplam Kırılan Kutu',
    'total_bosses_defeated': 'Yenilen Boss Sayısı',
    'total_monsters_killed': 'Yok Edilen Canavarlar',
    'badge_showcase': 'Rozet vitrini (en fazla 3)',
    'achievements': 'Başarımlar & ödüller',
    'claim_reward': 'Ödülü al',
    'claimed': 'Alındı',

    // Görevler
    'weekly_quests_title': 'Haftalık kademeli görevler',
    'quests_reset_time': 'Görevler Her Pazartesi Yenilenir',
    'collect_reward': 'Ödülü Topla',
    'completed': 'Tamamlandı',

    // Mağaza & Silahlar
    'ammo_pack': 'Mermi Paketi',
    'buy': 'Satın al',
    'equipped': 'Kuşanıldı',
    'equip': 'Kuşan',
    'upgrade': 'Güçlendir',
    'max_level': 'Maksimum seviye',
  };

  static const Map<String, String> _en = {
    // Main Menu
    'play_game': 'Play game',
    'play_game_sub': 'Current Progress: Stage',
    'team_mining': 'Team mining (1-10 players)',
    'team_mining_sub': 'Co-op mining and bonus with bot miners',
    'multiplayer_coming_soon': 'Multiplayer',
    'multiplayer_sub': '2-10 player Battle Royale',
    'quests_rewards': 'Quests & rewards',
    'quests_sub': 'Weekly Quests • Earn Gems & Gold',
    'weapon_shop': 'Weapon & ammo shop',
    'weapon_shop_sub': 'Buy Pistol, Rifle, Shotgun & Ammo',
    'forge_upgrade': 'Forge & upgrade',
    'forge_sub': 'Pickaxe, Hammer & Ore Upgrades',
    'costumes': 'Skins',
    'friends': 'Friends',
    'settings': 'Settings',
    'profile': 'Profile',
    'captain': 'Captain',
    'stage': 'Stage',

    // Language Switch
    'lang_switched': 'Language switched: English',

    // Coming Soon Dialog
    'coming_soon_title': 'Friends',
    'coming_soon_badge': 'Coming soon',
    'coming_soon_desc': 'The friends system is not ready yet. Once it is, you will be able to add friends and play together here.',
    'got_it': 'Got it',

    // In-Game HUD & Controls
    'dig_hit': 'DIG / HIT',
    'fire': 'FIRE',
    'bag': 'BAG',
    'shop': 'SHOP',
    'reset': 'RESET',
    'hp': 'HP',
    'energy': 'ENERGY',
    'ammo': 'AMMO',
    'depth': 'Depth',
    'boss_hp': 'BOSS HP',

    // Dialogs
    'stage_completed': 'Stage completed',
    'next_stage': 'Proceed to next stage',
    'item_found': 'New item found',
    'item_found_sub': 'Do you want to add this item to your inventory?',
    'take_it': 'Take it',
    'leave': 'Leave',

    // Bag & Inventory
    'miner_backpack': 'Miner backpack & inventory',
    'copper': 'Copper',
    'iron': 'Iron',
    'emeralds': 'Emeralds',
    'fossils': 'Fossils',
    'sell_all': 'Sell all (convert to gold)',
    'inventory_full': 'Backpack Full',

    // Settings
    'game_settings': 'Game settings',
    'activate_all_settings': 'Activate all settings (100% audio & SFX)',
    'all_settings_activated': 'All audio, vibrations and notifications are 100% enabled',
    'audio_vibration': 'Audio & vibration',
    'sfx_volume': 'Sound Effects (SFX)',
    'music_volume': 'Music Volume',
    'vibration': 'Vibration (Haptic Feedback)',
    'vibration_sub': 'Vibrates on digging blocks and explosions',
    'notifications': 'Notifications',
    'reminder_notif': 'Reminder notifications',
    'reminder_notif_sub': 'Daily reward and come-back reminders',
    'language_region': 'Language & region',
    'selected_language': 'Selected Language',
    'about': 'About',
    'game_version': 'Game Version',
    'developer': 'Developer',

    // Team Mining Lobby
    'team_lobby_title': 'Team mining lobby',
    'team_lobby_sub': '1-10 player team dig',
    'team_capacity': 'Team capacity:',
    'team_bonus': 'Team completion bonus:',
    'lobby_miners_ready': 'Miners in lobby (ready):',
    'invite_friend_id': 'Invite friend (ID)',
    'invite_to_slot': '+ Invite Friend to this Slot by ID',
    'start_team_mining': 'Start team mining for',

    // Profile & Achievements
    'miner_profile': 'Miner profile',
    'player_tag': 'Player Tag',
    'trophies': 'Trophies',
    'total_broken_tiles': 'Total Broken Blocks',
    'total_bosses_defeated': 'Bosses Defeated',
    'total_monsters_killed': 'Monsters Destroyed',
    'badge_showcase': 'Badge showcase (max 3)',
    'achievements': 'Achievements & rewards',
    'claim_reward': 'Claim reward',
    'claimed': 'Claimed',

    // Quests
    'weekly_quests_title': 'Weekly tiered quests',
    'quests_reset_time': 'Quests Refresh Every Monday',
    'collect_reward': 'Collect Reward',
    'completed': 'Completed',

    // Shop & Weapons
    'ammo_pack': 'Ammo Pack',
    'buy': 'Buy',
    'equipped': 'Equipped',
    'equip': 'Equip',
    'upgrade': 'Upgrade',
    'max_level': 'Max level',
  };
}
