import '../audio/audio_service.dart';
import 'game_layout_metrics.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../features/splash/presentation/widgets/cave_backdrop_painter.dart';
import '../../features/splash/presentation/widgets/lava_particles_painter.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Alt ekranların ortak iskeleti: mağara fonu, kor parçacıkları, cam başlık
/// çubuğu (geri düğmesi + ikon + başlık) ve isteğe bağlı alt çubuk.
/// `accent` geriye dönük uyumluluk için duruyor; görünümü etkilemez.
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
  final bool compact;
  final Widget? headerArt;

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
    this.compact = false,
    this.headerArt,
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
    for (int i = 0; i < 12; i++) {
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
    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0D),
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: AppColors.background),
                Opacity(
                  opacity: 0.5,
                  child: const CustomPaint(
                    size: Size.infinite,
                    painter: CaveBackdropPainter(glow: 0.4),
                  ),
                ),
                if (!MediaQuery.disableAnimationsOf(context))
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
    final m = GameLayoutMetrics(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? 8 : 12,
        vertical: widget.compact ? m.headerPadding : 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.hudPanel.withValues(alpha: 0.92),
        border: const Border(
          bottom: BorderSide(color: AppColors.outline, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (widget.showBack) ...[
            Material(
              color: AppColors.panelBox,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () {
                  AudioService().playClick();
                  Navigator.maybePop(context);
                },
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
          widget.headerArt ??
              Container(
                width: widget.compact ? 34 : 42,
                height: widget.compact ? 34 : 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.radiusChip + 2),
                  color: AppColors.panelBox,
                ),
                child: Icon(widget.icon, color: AppColors.steelLight, size: 22),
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
                    fontSize: widget.compact ? m.heading : 21,
                    height: 1.1,
                  ),
                ),
                if (widget.subtitle != null &&
                    (!widget.compact || m.scale <= 1.3))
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

/// Düz taş panel. Kenarlık yalnızca `accent` kor turuncusu (seçili/öne çıkan) ise renklenir.
/// `glow` geriye dönük uyumluluk için duruyor; parlama çizilmez.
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
        color: AppColors.shopPanel,
        border: Border.all(
          color: glow || accent == AppColors.lavaOrange
              ? accent
              : AppColors.outline,
        ),
      ),
      child: child,
    );
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius),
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
              color: AppColors.lavaOrange,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: AppTheme.label.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w700,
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
        color: AppColors.panelBox,
        borderRadius: BorderRadius.circular(AppTheme.radiusChip),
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
              fontWeight: FontWeight.w700,
              fontSize: 11,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// Büyük, düz renkli ana eylem butonu (alt çubuklar için).
class GlowButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final VoidCallback? onPressed;
  final double minHeight;

  /// Liste satırlarındaki tekrar eden eylemler için: dolu yerine çerçeveli.
  /// Ekranda tek dolu (ana) buton kuralını korur.
  final bool outlined;

  const GlowButton({
    super.key,
    required this.label,
    this.icon,
    this.color = AppColors.lavaOrange,
    this.onPressed,
    this.minHeight = 52,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    final bool filled = enabled && !outlined;
    final Color content = filled
        ? AppColors.onLava
        : (enabled ? color : AppColors.disabledText);
    final radius = BorderRadius.circular(AppTheme.radiusDialog);
    final Color edge = Color.lerp(color, Colors.black, 0.3)!;
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              color: filled ? color : AppColors.panelBox,
              border: Border.all(
                color: enabled ? (outlined ? color : edge) : AppColors.outline,
                width: 1,
              ),
            ),
            child: Container(
              constraints: BoxConstraints(minHeight: minHeight),
              padding: EdgeInsets.symmetric(
                horizontal: minHeight <= 42 ? 6 : 16,
                vertical: minHeight <= 42 ? 3 : 8,
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: minHeight <= 42 ? 16 : 24,
                      color: content,
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.screenTitle.copyWith(
                        fontSize: minHeight <= 42 ? 14 : 18,
                        letterSpacing: 1.0,
                        color: content,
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
