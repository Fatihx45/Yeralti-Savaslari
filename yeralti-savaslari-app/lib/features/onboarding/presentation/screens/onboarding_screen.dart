import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/forge_components.dart';
import 'username_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<_OnboardingItem> _items = const [
    _OnboardingItem(
      stepLabel: '01 / 04',
      icon: Icons.terrain_rounded,
      badgeText: 'DERİN KAZI & KEŞİF',
      title: 'Yeraltına İn & Keşfet',
      description:
          '500 bölümlük volkanik derinlik haritasında kazı yap. Gizli madenleri, elmasları ve antik hazineleri gün yüzüne çıkar.',
      accentColor: AppColors.lavaOrange,
    ),
    _OnboardingItem(
      stepLabel: '02 / 04',
      icon: Icons.shield_rounded,
      badgeText: 'AKSİYON & SAVUNMA',
      title: 'Savaş & Hayatta Kal',
      description:
          'Derinliklerdeki boss canavarlara karşı silahlarını kuşan. Canını yöneterek en derine ilk sen ulaş.',
      accentColor: AppColors.badgeRed,
    ),
    _OnboardingItem(
      stepLabel: '03 / 04',
      icon: Icons.groups_rounded,
      badgeText: 'MADENCİ EKİBİ',
      title: 'Ekip Kur, Birlikte Kaz',
      description:
          'Yapay zekâ madenci ekibinle güçlerini birleştir. Birlikte kazarak maden bonuslarını katla.',
      accentColor: AppColors.neonGreen,
    ),
    _OnboardingItem(
      stepLabel: '04 / 04',
      icon: Icons.hardware_rounded,
      badgeText: 'ÖDÜLLER & ATÖLYE',
      title: 'Görevler & Güçlendirmeler',
      description:
          'Günlük ve haftalık görevleri tamamla, altın ve elmas kazan. Atölyede kazmalarını ve silahlarını yükselt.',
      accentColor: AppColors.goldText,
    ),
  ];

  void _onNext() {
    if (_currentIndex < _items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _navigateToUsername();
    }
  }

  void _onBack() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isLast = _currentIndex == _items.length - 1;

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
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceLG,
                vertical: AppTheme.spaceSM,
              ),
              child: Column(
                children: [
                  // Üst satır: Sağda Atla
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _navigateToUsername,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 40),
                          foregroundColor: AppColors.secondaryText,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Atla',
                              style: AppTheme.body.copyWith(
                                color: AppColors.secondaryText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: AppColors.secondaryText,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Orta: Sayfa Kartı
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 680,
                          maxHeight: 260,
                        ),
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _items.length,
                          onPageChanged: (index) =>
                              setState(() => _currentIndex = index),
                          itemBuilder: (context, index) =>
                              _buildSlideCard(_items[index]),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppTheme.spaceSM),

                  // Alt kontrol satırı
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 100,
                        child: _currentIndex > 0
                            ? Align(
                                alignment: Alignment.centerLeft,
                                child: ForgeSecondaryButton(
                                  label: 'Geri',
                                  icon: Icons.arrow_back_rounded,
                                  minHeight: 42,
                                  onPressed: _onBack,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),

                      // Sayfa kapsülleri
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(_items.length, (idx) {
                          final bool active = idx == _currentIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.lavaOrange
                                  : AppColors.outline,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),

                      // Tek dolu turuncu ana eylem
                      ForgePrimaryButton(
                        label: isLast ? 'DEVAM ET' : 'İLERİ',
                        icon: Icons.arrow_forward_rounded,
                        expand: false,
                        minHeight: 44,
                        onPressed: _onNext,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlideCard(_OnboardingItem item) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusDialog),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.shopPanel,
          borderRadius: BorderRadius.circular(AppTheme.radiusDialog),
          border: Border.all(color: AppColors.outline, width: 1),
        ),
        child: Column(
          children: [
            // Üstte 3 px anlam rengi şeridi
            Container(height: 3, color: item.accentColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spaceLG),
                child: Row(
                  children: [
                    // Sol: Dövme çelik ikon kutusu + adım numarası
                    Container(
                      width: 124,
                      height: 124,
                      decoration: BoxDecoration(
                        color: AppColors.panelBox,
                        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                        border: Border.all(
                          color: AppColors.outlineStrong,
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item.icon, size: 48, color: item.accentColor),
                          const SizedBox(height: AppTheme.spaceSM),
                          Text(
                            item.stepLabel,
                            style: AppTheme.label.copyWith(
                              color: AppColors.secondaryText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceLG),

                    // Sağ: Etiket + Başlık + Açıklama
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spaceSM,
                              vertical: AppTheme.spaceXS,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.panelBox,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusChip),
                              border: Border.all(color: AppColors.outline),
                            ),
                            child: Text(
                              item.badgeText,
                              style: AppTheme.label.copyWith(
                                color: item.accentColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceSM),
                          Text(
                            item.title,
                            style: AppTheme.screenTitle,
                          ),
                          const SizedBox(height: AppTheme.spaceSM),
                          Text(
                            item.description,
                            style: AppTheme.body.copyWith(
                              color: AppColors.secondaryText,
                              height: 1.45,
                            ),
                          ),
                        ],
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
}

class _OnboardingItem {
  final String stepLabel;
  final IconData icon;
  final String badgeText;
  final String title;
  final String description;
  final Color accentColor;

  const _OnboardingItem({
    required this.stepLabel,
    required this.icon,
    required this.badgeText,
    required this.title,
    required this.description,
    required this.accentColor,
  });
}
