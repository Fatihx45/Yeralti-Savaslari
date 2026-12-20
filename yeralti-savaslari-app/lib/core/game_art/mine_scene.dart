import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mine_art.dart';

/// A miniature working mine beside the original game emblem.
class MineScene extends CustomPainter {
  final String skin;
  final Animation<double> pulse;
  final bool still;
  MineScene(this.skin, this.pulse, this.still)
    : super(repaint: still ? null : pulse);
  @override
  void paint(Canvas c, Size size) {
    final t = still ? 0.5 : pulse.value;
    final p = Paint();
    c.save();
    c.scale(size.width / 300, size.height / 100);
    void beam(double x, double y, double w, double h, Color color) {
      c.drawRect(Rect.fromLTWH(x, y, w, h), p..color = color);
    }

    const timber = Color(0xff78432b);
    const edge = Color(0xffc87b3b);
    const iron = Color(0xff4e5268);
    for (final x in [29.0, 255.0]) {
      beam(x, 13, 13, 74, timber);
      beam(x, 13, 3, 74, edge);
      for (final y in [24.0, 67.0]) {
        beam(x - 2, y, 17, 7, iron);
        beam(x + 3, y + 2, 3, 3, Colors.white54);
      }
    }
    beam(16, 6, 266, 11, timber);
    beam(16, 5, 266, 2, edge);
    for (int i = 0; i < 17; i++) {
      beam(14 + i * 16, 88, 10, 7, timber);
    }
    beam(8, 85, 284, 4, iron);
    beam(8, 85, 284, 1, Colors.white54);
    // Cart and ore
    for (final x in [215.0, 244.0]) {
      c.drawCircle(Offset(x, 80), 6, p..color = coal);
      c.drawCircle(Offset(x, 80), 3, p..color = Colors.blueGrey);
    }
    for (int i = 0; i < 4; i++) {
      beam(208 + i * 10, 47 - (i % 3) * 4, 12, 16, i.isEven ? brass : edge);
    }
    c.drawPath(
      Path()
        ..moveTo(201, 53)
        ..lineTo(258, 53)
        ..lineTo(250, 76)
        ..lineTo(208, 76)
        ..close(),
      p..color = iron,
    );
    beam(198, 51, 62, 5, const Color(0xff97a5ad));
    for (final x in [212.0, 242.0]) {
      beam(x, 61, 4, 4, Colors.white54);
    }
    // Lamp
    final x = 92 + 4 * t;
    c.drawLine(
      const Offset(94, 17),
      Offset(x, 34),
      p
        ..color = Colors.blueGrey
        ..strokeWidth = 2,
    );
    final lamp = Offset(x, 37);
    c.drawCircle(
      lamp,
      41,
      p
        ..shader = RadialGradient(
          colors: [
            brass.withValues(alpha: .36 + t * .12),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: lamp, radius: 41)),
    );
    p.shader = null;
    beam(x - 6, 31, 12, 14, coal);
    beam(x - 4, 33, 8, 10, brass);
    beam(x - 2, 34, 4, 7, Colors.white);
    miner(c, Offset(59, 57 - t), 2.55, outfit(skin));
    c.restore();
  }

  @override
  bool shouldRepaint(MineScene old) =>
      skin != old.skin || still != old.still || pulse != old.pulse;
}

class Workbench extends CustomPainter {
  final bool forge;
  final double strike;
  const Workbench({required this.forge, this.strike = 0});
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 88, size.height / 42);
    final p = Paint();
    void rect(double x, double y, double w, double h, Color color) =>
        c.drawRect(Rect.fromLTWH(x, y, w, h), p..color = color);
    const wood = Color(0xffa86435);
    const metal = Color(0xff8293aa);
    rect(3, 35, 81, 5, wood);
    rect(4, 35, 80, 1, brass);
    if (forge) {
      rect(18, 29, 32, 6, metal);
      rect(25, 20, 18, 10, metal);
      c.drawPath(
        Path()
          ..moveTo(4, 14)
          ..lineTo(54, 14)
          ..lineTo(48, 22)
          ..lineTo(18, 22)
          ..close(),
        p..color = metal,
      );
      rect(22, 12, 21, 3, Colors.orange);
      c.save();
      c.translate(62, 6);
      c.rotate(math.sin(math.pi * strike) * -.28);
      rect(-25, -1, 35, 4, wood);
      rect(-32, -5, 11, 11, Colors.blueGrey.shade200);
      c.restore();
      for (int i = 0; i < 3; i++) {
        rect(
          60.0 + 6 * i,
          27.0 - i % 2 * 5,
          4,
          8.0 + i % 2 * 5,
          i.isEven ? Colors.deepOrange : brass,
        );
      }
    } else {
      for (final x in [7.0, 45.0]) {
        rect(x, 11, 31, 24, wood);
        rect(x + 3, 14, 25, 18, const Color(0xff583423));
        c.drawLine(
          Offset(x + 3, 31),
          Offset(x + 27, 15),
          p
            ..strokeWidth = 4
            ..color = wood,
        );
        rect(x + 13, 18, 6, 8, brass);
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(Workbench old) =>
      old.forge != forge || old.strike != strike;
}
