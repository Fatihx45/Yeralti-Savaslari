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
  late final AnimationController _ambientController; // nabız (ileri-geri)
  late final AnimationController _orbitController; // sürekli dönen yörüngeler
  late final AnimationController _particleController;
  final List<LavaParticle> _particles = [];
  int _currentIndex = 0;

  static const Map<String, List<String>> _en = {
    'Yeraltına İn & Keşfet': [
      'DEEP DIG & DISCOVERY',
      'Descend & Explore',
      'Dig through a 500-stage volcanic depth map. Uncover hidden ores, gems and ancient treasures.',
      '500-stage volcanic map',
      'Hidden ores and treasure chests',
      'Gold and emerald veins',
    ],
    'Savaş & Hayatta Kal': [
      'ACTION & DEFENSE',
      'Fight & Survive',
      'Arm yourself against the boss monsters of the deep. Manage your health and be first to reach the bottom.',
      'Break the boss cores',
      'Equip weapons and pickaxes',
      'Manage health and energy wisely',
    ],
    'Ekip Kur, Birlikte Kaz': [
      'MINER SQUAD',
      'Build a Team, Dig Together',
      'Join forces with an AI miner crew. Dig together to multiply ore bonuses.',
      'AI-powered teammates',
      'Team bonus grows as you dig together',
      'Find rivals in the multiplayer arena',
    ],
    'Görevler & Güçlendirmeler': [
      'REWARDS & FORGE',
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
      orbitIcons: [
        Icons.diamond_rounded,
        Icons.explore_rounded,
        Icons.savings_rounded,
      ],
      badgeText: 'DERİN KAZI & KEŞİF',
      title: 'Yeraltına İn & Keşfet',
      description:
          '500 bölümlük volkanik derinlik haritasında kazı yap. Gizli madenleri, elmasları ve antik hazineleri gün yüzüne çıkar.',
      bullets: [
        '500 bölümlük volkanik harita',
        'Gizli madenler ve hazine sandıkları',
        'Altın ve zümrüt damarları',
      ],
      accentColor: AppColors.lavaOrange,
    ),
    _OnboardingItem(
      icon: Icons.shield_rounded,
      orbitIcons: [
        Icons.bolt_rounded,
        Icons.local_fire_department_rounded,
        Icons.favorite_rounded,
      ],
      badgeText: 'AKSİYON & SAVUNMA',
      title: 'Savaş & Hayatta Kal',
      description:
          'Derinliklerdeki boss canavarlara karşı silahlarını kuşan. Canını yöneterek en derine ilk sen ulaş.',
      bullets: [
        'Boss çekirdeklerini kır',
        'Silahlarını ve kazmalarını kuşan',
        'Canını ve enerjini akıllıca yönet',
      ],
      accentColor: AppColors.badgeRed,
    ),
    _OnboardingItem(
      icon: Icons.groups_rounded,
      orbitIcons: [
        Icons.handshake_rounded,
        Icons.emoji_events_rounded,
        Icons.military_tech_rounded,
      ],
      badgeText: 'MADENCİ EKİBİ',
      title: 'Ekip Kur, Birlikte Kaz',
      description:
          'Yapay zekâ madenci ekibinle güçlerini birleştir. Birlikte kazarak maden bonuslarını katla.',
      bullets: [
        'Yapay zekâ destekli takım arkadaşları',
        'Birlikte kazdıkça artan ekip bonusu',
        'Çok oyunculu arenada rakip bul',
      ],
      accentColor: AppColors.neonGreen,
    ),
    _OnboardingItem(
      icon: Icons.hardware_rounded,
      orbitIcons: [
        Icons.monetization_on_rounded,
        Icons.diamond_rounded,
        Icons.task_alt_rounded,
      ],
      badgeText: 'ÖDÜLLER & ATÖLYE',
      title: 'Görevler & Güçlendirmeler',
      description:
          'Günlük ve haftalık görevleri tamamla, altın ve elmas kazan. Atölyede kazmalarını ve silahlarını yükselt.',
      bullets: [
        'Günlük ve haftalık görevler',
        'Atölyede kalıcı yükseltmeler',
        'Altın ve elmas ödülleri',
      ],
      accentColor: AppColors.goldText,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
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

  Color get _blendedAccent {
    final p = _pageValue.clamp(0.0, _items.length - 1.0);
    final i = p.floor();
    final j = min(i + 1, _items.length - 1);
    return Color.lerp(_items[i].accentColor, _items[j].accentColor, p - i)!;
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
    _ambientController.dispose();
    _orbitController.dispose();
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
    return AnimatedBuilder(
      animation: Listenable.merge([_pageController, _ambientController]),
      builder: (context, _) {
        final accent = _blendedAccent;
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF0A0B0D),
                    const Color(0xFF14100F),
                    Color.lerp(const Color(0xFF14100F), accent, 0.16)!,
                  ],
                  stops: const [0.0, 0.6, 1.0],
                ),
              ),
            ),
            // Aktif sayfanın rengini taşıyan ışık: sol-merkezde (illüstrasyon arkası)
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.5, 0.0),
                  radius: 0.85,
                  colors: [
                    accent.withValues(alpha: 0.20 + 0.06 * _ambientController.value),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Opacity(
              opacity: 0.55,
              child: CustomPaint(
                size: Size.infinite,
                painter: CaveBackdropPainter(glow: _ambientController.value),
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
      },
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
            letterSpacing: 2.2,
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
                letterSpacing: 1.2,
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
                color: Colors.white.withValues(alpha: 0.04),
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
                        boxShadow: [
                          BoxShadow(
                            color: _items[i].accentColor.withValues(alpha: 0.7),
                            blurRadius: 6,
                          ),
                        ],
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
                      child: _HeroScene(
                        item: item,
                        orbit: _orbitController,
                        pulse: _ambientController,
                      ),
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
            color: item.accentColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppTheme.radiusChip),
            border: Border.all(color: item.accentColor.withValues(alpha: 0.55)),
          ),
          child: Text(
            en?[0] ?? item.badgeText,
            style: AppTheme.label.copyWith(
              color: item.accentColor,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spaceMD),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => LinearGradient(
            colors: [Colors.white, Color.lerp(Colors.white, item.accentColor, 0.45)!],
          ).createShader(bounds),
          child: Text(
            en?[1] ?? item.title,
            style: AppTheme.screenTitle.copyWith(
              fontSize: 34,
              height: 1.1,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spaceSM),
        Container(
          width: 56,
          height: 3,
          decoration: BoxDecoration(
            color: item.accentColor,
            borderRadius: BorderRadius.circular(2),
            boxShadow: [
              BoxShadow(
                color: item.accentColor.withValues(alpha: 0.7),
                blurRadius: 8,
              ),
            ],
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
                    color: item.accentColor.withValues(alpha: 0.18),
                    border: Border.all(
                      color: item.accentColor.withValues(alpha: 0.7),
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
              letterSpacing: 0.6,
            ),
          ),
          ForgePrimaryButton(
            label: isLast
                ? (deviceIsEn ? 'START ADVENTURE' : 'MACERAYA BAŞLA')
                : (deviceIsEn ? 'NEXT' : 'İLERİ'),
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

// ============================================================================
// İLLÜSTRASYON: hâle + yörünge halkaları + altıgen madalyon + dönen ikonlar
// ============================================================================

class _HeroScene extends StatelessWidget {
  final _OnboardingItem item;
  final Animation<double> orbit; // 0..1 sürekli
  final Animation<double> pulse; // 0..1 ileri-geri

  const _HeroScene({
    required this.item,
    required this.orbit,
    required this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final size = c.biggest.shortestSide;
        return AnimatedBuilder(
          animation: Listenable.merge([orbit, pulse]),
          builder: (context, _) {
            final t = orbit.value;
            final bob = sin(t * 2 * pi * 12) * 4; // süzülme
            final medal = size * 0.40;
            final orbitR = size * 0.40;

            return Stack(
              alignment: Alignment.center,
              children: [
                // Hâle
                Container(
                  width: size * (0.92 + 0.05 * pulse.value),
                  height: size * (0.92 + 0.05 * pulse.value),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        item.accentColor.withValues(alpha: 0.30),
                        item.accentColor.withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
                // Yörünge halkaları
                CustomPaint(
                  size: Size.square(size),
                  painter: _OrbitRingsPainter(
                    color: item.accentColor,
                    rotation: t,
                  ),
                ),
                // Yörüngedeki ikonlar
                for (int i = 0; i < item.orbitIcons.length; i++)
                  _orbitIcon(
                    icon: item.orbitIcons[i],
                    angle: t * 2 * pi * (i.isEven ? 1 : -1) +
                        i * (2 * pi / item.orbitIcons.length),
                    radius: orbitR,
                    size: size * 0.13,
                  ),
                // Merkez madalyon
                Transform.translate(
                  offset: Offset(0, bob),
                  child: SizedBox(
                    width: medal,
                    height: medal,
                    child: CustomPaint(
                      painter: _HexMedalPainter(color: item.accentColor),
                      child: Center(
                        child: Icon(
                          item.icon,
                          size: medal * 0.50,
                          color: item.accentColor,
                          shadows: [
                            Shadow(
                              color: item.accentColor.withValues(alpha: 0.9),
                              blurRadius: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _orbitIcon({
    required IconData icon,
    required double angle,
    required double radius,
    required double size,
  }) {
    return Transform.translate(
      offset: Offset(cos(angle) * radius, sin(angle) * radius),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF14161A),
          border: Border.all(color: item.accentColor.withValues(alpha: 0.75)),
          boxShadow: [
            BoxShadow(
              color: item.accentColor.withValues(alpha: 0.45),
              blurRadius: 12,
            ),
          ],
        ),
        child: Icon(icon, size: size * 0.55, color: AppColors.primaryText),
      ),
    );
  }
}

class _OrbitRingsPainter extends CustomPainter {
  final Color color;
  final double rotation;

  const _OrbitRingsPainter({required this.color, required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;

    final ring = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, r * 0.80, ring);
    canvas.drawCircle(center, r * 0.58, ring);

    // Dışta dönen parlak ark
    final rect = Rect.fromCircle(center: center, radius: r * 0.80);
    final arc = Paint()
      ..shader = SweepGradient(
        colors: [
          Colors.transparent,
          color.withValues(alpha: 0.9),
          Colors.transparent,
        ],
        stops: const [0.0, 0.16, 0.34],
        transform: GradientRotation(rotation * 2 * pi * 3),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, r * 0.80, arc);

    // İçte karşı yönde soluk ark
    final rect2 = Rect.fromCircle(center: center, radius: r * 0.58);
    final arc2 = Paint()
      ..shader = SweepGradient(
        colors: [
          Colors.transparent,
          Colors.white.withValues(alpha: 0.45),
          Colors.transparent,
        ],
        stops: const [0.0, 0.10, 0.22],
        transform: GradientRotation(-rotation * 2 * pi * 4),
      ).createShader(rect2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, r * 0.58, arc2);
  }

  @override
  bool shouldRepaint(covariant _OrbitRingsPainter old) =>
      old.rotation != rotation || old.color != color;
}

class _HexMedalPainter extends CustomPainter {
  final Color color;

  const _HexMedalPainter({required this.color});

  Path _hex(Offset c, double r) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final a = pi / 3 * i - pi / 2;
      final p = Offset(c.dx + r * cos(a), c.dy + r * sin(a));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final outer = _hex(c, r);
    final inner = _hex(c, r * 0.84);

    // Dış parıltı
    canvas.drawPath(
      outer,
      Paint()
        ..color = color.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );

    // Çelik çerçeve
    canvas.drawPath(
      outer,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.steelLight, AppColors.steelGray, Color(0xFF3A404A)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    // İç yüzey
    canvas.drawPath(
      inner,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(const Color(0xFF23262D), color, 0.20)!,
            const Color(0xFF111317),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    // İnce renkli iç kenar
    canvas.drawPath(
      inner,
      Paint()
        ..color = color.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(covariant _HexMedalPainter old) => old.color != color;
}

class _OnboardingItem {
  final IconData icon;
  final List<IconData> orbitIcons;
  final String badgeText;
  final String title;
  final String description;
  final List<String> bullets;
  final Color accentColor;

  const _OnboardingItem({
    required this.icon,
    required this.orbitIcons,
    required this.badgeText,
    required this.title,
    required this.description,
    required this.bullets,
    required this.accentColor,
  });
}
