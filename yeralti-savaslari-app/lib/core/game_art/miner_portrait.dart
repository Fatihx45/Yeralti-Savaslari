import 'package:flutter/material.dart';
import 'mine_art.dart';

class MinerPortrait extends StatefulWidget {
  final String skin;
  final bool animated;
  final Color? uniform;
  const MinerPortrait(
    this.skin, {
    super.key,
    this.animated = false,
    this.uniform,
  });
  @override
  State<MinerPortrait> createState() => _PortraitState();
}

class _PortraitState extends State<MinerPortrait>
    with SingleTickerProviderStateMixin {
  late final AnimationController pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  void _sync() {
    if (widget.animated && !MediaQuery.disableAnimationsOf(context)) {
      if (!pulse.isAnimating) pulse.repeat(reverse: true);
    } else {
      pulse.stop();
      pulse.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(MinerPortrait oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animated != widget.animated) _sync();
  }

  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _PortraitPainter(widget.skin, widget.uniform, pulse),
      size: Size.infinite,
    ),
  );
}

class _PortraitPainter extends CustomPainter {
  final String skin;
  final Color? uniform;
  final Animation<double> pulse;
  _PortraitPainter(this.skin, this.uniform, this.pulse) : super(repaint: pulse);
  @override
  void paint(Canvas canvas, Size size) {
    final base = outfit(skin);
    final scale = size.shortestSide / 28;
    final center =
        size.center(Offset.zero) +
        Offset(-1.8 * scale, (1 - pulse.value * .6) * scale);
    if (pulse.value > 0) {
      final halo = Rect.fromCircle(
        center: center,
        radius: size.shortestSide * .48,
      );
      canvas.drawOval(
        halo,
        Paint()
          ..shader = RadialGradient(
            colors: [
              brass.withValues(alpha: .12 * pulse.value),
              Colors.transparent,
            ],
          ).createShader(halo),
      );
    }
    miner(canvas, center, scale, (
      shirt: uniform ?? base.shirt,
      pants: base.pants,
      helmet: base.helmet,
    ), swing: pulse.value * .12);
  }

  @override
  bool shouldRepaint(_PortraitPainter old) =>
      old.skin != skin || old.uniform != uniform || old.pulse != pulse;
}
