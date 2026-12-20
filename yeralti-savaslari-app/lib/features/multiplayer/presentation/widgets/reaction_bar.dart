import 'package:derin_kazi/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../mining/application/game_notifier.dart';

class ReactionBar extends ConsumerWidget {
  const ReactionBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const emojis = ['👍', '⛏️', '💎', '🔥', '⚠️', '❤️'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.hudPanel.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: emojis.map((emoji) {
            return InkWell(
              onTap: () {
                ref.read(gameNotifierProvider.notifier).sendReaction(emoji);
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(emoji, style: const TextStyle(fontSize: 15)),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
