import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Açılış ekranının mağara fonu: tavandan sarkan sarkıtlar, zeminden yükselen
/// dikitler ve çatlaklardan sızan, nefes alan lav ışıması.
class CaveBackdropPainter extends CustomPainter {
  /// 0..1 arası, lav ışımasının nabzı (ileri-geri animasyon).
  final double glow;

  const CaveBackdropPainter({required this.glow});

  // (x konumu, yükseklik oranı, taban genişliği oranı)
  static const List<(double, double, double)> _stalactites = [
    (0.02, 0.10, 0.07),
    (0.10, 0.17, 0.09),
    (0.19, 0.08, 0.06),
    (0.29, 0.14, 0.08),
    (0.41, 0.07, 0.05),
    (0.52, 0.12, 0.07),
    (0.63, 0.18, 0.09),
    (0.74, 0.09, 0.06),
    (0.84, 0.15, 0.08),
    (0.94, 0.11, 0.07),
  ];

  static const List<(double, double, double)> _stalagmites = [
    (0.05, 0.09, 0.08),
    (0.16, 0.14, 0.09),
    (0.27, 0.07, 0.06),
    (0.38, 0.11, 0.07),
    (0.60, 0.08, 0.06),
    (0.71, 0.15, 0.09),
    (0.83, 0.10, 0.07),
    (0.93, 0.13, 0.08),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Zemin ışıması: lavın aydınlattığı alt bölge
    final glowAlpha = 0.34 + 0.16 * glow;
    final floorGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, 1.0),
        radius: 1.05,
        colors: [
          AppColors.lavaOrange.withValues(alpha: glowAlpha),
          AppColors.lavaDeep.withValues(alpha: glowAlpha * 0.45),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), floorGlow);

    // 2. Zeminde lav çatlakları
    _drawCracks(canvas, size);

    // 3. Dikitler (lavın önünde siyah siluet) ve sarkıtlar
    final rock = Paint()..color = const Color(0xFF07080A);
    final rim = Paint()
      ..color = AppColors.lavaGlow.withValues(alpha: 0.10 + 0.10 * glow)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final (x, hf, wf) in _stalagmites) {
      final path = _spike(
        baseCenterX: x * w,
        baseY: h + 2,
        height: hf * h,
        baseWidth: wf * w,
        up: true,
        seed: x,
      );
      canvas.drawPath(path, rock);
      canvas.drawPath(path, rim);
    }
    for (final (x, hf, wf) in _stalactites) {
      final path = _spike(
        baseCenterX: x * w,
        baseY: -2,
        height: hf * h,
        baseWidth: wf * w,
        up: false,
        seed: x + 0.5,
      );
      canvas.drawPath(path, rock);
    }

    // 4. Köşe karartması (vinyet)
    final vignette = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 1.0,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: 0.62),
        ],
        stops: const [0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), vignette);
  }

  Path _spike({
    required double baseCenterX,
    required double baseY,
    required double height,
    required double baseWidth,
    required bool up,
    required double seed,
  }) {
    final dir = up ? -1.0 : 1.0;
    final tipX = baseCenterX + sin(seed * 12.9898) * baseWidth * 0.18;
    final tipY = baseY + dir * height;
    final midY = baseY + dir * height * 0.55;
    final half = baseWidth / 2;
    return Path()
      ..moveTo(baseCenterX - half, baseY)
      ..lineTo(baseCenterX - half * 0.55, midY)
      ..lineTo(tipX, tipY)
      ..lineTo(baseCenterX + half * 0.5, midY - dir * height * 0.06)
      ..lineTo(baseCenterX + half, baseY)
      ..close();
  }

  void _drawCracks(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final crackPaint = Paint()
      ..color = AppColors.lavaGlow.withValues(alpha: 0.55 + 0.35 * glow)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2);

    final cracks = <List<Offset>>[
      [Offset(w * 0.08, h), Offset(w * 0.12, h * 0.93), Offset(w * 0.10, h * 0.88), Offset(w * 0.15, h * 0.82)],
      [Offset(w * 0.30, h), Offset(w * 0.27, h * 0.94), Offset(w * 0.32, h * 0.90)],
      [Offset(w * 0.52, h), Offset(w * 0.55, h * 0.95), Offset(w * 0.51, h * 0.90), Offset(w * 0.54, h * 0.85)],
      [Offset(w * 0.76, h), Offset(w * 0.73, h * 0.93), Offset(w * 0.78, h * 0.88)],
      [Offset(w * 0.92, h), Offset(w * 0.89, h * 0.94), Offset(w * 0.93, h * 0.89), Offset(w * 0.90, h * 0.84)],
    ];
    for (final pts in cracks) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final p in pts.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, crackPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CaveBackdropPainter oldDelegate) =>
      oldDelegate.glow != glow;
}

/// Logonun arkasında dönen, kesikli ışıltılı halka.
class GlowRingPainter extends CustomPainter {
  final double rotation; // 0..1

  const GlowRingPainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = min(size.width, size.height) / 2 - 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final base = Paint()
      ..color = AppColors.lavaOrange.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius, base);

    final arc = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * pi,
        colors: [
          Colors.transparent,
          AppColors.lavaGlow.withValues(alpha: 0.85),
          Colors.transparent,
        ],
        stops: const [0.0, 0.18, 0.36],
        transform: GradientRotation(rotation * 2 * pi),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, arc);

    // Karşı yönde daha soluk ikinci ark
    final arc2 = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * pi,
        colors: [
          Colors.transparent,
          AppColors.goldText.withValues(alpha: 0.5),
          Colors.transparent,
        ],
        stops: const [0.0, 0.12, 0.26],
        transform: GradientRotation(-rotation * 2 * pi + pi),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius - 8, arc2);
  }

  @override
  bool shouldRepaint(covariant GlowRingPainter oldDelegate) =>
      oldDelegate.rotation != rotation;
}
