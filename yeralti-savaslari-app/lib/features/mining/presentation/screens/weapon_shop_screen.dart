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

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameNotifierProvider);
    final player = gameState.player;

    return CaveScaffold(
      title: tx(en, 'MAĞAZA & CEPHANELİK', 'SHOP & ARMORY'),
      subtitle: tx(en, 'Silah, alet ve yükseltmeler', 'Weapons, tools and upgrades'),
      icon: Icons.storefront_rounded,
      accent: AppColors.rarePurple,
      actions: [
        Material(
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
                  const Icon(Icons.bolt_rounded,
                      size: 16, color: AppColors.lavaGlow),
                  const SizedBox(width: 4),
                  Text(
                    tx(en, 'GÜÇLENDİR', 'UPGRADE'),
                    style: AppTheme.label.copyWith(
                      color: AppColors.lavaGlow,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
      body: Column(
        children: [
          // Bakiye çubuğu
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            child: Row(
              children: [
                Expanded(child: _buildBalanceChip(Icons.monetization_on_rounded, '${player.gold}', AppColors.goldText)),
                const SizedBox(width: 6),
                Expanded(child: _buildBalanceChip(Icons.diamond_rounded, '${player.gems}', AppColors.cyanText)),
                const SizedBox(width: 6),
                Expanded(child: _buildBalanceChip(Icons.adjust_rounded, '${player.currentAmmo}', AppColors.lavaOrange)),
                const SizedBox(width: 6),
                Expanded(child: _buildBalanceChip(Icons.favorite_rounded, '${player.hp}/${player.maxHp}', AppColors.badgeRed)),
              ],
            ),
          ),

          if (gameState.lastMessage != null && gameState.lastMessage!.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.neonGreen.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppColors.neonGreen.withValues(alpha: 0.5)),
              ),
              child: Text(
                localizeGameMessage(gameState.lastMessage!, gameState.player.languageCode == 'en'),
                style: AppTheme.label.copyWith(
                  color: AppColors.neonGreen,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ),

          // Sekmeler
          Container(
            margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.outline),
            ),
            child: TabBar(
              controller: _tabController,
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [AppColors.lavaOrange, AppColors.lavaDeep],
                ),
              ),
              labelColor: AppColors.onLava,
              unselectedLabelColor: AppColors.secondaryText,
              labelStyle: AppTheme.label
                  .copyWith(fontWeight: FontWeight.w900, letterSpacing: 0.6),
              tabs: [
                Tab(height: 36, text: tx(en, 'SİLAHLAR', 'WEAPONS')),
                Tab(height: 36, text: tx(en, 'ALETLER', 'TOOLS')),
                Tab(height: 36, text: tx(en, 'CEPHANE', 'AMMO')),
              ],
            ),
          ),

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
      height: 34,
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
                fontWeight: FontWeight.w800,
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
    return GlassPanel(
      accent: highlighted ? AppColors.neonGreen : accent,
      glow: highlighted,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: RadialGradient(
                colors: [
                  accent.withValues(alpha: 0.30),
                  accent.withValues(alpha: 0.06),
                ],
              ),
              border: Border.all(color: accent.withValues(alpha: 0.6)),
            ),
            child: Center(
              child: Icon(icon, size: 28, color: accent),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.cardTitle.copyWith(fontSize: 17),
                      ),
                    ),
                    if (tag != null) ...[
                      const SizedBox(width: 6),
                      StatBadge(tag, color: AppColors.neonGreen),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.label.copyWith(color: AppColors.secondaryText),
                ),
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 4, children: badges),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                constraints: const BoxConstraints(minWidth: 84, minHeight: 44),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: enabled
                      ? LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color.lerp(buttonColor, Colors.white, 0.2)!,
                            Color.lerp(buttonColor, Colors.black, 0.25)!,
                          ],
                        )
                      : null,
                  color: enabled ? null : AppColors.panelBox,
                  border: Border.all(
                    color: enabled ? buttonColor : AppColors.outline,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      buttonLabel,
                      style: AppTheme.label.copyWith(
                        color: enabled
                            ? AppColors.onLava
                            : AppColors.disabledText,
                        fontWeight: FontWeight.w900,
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
    );
  }

  // 1. SİLAHLAR SEKMESİ
  Widget _buildWeaponsTab(dynamic player) {
    final weapons = WeaponType.values;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      itemCount: weapons.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final weapon = weapons[index];
        final bool isOwned = player.ownedWeapons.contains(weapon);
        final bool isEquipped = player.equippedWeapon == weapon;

        Widget? price;
        if (!isOwned) {
          if (weapon.goldPrice > 0) {
            price = CostLabel(weapon.goldPrice, Resource.gold,
                textColor: AppColors.onLava);
          }
          if (weapon.gemPrice > 0) {
            price = CostLabel(weapon.gemPrice, Resource.gems,
                textColor: AppColors.onLava);
          }
        }

        return _itemCard(
          icon: weaponIcon(weapon),
          title: weaponName(weapon, en),
          desc: weaponDesc(weapon, en),
          accent: AppColors.rarePurple,
          highlighted: isEquipped,
          tag: isEquipped ? tx(en, 'KUŞANILDI', 'EQUIPPED') : null,
          badges: [
            IconStatBadge(Icons.bolt_rounded, '${tx(en, 'Hasar', 'Dmg')} ${weapon.damage}', AppColors.badgeRed),
            IconStatBadge(Icons.grid_view_rounded, '${tx(en, 'Blok', 'Block')} ${weapon.tileDamage}', AppColors.goldText),
            IconStatBadge(Icons.battery_charging_full_rounded, '${tx(en, 'Şarjör', 'Ammo')} ${weapon.maxAmmo}', AppColors.cyanText),
          ],
          buttonLabel: isEquipped
              ? tx(en, 'KULLANILIYOR', 'IN USE')
              : (isOwned ? tx(en, 'KUŞAN', 'EQUIP') : tx(en, 'SATIN AL', 'BUY')),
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
      (tool: ToolType.shovel, price: 300, descEn: 'Digs soil and soft ground quickly.', desc: 'Toprak ve yumuşak zeminleri hızla kazar.'),
      (tool: ToolType.pickaxe, price: 600, descEn: 'Easily breaks hard rock and stone blocks.', desc: 'Sert kaya ve taş blokları kolayca kırar.'),
      (tool: ToolType.axe, price: 850, descEn: 'Splits roots and wooden supports.', desc: 'Kökleri ve ahşap destekleri parçalar.'),
      (tool: ToolType.baseballBat, price: 1100, descEn: 'Delivers heavy blows and staggers enemies.', desc: 'Ağır darbe vurur ve düşmanları sarsar.'),
      (tool: ToolType.diamondPick, price: 2000, descEn: 'Drills the hardest obsidian and diamond blocks.', desc: 'En sert obsidyen ve elmas blokları deler.'),
    ];

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      itemCount: tools.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = tools[index];
        final tool = item.tool;
        final bool isOwned = player.inventoryTools.contains(tool);

        return _itemCard(
          icon: toolIcon(tool),
          title: toolName(tool, en),
          desc: tx(en, item.desc, item.descEn),
          accent: AppColors.lavaGlow,
          highlighted: isOwned,
          tag: isOwned ? tx(en, 'SAHİPSİN', 'OWNED') : null,
          badges: [
            IconStatBadge(Icons.hardware_rounded, '${tx(en, 'Kazma', 'Dig')} +${tool.tileDamage}', AppColors.lavaGlow),
            IconStatBadge(Icons.bolt_rounded, '${tx(en, 'Saldırı', 'Attack')} +${tool.pvpDamage}', AppColors.badgeRed),
          ],
          buttonLabel: isOwned ? 'ENVANTERDE' : 'SATIN AL',
          price: isOwned
              ? null
              : CostLabel(item.price, Resource.gold, textColor: AppColors.onLava),
          buttonColor: AppColors.neonGreen,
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      children: [
        // 1. Tabanca Mermisi Paketi
        _buildUpgradeCard(
          icon: Icons.gps_fixed_rounded,
          title: tx(en, 'Tabanca Mermisi Paketi', 'Pistol Ammo Pack'),
          desc: tx(en, 'Standart 9mm tabanca mermisi (+15 Mermi ekler).', 'Standard 9mm pistol rounds (+15 ammo).'),
          cost: 120,
          onBuy: () {
            ref.read(gameNotifierProvider.notifier).buyAmmopack(15, 120);
          },
        ),

        // 2. Tüfek Mermisi Kasası
        _buildUpgradeCard(
          icon: Icons.flash_on_rounded,
          title: tx(en, 'Tüfek Yüksek Kalibre Mermisi', 'High-Caliber Rifle Ammo'),
          desc: tx(en, 'Yüksek delici güce sahip tüfek mermisi şarjörü (+30 Mermi ekler).', 'High-penetration rifle magazine (+30 ammo).'),
          cost: 220,
          onBuy: () {
            ref.read(gameNotifierProvider.notifier).buyAmmopack(30, 220);
          },
        ),

        // 3. Pompalı Saçma Fişeği
        _buildUpgradeCard(
          icon: Icons.scatter_plot_rounded,
          title: tx(en, 'Pompalı Saçma Fişekleri', 'Shotgun Shells'),
          desc: tx(en, 'Geniş saçılımlı ağır av fişeği paketi (+20 Mermi ekler).', 'Wide-spread heavy shell pack (+20 ammo).'),
          cost: 280,
          onBuy: () {
            ref.read(gameNotifierProvider.notifier).buyAmmopack(20, 280);
          },
        ),

        // 4. Ağır Roket & Lazer Hücresi
        _buildUpgradeCard(
          icon: Icons.rocket_launch_rounded,
          title: tx(en, 'Roket & Lazer Enerji Paketi', 'Rocket & Laser Energy Pack'),
          desc: tx(en, 'Yıkıcı patlayıcı roketler ve lazer hücreleri (+10 Mermi ekler).', 'Explosive rockets and laser cells (+10 ammo).'),
          cost: 380,
          onBuy: () {
            ref.read(gameNotifierProvider.notifier).buyAmmopack(10, 380);
          },
        ),

        // 5. Envanter Genişletme
        _buildUpgradeCard(
          icon: Icons.backpack_rounded,
          title: tx(en, 'Envanter Çantası Genişletme', 'Backpack Expansion'),
          desc: tx(en, 'Envanter yuva kapasitesini +2 Slot artırır (Mevcut: ${player.maxInventorySlots}/12 Slot).', 'Adds +2 inventory slots (Current: ${player.maxInventorySlots}/12).'),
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
          desc: tx(en, 'Maksimum Can kapasitenizi kalıcı olarak +30 Can artırır.', 'Permanently increases max health by +30.'),
          cost: 600,
          onBuy: () {
            ref.read(gameNotifierProvider.notifier).buyShieldUpgrade();
          },
        ),
      ],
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
      padding: const EdgeInsets.only(bottom: 10),
      child: _itemCard(
        icon: icon,
        title: title,
        desc: desc,
        accent: AppColors.goldText,
        tag: isMax ? tx(en, 'MAKSİMUM', 'MAX') : null,
        buttonLabel: isMax ? tx(en, 'MAKSİMUM', 'MAX') : tx(en, 'AL', 'BUY'),
        price: isMax ? null : CostLabel(cost, Resource.gold, textColor: AppColors.onLava),
        buttonColor: AppColors.neonGreen,
        onPressed: isMax ? null : onBuy,
      ),
    );
  }
}
