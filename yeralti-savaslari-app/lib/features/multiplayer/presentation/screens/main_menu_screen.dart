import '../../../../core/audio/audio_service.dart';
import '../widgets/main_menu_metrics.dart';
import '../../../../core/localization/game_text.dart';
import '../../../../core/game_art/mine_scene.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/ads/banner_ad_widget.dart';
import '../../../mining/application/game_notifier.dart';
import '../../../mining/domain/models/stage_config_model.dart';
import '../../../mining/presentation/screens/stage_select_screen.dart';
import '../../../mining/presentation/screens/weapon_shop_screen.dart';
import '../../../mining/presentation/screens/forge_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../cosmetics/presentation/screens/cosmetics_screen.dart';
import '../../../quests/presentation/widgets/quest_dialog.dart';
import '../../../daily_reward/daily_reward_service.dart';
import '../../../ai_team/presentation/screens/team_lobby_screen.dart';
import '../../../splash/presentation/widgets/cave_backdrop_painter.dart';
import '../../../splash/presentation/widgets/lava_particles_painter.dart';
import '../widgets/main_menu_action_button.dart';

class MainMenuScreen extends ConsumerStatefulWidget {
  final Widget banner;
  const MainMenuScreen({super.key, this.banner = const BannerAdWidget()});

  @override
  ConsumerState<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends ConsumerState<MainMenuScreen>
    with TickerProviderStateMixin {
  bool _autoDailyPopupChecked = false;
  late final AnimationController _pulseController;
  late final AnimationController _particleController;
  final List<LavaParticle> _particles = [];

  @override
  void dispose() {
    _pulseController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    AudioService().startBgm(scene: "menu");
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    final rnd = Random(11);
    for (int i = 0; i < 14; i++) {
      _particles.add(LavaParticle.random(rnd, const Size(800, 600)));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final player = ref.read(gameNotifierProvider).player;
      final bool enabled =
          player.notificationsEnergyFull ||
          player.notificationsDailyQuest ||
          player.notificationsInvites;
      NotificationService.instance.syncSettings(
        enabled: enabled,
        languageCode: player.languageCode,
        playerName: player.playerName,
      );
      _tryAutoShowDailyReward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulseController.stop();
      _particleController.stop();
    } else if (!_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
      _particleController.repeat();
    }
  }

  /// Çok oyunculu ve arkadaş özellikleri henüz açık değil.
  void _showComingSoon(bool isEn) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.hudPanel,
        duration: const Duration(milliseconds: 1500),
        content: Text(
          isEn ? 'Coming soon' : 'Yakında gelecek',
          style: AppTheme.body,
        ),
      ),
    );
  }

  void _tryAutoShowDailyReward() {
    if (_autoDailyPopupChecked || !mounted) return;
    final rewardState = ref.read(dailyRewardProvider);
    if (!rewardState.isLoaded) return;
    _autoDailyPopupChecked = true;
    if (!rewardState.canClaimToday) return;

    final lang = ref.read(gameNotifierProvider).player.languageCode;
    showDialog(
      context: context,
      builder: (_) => DailyRewardDialog(
        lang: lang,
        onRewardGranted: (reward) {
          ref
              .read(gameNotifierProvider.notifier)
              .grantDailyReward(gold: reward.gold, gems: reward.gems);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<DailyRewardState>(dailyRewardProvider, (_, next) {
      if (next.isLoaded) _tryAutoShowDailyReward();
    });
    final gameState = ref.watch(gameNotifierProvider);
    final int unlockedStage = gameState.player.unlockedStage;
    final String lang = gameState.player.languageCode;
    final bool isEn = lang == 'en';
    final stageConfig = StageConfigService.getConfig(unlockedStage);
    final bool isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0D),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildBackground(),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final m = MainMenuMetrics(box.maxHeight);
                      final biome = biomeLabel(stageConfig.biomeName, isEn);
                      return Column(
                        children: [
                          SizedBox(
                            height: m.header,
                            child: _buildTopBar(
                              context,
                              gameState,
                              lang,
                              isEn,
                              unlockedStage,
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: m.gutter,
                                vertical: m.gap,
                              ),
                              child: isLandscape
                                  ? _buildLandscapeBody(
                                      context,
                                      unlockedStage,
                                      biome,
                                      lang,
                                      isEn,
                                      m,
                                    )
                                  : _buildPortraitBody(
                                      context,
                                      unlockedStage,
                                      biome,
                                      lang,
                                      isEn,
                                    ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                widget.banner,
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ ARKA PLAN

  Widget _buildBackground() {
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: AppColors.background),
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) => Opacity(
              opacity: 0.82,
              child: CustomPaint(
                size: Size.infinite,
                painter: CaveBackdropPainter(glow: _pulseController.value),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _particleController,
            builder: (context, _) => CustomPaint(
              size: Size.infinite,
              painter: LavaParticlesPainter(
                animationValue: _particleController.value,
                particles: _particles,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ ÜST BAR

  Widget _iconButton({
    required IconData icon,
    required VoidCallback onTap,
    Color color = AppColors.primaryText,
    Color? borderColor,
    String? text,
  }) {
    return Material(
      color: AppColors.panelBox,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: text == null ? 36 : null,
          height: 36,
          padding: text == null
              ? null
              : const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor ?? AppColors.outlineStrong),
          ),
          child: text != null
              ? Text(
                  text,
                  style: AppTheme.label.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                )
              : Icon(icon, color: color, size: 19),
        ),
      ),
    );
  }

  Widget _statPill({
    required IconData icon,
    required Color color,
    required int value,
  }) {
    return Container(
      height: 32,
      padding: const EdgeInsets.only(left: 4, right: 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.hudPanel,
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.panelBox,
            ),
            child: Icon(icon, size: 15, color: color),
          ),
          const SizedBox(width: 7),
          Text(
            '$value',
            style: AppTheme.body.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    GameState gameState,
    String lang,
    bool isEn,
    int unlockedStage,
  ) {
    final String name = gameState.player.playerName;
    final String initial = name.isEmpty
        ? '?'
        : name.characters.first.toUpperCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: AppColors.hudPanel.withValues(alpha: 0.74),
        border: const Border(
          bottom: BorderSide(color: AppColors.outline, width: 1),
        ),
      ),
      child: Row(
        children: [
          Flexible(
            fit: FlexFit.tight,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child:
                    // Profil: avatar + isim + bölüm
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        ),
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.only(left: 4, right: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            color: AppColors.panelBox,
                            border: Border.all(color: AppColors.outlineStrong),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.lavaOrange,
                                  border: Border.all(
                                    color: AppColors.steelLight,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  initial,
                                  style: AppTheme.cardTitle.copyWith(
                                    color: AppColors.onLava,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppTheme.spaceSM),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 130,
                                    ),
                                    child: Text(
                                      name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.body.copyWith(
                                        fontWeight: FontWeight.w700,
                                        height: 1.1,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    isEn
                                        ? 'Stage $unlockedStage'
                                        : 'Bölüm $unlockedStage',
                                    style: AppTheme.label.copyWith(
                                      color: AppColors.secondaryText,
                                      fontWeight: FontWeight.w700,
                                      height: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              ),
            ),
          ),
          _statPill(
            icon: Icons.monetization_on_rounded,
            color: AppColors.goldText,
            value: gameState.player.gold,
          ),
          const SizedBox(width: AppTheme.spaceSM),
          _statPill(
            icon: Icons.diamond_rounded,
            color: AppColors.lavaOrange,
            value: gameState.player.gems,
          ),
          const SizedBox(width: AppTheme.spaceMD),

          _iconButton(
            icon: Icons.calendar_month_rounded,
            onTap: () => showDialog(
              context: context,
              builder: (_) => DailyRewardDialog(
                lang: lang,
                onRewardGranted: (reward) {
                  ref
                      .read(gameNotifierProvider.notifier)
                      .grantDailyReward(gold: reward.gold, gems: reward.gems);
                },
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spaceXS + 2),
          _iconButton(
            icon: Icons.language_rounded,
            text: isEn ? 'EN' : 'TR',
            onTap: () {
              ref.read(gameNotifierProvider.notifier).toggleLanguage();
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.hudPanel,
                  duration: const Duration(milliseconds: 1100),
                  content: Text(
                    AppStrings.tr('lang_switched', lang: isEn ? 'tr' : 'en'),
                    style: AppTheme.body,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: AppTheme.spaceXS + 2),
          _iconButton(
            icon: Icons.settings_rounded,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ SOL SÜTUN

  /// Yazı logosu: iki satır, altında turuncu çizgi.
  Widget _buildHeroLogo({double maxHeight = 190}) {
    final double fs = (maxHeight * 0.17).clamp(18.0, 32.0);
    final double emblem = maxHeight * 0.5;
    final skin = ref.watch(
      gameNotifierProvider.select((s) => s.player.equippedSkinId),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: emblem,
            width: emblem * 3,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: MineScene(
                        skin,
                        _pulseController,
                        MediaQuery.disableAnimationsOf(context),
                      ),
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.lavaOrange.withValues(alpha: 0.22),
                        blurRadius: 30,
                        spreadRadius: -2,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/image/logo_emblem.png',
                    width: emblem,
                    height: emblem,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    semanticLabel: 'Yeraltı Savaşları',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceXS),
          Text(
            'YERALTI',
            style: AppTheme.resultTitle.copyWith(fontSize: fs, height: 1.0),
          ),
          Text(
            'SAVAŞLARI',
            style: AppTheme.resultTitle.copyWith(
              fontSize: fs,
              height: 1.05,
              color: AppColors.lavaOrange,
            ),
          ),
        ],
      ),
    );
  }

  /// "Bölüm N / 500" ilerleme kartı.
  Widget _buildProgressCard(int unlockedStage, String biomeName, bool isEn) {
    final double progress = (unlockedStage / 500).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard + 4),
        color: AppColors.shopPanel,
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.terrain_rounded,
                size: 16,
                color: AppColors.steelGray,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  biomeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '$unlockedStage / 500',
                style: AppTheme.label.copyWith(
                  color: AppColors.goldText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: const Color(0xFF14161A),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.outline),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress < 0.02 ? 0.02 : progress,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: AppColors.lavaOrange,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickButtons(BuildContext context, String lang, bool isEn) {
    return Row(
      children: [
        Expanded(
          child: MainMenuActionButton(
            title: isEn ? 'Skins' : 'Kostüm',
            icon: Icons.checkroom_rounded,
            compact: true,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CosmeticsScreen()),
            ),
          ),
        ),
        const SizedBox(width: AppTheme.spaceSM),
        Expanded(
          child: MainMenuActionButton(
            title: isEn ? 'Friends' : 'Arkadaş',
            icon: Icons.group_rounded,
            compact: true,
            onTap: () => _showComingSoon(isEn),
          ),
        ),
      ],
    );
  }

  Widget _buildLandscapeBody(
    BuildContext context,
    int unlockedStage,
    String biomeName,
    String lang,
    bool isEn,
    MainMenuMetrics m,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 4,
          child: LayoutBuilder(
            builder: (context, c) {
              final double logoH = min(
                c.maxWidth / 1.5,
                (c.maxHeight - 110).clamp(76.0, 190.0),
              );
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeroLogo(maxHeight: logoH),
                    SizedBox(height: m.gap),
                    _buildProgressCard(unlockedStage, biomeName, isEn),
                    SizedBox(height: m.gap),
                    _buildQuickButtons(context, lang, isEn),
                  ],
                ),
              );
            },
          ),
        ),
        SizedBox(width: m.gutter),
        Expanded(
          flex: 6,
          child: Center(
            child: SingleChildScrollView(
              child: _buildActionColumn(
                context,
                unlockedStage,
                biomeName,
                lang,
                isEn,
                m,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPortraitBody(
    BuildContext context,
    int unlockedStage,
    String biomeName,
    String lang,
    bool isEn,
  ) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeroLogo(maxHeight: 170),
          const SizedBox(height: AppTheme.spaceSM),
          _buildProgressCard(unlockedStage, biomeName, isEn),
          const SizedBox(height: AppTheme.spaceSM),
          _buildQuickButtons(context, lang, isEn),
          const SizedBox(height: AppTheme.spaceMD),
          _buildActionColumn(context, unlockedStage, biomeName, lang, isEn),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ SAĞ SÜTUN

  /// Parlayan, ışık süpüren dev "OYUNA BAŞLA" butonu.
  Widget _buildPlayButton(
    BuildContext context,
    int unlockedStage,
    String biomeName,
    bool isEn, [
    MainMenuMetrics m = const MainMenuMetrics(400),
  ]) {
    final radius = BorderRadius.circular(AppTheme.radiusDialog);
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return child!;
      },
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: () {
            AudioService().playClick();
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StageSelectScreen()),
            );
          },
          borderRadius: radius,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              color: AppColors.lavaOrange,
              border: Border.all(color: AppColors.lavaGlow, width: 1),
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: m.play - 10,
                          height: m.play - 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.onLava.withValues(alpha: 0.88),
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: AppColors.lavaGlow,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spaceMD),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEn
                                    ? 'Play: stage $unlockedStage'
                                    : 'Oyna: bölüm $unlockedStage',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.screenTitle.copyWith(
                                  color: AppColors.onLava,
                                  fontSize: m.compact ? 18 : 20,
                                  height: 1.1,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                biomeName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.label.copyWith(
                                  color: AppColors.onLava.withValues(
                                    alpha: 0.8,
                                  ),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: AppColors.onLava.withValues(alpha: 0.75),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionColumn(
    BuildContext context,
    int unlockedStage,
    String biomeName,
    String lang,
    bool isEn, [
    MainMenuMetrics m = const MainMenuMetrics(400),
  ]) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildPlayButton(context, unlockedStage, biomeName, isEn, m),
        SizedBox(height: m.gap),
        Row(
          children: [
            Expanded(
              child: MainMenuActionButton(
                metrics: m,
                title: isEn ? 'Team Dig' : 'Ekip Kazısı',
                subtitle: isEn ? 'Bot squad' : 'Bot ekibi',
                icon: Icons.groups_rounded,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TeamLobbyScreen()),
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spaceSM),
            Expanded(
              child: MainMenuActionButton(
                metrics: m,
                title: isEn ? 'Quests' : 'Görevler',
                subtitle: isEn ? 'Tiered Quests' : 'Kademeli Görevler',
                icon: Icons.assignment_turned_in_rounded,
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => const QuestDialog(),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: m.gap),
        Row(
          children: [
            Expanded(
              child: MainMenuActionButton(
                metrics: m,
                title: isEn ? 'Shop' : 'Mağaza',
                subtitle: isEn ? 'Weapons & Gear' : 'Silah & Ekipman',
                icon: Icons.storefront_rounded,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WeaponShopScreen()),
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spaceSM),
            Expanded(
              child: MainMenuActionButton(
                metrics: m,
                title: isEn ? 'Forge' : 'Atölye',
                subtitle: isEn ? 'Upgrades' : 'Yükseltmeler',
                icon: Icons.hardware_rounded,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ForgeScreen()),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: m.gap),
        MainMenuActionButton(
          metrics: m,
          title: isEn ? 'Multiplayer' : 'Çok Oyunculu',
          subtitle: isEn ? 'Online Arena' : 'Çevrimiçi Arena',
          icon: Icons.public_rounded,
          onTap: () => _showComingSoon(isEn),
        ),
      ],
    );
  }
}
