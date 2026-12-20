import '../../../../core/audio/audio_service.dart';
import 'main_menu_metrics.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// Ana menü eylem kartı: düz taş yüzey, nötr çelik ikon.
/// Renk yalnızca etkileşimde (basılı kenarlık) ve rozette kullanılır;
/// kartlar tek başına rengârenk değildir. `compact` dar yan butonlar içindir.
class MainMenuActionButton extends StatefulWidget {
  final MainMenuMetrics metrics;
  final String title;
  final String? subtitle;
  final IconData icon;
  final bool isLocked;
  final bool compact;
  final String? badge;
  final VoidCallback onTap;

  const MainMenuActionButton({
    super.key,
    this.metrics = const MainMenuMetrics(400),
    required this.title,
    this.subtitle,
    required this.icon,
    this.isLocked = false,
    this.compact = false,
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
    final bool locked = widget.isLocked;
    final Color titleColor = locked
        ? AppColors.disabledText
        : AppColors.primaryText;
    final Color iconColor = locked
        ? AppColors.disabledText
        : AppColors.steelLight;
    final radius = BorderRadius.circular(AppTheme.radiusCard);
    final m = widget.metrics;
    final boxSize = widget.compact ? 28.0 : m.icon;

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: () {
            AudioService().playClick();
            widget.onTap();
          },
          onHighlightChanged: (v) => setState(() => _pressed = v),
          borderRadius: radius,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xe9353743),
                  Color(0xe521222e),
                  Color(0xe5161721),
                ],
                stops: [0, .24, 1],
              ),
              boxShadow: const [
                BoxShadow(color: Colors.black38, offset: Offset(0, 2)),
              ],
              border: Border.all(
                color: _pressed ? AppColors.lavaOrange : AppColors.outline,
                width: 1,
              ),
            ),
            child: Container(
              constraints: BoxConstraints(
                minHeight: (widget.compact ? 48 : m.card) - 2,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: widget.compact ? 6 : 8,
                vertical: 3,
              ),
              child: Row(
                children: [
                  Container(
                    width: boxSize,
                    height: boxSize,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                      color: AppColors.panelBox,
                    ),
                    child: Icon(
                      locked ? Icons.lock_outline_rounded : widget.icon,
                      color: iconColor,
                      size: widget.compact ? 17 : 18,
                    ),
                  ),
                  SizedBox(width: widget.compact ? 5 : 7),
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
                            fontSize: widget.compact ? 14 : m.title,
                            height: 1.18,
                          ),
                        ),
                        if (!widget.compact &&
                            widget.subtitle != null &&
                            widget.subtitle!.isNotEmpty)
                          Text(
                            widget.subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.label.copyWith(
                              fontSize: m.compact ? 10 : 11,
                              height: 1.2,
                              color: locked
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
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lavaOrange,
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusChip,
                        ),
                      ),
                      child: Text(
                        widget.badge!,
                        style: AppTheme.label.copyWith(
                          color: AppColors.onLava,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                  if (!locked &&
                      !widget.compact &&
                      MediaQuery.sizeOf(context).width >= 700) ...[
                    const SizedBox(width: AppTheme.spaceXS),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.steelGray,
                      size: 20,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
