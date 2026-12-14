import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/forge_components.dart';
import '../../../../core/persistence/save_service.dart';
import '../../../mining/application/game_notifier.dart';
import '../../../multiplayer/presentation/screens/main_menu_screen.dart';

class UsernameScreen extends ConsumerStatefulWidget {
  const UsernameScreen({super.key});

  @override
  ConsumerState<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends ConsumerState<UsernameScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _errorMessage;

  final List<String> _randomNames = const [
    'TitanyumUsta',
    'AteşKazması',
    'KayaKıran',
    'DerinAvcı',
    'VolkanMuhafız',
    'LavYutan',
    'GökGürültüsü',
    'ObsidyenKral',
    'MadenGözcüsü',
    'KızılYumruk',
  ];

  @override
  void initState() {
    super.initState();
    _pickRandomName();
  }

  void _pickRandomName() {
    final rnd = Random();
    _controller.text = _randomNames[rnd.nextInt(_randomNames.length)];
    _errorMessage = null;
    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _controller.text.trim();

    if (name.isEmpty) {
      setState(() => _errorMessage = 'Lütfen bir madenci adı girin.');
      return;
    }
    if (name.length < 3) {
      setState(() => _errorMessage = 'İsim en az 3 karakter olmalıdır.');
      return;
    }
    if (name.length > 16) {
      setState(() => _errorMessage = 'İsim en fazla 16 karakter olabilir.');
      return;
    }

    ref.read(gameNotifierProvider.notifier).setPlayerName(name);
    final updatedPlayer =
        ref.read(gameNotifierProvider).player.copyWith(playerName: name);
    await SaveService.savePlayer(updatedPlayer);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => const MainMenuScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Nötr kömür zemin + alt kor ışıması
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, 0.9),
                radius: 1.2,
                colors: [
                  AppColors.lavaDeep.withValues(alpha: 0.14),
                  AppColors.background,
                ],
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceLG,
                  vertical: AppTheme.spaceMD,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusDialog),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.shopPanel,
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusDialog),
                        border: Border.all(color: AppColors.outline, width: 1),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Üstte 3 px kor turuncu şerit
                          Container(height: 3, color: AppColors.lavaOrange),
                          Padding(
                            padding: const EdgeInsets.all(AppTheme.spaceLG),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Dövme çelik madenci rozeti
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: AppColors.panelBox,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.outlineStrong,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.badge_rounded,
                                    color: AppColors.lavaGlow,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(height: AppTheme.spaceSM),

                                Text(
                                  'MADENCİ KİMLİĞİNİ OLUŞTUR',
                                  textAlign: TextAlign.center,
                                  style: AppTheme.screenTitle,
                                ),
                                const SizedBox(height: AppTheme.spaceXS),
                                Text(
                                  'Yeraltı Savaşları dünyasında diğer madenciler seni bu isimle tanıyacak.',
                                  textAlign: TextAlign.center,
                                  style: AppTheme.body.copyWith(
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: AppTheme.spaceMD),

                                // İsim girişi + nötr çelik zar butonu
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _controller,
                                        maxLength: 16,
                                        style: AppTheme.body.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'Madenci adını yaz...',
                                          hintStyle: AppTheme.body.copyWith(
                                            color: AppColors.disabledText,
                                          ),
                                          errorText: _errorMessage,
                                          errorStyle: AppTheme.label.copyWith(
                                            color: AppColors.badgeRed,
                                          ),
                                          counterStyle: AppTheme.label,
                                          prefixIcon: const Icon(
                                            Icons.person_rounded,
                                            color: AppColors.goldText,
                                            size: 18,
                                          ),
                                          filled: true,
                                          fillColor: AppColors.panelBox,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: AppTheme.spaceMD,
                                            vertical: AppTheme.spaceMD,
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              AppTheme.radiusCard,
                                            ),
                                            borderSide: const BorderSide(
                                              color: AppColors.outline,
                                              width: 1,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              AppTheme.radiusCard,
                                            ),
                                            borderSide: const BorderSide(
                                              color: AppColors.lavaOrange,
                                              width: 1.5,
                                            ),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              AppTheme.radiusCard,
                                            ),
                                            borderSide: const BorderSide(
                                              color: AppColors.badgeRed,
                                              width: 1.2,
                                            ),
                                          ),
                                          focusedErrorBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              AppTheme.radiusCard,
                                            ),
                                            borderSide: const BorderSide(
                                              color: AppColors.badgeRed,
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                        onChanged: (_) {
                                          if (_errorMessage != null) {
                                            setState(() => _errorMessage = null);
                                          }
                                        },
                                        onSubmitted: (_) => _submit(),
                                      ),
                                    ),
                                    const SizedBox(width: AppTheme.spaceSM),
                                    Tooltip(
                                      message: 'Rastgele İsim',
                                      child: Material(
                                        color: AppColors.panelBox,
                                        borderRadius: BorderRadius.circular(
                                          AppTheme.radiusCard,
                                        ),
                                        child: InkWell(
                                          onTap: _pickRandomName,
                                          borderRadius: BorderRadius.circular(
                                            AppTheme.radiusCard,
                                          ),
                                          child: Container(
                                            width: 48,
                                            height: 48,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(
                                                AppTheme.radiusCard,
                                              ),
                                              border: Border.all(
                                                color: AppColors.outlineStrong,
                                                width: 1,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.casino_rounded,
                                              color: AppColors.primaryText,
                                              size: 22,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppTheme.spaceSM),

                                // Tek büyük dolu turuncu ana buton
                                ForgePrimaryButton(
                                  label: 'OYUNA BAŞLA',
                                  icon: Icons.play_arrow_rounded,
                                  minHeight: 50,
                                  onPressed: _submit,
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
            ),
          ),
        ],
      ),
    );
  }
}
