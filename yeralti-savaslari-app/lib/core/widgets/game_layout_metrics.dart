import 'package:flutter/material.dart';

class GameLayoutMetrics {
  static const gap = 6.0;
  static const inset = 8.0;
  final double scale;
  final bool short;
  GameLayoutMetrics(BuildContext context)
    : scale = MediaQuery.textScalerOf(context).scale(14) / 14,
      short = MediaQuery.sizeOf(context).height < 450;
  double get headerPadding => short ? 3 : 6;
  double get heading => short ? 16 : 18;
  double get tabHeight => short ? 34 : 40;
  int columns(double width, double minWidth, {int limit = 2}) =>
      ((width + gap) / (minWidth * scale.clamp(1, 1.8) + gap)).floor().clamp(
        1,
        limit,
      );
}

/// Pair cards by available width. Rows grow with translated text and upgrade costs.
class EquipmentList extends StatelessWidget {
  final IndexedWidgetBuilder itemBuilder;
  final int itemCount;
  const EquipmentList({
    super.key,
    required this.itemBuilder,
    required this.itemCount,
  });
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = GameLayoutMetrics.gap;
      final count = GameLayoutMetrics(context).columns(box.maxWidth - 16, 260);
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
        itemCount: (itemCount + count - 1) ~/ count,
        separatorBuilder: (_, _) => const SizedBox(height: gap),
        itemBuilder: (context, row) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int col = 0; col < count; col++) ...[
              if (col != 0) const SizedBox(width: gap),
              Expanded(
                child: row * count + col < itemCount
                    ? itemBuilder(context, row * count + col)
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    },
  );
}
