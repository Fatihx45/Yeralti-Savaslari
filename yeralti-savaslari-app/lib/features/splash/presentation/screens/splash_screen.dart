import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../mining/application/game_notifier.dart';
import '../../../multiplayer/presentation/screens/main_menu_screen.dart';
import '../../../onboarding/presentation/screens/onboarding_screen.dart';
import '../widgets/cave_backdrop_painter.dart';
import '../widgets/lava_particles_painter.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _particleController;
  late final AnimationController _pulseController;
  late final AnimationController _introController;
  late final AnimationController _shimmerController;
  late final AnimationController _ringController;

  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _barFade;

  double _loadingProgress = 0.0;
  Timer? _progressTimer;
  Timer? _tipTimer;
  int _currentTipIndex = 0;
  final List<LavaParticle> _particles = [];
  final Random _rnd = Random();

  final List<(IconData, String)> _loadingTipsTr = const [
    (Icons.terrain_rounded, '1–500 bölüm volkanik derinlik haritaları hazırlanıyor...'),
    (Icons.hardware_rounded, 'Titanyum kazmalar ve silahlar kuşanılıyor...'),
    (Icons.groups_rounded, 'Madenci ekibi ve görevler senkronize ediliyor...'),
    (Icons.shield_rounded, '500. bölüm Titan\'ın Kalbi mühürleniyor...'),
  ];

  final List<(IconData, String)> _loadingTipsEn = const [
    (Icons.terrain_rounded, 'Constructing Stage 1–500 volcanic depth maps...'),
    (Icons.hardware_rounded, 'Equipping titanium pickaxes and weapons...'),
    (Icons.groups_rounded, 'Synchronizing mining squad and quests...'),
    (Icons.shield_rounded, 'Sealing Stage 500 Heart of Titan...'),
  ];

  @override
  void initState() {
    super.initState();

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    // Giriş animasyonu: logo → başlık → yükleme çubuğu sırayla belirir
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );
    _titleFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.25, 0.7, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.25, 0.7, curve: Curves.easeOutCubic),
      ),
    );
    _barFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
    );

    for (int i = 0; i < 46; i++) {
      _particles.add(LavaParticle.random(_rnd, const Size(800, 600)));
    }

    _tipTimer = Timer.periodic(const Duration(milliseconds: 1000), (_) {
      if (mounted) {
        setState(() {
          _currentTipIndex = (_currentTipIndex + 1) % _loadingTipsTr.length;
        });
      }
    });

    _startProgress();
  }

  void _startProgress() {
    const totalSteps = 100;
    const intervalMs = 26;

    _progressTimer =
        Timer.periodic(const Duration(milliseconds: intervalMs), (timer) {
      if (!mounted) return;
      setState(() {
        _loadingProgress += 1.0 / totalSteps;
        if (_loadingProgress >= 1.0) {
          _loadingProgress = 1.0;
          _progressTimer?.cancel();
          _navigateToNextScreen();
        }
      });
    });
  }

  void _navigateToNextScreen() {
    Future.delayed(const Duration(milliseconds: 220), () async {
      if (!mounted) return;
      final prefs = await SharedPreferences.getInstance();
      final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;
      if (!mounted) return;

      final Widget targetScreen = hasSeenOnboarding
          ? const MainMenuScreen()
          : const OnboardingScreen();

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => targetScreen,
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    _particleController.dispose();
    _pulseController.dispose();
    _introController.dispose();
    _shimmerController.dispose();
    _ringController.dispose();
    _progressTimer?.cancel();
    _tipTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang =
        ref.watch(gameNotifierProvider.select((s) => s.player.languageCode));
    final isEn = lang == 'en';
    final tips = isEn ? _loadingTipsEn : _loadingTipsTr;
    final (tipIcon, tipText) = tips[_currentTipIndex % tips.length];
    final int percent = (_loadingProgress * 100).round().clamp(0, 100);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0D),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Koyu mağara zemini (üstten alta kömür → kızıl kahve)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0A0B0D),
                  Color(0xFF14100F),
                  Color(0xFF2A130A),
                ],
                stops: [0.0, 0.55, 1.0],
              ),
            ),
          ),

          // 2. Mağara siluetleri + nefes alan lav ışıması
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) => CustomPaint(
              size: Size.infinite,
              painter: CaveBackdropPainter(glow: _pulseController.value),
            ),
          ),

          // 3. Yükselen kor parçacıkları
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

          // 4. Merkez içerik
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceXL,
                  vertical: AppTheme.spaceMD,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildLogo(),
                    const SizedBox(height: AppTheme.spaceMD),
                    _buildTitle(isEn),
                    const SizedBox(height: AppTheme.spaceLG),
                    FadeTransition(
                      opacity: _barFade,
                      child: _buildLoadingBar(percent, tipIcon, tipText),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return FadeTransition(
      opacity: _logoFade,
      child: ScaleTransition(
        scale: _logoScale,
        child: SizedBox(
          height: 190,
          width: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Arkada nabız gibi atan lav hâlesi
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  final t = _pulseController.value;
                  return Container(
                    width: 190 + 14 * t,
                    height: 190 + 14 * t,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.lavaOrange.withValues(alpha: 0.30 + 0.14 * t),
                          AppColors.lavaDeep.withValues(alpha: 0.10),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                    ),
                  );
                },
              ),
              // Dönen ışıltılı halka
              AnimatedBuilder(
                animation: _ringController,
                builder: (context, _) => CustomPaint(
                  size: const Size(186, 186),
                  painter: GlowRingPainter(rotation: _ringController.value),
                ),
              ),
              // Logo (kenarları zemine eriyen)
              ScaleTransition(
                scale: Tween<double>(begin: 0.985, end: 1.03).animate(
                  CurvedAnimation(
                    parent: _pulseController,
                    curve: Curves.easeInOutSine,
                  ),
                ),
                child: SizedBox(
                  height: 150,
                  width: 170,
                  child: ShaderMask(
                    shaderCallback: (Rect bounds) => const RadialGradient(
                      center: Alignment.center,
                      radius: 0.72,
                      colors: [
                        Colors.white,
                        Colors.white,
                        Colors.transparent,
                      ],
                      stops: [0.0, 0.66, 1.0],
                    ).createShader(bounds),
                    blendMode: BlendMode.dstIn,
                    child: Image.asset(
                      'assets/image/logo.jpg',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(bool isEn) {
    return FadeTransition(
      opacity: _titleFade,
      child: SlideTransition(
        position: _titleSlide,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Metal parıltısı süpüren başlık
            AnimatedBuilder(
              animation: _shimmerController,
              builder: (context, child) {
                return ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (Rect bounds) => LinearGradient(
                    colors: const [
                      AppColors.steelLight,
                      Colors.white,
                      AppColors.lavaGlow,
                      Colors.white,
                      AppColors.steelLight,
                    ],
                    stops: const [0.0, 0.42, 0.5, 0.58, 1.0],
                    transform: _SlideGradientTransform(
                      _shimmerController.value * 2 - 1,
                    ),
                  ).createShader(bounds),
                  child: child,
                );
              },
              child: Text(
                isEn ? 'UNDERGROUND WARS' : 'YERALTI SAVAŞLARI',
                textAlign: TextAlign.center,
                style: AppTheme.resultTitle.copyWith(
                  fontSize: 34,
                  letterSpacing: 3.0,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: AppColors.lavaOrange.withValues(alpha: 0.55),
                      blurRadius: 18,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),

            // Süs ayracı: çizgi — elmas — çizgi
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dividerLine(reverse: false),
                const SizedBox(width: 8),
                const Icon(Icons.diamond_rounded,
                    size: 12, color: AppColors.lavaGlow),
                const SizedBox(width: 8),
                _dividerLine(reverse: true),
              ],
            ),
            const SizedBox(height: AppTheme.spaceSM),

            Text(
              isEn ? '500 STAGES  •  BATTLE ROYALE' : '500 BÖLÜM  •  BATTLE ROYALE',
              textAlign: TextAlign.center,
              style: AppTheme.label.copyWith(
                letterSpacing: 2.4,
                fontWeight: FontWeight.w700,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dividerLine({required bool reverse}) {
    return Container(
      width: 64,
      height: 1.5,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: reverse ? Alignment.centerLeft : Alignment.centerRight,
          end: reverse ? Alignment.centerRight : Alignment.centerLeft,
          colors: [
            AppColors.lavaGlow.withValues(alpha: 0.9),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingBar(int percent, IconData tipIcon, String tipText) {
    const double barHeight = 12;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final double fillWidth =
                  (constraints.maxWidth - 3) * _loadingProgress.clamp(0.0, 1.0);
              return SizedBox(
                height: barHeight + 10,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  clipBehavior: Clip.none,
                  children: [
                    // Çelik oluk
                    Container(
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: const Color(0xFF14161A),
                        borderRadius: BorderRadius.circular(barHeight),
                        border: Border.all(color: AppColors.outlineStrong, width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.lavaOrange
                                .withValues(alpha: 0.10 + 0.18 * _loadingProgress),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                    ),
                    // Erimiş metal dolgu
                    Positioned(
                      left: 1.5,
                      child: Container(
                        height: barHeight - 3,
                        width: fillWidth,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(barHeight),
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.lavaDeep,
                              AppColors.lavaOrange,
                              AppColors.lavaGlow,
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Ucundaki kıvılcım
                    Positioned(
                      left: fillWidth - 5,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.lavaGlow.withValues(alpha: 0.95),
                              blurRadius: 14,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '%$percent',
                style: AppTheme.label.copyWith(
                  color: AppColors.goldText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: AppTheme.spaceSM),
              Icon(tipIcon, size: 14, color: AppColors.secondaryText),
              const SizedBox(width: AppTheme.spaceXS),
              Flexible(
                child: Text(
                  tipText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.label,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Gradyanı yatayda kaydırarak parıltı süpürme efekti verir.
class _SlideGradientTransform extends GradientTransform {
  final double slidePercent;

  const _SlideGradientTransform(this.slidePercent);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0.0, 0.0);
  }
}
