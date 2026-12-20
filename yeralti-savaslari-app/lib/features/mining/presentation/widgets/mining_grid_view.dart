import 'juice_effects_layer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/game_notifier.dart';
import '../painters/tile_grid_painter.dart';

class MiningGridView extends ConsumerWidget {
  const MiningGridView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (grid, skin, reaction) = ref.watch(
      gameNotifierProvider.select(
        (s) => (s.grid, s.player.equippedSkinId, s.activeReactionEmoji),
      ),
    );

    return ClipRect(
      child: JuiceEffectsLayer(
        grid: grid,
        skin: skin,
        reaction: reaction,
        terrain: RepaintBoundary(
          child: CustomPaint(
            painter: TileGridPainter(grid: grid, terrain: true),
          ),
        ),
      ),
    );
  }
}
