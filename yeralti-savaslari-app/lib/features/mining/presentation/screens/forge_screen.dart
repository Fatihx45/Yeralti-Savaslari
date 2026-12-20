import 'package:derin_kazi/core/audio/audio_service.dart';
import '../../../../core/widgets/game_layout_metrics.dart';
import '../../../../core/game_art/mine_scene.dart';
import '../../../../core/game_art/equipment_art.dart';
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

  String? _notice;
  Widget _buildOreStock(GameState gameState) {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(8, 3, 8, 1),
        children: [
          _buildOreChip(
            Icons.monetization_on_rounded,
            '${gameState.player.gold}',
            tx(en, 'Altın', 'Gold'),
            AppColors.goldText,
          ),
          _buildOreChip(
            Icons.diamond_rounded,
            '${gameState.player.gems}',
            tx(en, 'Elmas', 'Gems'),
            AppColors.cyanText,
          ),
          _buildOreChip(
            Icons.circle,
            '${gameState.player.copper}',
            tx(en, 'Bakır', 'Copper'),
            const Color(0xFFD08A4E),
          ),
          _buildOreChip(
            Icons.circle,
            '${gameState.player.iron}',
            tx(en, 'Demir', 'Iron'),
            AppColors.steelLight,
          ),
          _buildOreChip(
            Icons.hexagon_rounded,
            '${gameState.player.emeralds}',
            tx(en, 'Zümrüt', 'Emerald'),
            AppColors.neonGreen,
          ),
          _buildOreChip(
            Icons.pest_control_rounded,
            '${gameState.player.fossils}',
            tx(en, 'Fosil', 'Fossil'),
            AppColors.rarePurple,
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
        margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.panelBox,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.outline),
        ),
        child: Text(
          localizeGameMessage(_notice!, gameState.player.languageCode == 'en'),
          style: AppTheme.label.copyWith(
            color: AppColors.goldText,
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
          Tab(
            height: metrics.tabHeight,
            text: tx(en, 'Silah güçlendirme', 'Weapon upgrades'),
          ),
          Tab(
            height: metrics.tabHeight,
            text: tx(en, 'Alet dövme', 'Tool forging'),
          ),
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

    final progress =
        player.weaponLevels.values.fold<int>(0, (a, b) => a + b) +
        player.toolLevels.values.fold<int>(0, (a, b) => a + b);
    final metrics = GameLayoutMetrics(context);
    return CaveScaffold(
      compact: true,
      headerArt: TweenAnimationBuilder<double>(
        key: ValueKey(progress),
        tween: Tween(begin: 0, end: 1),
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 380,
        ),
        builder: (_, t, _) => CustomPaint(
          size: const Size(62, 32),
          painter: Workbench(forge: true, strike: t),
        ),
      ),

      title: tx(en, 'Atölye & güçlendirme', 'Forge & upgrades'),
      subtitle: tx(
        en,
        'Silahlarını ve aletlerini dövüp güçlendir',
        'Forge and upgrade your weapons and tools',
      ),
      icon: Icons.hardware_rounded,
      accent: AppColors.lavaGlow,
      body: Column(
        children: [
          // Maden stoğu
          _buildOreStock(gameState),

          if (_notice?.isNotEmpty ?? false) _buildNotice(gameState),

          _buildTabBar(metrics),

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
              fontWeight: FontWeight.w700,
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

    return EquipmentList(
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

        final bool canAfford =
            !isMax &&
            player.gold >= reqGold &&
            player.copper >= reqCopper &&
            player.iron >= reqIron &&
            player.emeralds >= reqEmerald &&
            player.fossils >= reqFossil &&
            player.gems >= reqGem;

        return _forgeCard(
          item: weapon,
          title: weaponName(weapon, en),
          level: currentLvl,
          owned: isOwned,
          affordable: canAfford,
          stats: [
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
          costs: [
            _buildReqBadge(
              Resource.gold,
              reqGold,
              player.gold >= reqGold,
              null,
            ),
            if (reqCopper > 0)
              _buildReqBadge(
                Resource.copper,
                reqCopper,
                player.copper >= reqCopper,
                tx(en, 'Bakır', 'Copper'),
              ),
            if (reqIron > 0)
              _buildReqBadge(
                Resource.iron,
                reqIron,
                player.iron >= reqIron,
                tx(en, 'Demir', 'Iron'),
              ),
            if (reqEmerald > 0)
              _buildReqBadge(
                Resource.emerald,
                reqEmerald,
                player.emeralds >= reqEmerald,
                tx(en, 'Zümrüt', 'Emerald'),
              ),
            if (reqFossil > 0)
              _buildReqBadge(
                Resource.fossil,
                reqFossil,
                player.fossils >= reqFossil,
                tx(en, 'Fosil', 'Fossil'),
              ),
            if (reqGem > 0)
              _buildReqBadge(
                Resource.gems,
                reqGem,
                player.gems >= reqGem,
                tx(en, 'Elmas', 'Gems'),
              ),
          ],
          upgrade: () =>
              ref.read(gameNotifierProvider.notifier).upgradeWeapon(weapon),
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

    return EquipmentList(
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

        final bool canAfford =
            !isMax &&
            player.gold >= reqGold &&
            player.copper >= reqCopper &&
            player.iron >= reqIron &&
            player.emeralds >= reqEmerald &&
            player.gems >= reqGem;

        return _forgeCard(
          item: tool,
          title: toolName(tool, en),
          level: currentLvl,
          owned: isOwned,
          affordable: canAfford,
          stats: [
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
          costs: [
            _buildReqBadge(
              Resource.gold,
              reqGold,
              player.gold >= reqGold,
              null,
            ),
            if (reqCopper > 0)
              _buildReqBadge(
                Resource.copper,
                reqCopper,
                player.copper >= reqCopper,
                tx(en, 'Bakır', 'Copper'),
              ),
            if (reqIron > 0)
              _buildReqBadge(
                Resource.iron,
                reqIron,
                player.iron >= reqIron,
                tx(en, 'Demir', 'Iron'),
              ),
            if (reqEmerald > 0)
              _buildReqBadge(
                Resource.emerald,
                reqEmerald,
                player.emeralds >= reqEmerald,
                tx(en, 'Zümrüt', 'Emerald'),
              ),
            if (reqGem > 0)
              _buildReqBadge(
                Resource.gems,
                reqGem,
                player.gems >= reqGem,
                tx(en, 'Elmas', 'Gems'),
              ),
          ],
          upgrade: () =>
              ref.read(gameNotifierProvider.notifier).upgradeTool(tool),
        );
      },
    );
  }

  Widget _forgeCard({
    required Enum item,
    required String title,
    required int level,
    required bool owned,
    required bool affordable,
    required List<Widget> stats,
    required List<Widget> costs,
    required VoidCallback upgrade,
  }) {
    final max = level >= 5;
    final label = !owned
        ? tx(en, 'Mağazadan al', 'Buy in shop')
        : max
        ? tx(en, 'Maksimum', 'Max level')
        : !affordable
        ? tx(en, 'Yetersiz maden', 'Not enough ore')
        : tx(en, 'Güçlendir', 'Upgrade');
    return GlassPanel(
      accent: max ? AppColors.goldText : AppColors.lavaGlow,
      glow: max,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              EquipmentArt(item, size: 32, level: level),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: AppTheme.cardTitle.copyWith(fontSize: 14, height: 1.1),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '$level/5',
                style: AppTheme.label.copyWith(color: AppColors.goldText),
              ),
              const Icon(
                Icons.star_rounded,
                size: 14,
                color: AppColors.goldText,
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(children: [for (final stat in stats) Expanded(child: stat)]),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, box) {
              final button = GlowButton(
                minHeight: 38,
                icon: Icons.hardware_rounded,
                label: label,
                onPressed: owned && !max && affordable ? upgrade : null,
              );
              if (max) return button;
              final resources = Wrap(
                spacing: 4,
                runSpacing: 3,
                children: costs,
              );
              if (box.maxWidth < 324 ||
                  GameLayoutMetrics(context).scale > 1.15) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [resources, const SizedBox(height: 4), button],
                );
              }
              return Row(
                children: [
                  Expanded(child: resources),
                  const SizedBox(width: 6),
                  SizedBox(width: 150, child: button),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatUpgrade(
    String label,
    String current,
    String? next,
    Color color,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 10),
        ),
        const SizedBox(height: 1),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              current,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 11.5,
              ),
            ),
            if (next != null) ...[
              const Icon(Icons.arrow_forward, size: 10, color: Colors.white54),
              Text(
                next,
                style: const TextStyle(
                  color: AppColors.neonGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                ),
              ),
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
        color: AppColors.panelBox,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.outline, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(resourceIcon(res), size: 11, color: resourceColor(res)),
          const SizedBox(width: 3),
          Text(
            label == null ? '$count' : '$count $label',
            style: AppTheme.label.copyWith(
              color: isEnough ? AppColors.primaryText : AppColors.badgeRed,
              fontSize: 10,
              fontWeight: FontWeight.w700,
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
