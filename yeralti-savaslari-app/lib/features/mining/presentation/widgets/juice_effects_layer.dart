import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class FloatingPopup {
  final String text;
  final Color color;
  final bool isCritical;
  final double dx;
  final double dy;
  final DateTime createdAt;

  FloatingPopup({
    required this.text,
    required this.color,
    this.isCritical = false,
    required this.dx,
    required this.dy,
    required this.createdAt,
  });
}

/// Kazma ve vuruş hissi: kısa ekran sarsıntısı (screen shake) + uçan "+altın" / "KRİTİK!" metinleri.
class JuiceEffectsController extends ChangeNotifier {
  final Random _rnd = Random();
  final List<FloatingPopup> _popups = [];
  Offset _shakeOffset = Offset.zero;

  List<FloatingPopup> get popups => List.unmodifiable(_popups);
  Offset get shakeOffset => _shakeOffset;

  void triggerShake({double intensity = 3.5}) {
    _shakeOffset = Offset(
      (_rnd.nextDouble() * 2 - 1) * intensity,
      (_rnd.nextDouble() * 2 - 1) * intensity,
    );
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 90), () {
      _shakeOffset = Offset.zero;
      notifyListeners();
    });
  }

  void spawnPopup({
    required String text,
    Color color = AppColors.goldText,
    bool isCritical = false,
    double dx = 0.5,
    double dy = 0.45,
  }) {
    final now = DateTime.now();
    _popups.removeWhere((p) => now.difference(p.createdAt).inMilliseconds > 850);
    _popups.add(
      FloatingPopup(
        text: text,
        color: color,
        isCritical: isCritical,
        dx: (dx + (_rnd.nextDouble() - 0.5) * 0.08).clamp(0.15, 0.85),
        dy: dy.clamp(0.2, 0.8),
        createdAt: now,
      ),
    );
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 900), () {
      final t = DateTime.now();
      _popups.removeWhere((p) => t.difference(p.createdAt).inMilliseconds >= 850);
      notifyListeners();
    });
  }
}

class JuiceEffectsLayer extends StatelessWidget {
  final JuiceEffectsController controller;
  final Widget child;

  const JuiceEffectsLayer({
    super.key,
    required this.controller,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Transform.translate(
          offset: controller.shakeOffset,
          child: Stack(
            fit: StackFit.expand,
            children: [
              child,
              IgnorePointer(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: controller.popups.map((p) {
                        return Positioned(
                          left: constraints.maxWidth * p.dx - 32,
                          top: constraints.maxHeight * p.dy - 14,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: 1.0),
                            duration: const Duration(milliseconds: 800),
                            builder: (context, t, child) {
                              return Transform.translate(
                                offset: Offset(0, -26 * t),
                                child: Opacity(
                                  opacity: (1.0 - t).clamp(0.0, 1.0),
                                  child: child,
                                ),
                              );
                            },
                            child: Text(
                              p.text,
                              style: TextStyle(
                                color: p.color,
                                fontSize: p.isCritical ? 15 : 12,
                                fontWeight: FontWeight.w700,
                                shadows: const [
                                  Shadow(color: Colors.black, blurRadius: 4),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
