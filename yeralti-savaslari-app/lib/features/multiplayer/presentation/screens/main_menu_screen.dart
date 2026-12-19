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
import '../../../friends/presentation/screens/friends_screen.dart';
import '../../../quests/presentation/widgets/quest_dialog.dart';
import '../../../daily_reward/daily_reward_service.dart';
import '../../../ai_team/presentation/screens/team_lobby_screen.dart';
import '../../../splash/presentation/widgets/cave_backdrop_painter.dart';
import '../../../splash/presentation/widgets/lava_particles_painter.dart';
import '../widgets/main_menu_action_button.dart';
import 'matchmaking_screen.dart';

class MainMenuScreen extends ConsumerStatefulWidget {
  const MainMenuScreen({super.key});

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
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    final rnd = Random(11);
    for (int i = 0; i < 34; i++) {
      _particles.add(LavaParticle.random(rnd, const Size(800, 600)));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final player = ref.read(gameNotifierProvider).player;
      final bool enabled = player.notificationsEnergyFull ||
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
          ref.read(gameNotifierProvider.notifier).grantDailyReward(
                gold: reward.gold,
                gems: reward.gems,
              );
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
                _buildTopBar(context, gameState, lang, isEn, unlockedStage),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceLG,
                      vertical: AppTheme.spaceSM,
                    ),
                    child: isLandscape
                        ? _buildLandscapeBody(
                            context,
                            unlockedStage,
                            stageConfig.biomeName,
                            lang,
                            isEn,
                          )
                        : _buildPortraitBody(
                            context,
                            unlockedStage,
                            stageConfig.biomeName,
                            lang,
                            isEn,
                          ),
                  ),
                ),
                const BannerAdWidget(),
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
              opacity: 0.6,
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
          width: text == null ? 38 : null,
          height: 38,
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
      height: 38,
      padding: const EdgeInsets.only(left: 6, right: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.hudPanel,
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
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
    final String initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();

    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: AppColors.hudPanel.withValues(alpha: 0.92),
        border: const Border(
          bottom: BorderSide(color: AppColors.outline, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Profil: avatar + isim + bölüm
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              ),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 46,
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
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.lavaOrange,
                        border: Border.all(color: AppColors.steelLight, width: 1.5),
                      ),
                      child: Text(
                        initial,
                        style: AppTheme.cardTitle.copyWith(
                          color: AppColors.onLava,
                          fontSize: 18,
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
                          constraints: const BoxConstraints(maxWidth: 130),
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
                          isEn ? 'Stage $unlockedStage' : 'Bölüm $unlockedStage',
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

          const Spacer(),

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
                  ref.read(gameNotifierProvider.notifier).grantDailyReward(
                        gold: reward.gold,
                        gems: reward.gems,
                      );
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceSM),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            child: Image.asset(
              'assets/image/logo.jpeg',
              width: emblem,
              height: emblem,
              fit: BoxFit.cover,
              semanticLabel: 'Yeraltı Savaşları',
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
      padding: const EdgeInsets.all(AppTheme.spaceMD),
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
              const Icon(Icons.terrain_rounded,
                  size: 16, color: AppColors.steelGray),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  biomeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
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
          const SizedBox(height: AppTheme.spaceSM),
          Container(
            height: 8,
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
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FriendsScreen()),
            ),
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
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 4,
          child: LayoutBuilder(
            builder: (context, c) {
              final double logoH = (c.maxHeight - 200).clamp(110.0, 210.0);
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeroLogo(maxHeight: logoH),
                    const SizedBox(height: AppTheme.spaceSM),
                    _buildProgressCard(unlockedStage, biomeName, isEn),
                    const SizedBox(height: AppTheme.spaceSM),
                    _buildQuickButtons(context, lang, isEn),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(width: AppTheme.spaceLG),
        Expanded(
          flex: 6,
          child: Center(
            child: SingleChildScrollView(
              child: _buildActionColumn(
                  context, unlockedStage, biomeName, lang, isEn),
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
    bool isEn,
  ) {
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
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const StageSelectScreen()),
          ),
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
                      horizontal: AppTheme.spaceLG,
                      vertical: AppTheme.spaceMD + 2,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.onLava.withValues(alpha: 0.88),
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: AppColors.lavaGlow,
                            size: 32,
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
                                  fontSize: 22,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                biomeName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.label.copyWith(
                                  color: AppColors.onLava.withValues(alpha: 0.8),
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
    bool isEn,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildPlayButton(context, unlockedStage, biomeName, isEn),
        const SizedBox(height: AppTheme.spaceMD),
        Row(
          children: [
            Expanded(
              child: MainMenuActionButton(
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
                title: isEn ? 'Quests' : 'Görevler',
                subtitle: isEn ? 'Weekly Quests' : 'Haftalık Görevler',
                icon: Icons.assignment_turned_in_rounded,
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => const QuestDialog(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceSM),
        Row(
          children: [
            Expanded(
              child: MainMenuActionButton(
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
        const SizedBox(height: AppTheme.spaceSM),
        MainMenuActionButton(
          title: isEn ? 'Multiplayer' : 'Çok Oyunculu',
          subtitle: isEn ? 'Online Arena' : 'Çevrimiçi Arena',
          icon: Icons.public_rounded,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MatchmakingScreen()),
          ),
        ),
      ],
    );
  }
}
