import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../mining/application/game_notifier.dart';
import 'package:derin_kazi/core/localization/game_text.dart';

class CountdownOverlay extends ConsumerWidget {
  const CountdownOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameNotifierProvider);
    final isEn = gameState.player.languageCode == 'en';
    final phase = gameState.battlePhase;

    if (!phase.isCountdown) {
      return const SizedBox.shrink();
    }

    final int seconds = phase.countdownSeconds;

    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.75),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tx(isEn, 'Battle Royale başlıyor', 'Battle Royale is starting'),
                style: TextStyle(
                  color: AppColors.goldText,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.shopPanel,
                  border: Border.all(color: AppColors.neonGreen, width: 3),
                ),
                child: Center(
                  child: Text(
                    seconds > 0 ? '$seconds' : tx(isEn, 'BAŞLA!', 'GO!'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 44,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                tx(isEn, 'Kutuları kır, aletleri bul ve hayatta kal!', 'Break blocks, find tools and survive!'),
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
