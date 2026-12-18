import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Ana eylem butonu: #FF6A1F -> #C73E0A dikey degrade, üstte 1 px açık çizgi,
/// altta 3 px koyu kalınlık, basılınca 2 px aşağı iner.
class ForgePrimaryButton extends StatefulWidget {
  final String label;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double minHeight;
  final bool expand;

  const ForgePrimaryButton({
    super.key,
    required this.label,
    this.subtitle,
    this.icon,
    this.onPressed,
    this.minHeight = 48,
    this.expand = true,
  });

  @override
  State<ForgePrimaryButton> createState() => _ForgePrimaryButtonState();
}

class _ForgePrimaryButtonState extends State<ForgePrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onPressed != null;
    final double bottomDepth = _pressed ? 1.0 : 3.0;
    final double topOffset = _pressed ? 2.0 : 0.0;

    final child = GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed?.call();
            }
          : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        margin: EdgeInsets.only(top: topOffset, bottom: 3.0 - bottomDepth),
        constraints: BoxConstraints(minHeight: widget.minHeight, minWidth: 48),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          gradient: enabled
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.lavaOrange, AppColors.lavaDeep],
                )
              : null,
          color: enabled ? null : AppColors.panelBox,
          border: Border.all(
            color: enabled ? AppColors.lavaDeep : AppColors.outline,
            width: 1,
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: const Color(0xFF7A2104),
                    blurRadius: 0,
                    offset: Offset(0, bottomDepth),
                  ),
                  BoxShadow(
                    color: AppColors.lavaOrange.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceLG,
          vertical: AppTheme.spaceSM,
        ),
        child: Row(
          mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(
                widget.icon,
                color: enabled ? AppColors.onLava : AppColors.disabledText,
                size: 20,
              ),
              const SizedBox(width: AppTheme.spaceSM),
            ],
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.cardTitle.copyWith(
                      color: enabled ? AppColors.onLava : AppColors.disabledText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (widget.subtitle != null)
                    Text(
                      widget.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.label.copyWith(
                        color: enabled
                            ? AppColors.onLava.withValues(alpha: 0.85)
                            : AppColors.disabledText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return widget.expand ? SizedBox(width: double.infinity, child: child) : child;
  }
}

/// İkincil buton: panelBox dolgu, outlineStrong kenarlık, açık yazı.
class ForgeSecondaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final VoidCallback? onPressed;
  final double minHeight;
  final bool expand;

  const ForgeSecondaryButton({
    super.key,
    required this.label,
    this.icon,
    this.iconColor,
    this.onPressed,
    this.minHeight = 48,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    final button = Material(
      color: AppColors.panelBox,
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight, minWidth: 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spaceMD,
            vertical: AppTheme.spaceSM,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            border: Border.all(
              color: enabled ? AppColors.outlineStrong : AppColors.outline,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 18,
                  color: enabled
                      ? (iconColor ?? AppColors.primaryText)
                      : AppColors.disabledText,
                ),
                const SizedBox(width: AppTheme.spaceSM),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body.copyWith(
                    color: enabled ? AppColors.primaryText : AppColors.disabledText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Tehlike butonu: saydam dolgu, badgeRed kenarlık ve yazı.
class ForgeDangerButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double minHeight;

  const ForgeDangerButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.minHeight = 48,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight, minWidth: 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spaceMD,
            vertical: AppTheme.spaceSM,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            border: Border.all(color: AppColors.badgeRed, width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: AppColors.badgeRed),
                const SizedBox(width: AppTheme.spaceSM),
              ],
              Text(
                label,
                style: AppTheme.body.copyWith(
                  color: AppColors.badgeRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Standart kart: shopPanel, 1 px outline, köşe 10, parıltı yok.
/// Seçiliyse: 2 px lavaOrange ve hafif lav parıltısı.
class ForgeCard extends StatelessWidget {
  final Widget child;
  final bool selected;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const ForgeCard({
    super.key,
    required this.child,
    this.selected = false,
    this.onTap,
    this.padding = const EdgeInsets.all(AppTheme.spaceMD),
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF252830), Color(0xFF181A1F)],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(
          color: selected ? AppColors.lavaOrange : AppColors.outline,
          width: selected ? 2.0 : 1.0,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: AppColors.lavaOrange.withValues(alpha: 0.22),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        child: content,
      ),
    );
  }
}

/// Para / Elmas çipi: panelBox, ikon renkli, sayı primaryText.
class CurrencyChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;

  const CurrencyChip({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceSM,
        vertical: AppTheme.spaceXS,
      ),
      decoration: BoxDecoration(
        color: AppColors.panelBox,
        borderRadius: BorderRadius.circular(AppTheme.radiusChip),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: AppTheme.spaceXS),
          Text(
            value,
            style: AppTheme.body.copyWith(
              color: AppColors.primaryText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Ortak diyalog şablonu: shopPanel, köşe 16, üstte 3 px anlam rengi şeridi.
class ForgeDialog extends StatelessWidget {
  final Color accentColor;
  final String title;
  final IconData? icon;
  final Widget content;
  final List<Widget> actions;
  final double maxWidth;

  const ForgeDialog({
    super.key,
    required this.accentColor,
    required this.title,
    this.icon,
    required this.content,
    this.actions = const [],
    this.maxWidth = 420,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusDialog + 4),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1F2228), Color(0xFF121418)],
            ),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.55),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.22),
                blurRadius: 28,
                spreadRadius: -2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusDialog + 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Başlık şeridi
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.spaceLG,
                    AppTheme.spaceMD,
                    AppTheme.spaceLG,
                    AppTheme.spaceMD,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        accentColor.withValues(alpha: 0.22),
                        Colors.transparent,
                      ],
                    ),
                    border: Border(
                      bottom: BorderSide(
                        color: accentColor.withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (icon != null) ...[
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: accentColor.withValues(alpha: 0.16),
                            border: Border.all(color: accentColor),
                          ),
                          child: Icon(icon, color: accentColor, size: 22),
                        ),
                        const SizedBox(width: AppTheme.spaceMD),
                      ],
                      Expanded(
                        child: Text(
                          title,
                          style: AppTheme.screenTitle.copyWith(
                            color: AppColors.primaryText,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.spaceLG,
                      AppTheme.spaceMD,
                      AppTheme.spaceLG,
                      0,
                    ),
                    child: content,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppTheme.spaceLG),
                  child: actions.isEmpty
                      ? const SizedBox.shrink()
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: actions
                              .map((w) => Padding(
                                    padding: const EdgeInsets.only(
                                        left: AppTheme.spaceSM),
                                    child: w,
                                  ))
                              .toList(),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
