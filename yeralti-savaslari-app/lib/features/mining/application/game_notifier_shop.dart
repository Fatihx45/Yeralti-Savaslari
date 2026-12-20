// Mağaza, silah/alet satın alma ve yükseltme işlemleri. GameNotifier ile aynı kütüphanedir (part), davranış aynıdır.
// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member

part of 'game_notifier.dart';

extension GameNotifierShop on GameNotifier {
  // MAĞAZA VE EKİPMAN YÖNETİMİ
  bool buyWeapon(WeaponType weapon) {
    if (state.player.ownedWeapons.contains(weapon)) {
      // Zaten sahip, kuşan
      equipWeapon(weapon);
      return true;
    }

    final int gCost = weapon.goldPrice;
    final int gemCost = weapon.gemPrice;

    if (state.player.gold < gCost || state.player.gems < gemCost) {
      AudioService().cue('deny', gain: .4);
      state = state.copyWith(lastMessage: 'Yetersiz Bakiye! (Gereken: $gCost Altın $gemCost Elmas)');
      return false;
    }

    AudioService().cue("purchase");
    final updatedWeapons = List<WeaponType>.from(state.player.ownedWeapons)..add(weapon);
    final updatedGold = state.player.gold - gCost;
    final updatedGems = state.player.gems - gemCost;
    final updatedAmmo = state.player.currentAmmo + weapon.maxAmmo;

    _triggerHaptic('heavy');
    state = state.copyWith(
      player: state.player.copyWith(
        gold: updatedGold,
        gems: updatedGems,
        ownedWeapons: updatedWeapons,
        equippedWeapon: weapon,
        currentAmmo: updatedAmmo,
      ),
      lastMessage: '${weapon.displayName} satın alındı ve kuşandı! (+${weapon.maxAmmo} Mermi)',
    );
    _saveState();
    return true;
  }

  void equipWeapon(WeaponType weapon) {
    if (!state.player.ownedWeapons.contains(weapon)) return;
    AudioService().cue("equip");
    _triggerHaptic('selection');
    state = state.copyWith(
      player: state.player.copyWith(equippedWeapon: weapon),
      lastMessage: 'Aktif Silah: ${weapon.displayName}',
    );
    _saveState();
  }

  bool buyAmmopack(int amount, int goldCost) {
    if (state.player.gold < goldCost) {
      AudioService().cue('deny', gain: .4);
      state = state.copyWith(lastMessage: 'Yetersiz Altın! ($goldCost gerekli)');
      return false;
    }

    _triggerHaptic('selection');
    state = state.copyWith(
      player: state.player.copyWith(
        gold: state.player.gold - goldCost,
        currentAmmo: state.player.currentAmmo + amount,
      ),
      lastMessage: '+$amount Mermi satın alındı! (Toplam: ${state.player.currentAmmo + amount})',
    );
    _saveState();
    return true;
  }

  bool buyInventorySlotExpansion() {
    const int cost = 750;
    if (state.player.maxInventorySlots >= 12) {
      state = state.copyWith(lastMessage: 'Maksimum envanter kapasitesine ulaşıldı (12 Yuva)!');
      return false;
    }
    if (state.player.gold < cost) {
      AudioService().cue('deny', gain: .4);
      state = state.copyWith(lastMessage: 'Yetersiz Altın! ($cost gerekli)');
      return false;
    }

    final newSlots = state.player.maxInventorySlots + 2;
    _triggerHaptic('heavy');
    state = state.copyWith(
      player: state.player.copyWith(
        gold: state.player.gold - cost,
        maxInventorySlots: newSlots,
      ),
      lastMessage: 'Envanter genişletildi! Yeni Kapasite: $newSlots Yuva!',
    );
    _saveState();
    return true;
  }

  bool buyTool(ToolType tool, int goldCost) {
    if (state.player.gold < goldCost) {
      AudioService().cue('deny', gain: .4);
      state = state.copyWith(lastMessage: 'Yetersiz Altın! ($goldCost gerekli)');
      return false;
    }

    List<ToolType> tools = List<ToolType>.from(state.player.inventoryTools);
    if (!tools.contains(tool)) {
      if (tools.length < state.player.maxInventorySlots) {
        tools.add(tool);
      } else {
        tools[state.player.activeToolIndex.clamp(0, tools.length - 1)] = tool;
      }
    }

    _triggerHaptic('selection');
    state = state.copyWith(
      player: state.player.copyWith(
        gold: state.player.gold - goldCost,
        inventoryTools: tools,
      ),
      lastMessage: '${tool.displayName} satın alındı ve envantere eklendi!',
    );
    _saveState();
    return true;
  }

  bool buyShieldUpgrade() {
    const int cost = 600;
    if (state.player.gold < cost) {
      AudioService().cue('deny', gain: .4);
      state = state.copyWith(lastMessage: 'Yetersiz Altın! ($cost gerekli)');
      return false;
    }

    final newMaxHp = state.player.maxHp + 30;
    final newHp = state.player.hp + 30;

    _triggerHaptic('heavy');
    state = state.copyWith(
      player: state.player.copyWith(
        gold: state.player.gold - cost,
        maxHp: newMaxHp,
        hp: newHp,
      ),
      lastMessage: 'Çelik Zırh satın alındı! (+30 Max Can)',
    );
    _saveState();
    return true;
  }

  // DEMİRCİ / FORGE GÜÇLENDİRME SİSTEMİ
  bool upgradeWeapon(WeaponType weapon) {
    final currentLvl = state.player.getWeaponLevel(weapon);
    if (currentLvl >= 5) {
      state = state.copyWith(lastMessage: 'Bu silah maksimum seviyede (Seviye 5)!');
      return false;
    }

    int goldCost = 300;
    int copperCost = 0;
    int ironCost = 0;
    int emeraldCost = 0;
    int fossilCost = 0;
    int gemCost = 0;

    switch (currentLvl) {
      case 1:
        goldCost = 300;
        copperCost = 3;
        break;
      case 2:
        goldCost = 700;
        copperCost = 5;
        ironCost = 3;
        break;
      case 3:
        goldCost = 1500;
        ironCost = 5;
        emeraldCost = 2;
        gemCost = 2;
        break;
      case 4:
        goldCost = 3200;
        emeraldCost = 4;
        fossilCost = 1;
        gemCost = 6;
        break;
    }

    final p = state.player;
    if (p.gold < goldCost ||
        p.copper < copperCost ||
        p.iron < ironCost ||
        p.emeralds < emeraldCost ||
        p.fossils < fossilCost ||
        p.gems < gemCost) {
      AudioService().cue('deny', gain: .4);
      state = state.copyWith(lastMessage: 'Yetersiz Maden veya Altın! Demircide gereksinimleri kontrol edin.');
      return false;
    }

    final nextLvl = currentLvl + 1;
    final updatedWeaponLevels = Map<WeaponType, int>.from(p.weaponLevels);
    updatedWeaponLevels[weapon] = nextLvl;

    _triggerHaptic('heavy');
    AudioService().playUpgrade();
    state = state.copyWith(
      player: p.copyWith(
        gold: p.gold - goldCost,
        copper: p.copper - copperCost,
        iron: p.iron - ironCost,
        emeralds: p.emeralds - emeraldCost,
        fossils: p.fossils - fossilCost,
        gems: p.gems - gemCost,
        weaponLevels: updatedWeaponLevels,
      ),
      lastMessage: '${weapon.displayName} Seviye $nextLvl\'e Yükseltildi! Hasar ve blok kırma gücü arttı!',
    );
    _saveState();
    return true;
  }

  bool upgradeTool(ToolType tool) {
    final currentLvl = state.player.getToolLevel(tool);
    if (currentLvl >= 5) {
      state = state.copyWith(lastMessage: 'Bu alet maksimum seviyede (Seviye 5)!');
      return false;
    }

    int goldCost = 250;
    int copperCost = 0;
    int ironCost = 0;
    int emeraldCost = 0;
    int gemCost = 0;

    switch (currentLvl) {
      case 1:
        goldCost = 250;
        copperCost = 2;
        break;
      case 2:
        goldCost = 550;
        copperCost = 4;
        ironCost = 2;
        break;
      case 3:
        goldCost = 1100;
        ironCost = 4;
        emeraldCost = 2;
        gemCost = 1;
        break;
      case 4:
        goldCost = 2400;
        emeraldCost = 3;
        gemCost = 4;
        break;
    }

    final p = state.player;
    if (p.gold < goldCost ||
        p.copper < copperCost ||
        p.iron < ironCost ||
        p.emeralds < emeraldCost ||
        p.gems < gemCost) {
      AudioService().cue('deny', gain: .4);
      state = state.copyWith(lastMessage: 'Yetersiz Maden veya Altın! Demircide gereksinimleri kontrol edin.');
      return false;
    }

    final nextLvl = currentLvl + 1;
    final updatedToolLevels = Map<ToolType, int>.from(p.toolLevels);
    updatedToolLevels[tool] = nextLvl;

    _triggerHaptic('heavy');
    AudioService().playUpgrade();
    state = state.copyWith(
      player: p.copyWith(
        gold: p.gold - goldCost,
        copper: p.copper - copperCost,
        iron: p.iron - ironCost,
        emeralds: p.emeralds - emeraldCost,
        gems: p.gems - gemCost,
        toolLevels: updatedToolLevels,
      ),
      lastMessage: '${tool.displayName} Seviye $nextLvl\'e Dövüldü! Kazma gücü arttı!',
    );
    _saveState();
    return true;
  }
}
