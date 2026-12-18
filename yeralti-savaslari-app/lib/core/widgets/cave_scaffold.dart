import 'dart:math';
import 'package:flutter/material.dart';
import '../../features/splash/presentation/widgets/cave_backdrop_painter.dart';
import '../../features/splash/presentation/widgets/lava_particles_painter.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Alt ekranların ortak iskeleti: mağara fonu, kor parçacıkları, cam başlık
/// çubuğu (geri düğmesi + renkli ikon + başlık) ve isteğe bağlı alt çubuk.
class CaveScaffold extends StatefulWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accent;
  final List<Widget> actions;
  final Widget body;
  final Widget? bottom;
  final bool showBack;
  final bool showHeader;

  const CaveScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.accent = AppColors.lavaOrange,
    this.actions = const [],
    required this.body,
    this.bottom,
    this.showBack = true,
    this.showHeader = true,
  });

  @override
  State<CaveScaffold> createState() => _CaveScaffoldState();
}

class _CaveScaffoldState extends State<CaveScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _particles;
  final List<LavaParticle> _list = [];

  @override
  void initState() {
    super.initState();
    _particles = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
    final rnd = Random(3);
    for (int i = 0; i < 22; i++) {
      _list.add(LavaParticle.random(rnd, const Size(800, 600)));
    }
  }

  @override
  void dispose() {
    _particles.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent;
    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0D),
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF0A0B0D),
                        const Color(0xFF13100F),
                        Color.lerp(const Color(0xFF13100F), accent, 0.16)!,
                      ],
                      stops: const [0.0, 0.6, 1.0],
                    ),
                  ),
                ),
                Opacity(
                  opacity: 0.5,
                  child: const CustomPaint(
                    size: Size.infinite,
                    painter: CaveBackdropPainter(glow: 0.4),
                  ),
                ),
                AnimatedBuilder(
                  animation: _particles,
                  builder: (context, _) => CustomPaint(
                    size: Size.infinite,
                    painter: LavaParticlesPainter(
                      animationValue: _particles.value,
                      particles: _list,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                if (widget.showHeader) _header(context),
                Expanded(child: widget.body),
                if (widget.bottom != null) widget.bottom!,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final accent = widget.accent;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceMD,
        vertical: AppTheme.spaceSM,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        border: Border(
          bottom: BorderSide(color: accent.withValues(alpha: 0.35), width: 1),
        ),
      ),
      child: Row(
        children: [
          if (widget.showBack) ...[
            Material(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => Navigator.maybePop(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.outlineStrong),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 17,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spaceMD),
          ],
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withValues(alpha: 0.30),
                  accent.withValues(alpha: 0.10),
                ],
              ),
              border: Border.all(color: accent.withValues(alpha: 0.6)),
              boxShadow: [
                BoxShadow(color: accent.withValues(alpha: 0.30), blurRadius: 12),
              ],
            ),
            child: Icon(widget.icon, color: accent, size: 22),
          ),
          const SizedBox(width: AppTheme.spaceMD),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.screenTitle.copyWith(
                    fontSize: 21,
                    letterSpacing: 1.2,
                    height: 1.1,
                  ),
                ),
                if (widget.subtitle != null)
                  Text(
                    widget.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.label.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
              ],
            ),
          ),
          ...widget.actions,
        ],
      ),
    );
  }
}

/// Cam görünümlü, vurgu renginde ince kenarlıklı panel.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final Color accent;
  final EdgeInsetsGeometry padding;
  final bool glow;
  final VoidCallback? onTap;

  const GlassPanel({
    super.key,
    required this.child,
    this.accent = AppColors.outlineStrong,
    this.padding = const EdgeInsets.all(AppTheme.spaceMD),
    this.glow = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTheme.radiusCard + 4);
    final box = Ink(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(const Color(0xFF23262D), accent, 0.10)!
                .withValues(alpha: 0.92),
            const Color(0xFF15171B).withValues(alpha: 0.94),
          ],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.38)),
      ),
      child: child,
    );
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: glow
            ? [BoxShadow(color: accent.withValues(alpha: 0.22), blurRadius: 18)]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: onTap == null
            ? box
            : InkWell(onTap: onTap, borderRadius: radius, child: box),
      ),
    );
  }
}

/// Bölüm başlığı: renkli ince çubuk + büyük harfli etiket.
class SectionLabel extends StatelessWidget {
  final String text;
  final Color accent;
  final Widget? trailing;

  const SectionLabel(
    this.text, {
    super.key,
    this.accent = AppColors.lavaOrange,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceSM),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 14,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(2),
              boxShadow: [
                BoxShadow(color: accent.withValues(alpha: 0.7), blurRadius: 6),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: AppTheme.label.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Küçük renkli rozet.
class StatBadge extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;

  const StatBadge(this.text, {super.key, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: AppTheme.label.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 11,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// Büyük, parlayan ana eylem butonu (alt çubuklar için).
class GlowButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final VoidCallback? onPressed;
  final double minHeight;

  const GlowButton({
    super.key,
    required this.label,
    this.icon,
    this.color = AppColors.lavaOrange,
    this.onPressed,
    this.minHeight = 52,
  });

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    final radius = BorderRadius.circular(AppTheme.radiusDialog);
    final Color top = Color.lerp(color, Colors.white, 0.25)!;
    final Color bottom = Color.lerp(color, Colors.black, 0.3)!;
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.45),
                  blurRadius: 20,
                  spreadRadius: -3,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: enabled
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [top, color, bottom],
                      stops: const [0.0, 0.45, 1.0],
                    )
                  : null,
              color: enabled ? null : AppColors.panelBox,
              border: Border.all(
                color: enabled ? top : AppColors.outline,
                width: 1.2,
              ),
            ),
            child: Container(
              constraints: BoxConstraints(minHeight: minHeight),
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceLG,
                vertical: AppTheme.spaceSM,
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 24,
                      color: enabled ? AppColors.onLava : AppColors.disabledText,
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.screenTitle.copyWith(
                        fontSize: 18,
                        letterSpacing: 1.0,
                        color:
                            enabled ? AppColors.onLava : AppColors.disabledText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
