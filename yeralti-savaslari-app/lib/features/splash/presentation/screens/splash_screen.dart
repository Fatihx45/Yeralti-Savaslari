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
import '../widgets/lava_particles_painter.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _particleController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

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
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.98, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );

    for (int i = 0; i < 40; i++) {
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
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Nötr kömür zemin + alttan hafif kor ışıması
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, 0.85),
                radius: 1.15,
                colors: [
                  AppColors.lavaDeep.withValues(alpha: 0.18),
                  AppColors.background,
                ],
              ),
            ),
          ),

          // 2. Lav parçacıkları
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

          // 3. Merkez içerik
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
                    // Çerçevesiz, kenarları zemine eriyen nefes alan logo
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) => Transform.scale(
                        scale: _pulseAnimation.value,
                        child: child,
                      ),
                      child: SizedBox(
                        height: 156,
                        width: 180,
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
                    const SizedBox(height: AppTheme.spaceSM),

                    // Başlık (Oswald 28 pt)
                    Text(
                      isEn ? 'UNDERGROUND WARS' : 'YERALTI SAVAŞLARI',
                      textAlign: TextAlign.center,
                      style: AppTheme.resultTitle.copyWith(
                        letterSpacing: 2.0,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceLG),

                    // Dövme çelik yükleme çubuğu
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Column(
                        children: [
                          Container(
                            height: 10,
                            padding: const EdgeInsets.all(1.5),
                            decoration: BoxDecoration(
                              color: AppColors.panelBox,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusChip),
                              border: Border.all(
                                color: AppColors.outline,
                                width: 1,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: _loadingProgress.clamp(0.0, 1.0),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.lavaDeep,
                                          AppColors.lavaOrange,
                                          AppColors.lavaGlow,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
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
                              Icon(
                                tipIcon,
                                size: 14,
                                color: AppColors.secondaryText,
                              ),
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
}
