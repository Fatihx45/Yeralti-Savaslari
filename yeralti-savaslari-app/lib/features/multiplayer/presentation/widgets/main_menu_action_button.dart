import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// Ana menü eylem kartı: vurgu renginde parlayan ikon, üst ışık çizgisi,
/// basınca hafifçe küçülme ve isteğe bağlı rozet.
class MainMenuActionButton extends StatefulWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color iconColor;
  final bool isLocked;
  final String? badge;
  final VoidCallback onTap;

  const MainMenuActionButton({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.iconColor,
    this.isLocked = false,
    this.badge,
    required this.onTap,
  });

  @override
  State<MainMenuActionButton> createState() => _MainMenuActionButtonState();
}

class _MainMenuActionButtonState extends State<MainMenuActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final Color accent =
        widget.isLocked ? AppColors.disabledText : widget.iconColor;
    final Color titleColor =
        widget.isLocked ? AppColors.disabledText : AppColors.primaryText;
    final radius = BorderRadius.circular(AppTheme.radiusCard + 2);

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: _pressed ? 0.28 : 0.10),
              blurRadius: 18,
              spreadRadius: -2,
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            borderRadius: radius,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(const Color(0xFF23262D), accent, 0.10)!,
                    const Color(0xFF181A1F),
                  ],
                ),
                border: Border.all(
                  color: accent.withValues(alpha: 0.32),
                  width: 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: Stack(
                  children: [
                    // Üst kenarda vurgu ışığı
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              accent.withValues(alpha: 0.9),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(
                      constraints: const BoxConstraints(minHeight: 64),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spaceMD,
                        vertical: AppTheme.spaceSM + 2,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusChip + 2),
                              color: accent.withValues(alpha: 0.14),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Icon(
                              widget.isLocked
                                  ? Icons.lock_outline_rounded
                                  : widget.icon,
                              color: accent,
                              size: 22,
                              shadows: [
                                Shadow(
                                  color: accent.withValues(alpha: 0.8),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppTheme.spaceSM + 2),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.cardTitle.copyWith(
                                    color: titleColor,
                                    fontSize: 17,
                                  ),
                                ),
                                if (widget.subtitle != null &&
                                    widget.subtitle!.isNotEmpty)
                                  Text(
                                    widget.subtitle!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.label.copyWith(
                                      color: widget.isLocked
                                          ? AppColors.disabledText
                                          : AppColors.secondaryText,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (widget.badge != null) ...[
                            const SizedBox(width: AppTheme.spaceSM),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.6),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: accent,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    widget.badge!,
                                    style: AppTheme.label.copyWith(
                                      color: accent,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 10,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (!widget.isLocked) ...[
                            const SizedBox(width: AppTheme.spaceXS),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: accent.withValues(alpha: 0.8),
                              size: 20,
                            ),
                          ],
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
    );
  }
}
