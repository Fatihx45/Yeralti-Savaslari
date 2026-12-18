import 'package:derin_kazi/core/theme/app_colors.dart';
import 'package:derin_kazi/core/theme/app_theme.dart';
import 'package:derin_kazi/core/widgets/cave_scaffold.dart';
import 'package:derin_kazi/core/widgets/forge_components.dart';
import 'package:flutter/material.dart';

class BattleResultDialog extends StatelessWidget {
  final String? winnerName;
  final bool isDraw;
  final VoidCallback onPlayAgain;
  final VoidCallback onMainMenu;

  const BattleResultDialog({
    super.key,
    this.winnerName,
    this.isDraw = false,
    required this.onPlayAgain,
    required this.onMainMenu,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasWinner = !isDraw && winnerName != null;
    final Color accent = hasWinner ? AppColors.goldText : AppColors.cyanText;

    return ForgeDialog(
      accentColor: accent,
      title: hasWinner ? 'ŞAMPİYON BELLİ OLDU' : 'OYUN BERABERE BİTTİ',
      icon: hasWinner ? Icons.emoji_events_rounded : Icons.handshake_rounded,
      maxWidth: 420,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [accent.withValues(alpha: 0.4), Colors.transparent],
              ),
              border: Border.all(color: accent, width: 2),
            ),
            child: Icon(
              hasWinner ? Icons.emoji_events_rounded : Icons.handshake_rounded,
              size: 44,
              color: accent,
            ),
          ),
          const SizedBox(height: 14),
          if (hasWinner)
            Text(winnerName!,
                textAlign: TextAlign.center,
                style: AppTheme.screenTitle.copyWith(fontSize: 26, color: accent)),
          const SizedBox(height: 6),
          Text(
            hasWinner
                ? 'Hayatta kalan tek madenci oldu!'
                : 'Süre doldu, birden fazla madenci hayatta kaldı.',
            textAlign: TextAlign.center,
            style: AppTheme.body.copyWith(color: AppColors.secondaryText),
          ),
        ],
      ),
      actions: [
        ForgeSecondaryButton(
          label: 'Ana Menü',
          minHeight: 44,
          onPressed: onMainMenu,
        ),
        GlowButton(
          label: 'YENİ MAÇ',
          icon: Icons.replay_rounded,
          color: AppColors.neonGreen,
          minHeight: 44,
          onPressed: onPlayAgain,
        ),
      ],
    );
  }
}
