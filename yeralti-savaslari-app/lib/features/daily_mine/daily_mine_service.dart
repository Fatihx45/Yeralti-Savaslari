import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Günün Madeni (Daily Mine):
/// Herkese aynı gün için aynı deterministik tohumu (YYYYMMDD) üretir,
/// günde 1 ücretsiz deneme (+1 reklamla ek deneme) ve en yüksek skoru saklar.
class DailyMineState {
  final int todaySeed;
  final String todayLabel;
  final int attemptsUsedToday;
  final int bestScoreToday;
  final bool isLoaded;

  const DailyMineState({
    required this.todaySeed,
    required this.todayLabel,
    this.attemptsUsedToday = 0,
    this.bestScoreToday = 0,
    this.isLoaded = false,
  });

  bool get hasFreeAttempt => attemptsUsedToday == 0;
  bool get canWatchAdForExtraAttempt => attemptsUsedToday == 1;
}

class DailyMineNotifier extends StateNotifier<DailyMineState> {
  static const _kDateKey = 'daily_mine_date';
  static const _kAttemptsKey = 'daily_mine_attempts';
  static const _kBestScoreKey = 'daily_mine_best_score';

  DailyMineNotifier()
      : super(
          DailyMineState(
            todaySeed: _computeTodaySeed(),
            todayLabel: _computeTodayLabel(),
          ),
        ) {
    load();
  }

  static int _computeTodaySeed() {
    final now = DateTime.now();
    return now.year * 10000 + now.month * 100 + now.day;
  }

  static String _computeTodayLabel() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final int todaySeed = _computeTodaySeed();
    final int savedDate = prefs.getInt(_kDateKey) ?? 0;

    if (savedDate != todaySeed) {
      await prefs.setInt(_kDateKey, todaySeed);
      await prefs.setInt(_kAttemptsKey, 0);
      await prefs.setInt(_kBestScoreKey, 0);
      state = DailyMineState(
        todaySeed: todaySeed,
        todayLabel: _computeTodayLabel(),
        attemptsUsedToday: 0,
        bestScoreToday: 0,
        isLoaded: true,
      );
    } else {
      state = DailyMineState(
        todaySeed: todaySeed,
        todayLabel: _computeTodayLabel(),
        attemptsUsedToday: prefs.getInt(_kAttemptsKey) ?? 0,
        bestScoreToday: prefs.getInt(_kBestScoreKey) ?? 0,
        isLoaded: true,
      );
    }
  }

  Future<void> consumeAttempt() async {
    final prefs = await SharedPreferences.getInstance();
    final nextAttempts = state.attemptsUsedToday + 1;
    await prefs.setInt(_kAttemptsKey, nextAttempts);
    state = DailyMineState(
      todaySeed: state.todaySeed,
      todayLabel: state.todayLabel,
      attemptsUsedToday: nextAttempts,
      bestScoreToday: state.bestScoreToday,
      isLoaded: true,
    );
  }

  Future<void> recordScore(int score) async {
    if (score <= state.bestScoreToday) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kBestScoreKey, score);
    state = DailyMineState(
      todaySeed: state.todaySeed,
      todayLabel: state.todayLabel,
      attemptsUsedToday: state.attemptsUsedToday,
      bestScoreToday: score,
      isLoaded: true,
    );
  }
}

final dailyMineProvider =
    StateNotifierProvider<DailyMineNotifier, DailyMineState>((ref) {
  return DailyMineNotifier();
});
