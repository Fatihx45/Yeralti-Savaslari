import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// Ana menü ikincil / kilitli eylem kartı.
/// Renk yalnızca ikonda yer alır; kilitli kartta parıltı yoktur.
class MainMenuActionButton extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color iconColor;
  final bool isLocked;
  final VoidCallback onTap;

  const MainMenuActionButton({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.iconColor,
    this.isLocked = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color effectiveIconColor =
        isLocked ? AppColors.disabledText : iconColor;
    final Color effectiveTitleColor =
        isLocked ? AppColors.disabledText : AppColors.primaryText;

    return Material(
      color: AppColors.shopPanel,
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spaceMD,
            vertical: AppTheme.spaceSM,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            border: Border.all(
              color: isLocked ? AppColors.outline : AppColors.outlineStrong,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.panelBox,
                  borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                ),
                child: Icon(
                  isLocked ? Icons.lock_outline_rounded : icon,
                  color: effectiveIconColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: AppTheme.spaceSM),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.cardTitle.copyWith(
                        color: effectiveTitleColor,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.label.copyWith(
                          color: isLocked
                              ? AppColors.disabledText
                              : AppColors.secondaryText,
                        ),
                      ),
                  ],
                ),
              ),
              if (!isLocked)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.secondaryText,
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
