import '../../../../core/widgets/game_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../mining/application/game_notifier.dart';
import '../../../mining/domain/models/tool_model.dart';

class InventorySlotBar extends ConsumerWidget {
  const InventorySlotBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameNotifierProvider);
    final tools = gameState.player.inventoryTools;
    final activeIndex = gameState.player.activeToolIndex;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.hudPanel.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.outline, width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (index) {
          final bool hasTool = index < tools.length;
          final ToolType? tool = hasTool ? tools[index] : null;
          final bool isActive = hasTool && index == activeIndex;

          return Opacity(
            opacity: hasTool ? 1.0 : 0.4,
            child: GestureDetector(
              onTap: hasTool
                  ? () {
                      ref.read(gameNotifierProvider.notifier).selectInventoryTool(index);
                    }
                  : null,
              child: Container(
                width: 36,
                height: 36,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.panelBox : AppColors.shopPanel,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isActive
                        ? AppColors.lavaOrange
                        : (hasTool ? AppColors.outlineStrong : AppColors.outline),
                    width: isActive ? 2.0 : 1.0,
                  ),
                ),
                child: Center(
                  child: hasTool
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              toolIcon(tool!),
                              size: 14,
                              color: AppColors.primaryText,
                            ),
                            Text(
                              '+${tool.pvpDamage}',
                              style: const TextStyle(
                                color: AppColors.goldText,
                                fontSize: 7,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        )
                      : Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: AppColors.disabledText,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

