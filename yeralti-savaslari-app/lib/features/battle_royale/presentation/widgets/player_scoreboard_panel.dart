import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../mining/application/game_notifier.dart';

class PlayerScoreboardPanel extends ConsumerWidget {
  const PlayerScoreboardPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameNotifierProvider);
    final myPlayer = gameState.player;
    final otherPlayers = gameState.grid.otherPlayers;

    const List<Color> playerColors = [
      AppColors.cyanText,
      AppColors.badgeRed,
      AppColors.neonGreen,
      AppColors.lavaGlow,
      AppColors.rarePurple,
    ];

    return Container(
      constraints: const BoxConstraints(maxWidth: 180),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.hudPanel.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline, width: 1.2),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 6),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.military_tech,
                color: AppColors.goldText,
                size: 12,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  myPlayer.languageCode == 'en' ? 'Miners' : 'Madenciler',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.goldText,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),

          // 1. Kendi Karakterimiz
          _buildPlayerRow(
            name: myPlayer.languageCode == 'en' ? 'You' : 'Sen',
            hp: myPlayer.hp,
            maxHp: myPlayer.maxHp,
            color: AppColors.cyanText,
            isMe: true,
          ),

          // 2. Diğer Oyuncular
          for (int i = 0; i < otherPlayers.length; i++) ...[
            const SizedBox(height: 3),
            _buildPlayerRow(
              name: otherPlayers[i].displayName,
              hp: otherPlayers[i].hp,
              maxHp: otherPlayers[i].maxHp,
              color:
                  playerColors[(otherPlayers[i].colorIndex) %
                      playerColors.length],
              isMe: false,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlayerRow({
    required String name,
    required int hp,
    required int maxHp,
    required Color color,
    required bool isMe,
  }) {
    final bool isAlive = hp > 0;
    final double ratio = maxHp > 0 ? (hp / maxHp).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isAlive ? color : AppColors.steelGray,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      name,
                      style: TextStyle(
                        color: isAlive ? Colors.white : Colors.white38,
                        fontSize: 10,
                        fontWeight: isMe ? FontWeight.bold : FontWeight.normal,
                        decoration: isAlive ? null : TextDecoration.lineThrough,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Text(
              isAlive ? '$hp' : 'X',
              style: TextStyle(
                color: isAlive ? AppColors.badgeRed : AppColors.steelGray,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Container(
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.shopPanel,
            borderRadius: BorderRadius.circular(2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: ratio,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(
                isAlive
                    ? (isMe ? AppColors.neonGreen : color)
                    : AppColors.steelGray,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
