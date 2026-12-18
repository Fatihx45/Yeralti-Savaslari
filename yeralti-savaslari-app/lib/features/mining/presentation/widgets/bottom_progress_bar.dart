import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/game_notifier.dart';

class BottomProgressBar extends ConsumerWidget {
  const BottomProgressBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameNotifierProvider);
    final bool isEn = gameState.player.languageCode == 'en';
    final energy = gameState.player.energy;
    final maxEnergy = gameState.player.maxEnergy;
    final double energyRatio = maxEnergy > 0 ? (energy / maxEnergy).clamp(0.0, 1.0) : 0.0;

    final hp = gameState.player.hp;
    final maxHp = gameState.player.maxHp;
    final double hpRatio = maxHp > 0 ? (hp / maxHp).clamp(0.0, 1.0) : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: _statBar(
              icon: Icons.favorite_rounded,
              label: isEn ? 'HEALTH' : 'CAN',
              value: '$hp / $maxHp',
              ratio: hpRatio,
              color: AppColors.badgeRed,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _statBar(
              icon: Icons.bolt_rounded,
              label: isEn ? 'ENERGY' : 'ENERJİ',
              value: '$energy / $maxEnergy',
              ratio: energyRatio,
              color: AppColors.neonGreen,
              hint: isEn ? '+1 / 25s' : '+1 / 25sn',
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBar({
    required IconData icon,
    required String label,
    required String value,
    required double ratio,
    required Color color,
    String? hint,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTheme.label.copyWith(
                color: AppColors.secondaryText,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const Spacer(),
            if (hint != null) ...[
              Text(
                hint,
                style: AppTheme.label.copyWith(
                  color: AppColors.disabledText,
                  fontSize: 9,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              value,
              style: AppTheme.label.copyWith(
                color: AppColors.primaryText,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Container(
            height: 9,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              border: Border.all(color: color.withValues(alpha: 0.45)),
              borderRadius: BorderRadius.circular(5),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: ratio,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withValues(alpha: 0.75), color],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
