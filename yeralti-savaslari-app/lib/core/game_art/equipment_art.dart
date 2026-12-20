import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../features/mining/domain/models/tool_model.dart';
import '../../features/mining/domain/models/weapon_model.dart';
import 'mine_art.dart';

/// Shared silhouettes for the inventory, shop, forge and action buttons.
class EquipmentArt extends StatelessWidget {
  final Enum item;
  final double size;
  final int level;
  const EquipmentArt(this.item, {super.key, this.size = 34, this.level = 0});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    key: ValueKey((item, level)),
    tween: Tween(begin: 1, end: 0),
    duration: Duration(
      milliseconds: level > 0 && !MediaQuery.disableAnimationsOf(context)
          ? 360
          : 0,
    ),
    builder: (_, t, _) =>
        CustomPaint(size: Size.square(size), painter: _Gear(item, t)),
  );
}

class _Gear extends CustomPainter {
  final Enum item;
  final double heat;
  _Gear(this.item, this.heat);
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 32);
    c.translate(16, 16);
    c.rotate(-.23 + math.sin(heat * math.pi) * .23);
    final p = Paint();
    const wood = Color(0xffd48140);
    const metal = Color(0xffbfd4e3);
    const shadow = Color(0xff697c96);
    void block(double x, double y, double w, double h, Color color) {
      final r = Rect.fromLTWH(x, y, w, h);
      c.drawRect(r.inflate(.8), p..color = coal);
      c.drawRect(r, p..color = color);
    }

    if (item is ToolType) {
      c.rotate(.91);
      block(-1.7, -9, 3.4, 23, wood);
      block(-2.1, 7, 4.2, 6, const Color(0xff92472c));
      switch (item) {
        case ToolType.pickaxe || ToolType.diamondPick:
          final path = Path()
            ..moveTo(-12, -3)
            ..quadraticBezierTo(-4, -15, 11, -10)
            ..lineTo(12, -6)
            ..lineTo(1, -7)
            ..close();
          c.drawPath(
            path,
            p
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = coal,
          );
          c.drawPath(
            path,
            p
              ..style = PaintingStyle.fill
              ..color = item == ToolType.diamondPick
                  ? Colors.cyanAccent
                  : metal,
          );
          block(-2, -11, 4, 5, brass);
        case ToolType.axe:
          block(-8, -12, 10, 9, metal);
          block(-9, -13, 3, 11, shadow);
        case ToolType.shovel:
          block(-5, -13, 10, 11, shadow);
          block(-4, -13, 8, 4, metal);
        case ToolType.screwdriver:
          block(-1, -14, 2, 15, metal);
          block(-3, 0, 6, 12, Colors.orange);
        default:
          block(-3, -14, 6, 16, wood);
          block(-3, -10, 6, 2, brass);
      }
    } else {
      final laser = item == WeaponType.laserGun;
      final rocket = item == WeaponType.rocketLauncher;
      final pistol = item == WeaponType.pistol;
      block(-9, 0, 5, 10, wood);
      if (!pistol) block(-14, -4, 6, 7, wood);
      block(
        -10,
        -6,
        pistol ? 19 : 24,
        rocket ? 10 : 6,
        rocket ? const Color(0xff90ae76) : metal,
      );
      block(-8, -3, 12, 3, laser ? Colors.cyanAccent : shadow);
      block(pistol ? 7 : 11, -7, 3, rocket ? 12 : 8, shadow);
      if (item == WeaponType.rifle) block(-5, -10, 9, 3, brass);
      if (item == WeaponType.shotgun) block(1, 0, 10, 4, wood);
      if (laser) block(-6, -10, 8, 4, Colors.cyanAccent);
    }
    if (heat > 0) {
      for (int i = 0; i < 6; i++) {
        c.rotate(math.pi / 3);
        c.drawCircle(
          Offset(11 + 5 * (1 - heat), 0),
          1.7 * heat,
          p..color = brass,
        );
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Gear old) => old.item != item || old.heat != heat;
}
