import 'package:derin_kazi/core/audio/audio_service.dart';
import '../../../../core/widgets/game_layout_metrics.dart';
import '../../../../core/game_art/mine_scene.dart';
import '../../../../core/game_art/equipment_art.dart';
import 'package:flutter/material.dart';
import '../../../../core/localization/game_text.dart';
import '../../../../core/localization/game_messages.dart';
import '../../../../core/widgets/game_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/cave_scaffold.dart';
import '../../application/game_notifier.dart';
import '../../domain/models/weapon_model.dart';
import '../../domain/models/tool_model.dart';
import 'forge_screen.dart';

class WeaponShopScreen extends ConsumerStatefulWidget {
  const WeaponShopScreen({super.key});

  @override
  ConsumerState<WeaponShopScreen> createState() => _WeaponShopScreenState();
}

class _WeaponShopScreenState extends ConsumerState<WeaponShopScreen>
    with SingleTickerProviderStateMixin {
  bool get en => ref.watch(gameNotifierProvider).player.languageCode == 'en';

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String? _notice;
  Widget _buildUpgradeAction(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (ctx) => const ForgeScreen()),
        ),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: AppColors.lavaOrange.withValues(alpha: 0.14),
            border: Border.all(color: AppColors.lavaOrange),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.bolt_rounded,
                size: 16,
                color: AppColors.lavaGlow,
              ),
              const SizedBox(width: 4),
              Text(
                tx(en, 'Güçlendir', 'Upgrade'),
                style: AppTheme.label.copyWith(
                  color: AppColors.lavaGlow,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceBar(GameState gameState) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 3, 8, 1),
      child: Row(
        children: [
          Expanded(
            child: _buildBalanceChip(
              Icons.monetization_on_rounded,
              '${gameState.player.gold}',
              AppColors.goldText,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _buildBalanceChip(
              Icons.diamond_rounded,
              '${gameState.player.gems}',
              AppColors.cyanText,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _buildBalanceChip(
              Icons.adjust_rounded,
              '${gameState.player.currentAmmo}',
              AppColors.lavaOrange,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _buildBalanceChip(
              Icons.favorite_rounded,
              '${gameState.player.hp}/${gameState.player.maxHp}',
              AppColors.badgeRed,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotice(GameState gameState) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(_notice),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(
        milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 180,
      ),
      builder: (_, value, child) => Opacity(opacity: value, child: child),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.panelBox,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.outline),
        ),
        child: Text(
          localizeGameMessage(_notice!, gameState.player.languageCode == 'en'),
          style: AppTheme.label.copyWith(
            color: AppColors.neonGreen,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildTabBar(GameLayoutMetrics metrics) {
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
      ),
      child: TabBar(
        onTap: (_) => AudioService().playClick(),
        controller: _tabController,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: AppColors.lavaOrange,
        ),
        labelColor: AppColors.onLava,
        unselectedLabelColor: AppColors.secondaryText,
        labelStyle: AppTheme.label.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
        tabs: [
          Tab(height: metrics.tabHeight, text: tx(en, 'Silahlar', 'Weapons')),
          Tab(height: metrics.tabHeight, text: tx(en, 'Aletler', 'Tools')),
          Tab(height: metrics.tabHeight, text: tx(en, 'Cephane', 'Ammo')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(gameNotifierProvider.select((s) => s.lastMessage), (_, message) {
      if (ModalRoute.of(context)?.isCurrent == true) {
        setState(() => _notice = message);
      }
    });
    final gameState = ref.watch(gameNotifierProvider);
    final player = gameState.player;

    final metrics = GameLayoutMetrics(context);
    return CaveScaffold(
      compact: true,
      headerArt: const CustomPaint(
        size: Size(62, 32),
        painter: Workbench(forge: false),
      ),
      title: tx(en, 'Mağaza & cephanelik', 'Shop & armory'),
      subtitle: tx(
        en,
        'Silah, alet ve yükseltmeler',
        'Weapons, tools and upgrades',
      ),
      icon: Icons.storefront_rounded,
      accent: AppColors.lavaOrange,
      actions: [_buildUpgradeAction(context)],
      body: Column(
        children: [
          // Bakiye çubuğu
          _buildBalanceBar(gameState),

          if (_notice?.isNotEmpty ?? false) _buildNotice(gameState),

          // Sekmeler
          _buildTabBar(metrics),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildWeaponsTab(player),
                _buildToolsTab(player),
                _buildUpgradesTab(player),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceChip(IconData icon, String value, Color color) {
    return Container(
      height: 28,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.label.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Ortak ürün kartı (silah / alet / paket).
  Widget _itemCard({
    required IconData icon,
    Enum? gear,
    required String title,
    required String desc,
    required Color accent,
    List<Widget> badges = const [],
    bool highlighted = false,
    String? tag,
    required String buttonLabel,
    Widget? price,
    required Color buttonColor,
    VoidCallback? onPressed,
  }) {
    final bool enabled = onPressed != null;
    return LayoutBuilder(
      builder: (context, box) {
        final inlineDescription =
            gear == null ||
            (box.maxWidth >= 380 && GameLayoutMetrics(context).scale <= 1.1);
        return GlassPanel(
          accent: highlighted ? AppColors.neonGreen : AppColors.outlineStrong,
          glow: highlighted,
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.panelBox,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: accent.withValues(alpha: .6)),
                    ),
                    child: gear == null
                        ? Icon(icon, size: 21, color: accent)
                        : EquipmentArt(gear, size: 31),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTheme.cardTitle.copyWith(
                            fontSize: 14,
                            height: 1.15,
                          ),
                        ),
                        if (tag != null)
                          Text(
                            tag,
                            style: AppTheme.label.copyWith(
                              color: AppColors.lavaOrange,
                            ),
                          ),
                        if (inlineDescription)
                          Text(
                            desc,
                            style: AppTheme.label.copyWith(
                              fontSize: 10,
                              color: AppColors.secondaryText,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onPressed,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 72,
                          minHeight: 48,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: enabled ? buttonColor : AppColors.panelBox,
                          border: Border.all(
                            color: enabled ? buttonColor : AppColors.outline,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              buttonLabel,
                              style: AppTheme.label.copyWith(
                                color: enabled
                                    ? AppColors.onLava
                                    : AppColors.disabledText,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                            ?price,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (badges.isNotEmpty) ...[
                const SizedBox(height: 2),
                Wrap(spacing: 4, runSpacing: 3, children: badges),
              ],
              if (!inlineDescription)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    desc,
                    style: AppTheme.label.copyWith(
                      color: AppColors.secondaryText,
                      fontSize: 10,
                      height: 1.1,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // 1. SİLAHLAR SEKMESİ
  Widget _buildWeaponsTab(dynamic player) {
    final weapons = WeaponType.values;

    return EquipmentList(
      itemCount: weapons.length,

      itemBuilder: (context, index) {
        final weapon = weapons[index];
        final bool isOwned = player.ownedWeapons.contains(weapon);
        final bool isEquipped = player.equippedWeapon == weapon;

        Widget? price;
        if (!isOwned) {
          if (weapon.goldPrice > 0) {
            price = CostLabel(
              weapon.goldPrice,
              Resource.gold,
              textColor: AppColors.onLava,
            );
          }
          if (weapon.gemPrice > 0) {
            price = CostLabel(
              weapon.gemPrice,
              Resource.gems,
              textColor: AppColors.onLava,
            );
          }
        }

        return _itemCard(
          gear: weapon,
          icon: weaponIcon(weapon),
          title: weaponName(weapon, en),
          desc: weaponDesc(weapon, en),
          accent: AppColors.lavaOrange,
          highlighted: isEquipped,
          tag: isEquipped ? tx(en, 'Kuşanıldı', 'Equipped') : null,
          badges: [
            IconStatBadge(
              Icons.bolt_rounded,
              '${tx(en, 'Hasar', 'Dmg')} ${weapon.damage}',
              AppColors.badgeRed,
            ),
            IconStatBadge(
              Icons.grid_view_rounded,
              '${tx(en, 'Blok', 'Block')} ${weapon.tileDamage}',
              AppColors.goldText,
            ),
            IconStatBadge(
              Icons.battery_charging_full_rounded,
              '${tx(en, 'Şarjör', 'Ammo')} ${weapon.maxAmmo}',
              AppColors.cyanText,
            ),
          ],
          buttonLabel: isEquipped
              ? tx(en, 'Kullanılıyor', 'In use')
              : (isOwned
                    ? tx(en, 'Kuşan', 'Equip')
                    : tx(en, 'Satın al', 'Buy')),
          price: price,
          buttonColor: isEquipped
              ? AppColors.outlineStrong
              : (isOwned ? AppColors.cyanText : AppColors.neonGreen),
          onPressed: isEquipped
              ? null
              : () {
                  if (isOwned) {
                    ref.read(gameNotifierProvider.notifier).equipWeapon(weapon);
                  } else {
                    ref.read(gameNotifierProvider.notifier).buyWeapon(weapon);
                  }
                },
        );
      },
    );
  }

  // 2. MADEN ALETLERİ SEKMESİ
  Widget _buildToolsTab(dynamic player) {
    final tools = [
      (
        tool: ToolType.shovel,
        price: 300,
        descEn: 'Digs soil and soft ground quickly.',
        desc: 'Toprak ve yumuşak zeminleri hızla kazar.',
      ),
      (
        tool: ToolType.pickaxe,
        price: 600,
        descEn: 'Easily breaks hard rock and stone blocks.',
        desc: 'Sert kaya ve taş blokları kolayca kırar.',
      ),
      (
        tool: ToolType.axe,
        price: 850,
        descEn: 'Splits roots and wooden supports.',
        desc: 'Kökleri ve ahşap destekleri parçalar.',
      ),
      (
        tool: ToolType.baseballBat,
        price: 1100,
        descEn: 'Delivers heavy blows and staggers enemies.',
        desc: 'Ağır darbe vurur ve düşmanları sarsar.',
      ),
      (
        tool: ToolType.diamondPick,
        price: 2000,
        descEn: 'Drills the hardest obsidian and diamond blocks.',
        desc: 'En sert obsidyen ve elmas blokları deler.',
      ),
    ];

    return EquipmentList(
      itemCount: tools.length,

      itemBuilder: (context, index) {
        final item = tools[index];
        final tool = item.tool;
        final bool isOwned = player.inventoryTools.contains(tool);

        return _itemCard(
          gear: tool,
          icon: toolIcon(tool),
          title: toolName(tool, en),
          desc: tx(en, item.desc, item.descEn),
          accent: AppColors.lavaGlow,
          highlighted: isOwned,
          tag: isOwned ? tx(en, 'Sahipsin', 'Owned') : null,
          badges: [
            IconStatBadge(
              Icons.hardware_rounded,
              '${tx(en, 'Kazma', 'Dig')} +${tool.tileDamage}',
              AppColors.lavaGlow,
            ),
            IconStatBadge(
              Icons.bolt_rounded,
              '${tx(en, 'Saldırı', 'Attack')} +${tool.pvpDamage}',
              AppColors.badgeRed,
            ),
          ],
          buttonLabel: isOwned ? 'Envanterde' : 'Satın al',
          price: isOwned
              ? null
              : CostLabel(
                  item.price,
                  Resource.gold,
                  textColor: AppColors.onLava,
                ),
          buttonColor: AppColors.lavaOrange,
          onPressed: isOwned
              ? null
              : () => ref
                    .read(gameNotifierProvider.notifier)
                    .buyTool(tool, item.price),
        );
      },
    );
  }

  // 3. CEPHANE & YÜKSELTME SEKMESİ
  Widget _buildUpgradesTab(dynamic player) {
    final cards = <Widget>[
      // 1. Tabanca Mermisi Paketi
      _buildUpgradeCard(
        icon: Icons.gps_fixed_rounded,
        title: tx(en, 'Tabanca Mermisi Paketi', 'Pistol Ammo Pack'),
        desc: tx(
          en,
          'Standart 9mm tabanca mermisi (+15 Mermi ekler).',
          'Standard 9mm pistol rounds (+15 ammo).',
        ),
        cost: 120,
        onBuy: () {
          ref.read(gameNotifierProvider.notifier).buyAmmopack(15, 120);
        },
      ),

      // 2. Tüfek Mermisi Kasası
      _buildUpgradeCard(
        icon: Icons.flash_on_rounded,
        title: tx(
          en,
          'Tüfek Yüksek Kalibre Mermisi',
          'High-Caliber Rifle Ammo',
        ),
        desc: tx(
          en,
          'Yüksek delici güce sahip tüfek mermisi şarjörü (+30 Mermi ekler).',
          'High-penetration rifle magazine (+30 ammo).',
        ),
        cost: 220,
        onBuy: () {
          ref.read(gameNotifierProvider.notifier).buyAmmopack(30, 220);
        },
      ),

      // 3. Pompalı Saçma Fişeği
      _buildUpgradeCard(
        icon: Icons.scatter_plot_rounded,
        title: tx(en, 'Pompalı Saçma Fişekleri', 'Shotgun Shells'),
        desc: tx(
          en,
          'Geniş saçılımlı ağır av fişeği paketi (+20 Mermi ekler).',
          'Wide-spread heavy shell pack (+20 ammo).',
        ),
        cost: 280,
        onBuy: () {
          ref.read(gameNotifierProvider.notifier).buyAmmopack(20, 280);
        },
      ),

      // 4. Ağır Roket & Lazer Hücresi
      _buildUpgradeCard(
        icon: Icons.rocket_launch_rounded,
        title: tx(
          en,
          'Roket & Lazer Enerji Paketi',
          'Rocket & Laser Energy Pack',
        ),
        desc: tx(
          en,
          'Yıkıcı patlayıcı roketler ve lazer hücreleri (+10 Mermi ekler).',
          'Explosive rockets and laser cells (+10 ammo).',
        ),
        cost: 380,
        onBuy: () {
          ref.read(gameNotifierProvider.notifier).buyAmmopack(10, 380);
        },
      ),

      // 5. Envanter Genişletme
      _buildUpgradeCard(
        icon: Icons.backpack_rounded,
        title: tx(en, 'Envanter Çantası Genişletme', 'Backpack Expansion'),
        desc: tx(
          en,
          'Envanter yuva kapasitesini +2 Slot artırır (Mevcut: ${player.maxInventorySlots}/12 Slot).',
          'Adds +2 inventory slots (Current: ${player.maxInventorySlots}/12).',
        ),
        cost: 750,
        isMax: player.maxInventorySlots >= 12,
        onBuy: () {
          ref.read(gameNotifierProvider.notifier).buyInventorySlotExpansion();
        },
      ),

      // 6. Çelik Zırh
      _buildUpgradeCard(
        icon: Icons.shield_rounded,
        title: tx(en, 'Titanyum Madenci Zırhı', 'Titanium Miner Armor'),
        desc: tx(
          en,
          'Maksimum Can kapasitenizi kalıcı olarak +30 Can artırır.',
          'Permanently increases max health by +30.',
        ),
        cost: 600,
        onBuy: () {
          ref.read(gameNotifierProvider.notifier).buyShieldUpgrade();
        },
      ),
    ];
    return EquipmentList(
      itemCount: cards.length,
      itemBuilder: (_, i) => cards[i],
    );
  }

  Widget _buildUpgradeCard({
    required IconData icon,
    required String title,
    required String desc,
    required int cost,
    required VoidCallback onBuy,
    bool isMax = false,
  }) {
    return Padding(
      padding: EdgeInsets.zero,
      child: _itemCard(
        icon: icon,
        title: title,
        desc: desc,
        accent: AppColors.goldText,
        tag: isMax ? tx(en, 'Maksimum', 'Max') : null,
        buttonLabel: isMax ? tx(en, 'Maksimum', 'Max') : tx(en, 'AL', 'Buy'),
        price: isMax
            ? null
            : CostLabel(cost, Resource.gold, textColor: AppColors.onLava),
        buttonColor: AppColors.lavaOrange,
        onPressed: isMax ? null : onBuy,
      ),
    );
  }
}
