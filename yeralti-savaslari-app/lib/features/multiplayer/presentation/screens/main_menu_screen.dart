import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/forge_components.dart';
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
import '../widgets/main_menu_action_button.dart';

class MainMenuScreen extends ConsumerStatefulWidget {
  const MainMenuScreen({super.key});

  @override
  ConsumerState<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends ConsumerState<MainMenuScreen> {
  bool _autoDailyPopupChecked = false;

  @override
  void initState() {
    super.initState();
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

  void _showComingSoonDialog(BuildContext context, String lang, {bool isFriends = false}) {
    showDialog(
      context: context,
      builder: (ctx) => ForgeDialog(
        accentColor: isFriends ? AppColors.cyanText : AppColors.lavaOrange,
        title: isFriends
            ? AppStrings.tr('friends', lang: lang)
            : AppStrings.tr('coming_soon_title', lang: lang),
        icon: isFriends ? Icons.group_rounded : Icons.lock_clock_rounded,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceSM,
                vertical: AppTheme.spaceXS,
              ),
              decoration: BoxDecoration(
                color: AppColors.panelBox,
                borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                border: Border.all(color: AppColors.outline),
              ),
              child: Text(
                AppStrings.tr('coming_soon_badge', lang: lang),
                style: AppTheme.label.copyWith(
                  color: isFriends ? AppColors.cyanText : AppColors.lavaGlow,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceMD),
            Text(
              isFriends
                  ? (lang == 'en'
                      ? 'The friends system is coming soon! You will be able to play with your friends in the near future.'
                      : 'Arkadaş sistemi yakında geliyor! Yakın gelecekte arkadaşlarınla birlikte oynayabileceksin.')
                  : AppStrings.tr('coming_soon_desc', lang: lang),
              style: AppTheme.body.copyWith(
                color: AppColors.secondaryText,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          ForgePrimaryButton(
            label: AppStrings.tr('got_it', lang: lang),
            expand: false,
            minHeight: 40,
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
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
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ==========================================
            // 1. AYRI ÜST ÇUBUK (hiçbir karta değmez)
            // ==========================================
            _buildTopBar(context, gameState, lang, isEn),

            // ==========================================
            // 2. ANA İÇERİK ALANI
            // ==========================================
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

            // ==========================================
            // 3. BANNER REKLAM
            // ==========================================
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    GameState gameState,
    String lang,
    bool isEn,
  ) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
      decoration: const BoxDecoration(
        color: AppColors.hudPanel,
        border: Border(bottom: BorderSide(color: AppColors.outline, width: 1)),
      ),
      child: Row(
        children: [
          // Sol: Tek profil özeti
          Material(
            color: AppColors.panelBox,
            borderRadius: BorderRadius.circular(AppTheme.radiusChip),
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusChip),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSM),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                  border: Border.all(color: AppColors.outlineStrong),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.person_rounded,
                      color: AppColors.primaryText,
                      size: 16,
                    ),
                    const SizedBox(width: AppTheme.spaceXS),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 120),
                      child: Text(
                        gameState.player.playerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const Spacer(),

          // Sağ: Günlük Ödül · Altın · Elmas · TR · Ayarlar
          Material(
            color: AppColors.panelBox,
            borderRadius: BorderRadius.circular(AppTheme.radiusChip),
            child: InkWell(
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
              borderRadius: BorderRadius.circular(AppTheme.radiusChip),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSM),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                  border: Border.all(color: AppColors.goldText),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: AppColors.goldText,
                  size: 17,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spaceXS),

          CurrencyChip(
            icon: Icons.monetization_on_rounded,
            iconColor: AppColors.goldText,
            value: '${gameState.player.gold}',
          ),
          const SizedBox(width: AppTheme.spaceXS),
          CurrencyChip(
            icon: Icons.diamond_rounded,
            iconColor: AppColors.cyanText,
            value: '${gameState.player.gems}',
          ),
          const SizedBox(width: AppTheme.spaceSM),

          // Dil değiştirici
          Material(
            color: AppColors.panelBox,
            borderRadius: BorderRadius.circular(AppTheme.radiusChip),
            child: InkWell(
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
              borderRadius: BorderRadius.circular(AppTheme.radiusChip),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSM),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Text(
                  isEn ? 'EN' : 'TR',
                  style: AppTheme.label.copyWith(
                    color: AppColors.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spaceXS),

          // Ayarlar
          Material(
            color: AppColors.panelBox,
            borderRadius: BorderRadius.circular(AppTheme.radiusChip),
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusChip),
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                  border: Border.all(color: AppColors.outline),
                ),
                child: const Icon(
                  Icons.settings_rounded,
                  color: AppColors.primaryText,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Çerçevesiz, kenarları zemine eriyen logo
  Widget _buildFadedLogo({double maxHeight = 160}) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: ShaderMask(
        shaderCallback: (Rect bounds) {
          return const RadialGradient(
            center: Alignment.center,
            radius: 0.72,
            colors: [
              Colors.white,
              Colors.white,
              Colors.transparent,
            ],
            stops: [0.0, 0.68, 1.0],
          ).createShader(bounds);
        },
        blendMode: BlendMode.dstIn,
        child: Image.asset(
          'assets/image/logo.jpg',
          fit: BoxFit.contain,
        ),
      ),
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
        // SOL SÜTUN: Çerçevesiz Logo + hemen altında [Kostüm] [Arkadaş]
        Expanded(
          flex: 4,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: _buildFadedLogo(maxHeight: 175),
              ),
              const SizedBox(height: AppTheme.spaceMD),
              Row(
                children: [
                  Expanded(
                    child: ForgeSecondaryButton(
                      label: isEn ? 'Skins' : 'Kostüm',
                      icon: Icons.checkroom_rounded,
                      iconColor: AppColors.goldText,
                      minHeight: 44,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CosmeticsScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceSM),
                  Expanded(
                    child: ForgeSecondaryButton(
                      label: isEn ? 'Friends' : 'Arkadaş',
                      icon: Icons.group_rounded,
                      iconColor: AppColors.cyanText,
                      minHeight: 44,
                      onPressed: () =>
                          _showComingSoonDialog(context, lang, isFriends: true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(width: AppTheme.spaceLG),

        // SAĞ SÜTUN: Tek Ana Buton + 2x2 İkincil Kart + Kilitli Çok Oyunculu
        Expanded(
          flex: 6,
          child: SingleChildScrollView(
            child: _buildActionColumn(context, unlockedStage, biomeName, lang, isEn),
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
          _buildFadedLogo(maxHeight: 150),
          const SizedBox(height: AppTheme.spaceSM),
          Row(
            children: [
              Expanded(
                child: ForgeSecondaryButton(
                  label: isEn ? 'Skins' : 'Kostüm',
                  icon: Icons.checkroom_rounded,
                  iconColor: AppColors.goldText,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CosmeticsScreen()),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spaceSM),
              Expanded(
                child: ForgeSecondaryButton(
                  label: isEn ? 'Friends' : 'Arkadaş',
                  icon: Icons.group_rounded,
                  iconColor: AppColors.cyanText,
                  onPressed: () =>
                      _showComingSoonDialog(context, lang, isFriends: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMD),
          _buildActionColumn(context, unlockedStage, biomeName, lang, isEn),
        ],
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
        // 1. TEK DOLU TURUNCU ANA BUTON
        ForgePrimaryButton(
          label: isEn
              ? 'PLAY GAME — Stage $unlockedStage'
              : 'OYUNA BAŞLA — Bölüm $unlockedStage',
          subtitle: biomeName,
          icon: Icons.play_arrow_rounded,
          minHeight: 54,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const StageSelectScreen()),
          ),
        ),
        const SizedBox(height: AppTheme.spaceSM),

        // 2. 2x2 İKİNCİL KARTLAR (renk yalnızca ikonda)
        Row(
          children: [
            Expanded(
              child: MainMenuActionButton(
                title: isEn ? 'Team Dig' : 'Ekip Kazısı',
                subtitle: isEn ? 'AI Squad' : 'Yapay Zeka Ekibi',
                icon: Icons.groups_rounded,
                iconColor: AppColors.neonGreen,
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
                iconColor: AppColors.goldText,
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
                iconColor: AppColors.goldText,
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
                iconColor: AppColors.lavaGlow,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ForgeScreen()),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceSM),

        // 3. ÇOK OYUNCULU (KİLİTLİ — YAKINDA)
        MainMenuActionButton(
          title: isEn ? 'Multiplayer — Coming Soon' : 'Çok Oyunculu — Yakında',
          subtitle: isEn ? 'Online Arena' : 'Çevrimiçi Arena',
          icon: Icons.public_rounded,
          iconColor: AppColors.disabledText,
          isLocked: true,
          onTap: () => _showComingSoonDialog(context, lang),
        ),
      ],
    );
  }
}
