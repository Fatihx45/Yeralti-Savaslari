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
    (Icons.terrain_rounded, 'Bölümler yükleniyor...'),
    (Icons.hardware_rounded, 'Kazma ve silahlar hazırlanıyor...'),
    (Icons.groups_rounded, 'Görevler yükleniyor...'),
    (Icons.shield_rounded, 'Kayıtlı ilerleme okunuyor...'),
  ];

  final List<(IconData, String)> _loadingTipsEn = const [
    (Icons.terrain_rounded, 'Loading stages...'),
    (Icons.hardware_rounded, 'Preparing pickaxes and weapons...'),
    (Icons.groups_rounded, 'Loading quests...'),
    (Icons.shield_rounded, 'Reading saved progress...'),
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

    // Giriş animasyonu: logo → başlık → yükleme çubuğu sırayla belirir
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.82, end: 1.0).animate(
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

  /// Madenci kaskı amblemi: arkasında nefes alan lav ışıması ve dönen halka.
  Widget _buildLogo() {
    final double size =
        (MediaQuery.sizeOf(context).height * 0.24).clamp(84.0, 164.0);
    final double ringSize = size * 1.28;
    return FadeTransition(
      opacity: _logoFade,
      child: ScaleTransition(
        scale: _logoScale,
        child: SizedBox(
          width: ringSize,
          height: ringSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) => Container(
                  width: size * 0.9,
                  height: size * 0.9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.lavaOrange
                            .withValues(alpha: 0.18 + 0.2 * _pulseController.value),
                        blurRadius: 36 + 22 * _pulseController.value,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _particleController,
                builder: (context, _) => CustomPaint(
                  size: Size.square(ringSize),
                  painter: GlowRingPainter(
                    rotation: (_particleController.value * 3) % 1.0,
                  ),
                ),
              ),
              Image.asset(
                'assets/image/logo_emblem.png',
                width: size,
                height: size,
                filterQuality: FilterQuality.high,
                semanticLabel: 'Yeraltı Savaşları',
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
            Text(
              isEn ? 'UNDERGROUND WARS' : 'YERALTI SAVAŞLARI',
              textAlign: TextAlign.center,
              style: AppTheme.resultTitle.copyWith(
                fontSize: 38,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            Text(
              isEn ? '500 stages, Battle Royale' : '500 bölüm, Battle Royale',
              textAlign: TextAlign.center,
              style: AppTheme.label.copyWith(color: AppColors.secondaryText),
            ),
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
                          color: AppColors.lavaOrange,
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
