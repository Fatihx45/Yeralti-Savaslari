import '../mining/application/game_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/analytics/analytics_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

enum TutorialStep {
  digFirstBlock,
  collectGold,
  defeatFirstEnemy,
  buyFirstUpgrade,
  completed,
}

class TutorialNotifier extends StateNotifier<TutorialStep> {
  static const _kCompletedKey = 'interactive_tutorial_completed';

  TutorialNotifier() : super(TutorialStep.completed) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final bool done = prefs.getBool(_kCompletedKey) ?? false;
    final savedStep = (prefs.getInt('interactive_tutorial_step') ?? 0).clamp(
      0,
      TutorialStep.completed.index - 1,
    );
    state = done ? TutorialStep.completed : TutorialStep.values[savedStep];
    if (!done) {
      AnalyticsService.instance.logTutorialStep(1, 'dig_first_block');
    }
  }

  Future<void> advance() async {
    if (state == TutorialStep.completed) return;
    final nextIndex = state.index + 1;
    if (nextIndex >= TutorialStep.completed.index) {
      await complete();
    } else {
      final next = TutorialStep.values[nextIndex];
      state = next;
      AnalyticsService.instance.logTutorialStep(
        nextIndex + 1,
        TutorialStep.values[nextIndex].name,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('interactive_tutorial_step', nextIndex);
    }
  }

  void observeGame(GameState? previous, GameState next) {
    if (previous == null || state == TutorialStep.completed) return;
    final sameStage = previous.grid.stage == next.grid.stage;
    final dug =
        sameStage &&
        next.grid.tilesClearedInStage > previous.grid.tilesClearedInStage;
    final defeated =
        sameStage &&
        previous.grid.enemies.where((enemy) => enemy.isAlive).length >
            next.grid.enemies.where((enemy) => enemy.isAlive).length;
    final upgraded =
        next.player.weaponLevels.entries.any(
          (entry) =>
              entry.value > (previous.player.weaponLevels[entry.key] ?? 1),
        ) ||
        next.player.toolLevels.entries.any(
          (entry) => entry.value > (previous.player.toolLevels[entry.key] ?? 1),
        ) ||
        next.player.upgrades.entries.any(
          (entry) =>
              entry.value.level >
              (previous.player.upgrades[entry.key]?.level ?? entry.value.level),
        );
    switch (state) {
      case TutorialStep.digFirstBlock:
        if (dug) advance();
      case TutorialStep.collectGold:
        if (dug && next.player.gold > previous.player.gold) advance();
      case TutorialStep.defeatFirstEnemy:
        if (defeated) advance();
      case TutorialStep.buyFirstUpgrade:
        if (upgraded) complete();
      case TutorialStep.completed:
        break;
    }
  }

  Future<void> complete() async {
    state = TutorialStep.completed;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kCompletedKey, true);
    AnalyticsService.instance.logTutorialComplete();
  }
}

final tutorialProvider = StateNotifierProvider<TutorialNotifier, TutorialStep>((
  ref,
) {
  final notifier = TutorialNotifier();
  ref.listen<GameState>(gameNotifierProvider, notifier.observeGame);
  return notifier;
});

/// Oynarken öğreten, tahtayı kapatmayan ince üst eğitim şeridi.
class TutorialBanner extends ConsumerWidget {
  final String lang;

  const TutorialBanner({super.key, required this.lang});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(tutorialProvider);
    if (step == TutorialStep.completed) return const SizedBox.shrink();

    final bool isEn = lang == 'en';
    final (String title, IconData icon) = switch (step) {
      TutorialStep.digFirstBlock => (
        isEn
            ? '1/4 · Move with the left pad and press DIG to break a block.'
            : '1/4 · Sol kolla yön seç ve KAZ tuşuyla ilk bloğu kır.',
        Icons.hardware_rounded,
      ),
      TutorialStep.collectGold => (
        isEn
            ? '2/4 · Break rocks to uncover and collect your first gold'
            : '2/4 · Kayaları kırıp ilk altınını topla',
        Icons.monetization_on_rounded,
      ),
      TutorialStep.defeatFirstEnemy => (
        isEn
            ? '3/4 · Watch out! Use DIG or FIRE to defeat the first enemy.'
            : '3/4 · Dikkat! İlk düşmanı KAZ veya ATEŞ ile yen.',
        Icons.gps_fixed_rounded,
      ),
      TutorialStep.buyFirstUpgrade => (
        isEn
            ? '4/4 · Open Shop/Forge to buy your first upgrade'
            : '4/4 · Mağaza veya Atölye\'den ilk yükseltmeni al',
        Icons.upgrade_rounded,
      ),
      TutorialStep.completed => ('', Icons.check),
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xb012151f),
        borderRadius: BorderRadius.circular(AppTheme.radiusChip),
        border: Border.all(color: AppColors.lavaOrange, width: 1.2),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.lavaGlow),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.label.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => ref.read(tutorialProvider.notifier).advance(),
            child: Text(
              isEn ? 'Next' : 'İleri',
              style: AppTheme.label.copyWith(
                color: AppColors.lavaGlow,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => ref.read(tutorialProvider.notifier).complete(),
            child: Text(
              isEn ? 'Skip' : 'Atla',
              style: AppTheme.label.copyWith(color: AppColors.secondaryText),
            ),
          ),
        ],
      ),
    );
  }
}
