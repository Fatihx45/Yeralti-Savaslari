import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/localization/game_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/forge_components.dart';
import '../../../splash/presentation/widgets/cave_backdrop_painter.dart';
import '../../../splash/presentation/widgets/lava_particles_painter.dart';
import 'username_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _particleController;
  final List<LavaParticle> _particles = [];
  int _currentIndex = 0;

  static const Map<String, List<String>> _en = {
    'Yeraltına İn & Keşfet': [
      'Deep dig & discovery',
      'Descend & Explore',
      'Dig down through 500 stages. Find ores, gems and treasure chests.',
      '500 stages',
      'Hidden ores and treasure chests',
      'Gold and emerald veins',
    ],
    'Savaş & Hayatta Kal': [
      'Action & defense',
      'Fight & Survive',
      'Arm yourself against the boss monsters of the deep. Manage your health and be first to reach the bottom.',
      'Break the boss cores',
      'Equip weapons and pickaxes',
      'Keep an eye on health and energy',
    ],
    'Ekip Kur, Birlikte Kaz': [
      'Miner squad',
      'Build a Team, Dig Together',
      'Team up with bot miners. Dig together to raise your ore bonus.',
      'Bot miner teammates',
      'Team bonus grows as you dig together',
      'Find rivals in the multiplayer arena',
    ],
    'Görevler & Güçlendirmeler': [
      'Rewards & forge',
      'Quests & Upgrades',
      'Complete daily and weekly quests to earn gold and gems. Upgrade your pickaxes and weapons at the forge.',
      'Daily and weekly quests',
      'Permanent forge upgrades',
      'Gold and gem rewards',
    ],
  };

  static const List<_OnboardingItem> _items = [
    _OnboardingItem(
      icon: Icons.terrain_rounded,
      badgeText: 'Derin kazı & keşif',
      title: 'Yeraltına İn & Keşfet',
      description:
          '500 bölüm boyunca aşağı kaz. Maden, elmas ve hazine sandıkları bulursun.',
      bullets: [
        '500 bölüm',
        'Gizli madenler ve hazine sandıkları',
        'Altın ve zümrüt damarları',
      ],
      accentColor: AppColors.lavaOrange,
    ),
    _OnboardingItem(
      icon: Icons.shield_rounded,
      badgeText: 'Aksiyon & savunma',
      title: 'Savaş & Hayatta Kal',
      description:
          'Derinliklerdeki boss canavarlara karşı silahlarını kuşan. Canını yöneterek en derine ilk sen ulaş.',
      bullets: [
        'Boss çekirdeklerini kır',
        'Silahlarını ve kazmalarını kuşan',
        'Canını ve enerjini takip et',
      ],
      accentColor: AppColors.lavaOrange,
    ),
    _OnboardingItem(
      icon: Icons.groups_rounded,
      badgeText: 'Madenci ekibi',
      title: 'Ekip Kur, Birlikte Kaz',
      description:
          'Bot madencilerle takım kur. Birlikte kazdıkça maden bonusu artar.',
      bullets: [
        'Bot madenci takım arkadaşları',
        'Birlikte kazdıkça artan ekip bonusu',
        'Çok oyunculu arenada rakip bul',
      ],
      accentColor: AppColors.lavaOrange,
    ),
    _OnboardingItem(
      icon: Icons.hardware_rounded,
      badgeText: 'Ödüller & atölye',
      title: 'Görevler & Güçlendirmeler',
      description:
          'Günlük ve haftalık görevleri tamamla, altın ve elmas kazan. Atölyede kazmalarını ve silahlarını yükselt.',
      bullets: [
        'Günlük ve haftalık görevler',
        'Atölyede kalıcı yükseltmeler',
        'Altın ve elmas ödülleri',
      ],
      accentColor: AppColors.lavaOrange,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    final rnd = Random(7);
    for (int i = 0; i < 34; i++) {
      _particles.add(LavaParticle.random(rnd, const Size(800, 600)));
    }
  }

  double get _pageValue {
    if (_pageController.hasClients && _pageController.position.haveDimensions) {
      return _pageController.page ?? _currentIndex.toDouble();
    }
    return _currentIndex.toDouble();
  }

  void _onNext() {
    if (_currentIndex < _items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    } else {
      _navigateToUsername();
    }
  }

  void _onBack() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _navigateToUsername() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) => const UsernameScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isLast = _currentIndex == _items.length - 1;

    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
          _onNext();
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
          _onBack();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0B0D),
        body: Stack(
          fit: StackFit.expand,
          children: [
            _buildBackground(),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceLG,
                  vertical: AppTheme.spaceSM,
                ),
                child: Column(
                  children: [
                    _buildTopBar(),
                    const SizedBox(height: AppTheme.spaceSM),
                    _buildSegmentedProgress(),
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _items.length,
                        onPageChanged: (index) =>
                            setState(() => _currentIndex = index),
                        itemBuilder: (context, index) => AnimatedBuilder(
                          animation: _pageController,
                          builder: (context, _) =>
                              _buildPage(_items[index], index - _pageValue),
                        ),
                      ),
                    ),
                    _buildBottomBar(isLast),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- ARKA PLAN

  Widget _buildBackground() {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.background),
        Opacity(
          opacity: 0.55,
          child: CustomPaint(
            size: Size.infinite,
            painter: CaveBackdropPainter(glow: 0.5),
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
    );
  }

  // ------------------------------------------------------------------ ÜST BAR

  Widget _buildTopBar() {
    return Row(
      children: [
        const Icon(Icons.local_fire_department_rounded,
            size: 18, color: AppColors.lavaGlow),
        const SizedBox(width: 6),
        Text(
          'YERALTI SAVAŞLARI',
          style: AppTheme.label.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.secondaryText,
          ),
        ),
        const Spacer(),
        AnimatedBuilder(
          animation: _pageController,
          builder: (context, _) {
            final step = (_pageValue.round() + 1).clamp(1, _items.length);
            return Text(
              '0$step / 0${_items.length}',
              style: AppTheme.label.copyWith(
                color: AppColors.secondaryText,
                fontWeight: FontWeight.w700,
              ),
            );
          },
        ),
        const SizedBox(width: AppTheme.spaceMD),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _navigateToUsername,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.outlineStrong),
                color: AppColors.panelBox,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    deviceIsEn ? 'Skip' : 'Atla',
                    style: AppTheme.body.copyWith(
                      color: AppColors.primaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.chevron_right_rounded,
                      size: 18, color: AppColors.primaryText),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSegmentedProgress() {
    return AnimatedBuilder(
      animation: _pageController,
      builder: (context, _) {
        final p = _pageValue;
        return Row(
          children: List.generate(_items.length, (i) {
            final fill = (p - i + 1).clamp(0.0, 1.0);
            return Expanded(
              child: Container(
                height: 3,
                margin: EdgeInsets.only(right: i == _items.length - 1 ? 0 : 6),
                decoration: BoxDecoration(
                  color: AppColors.outline.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: fill,
                    child: Container(
                      decoration: BoxDecoration(
                        color: _items[i].accentColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  // -------------------------------------------------------------------- SAYFA

  Widget _buildPage(_OnboardingItem item, double delta) {
    final visibility = (1 - delta.abs()).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final heroSize = min(constraints.maxHeight - 8, constraints.maxWidth * 0.42);
        final double heroBox = max(120.0, min(heroSize, 340.0));

        return Row(
          children: [
            // Sol: paralaks illüstrasyon
            Expanded(
              flex: 5,
              child: Center(
                child: Opacity(
                  opacity: visibility,
                  child: Transform.translate(
                    offset: Offset(delta * 110, 0),
                    child: SizedBox(
                      width: heroBox,
                      height: heroBox,
                      child: _HeroScene(item: item),
                    ),
                  ),
                ),
              ),
            ),
            // Sağ: metin bloğu
            Expanded(
              flex: 6,
              child: LayoutBuilder(
                builder: (context, c) {
                  return Opacity(
                    opacity: visibility,
                    child: Transform.translate(
                      offset: Offset(delta * 50, 0),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: min(c.maxWidth, 520.0),
                          child: _buildText(item),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildText(_OnboardingItem item) {
    final List<String>? en = deviceIsEn ? _en[item.title] : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spaceSM + 2,
            vertical: AppTheme.spaceXS + 1,
          ),
          decoration: BoxDecoration(
            color: AppColors.panelBox,
            borderRadius: BorderRadius.circular(AppTheme.radiusChip),
            border: Border.all(color: AppColors.outline),
          ),
          child: Text(
            en?[0] ?? item.badgeText,
            style: AppTheme.label.copyWith(
              color: item.accentColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spaceMD),
        Text(
          en?[1] ?? item.title,
          style: AppTheme.screenTitle.copyWith(
            fontSize: 30,
            height: 1.1,
            color: AppColors.primaryText,
          ),
        ),
        const SizedBox(height: AppTheme.spaceSM),
        Container(
          width: 56,
          height: 3,
          decoration: BoxDecoration(
            color: item.accentColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: AppTheme.spaceMD),
        Text(
          en?[2] ?? item.description,
          style: AppTheme.body.copyWith(
            color: AppColors.secondaryText,
            height: 1.5,
          ),
        ),
        const SizedBox(height: AppTheme.spaceMD),
        ...item.bullets.indexed.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.panelBox,
                    border: Border.all(
                      color: AppColors.outline,
                    ),
                  ),
                  child: Icon(Icons.check_rounded,
                      size: 13, color: item.accentColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    (en != null && en.length > 3 + e.$1) ? en[3 + e.$1] : e.$2,
                    style: AppTheme.body.copyWith(
                      color: AppColors.primaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------ ALT BAR

  Widget _buildBottomBar(bool isLast) {
    return Padding(
      padding: const EdgeInsets.only(top: AppTheme.spaceSM),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 110,
            child: _currentIndex > 0
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: ForgeSecondaryButton(
                      label: deviceIsEn ? 'Back' : 'Geri',
                      icon: Icons.arrow_back_rounded,
                      minHeight: 42,
                      onPressed: _onBack,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Text(
            deviceIsEn ? 'Swipe to continue' : 'Kaydırarak ilerle',
            style: AppTheme.label.copyWith(
              color: AppColors.disabledText,
            ),
          ),
          ForgePrimaryButton(
            label: isLast
                ? (deviceIsEn ? 'Start adventure' : 'Maceraya başla')
                : (deviceIsEn ? 'Next' : 'İleri'),
            icon: isLast ? Icons.play_arrow_rounded : Icons.arrow_forward_rounded,
            expand: false,
            minHeight: 46,
            onPressed: _onNext,
          ),
        ],
      ),
    );
  }
}

class _HeroScene extends StatelessWidget {
  final _OnboardingItem item;

  const _HeroScene({required this.item});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final size = c.biggest.shortestSide * 0.62;
        return Center(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppColors.shopPanel,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              border: Border.all(color: AppColors.outline, width: 1.5),
            ),
            child: Icon(item.icon, size: size * 0.5, color: AppColors.lavaOrange),
          ),
        );
      },
    );
  }
}

class _OnboardingItem {
  final IconData icon;
  final String badgeText;
  final String title;
  final String description;
  final List<String> bullets;
  final Color accentColor;

  const _OnboardingItem({
    required this.icon,
    required this.badgeText,
    required this.title,
    required this.description,
    required this.bullets,
    required this.accentColor,
  });
}
