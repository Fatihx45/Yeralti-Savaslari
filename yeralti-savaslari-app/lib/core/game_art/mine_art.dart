import 'dart:math' as math;
import 'package:flutter/material.dart';

const coal = Color(0xff12121d);
const brass = Color(0xffffbc42);
const steel = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xff343744), Color(0xff20212c), Color(0xff161721)],
  stops: [0, .24, 1],
);

typedef Outfit = ({Color helmet, Color shirt, Color pants});
Outfit outfit(String skin) => switch (skin) {
  'gold_knight' => (
    helmet: const Color(0xfffff8dc),
    shirt: brass,
    pants: const Color(0xffb8860b),
  ),
  'lava_miner' => (
    helmet: const Color(0xffff6e40),
    shirt: const Color(0xffff3d00),
    pants: const Color(0xff212121),
  ),
  'emerald_guardian' => (
    helmet: const Color(0xff69f0ae),
    shirt: const Color(0xff39d98a),
    pants: const Color(0xff1b5e20),
  ),
  'crystal_lord' => (
    helmet: const Color(0xffe0f7fa),
    shirt: Colors.cyanAccent,
    pants: const Color(0xff006064),
  ),
  _ => (
    helmet: Colors.white,
    shirt: const Color(0xff1976d2),
    pants: const Color(0xffd32f2f),
  ),
};

/// Local coordinates span -12..12, shared by the board and menu portrait.
void miner(
  Canvas c,
  Offset center,
  double scale,
  Outfit suit, {
  bool left = false,
  double swing = 0,
  double step = 0,
  double recoil = 0,
  bool rival = false,
}) {
  c.save();
  c.translate(center.dx, center.dy);
  c.scale(left ? -scale : scale, scale);
  final p = Paint();
  void box(
    double x,
    double y,
    double w,
    double h,
    Color color, [
    double r = 1,
  ]) {
    final shape = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, w, h),
      Radius.circular(r),
    );
    c.drawRRect(shape.inflate(.6), p..color = coal);
    c.drawRRect(shape, p..color = color);
  }

  const leather = Color(0xff985036);
  const skin = Color(0xffffbc7a);
  c.drawOval(const Rect.fromLTWH(-9, 8, 18, 3), p..color = Colors.black54);
  for (final side in [-1, 1]) {
    final x = side * 2.6 + side * step;
    box(x - 1.8, 4, 3.6, 5, suit.pants);
    box(x - 2, 8 - (step * side).abs(), 4.7, 2.4, leather);
  }
  c.translate(-recoil * 1.4, -step.abs() * .6);
  box(-8, -1, 5, 7, leather);
  box(-5, -1, 10, 7, suit.shirt, 2);
  box(-4, 4, 8, 1.6, coal);
  box(-.5, 4, 2, 1.5, brass, .2);
  box(-5, -7, 11, 7.5, skin, 2.5);
  if (rival) box(-5, -3, 11, 4, const Color(0xffac2835));
  for (final x in [-.5, 4.0]) {
    box(x, -4, 1, 1.8, coal);
  }
  c.drawArc(
    const Rect.fromLTWH(-6.6, -12, 12.2, 12),
    math.pi,
    math.pi,
    true,
    p..color = coal,
  );
  c.drawArc(
    const Rect.fromLTWH(-6, -11.3, 11, 11),
    math.pi,
    math.pi,
    true,
    p..color = suit.helmet,
  );
  box(-7, -7, 14, 2, suit.helmet);
  box(0, -11, 4.6, 5, brass, 2);
  c.drawCircle(
    const Offset(2.3, -8.6),
    1.35,
    p..color = const Color(0xfffff8c7),
  );
  box(-6, 1, 3, 3, skin);
  c.translate(5, 2);
  c.rotate(-.22 + 1.4 * swing);
  if (recoil > 0) {
    box(0, -2, 7, 2.8, const Color(0xff97adc0));
  } else {
    box(2, -6, 1.5, 11, leather);
    final head = Path()
      ..moveTo(-1, -4)
      ..quadraticBezierTo(2, -10, 7, -4)
      ..lineTo(3, -5)
      ..close();
    c.drawPath(
      head,
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = coal,
    );
    c.drawPath(
      head,
      p
        ..style = PaintingStyle.fill
        ..color = const Color(0xffc2d4df),
    );
  }
  box(0, -1, 3.5, 3.5, skin);
  c.restore();
}

void creature(
  Canvas c,
  Offset center,
  double scale,
  String name, {
  required bool boss,
  required bool elite,
}) {
  if (name.contains('Haydut') ||
      name.contains('Kazıcı') ||
      name.contains('Muhafız')) {
    miner(
      c,
      center,
      scale,
      (
        helmet: boss ? brass : Colors.deepOrange,
        shirt: Colors.red.shade800,
        pants: Colors.blueGrey,
      ),
      left: true,
      rival: true,
    );
    return;
  }
  c.save();
  c.translate(center.dx, center.dy);
  c.scale(scale);
  final p = Paint()..strokeCap = StrokeCap.round;
  final rat = name.contains('Sıçan');
  final wing = name.contains('Yarasa');
  final shell = boss
      ? brass
      : elite
      ? const Color(0xffd76140)
      : const Color(0xff968ca8);
  if (rat) {
    c.drawPath(
      Path()
        ..moveTo(4, 3)
        ..quadraticBezierTo(10, 7, 11, 0),
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.pinkAccent.shade100,
    );
    c.drawOval(
      const Rect.fromLTWH(-9, -4, 16, 10),
      p
        ..style = PaintingStyle.fill
        ..color = shell,
    );
    c.drawCircle(const Offset(-3, -4), 3, p..color = const Color(0xffffa7a0));
    c.drawCircle(const Offset(-9, 2), 1.6, p..color = Colors.redAccent);
    c.drawCircle(const Offset(-6, 0), 1.3, p..color = coal);
  } else {
    for (final s in [-1.0, 1.0]) {
      c.save();
      c.scale(s, 1);
      if (wing) {
        c.drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(12, -7)
            ..lineTo(10, 5)
            ..lineTo(6, 2)
            ..lineTo(2, 5)
            ..close(),
          p..color = shell,
        );
      } else {
        for (final y in [-4.0, 0.0, 4.0]) {
          c.drawLine(
            Offset(4, y),
            Offset(9, y + 2),
            p
              ..strokeWidth = 2
              ..color = shell,
          );
        }
      }
      c.restore();
    }
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -8, 14, 16),
        const Radius.circular(5),
      ),
      p..color = shell,
    );
    c.drawRect(const Rect.fromLTWH(-6, -3, 12, 6), p..color = coal);
    for (final s in [-1.0, 1.0]) {
      c.drawLine(
        Offset(s * 2, 0),
        Offset(s * 4, -1),
        p
          ..strokeWidth = 2
          ..color = Colors.orangeAccent,
      );
    }
  }
  c.restore();
}
