import '../../../../core/localization/game_text.dart';
import '../../../../core/localization/game_messages.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/game_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/cave_scaffold.dart';
import '../../application/game_notifier.dart';
import '../../domain/models/weapon_model.dart';
import '../../domain/models/tool_model.dart';

class ForgeScreen extends ConsumerStatefulWidget {
  const ForgeScreen({super.key});

  @override
  ConsumerState<ForgeScreen> createState() => _ForgeScreenState();
}

class _ForgeScreenState extends ConsumerState<ForgeScreen>
    with SingleTickerProviderStateMixin {
  bool get en => ref.watch(gameNotifierProvider).player.languageCode == 'en';

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
      title: tx(en, 'ATÖLYE & GÜÇLENDİRME', 'FORGE & UPGRADES'),
      subtitle: tx(en, 'Silahlarını ve aletlerini dövüp güçlendir', 'Forge and upgrade your weapons and tools'),
      icon: Icons.hardware_rounded,
      accent: AppColors.lavaGlow,
      body: Column(
        children: [
          // Maden stoğu
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
              children: [
                _buildOreChip(Icons.monetization_on_rounded, '${player.gold}', tx(en, 'Altın', 'Gold'), AppColors.goldText),
                _buildOreChip(Icons.diamond_rounded, '${player.gems}', tx(en, 'Elmas', 'Gems'), AppColors.cyanText),
                _buildOreChip(Icons.circle, '${player.copper}', tx(en, 'Bakır', 'Copper'), const Color(0xFFD08A4E)),
                _buildOreChip(Icons.circle, '${player.iron}', tx(en, 'Demir', 'Iron'), AppColors.steelLight),
                _buildOreChip(Icons.hexagon_rounded, '${player.emeralds}', tx(en, 'Zümrüt', 'Emerald'), AppColors.neonGreen),
                _buildOreChip(Icons.pest_control_rounded, '${player.fossils}', tx(en, 'Fosil', 'Fossil'), AppColors.rarePurple),
              ],
            ),
          ),

          if (gameState.lastMessage != null && gameState.lastMessage!.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.goldText.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppColors.goldText.withValues(alpha: 0.5)),
              ),
              child: Text(
                localizeGameMessage(gameState.lastMessage!, gameState.player.languageCode == 'en'),
                style: AppTheme.label.copyWith(
                  color: AppColors.goldText,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ),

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
                Tab(height: 36, text: tx(en, 'SİLAH GÜÇLENDİRME', 'WEAPON UPGRADES')),
                Tab(height: 36, text: tx(en, 'ALET DÖVME', 'TOOL FORGING')),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildWeaponForgeTab(player),
                _buildToolForgeTab(player),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOreChip(IconData icon, String count, String label, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            count,
            style: AppTheme.label.copyWith(
              color: AppColors.primaryText,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTheme.label.copyWith(color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }

  // 1. SİLAH GÜÇLENDİRME SEKMESİ
  Widget _buildWeaponForgeTab(dynamic player) {
    final weapons = WeaponType.values;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemCount: weapons.length,
      itemBuilder: (context, index) {
        final weapon = weapons[index];
        final bool isOwned = player.ownedWeapons.contains(weapon);
        final int currentLvl = player.getWeaponLevel(weapon);
        final bool isMax = currentLvl >= 5;

        final curDmg = player.getWeaponDamage(weapon);
        final nextDmg = curDmg + 12;
        final curTileDmg = player.getWeaponTileDamage(weapon);
        final nextTileDmg = curTileDmg + 6;
        final curAmmo = player.getWeaponMaxAmmo(weapon);
        final nextAmmo = curAmmo + 3;

        // Gereksinimler
        int reqGold = 300;
        int reqCopper = 0;
        int reqIron = 0;
        int reqEmerald = 0;
        int reqFossil = 0;
        int reqGem = 0;

        switch (currentLvl) {
          case 1:
            reqGold = 300;
            reqCopper = 3;
            break;
          case 2:
            reqGold = 700;
            reqCopper = 5;
            reqIron = 3;
            break;
          case 3:
            reqGold = 1500;
            reqIron = 5;
            reqEmerald = 2;
            reqGem = 2;
            break;
          case 4:
            reqGold = 3200;
            reqEmerald = 4;
            reqFossil = 1;
            reqGem = 6;
            break;
        }

        final bool canAfford = !isMax &&
            player.gold >= reqGold &&
            player.copper >= reqCopper &&
            player.iron >= reqIron &&
            player.emeralds >= reqEmerald &&
            player.fossils >= reqFossil &&
            player.gems >= reqGem;

        return GlassPanel(
          accent: isMax ? AppColors.goldText : AppColors.lavaGlow,
          glow: isMax,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Başlık Satırı: İkon, İsim, Seviye Yıldızları
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.lavaGlow.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.lavaGlow.withValues(alpha: 0.5)),
                    ),
                    child: Center(
                      child: Icon(weaponIcon(weapon), size: 26, color: AppColors.lavaGlow),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              weaponName(weapon, en),
                              style: AppTheme.cardTitle.copyWith(fontSize: 17),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: isMax ? AppColors.goldText : AppColors.panelBox,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                isMax ? 'MAX LV.5' : tx(en, 'SEVİYE $currentLvl/5', 'LEVEL $currentLvl/5'),
                                style: TextStyle(
                                  color: isMax ? Colors.black : AppColors.goldText,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 1),
                        // Yıldız göstergesi
                        Row(
                          children: List.generate(
                            5,
                            (i) => Icon(
                              Icons.star,
                              size: 11,
                              color: i < currentLvl ? AppColors.goldText : Colors.white24,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Stat Karşılaştırma Paneli
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0F12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatUpgrade(
                      tx(en, 'Hasar', 'Damage'),
                      '$curDmg',
                      isMax ? null : '$nextDmg',
                      Colors.redAccent,
                    ),
                    _buildStatUpgrade(
                      tx(en, 'Blok Delme', 'Block Dmg'),
                      '$curTileDmg',
                      isMax ? null : '$nextTileDmg',
                      Colors.amberAccent,
                    ),
                    _buildStatUpgrade(
                      tx(en, 'Şarjör', 'Ammo'),
                      '$curAmmo',
                      isMax ? null : '$nextAmmo',
                      Colors.lightBlueAccent,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),

              // Gereken Madenler & Güçlendir Butonu
              if (!isMax) ...[
                Wrap(
                  spacing: 4,
                  runSpacing: 3,
                  children: [
                    _buildReqBadge(Resource.gold, reqGold, player.gold >= reqGold, null),
                    if (reqCopper > 0)
                      _buildReqBadge(Resource.copper, reqCopper, player.copper >= reqCopper, tx(en, 'Bakır', 'Copper')),
                    if (reqIron > 0)
                      _buildReqBadge(Resource.iron, reqIron, player.iron >= reqIron, tx(en, 'Demir', 'Iron')),
                    if (reqEmerald > 0)
                      _buildReqBadge(Resource.emerald, reqEmerald, player.emeralds >= reqEmerald, tx(en, 'Zümrüt', 'Emerald')),
                    if (reqFossil > 0)
                      _buildReqBadge(Resource.fossil, reqFossil, player.fossils >= reqFossil, tx(en, 'Fosil', 'Fossil')),
                    if (reqGem > 0)
                      _buildReqBadge(Resource.gems, reqGem, player.gems >= reqGem, tx(en, 'Elmas', 'Gems')),
                  ],
                ),
                const SizedBox(height: 6),
              ],

              // Eylem Butonu
              GlowButton(
                minHeight: 44,
                color: AppColors.lavaOrange,
                icon: Icons.hardware_rounded,
                label: !isOwned
                    ? tx(en, 'ÖNCE MAĞAZADAN SATIN ALIN', 'BUY IT IN THE SHOP FIRST')
                    : (isMax
                        ? tx(en, 'MAKSİMUM GÜÇTE', 'MAX POWER')
                        : (canAfford
                            ? tx(en, 'GÜÇLENDİR (SEVİYE ${currentLvl + 1})', 'UPGRADE (LEVEL ${currentLvl + 1})')
                            : tx(en, 'YETERSİZ MADEN', 'NOT ENOUGH ORE'))),
                onPressed: (!isOwned || isMax || !canAfford)
                    ? null
                    : () => ref
                        .read(gameNotifierProvider.notifier)
                        .upgradeWeapon(weapon),
              ),
            ],
          ),
        );
      },
    );
  }

  // 2. ALET DÖVME SEKMESİ
  Widget _buildToolForgeTab(dynamic player) {
    final tools = [
      ToolType.shovel,
      ToolType.pickaxe,
      ToolType.axe,
      ToolType.baseballBat,
      ToolType.diamondPick,
    ];

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemCount: tools.length,
      itemBuilder: (context, index) {
        final tool = tools[index];
        final bool isOwned = player.inventoryTools.contains(tool);
        final int currentLvl = player.getToolLevel(tool);
        final bool isMax = currentLvl >= 5;

        final curDmg = player.getToolTileDamage(tool);
        final nextDmg = curDmg + 4;
        final curPvp = player.getToolPvpDamage(tool);
        final nextPvp = curPvp + 6;

        // Gereksinimler
        int reqGold = 250;
        int reqCopper = 0;
        int reqIron = 0;
        int reqEmerald = 0;
        int reqGem = 0;

        switch (currentLvl) {
          case 1:
            reqGold = 250;
            reqCopper = 2;
            break;
          case 2:
            reqGold = 550;
            reqCopper = 4;
            reqIron = 2;
            break;
          case 3:
            reqGold = 1100;
            reqIron = 4;
            reqEmerald = 2;
            reqGem = 1;
            break;
          case 4:
            reqGold = 2400;
            reqEmerald = 3;
            reqGem = 4;
            break;
        }

        final bool canAfford = !isMax &&
            player.gold >= reqGold &&
            player.copper >= reqCopper &&
            player.iron >= reqIron &&
            player.emeralds >= reqEmerald &&
            player.gems >= reqGem;

        return GlassPanel(
          accent: isMax ? AppColors.neonGreen : AppColors.lavaGlow,
          glow: isMax,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Başlık
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.lavaGlow.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.lavaGlow.withValues(alpha: 0.5)),
                    ),
                    child: Center(
                      child: Icon(toolIcon(tool), size: 26, color: AppColors.lavaGlow),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              toolName(tool, en),
                              style: AppTheme.cardTitle.copyWith(fontSize: 17),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: isMax ? AppColors.neonGreen : AppColors.panelBox,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                isMax ? 'MAX LV.5' : tx(en, 'SEVİYE $currentLvl/5', 'LEVEL $currentLvl/5'),
                                style: TextStyle(
                                  color: isMax ? Colors.black : AppColors.neonGreen,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 1),
                        Row(
                          children: List.generate(
                            5,
                            (i) => Icon(
                              Icons.star,
                              size: 11,
                              color: i < currentLvl ? AppColors.neonGreen : Colors.white24,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Statlar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0F12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatUpgrade(
                      tx(en, 'Kazma Gücü', 'Dig Power'),
                      '+$curDmg',
                      isMax ? null : '+$nextDmg',
                      Colors.orangeAccent,
                    ),
                    _buildStatUpgrade(
                      tx(en, 'Saldırı Gücü', 'Attack Power'),
                      '+$curPvp',
                      isMax ? null : '+$nextPvp',
                      Colors.redAccent,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),

              // Gereksinimler
              if (!isMax) ...[
                Wrap(
                  spacing: 4,
                  runSpacing: 3,
                  children: [
                    _buildReqBadge(Resource.gold, reqGold, player.gold >= reqGold, null),
                    if (reqCopper > 0)
                      _buildReqBadge(Resource.copper, reqCopper, player.copper >= reqCopper, tx(en, 'Bakır', 'Copper')),
                    if (reqIron > 0)
                      _buildReqBadge(Resource.iron, reqIron, player.iron >= reqIron, tx(en, 'Demir', 'Iron')),
                    if (reqEmerald > 0)
                      _buildReqBadge(Resource.emerald, reqEmerald, player.emeralds >= reqEmerald, tx(en, 'Zümrüt', 'Emerald')),
                    if (reqGem > 0)
                      _buildReqBadge(Resource.gems, reqGem, player.gems >= reqGem, tx(en, 'Elmas', 'Gems')),
                  ],
                ),
                const SizedBox(height: 6),
              ],

              // Buton
              GlowButton(
                minHeight: 44,
                color: AppColors.neonGreen,
                icon: Icons.hardware_rounded,
                label: !isOwned
                    ? tx(en, 'ÖNCE MAĞAZADAN ALIN', 'BUY IT IN THE SHOP FIRST')
                    : (isMax
                        ? tx(en, 'MAKSİMUM SEVİYE', 'MAX LEVEL')
                        : (canAfford
                            ? tx(en, 'DÖV (SEVİYE ${currentLvl + 1})', 'FORGE (LEVEL ${currentLvl + 1})')
                            : tx(en, 'YETERSİZ MADEN', 'NOT ENOUGH ORE'))),
                onPressed: (!isOwned || isMax || !canAfford)
                    ? null
                    : () => ref
                        .read(gameNotifierProvider.notifier)
                        .upgradeTool(tool),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatUpgrade(String label, String current, String? next, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 9)),
        const SizedBox(height: 1),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(current, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11.5)),
            if (next != null) ...[
              const Icon(Icons.arrow_forward, size: 10, color: Colors.white54),
              Text(next, style: const TextStyle(color: AppColors.neonGreen, fontWeight: FontWeight.w900, fontSize: 11.5)),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildReqBadge(Resource res, int count, bool isEnough, String? label) {
    final Color tone = isEnough ? AppColors.neonGreen : AppColors.badgeRed;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: tone.withValues(alpha: 0.6), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(resourceIcon(res), size: 11, color: resourceColor(res)),
          const SizedBox(width: 3),
          Text(
            label == null ? '$count' : '$count $label',
            style: AppTheme.label.copyWith(
              color: AppColors.primaryText,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 3),
          Icon(
            isEnough ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 11,
            color: tone,
          ),
        ],
      ),
    );
  }
}
