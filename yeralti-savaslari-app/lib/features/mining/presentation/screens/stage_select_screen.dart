import 'package:flutter/material.dart';
import '../../../../core/localization/game_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/cave_scaffold.dart';
import '../../../../core/widgets/game_icons.dart';
import '../../application/game_notifier.dart';
import '../../domain/models/stage_config_model.dart';
import '../screens/mining_screen.dart';

class StageSelectScreen extends ConsumerStatefulWidget {
  const StageSelectScreen({super.key});

  @override
  ConsumerState<StageSelectScreen> createState() => _StageSelectScreenState();
}

class _StageSelectScreenState extends ConsumerState<StageSelectScreen>
    with SingleTickerProviderStateMixin {
  int _selectedBiomeIndex = 0;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  final List<Map<String, Object>> _biomes = const [
    {'name': 'Kızıl Toprak Vadisi', 'nameEn': 'Red Earth Valley', 'start': 1, 'end': 50, 'color': AppColors.neonGreen, 'icon': Icons.terrain_rounded},
    {'name': 'Bakır Yamaçları', 'nameEn': 'Copper Slopes', 'start': 51, 'end': 100, 'color': Color(0xFFFFB74D), 'icon': Icons.circle},
    {'name': 'Kömür Galerileri', 'nameEn': 'Coal Galleries', 'start': 101, 'end': 150, 'color': Color(0xFF90A4AE), 'icon': Icons.hardware_rounded},
    {'name': 'Demir Kemer', 'nameEn': 'Iron Arch', 'start': 151, 'end': 200, 'color': Color(0xFFB0BEC5), 'icon': Icons.radio_button_unchecked_rounded},
    {'name': 'Zümrüt Mağaraları', 'nameEn': 'Emerald Caves', 'start': 201, 'end': 250, 'color': AppColors.neonGreenAccent, 'icon': Icons.hexagon_rounded},
    {'name': 'Obsidyen Yarıkları', 'nameEn': 'Obsidian Rifts', 'start': 251, 'end': 300, 'color': Color(0xFFBA68C8), 'icon': Icons.change_history_rounded},
    {'name': 'Ejder Damarı', 'nameEn': 'Dragon Vein', 'start': 301, 'end': 350, 'color': AppColors.badgeRed, 'icon': Icons.whatshot_rounded},
    {'name': 'Buzul Çekirdeği', 'nameEn': 'Glacier Core', 'start': 351, 'end': 400, 'color': Color(0xFF4FC3F7), 'icon': Icons.ac_unit_rounded},
    {'name': 'Volkanik Uçurum', 'nameEn': 'Volcanic Abyss', 'start': 401, 'end': 450, 'color': AppColors.lavaGlow, 'icon': Icons.local_fire_department_rounded},
    {'name': "Titan'ın Kalbi", 'nameEn': "Titan's Heart", 'start': 451, 'end': 500, 'color': AppColors.rarePurple, 'icon': Icons.workspace_premium_rounded},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final unlocked = ref.read(gameNotifierProvider).player.unlockedStage;
      // Oyuncunun kaldığı biyomu otomatik seç
      for (int i = 0; i < _biomes.length; i++) {
        final int bStart = _biomes[i]['start'] as int;
        final int bEnd = _biomes[i]['end'] as int;
        if (unlocked >= bStart && unlocked <= bEnd) {
          setState(() {
            _selectedBiomeIndex = i;
          });
          break;
        }
      }
    });
  }

  void _launchStage(int stageNumber) {
    ref.read(gameNotifierProvider.notifier).startStage(stageNumber);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (ctx) => const MiningScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameNotifierProvider);
    final bool en = gameState.player.languageCode == 'en';
    final int unlockedStage = gameState.player.unlockedStage;
    final currentBiome = _biomes[_selectedBiomeIndex];
    final int startStage = currentBiome['start'] as int;
    final int endStage = currentBiome['end'] as int;
    final Color biomeColor = currentBiome['color'] as Color;

    return CaveScaffold(
      title: tx(en, 'BÖLÜM SEÇİMİ', 'STAGE SELECT'),
      subtitle: tx(en, '500 Bölüm • 10 Biyom', '500 Stages • 10 Biomes'),
      icon: Icons.map_rounded,
      accent: biomeColor,
      actions: [
        CostLabel(gameState.player.gems, Resource.gems),
        const SizedBox(width: 10),
        CostLabel(gameState.player.gold, Resource.gold),
      ],
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: GlowButton(
          label: tx(en, 'DEVAM ET — BÖLÜM $unlockedStage',
              'CONTINUE — STAGE $unlockedStage'),
          icon: Icons.play_arrow_rounded,
          minHeight: 46,
          onPressed: () => _launchStage(unlockedStage),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        child: Column(
          children: [
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _biomes.length,
                itemBuilder: (context, index) =>
                    _biomeCard(index, unlockedStage, en),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: GlassPanel(
                accent: biomeColor,
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    _biomeInfo(en, startStage, endStage, unlockedStage,
                        biomeColor, currentBiome),
                    const SizedBox(height: 10),
                    Expanded(
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 10,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1.45,
                        ),
                        itemCount: endStage - startStage + 1,
                        itemBuilder: (context, index) => _stageCell(
                            startStage + index, unlockedStage, biomeColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _biomeCard(int index, int unlockedStage, bool en) {
    final biome = _biomes[index];
    final bool sel = _selectedBiomeIndex == index;
    final int start = biome['start'] as int;
    final bool open = unlockedStage >= start;
    final Color color = biome['color'] as Color;
    final int done = (unlockedStage - start).clamp(0, 50);
    final double progress = done / 50;
    final Color fg = open ? color : AppColors.disabledText;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => setState(() => _selectedBiomeIndex = index),
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 168,
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          decoration: BoxDecoration(
            gradient: sel
                ? LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.28),
                      color.withValues(alpha: 0.08),
                    ],
                  )
                : null,
            color: sel ? null : AppColors.panelBox,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: sel ? color : AppColors.outline,
              width: sel ? 1.6 : 1,
            ),
            boxShadow: sel
                ? [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 10)]
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: fg.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  open ? biome['icon'] as IconData : Icons.lock_rounded,
                  size: 17,
                  color: fg,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx(en, biome['name'] as String, biome['nameEn'] as String),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.label.copyWith(
                        color: sel
                            ? AppColors.primaryText
                            : (open
                                ? AppColors.secondaryText
                                : AppColors.disabledText),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation(fg),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      open ? '$done / 50' : '$start - ${biome['end']}',
                      style: AppTheme.label.copyWith(
                        fontSize: 10,
                        color: open ? fg : AppColors.disabledText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _biomeInfo(bool en, int start, int end, int unlockedStage, Color color,
      Map<String, Object> biome) {
    int mini = 0, boss = 0;
    for (int i = start; i <= end; i++) {
      final t = StageConfigService.getConfig(i).bossType;
      if (t == BossType.miniBoss) mini++;
      if (t == BossType.biomeBoss || t == BossType.finalBoss) boss++;
    }
    final int done = (unlockedStage - start).clamp(0, 50);

    Widget legend(IconData icon, Color c, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: c),
            const SizedBox(width: 4),
            Text(text,
                style: AppTheme.label
                    .copyWith(fontSize: 11, color: AppColors.secondaryText)),
          ],
        );

    return Row(
      children: [
        Container(
          width: 4,
          height: 34,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                tx(en, biome['name'] as String, biome['nameEn'] as String)
                    .toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.cardTitle.copyWith(fontSize: 16, color: color),
              ),
              Text(
                tx(en, 'Bölüm $start–$end • $done/50 tamamlandı',
                    'Stages $start–$end • $done/50 cleared'),
                style: AppTheme.label.copyWith(
                    fontSize: 11, color: AppColors.secondaryText),
              ),
            ],
          ),
        ),
        legend(Icons.bolt_rounded, AppColors.badgeRed,
            tx(en, 'Mini boss ×$mini', 'Mini boss ×$mini')),
        const SizedBox(width: 12),
        legend(Icons.emoji_events_rounded, AppColors.goldText,
            tx(en, 'Biyom bossu ×$boss', 'Biome boss ×$boss')),
      ],
    );
  }

  Widget _stageCell(int stageNum, int unlockedStage, Color biomeColor) {
    final bool isUnlocked = stageNum <= unlockedStage;
    final bool isCompleted = stageNum < unlockedStage;
    final bool isCurrent = stageNum == unlockedStage;

    final config = StageConfigService.getConfig(stageNum);
    IconData? badge;
    Color? badgeColor;
    if (config.bossType == BossType.finalBoss) {
      badge = Icons.workspace_premium_rounded;
      badgeColor = AppColors.rarePurple;
    } else if (config.bossType == BossType.biomeBoss) {
      badge = Icons.emoji_events_rounded;
      badgeColor = AppColors.goldText;
    } else if (config.bossType == BossType.miniBoss) {
      badge = Icons.bolt_rounded;
      badgeColor = AppColors.badgeRed;
    }

    Color border = AppColors.outline;
    Gradient? gradient;
    Color bg = AppColors.background.withValues(alpha: 0.6);
    if (isCurrent) {
      gradient = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.lavaGlow, AppColors.lavaOrange],
      );
      border = AppColors.lavaGlow;
    } else if (isCompleted) {
      gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          biomeColor.withValues(alpha: 0.22),
          biomeColor.withValues(alpha: 0.06),
        ],
      );
      border = biomeColor.withValues(alpha: 0.55);
    } else if (isUnlocked) {
      bg = AppColors.panelBox;
    }
    if (badgeColor != null) {
      border = badgeColor.withValues(alpha: isUnlocked ? 1 : 0.55);
    }

    final Color numColor = isCurrent
        ? Colors.white
        : isCompleted
            ? AppColors.primaryText
            : isUnlocked
                ? AppColors.primaryText
                : AppColors.disabledText.withValues(alpha: 0.55);

    Widget cell(double glow) => Container(
          decoration: BoxDecoration(
            color: gradient == null ? bg : null,
            gradient: gradient,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border, width: isCurrent ? 2 : 1.2),
            boxShadow: isCurrent
                ? [
                    BoxShadow(
                      color: AppColors.lavaOrange
                          .withValues(alpha: 0.25 + 0.35 * glow),
                      blurRadius: 6 + 8 * glow,
                    ),
                  ]
                : (badgeColor != null && isUnlocked)
                    ? [
                        BoxShadow(
                            color: badgeColor.withValues(alpha: 0.25),
                            blurRadius: 6)
                      ]
                    : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                '$stageNum',
                style: AppTheme.cardTitle.copyWith(
                  fontSize: isCurrent ? 20 : 16,
                  color: numColor,
                ),
              ),
              if (badge != null)
                Positioned(
                  top: 3,
                  right: 4,
                  child: Icon(badge, size: 12, color: badgeColor),
                ),
              if (isCompleted)
                Positioned(
                  bottom: 3,
                  child: Icon(Icons.check_circle_rounded,
                      size: 11, color: biomeColor.withValues(alpha: 0.9)),
                ),
              if (!isUnlocked)
                Positioned(
                  bottom: 3,
                  child: Icon(Icons.lock_rounded,
                      size: 10,
                      color: AppColors.disabledText.withValues(alpha: 0.7)),
                ),
              if (isCurrent)
                const Positioned(
                  bottom: 2,
                  child: Icon(Icons.play_arrow_rounded,
                      size: 13, color: Colors.white),
                ),
            ],
          ),
        );

    return InkWell(
      onTap: isUnlocked ? () => _launchStage(stageNum) : null,
      borderRadius: BorderRadius.circular(10),
      child: isCurrent
          ? AnimatedBuilder(
              animation: _pulse,
              builder: (_, _) => cell(_pulse.value),
            )
          : cell(0),
    );
  }
}
