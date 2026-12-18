import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/ads/ad_service.dart';
import '../../core/analytics/analytics_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cave_scaffold.dart';
import '../../core/widgets/forge_components.dart';

class DailyRewardItem {
  final int day;
  final int gold;
  final int gems;
  final String labelTr;
  final String labelEn;
  final bool isSpecial;

  const DailyRewardItem({
    required this.day,
    this.gold = 0,
    this.gems = 0,
    required this.labelTr,
    required this.labelEn,
    this.isSpecial = false,
  });
}

const List<DailyRewardItem> kDailyRewards = [
  DailyRewardItem(day: 1, gold: 150, labelTr: '150 Altın', labelEn: '150 Gold'),
  DailyRewardItem(day: 2, gold: 250, labelTr: '250 Altın', labelEn: '250 Gold'),
  DailyRewardItem(day: 3, gems: 10, labelTr: '10 Elmas', labelEn: '10 Gems'),
  DailyRewardItem(day: 4, gold: 400, labelTr: '400 Altın', labelEn: '400 Gold'),
  DailyRewardItem(day: 5, gems: 20, labelTr: '20 Elmas', labelEn: '20 Gems'),
  DailyRewardItem(day: 6, gold: 750, labelTr: '750 Altın', labelEn: '750 Gold'),
  DailyRewardItem(
    day: 7,
    gold: 1000,
    gems: 50,
    labelTr: 'Nadir Sandık',
    labelEn: 'Rare Chest',
    isSpecial: true,
  ),
];

class DailyRewardState {
  final int currentStreak; // 1..7
  final bool canClaimToday;
  final bool canRescueStreak;
  final bool isLoaded;

  const DailyRewardState({
    this.currentStreak = 1,
    this.canClaimToday = false,
    this.canRescueStreak = false,
    this.isLoaded = false,
  });
}

class DailyRewardNotifier extends StateNotifier<DailyRewardState> {
  static const _kStreakKey = 'daily_reward_streak';
  static const _kLastClaimKey = 'daily_reward_last_claim_ymd';

  DailyRewardNotifier() : super(const DailyRewardState()) {
    load();
  }

  String _todayYmd() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final int savedStreak = prefs.getInt(_kStreakKey) ?? 0;
    final String? lastYmd = prefs.getString(_kLastClaimKey);
    final String today = _todayYmd();

    if (lastYmd == null) {
      state = const DailyRewardState(
        currentStreak: 1,
        canClaimToday: true,
        canRescueStreak: false,
        isLoaded: true,
      );
      return;
    }

    if (lastYmd == today) {
      state = DailyRewardState(
        currentStreak: savedStreak.clamp(1, 7),
        canClaimToday: false,
        canRescueStreak: false,
        isLoaded: true,
      );
      return;
    }

    final DateTime? lastDate = DateTime.tryParse(lastYmd);
    final DateTime todayDate = DateTime.parse(today);
    final int diffDays = lastDate != null ? todayDate.difference(lastDate).inDays : 99;

    if (diffDays == 1) {
      final nextDay = (savedStreak % 7) + 1;
      state = DailyRewardState(
        currentStreak: nextDay,
        canClaimToday: true,
        canRescueStreak: false,
        isLoaded: true,
      );
    } else if (diffDays == 2 && savedStreak > 0) {
      // 1 gün kaçırıldı: reklamla seri kurtarılabilir
      final nextDay = (savedStreak % 7) + 1;
      state = DailyRewardState(
        currentStreak: nextDay,
        canClaimToday: true,
        canRescueStreak: true,
        isLoaded: true,
      );
    } else {
      state = const DailyRewardState(
        currentStreak: 1,
        canClaimToday: true,
        canRescueStreak: false,
        isLoaded: true,
      );
    }
  }

  Future<DailyRewardItem?> claim({bool rescued = false}) async {
    if (!state.canClaimToday) return null;
    final int targetDay = (state.canRescueStreak && !rescued) ? 1 : state.currentStreak;
    final item = kDailyRewards[(targetDay - 1).clamp(0, 6)];

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kStreakKey, targetDay);
    await prefs.setString(_kLastClaimKey, _todayYmd());

    AnalyticsService.instance.logDailyRewardClaim(targetDay, rescued: rescued);

    state = DailyRewardState(
      currentStreak: targetDay,
      canClaimToday: false,
      canRescueStreak: false,
      isLoaded: true,
    );
    return item;
  }
}

final dailyRewardProvider =
    StateNotifierProvider<DailyRewardNotifier, DailyRewardState>((ref) {
  return DailyRewardNotifier();
});

class DailyRewardDialog extends ConsumerWidget {
  final String lang;
  final void Function(DailyRewardItem reward) onRewardGranted;

  const DailyRewardDialog({
    super.key,
    required this.lang,
    required this.onRewardGranted,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rewardState = ref.watch(dailyRewardProvider);
    final bool isEn = lang == 'en';

    // Bugünün ödülü alındıysa mevcut gün de "tamamlandı" sayılır.
    final bool claimedToday = rewardState.isLoaded && !rewardState.canClaimToday;
    final int streak = rewardState.currentStreak;
    final int doneDays = claimedToday ? streak : streak - 1;

    return ForgeDialog(
      accentColor: AppColors.goldText,
      title: isEn ? 'DAILY REWARDS' : 'GÜNLÜK GİRİŞ ÖDÜLÜ',
      icon: Icons.calendar_month_rounded,
      maxWidth: 520,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Seri ilerlemesi
          Row(
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  size: 18, color: AppColors.lavaGlow),
              const SizedBox(width: 6),
              Text(
                isEn ? 'LOGIN STREAK' : 'GİRİŞ SERİSİ',
                style: AppTheme.label.copyWith(
                  color: AppColors.primaryText,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              Text(
                '${doneDays.clamp(0, 7)} / 7',
                style: AppTheme.label.copyWith(
                  color: AppColors.goldText,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(7, (i) {
              final bool on = i < doneDays;
              return Expanded(
                child: Container(
                  height: 6,
                  margin: EdgeInsets.only(right: i == 6 ? 0 : 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: on ? AppColors.goldText : AppColors.outline,
                    boxShadow: on
                        ? [
                            BoxShadow(
                              color: AppColors.goldText.withValues(alpha: 0.6),
                              blurRadius: 6,
                            ),
                          ]
                        : null,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppTheme.spaceMD),

          // Gün 1-6
          for (final range in const [[0, 3], [3, 6]]) ...[
            IntrinsicHeight(
              child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = range[0]; i < range[1]; i++) ...[
                  Expanded(
                    child: _dayTile(
                      kDailyRewards[i],
                      isEn: isEn,
                      state: _stateOf(kDailyRewards[i].day, streak, claimedToday),
                    ),
                  ),
                  if (i != range[1] - 1) const SizedBox(width: AppTheme.spaceSM),
                ],
              ],
            ),
            ),
            const SizedBox(height: AppTheme.spaceSM),
          ],

          // Gün 7: büyük sandık
          _chestTile(
            kDailyRewards[6],
            isEn: isEn,
            state: _stateOf(7, streak, claimedToday),
          ),

          if (rewardState.canRescueStreak) ...[
            const SizedBox(height: AppTheme.spaceMD),
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceSM + 2),
              decoration: BoxDecoration(
                color: AppColors.lavaOrange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.lavaOrange.withValues(alpha: 0.6)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      size: 20, color: AppColors.lavaGlow),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isEn
                          ? 'You missed yesterday! Watch a short ad to keep your streak.'
                          : 'Dünü kaçırdın! Serini korumak için kısa bir ödüllü reklam izleyebilirsin.',
                      style: AppTheme.label.copyWith(
                        color: AppColors.lavaGlow,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      actions: [
        ForgeSecondaryButton(
          label: isEn ? 'Close' : 'Kapat',
          minHeight: 40,
          onPressed: () => Navigator.pop(context),
        ),
        if (rewardState.canClaimToday && rewardState.canRescueStreak)
          ForgeSecondaryButton(
            label: isEn ? 'Rescue Streak (Ad)' : 'Seriyi Kurtar (Reklam)',
            icon: Icons.play_circle_outline_rounded,
            iconColor: AppColors.goldText,
            minHeight: 40,
            onPressed: () {
              AdService.instance.showRewardedAd(
                placement: 'daily_streak_rescue',
                onRewarded: () async {
                  final reward = await ref
                      .read(dailyRewardProvider.notifier)
                      .claim(rescued: true);
                  if (reward != null) {
                    onRewardGranted(reward);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              );
            },
          ),
        if (rewardState.canClaimToday)
          GlowButton(
            label: isEn ? 'CLAIM' : 'ÖDÜLÜ AL',
            icon: Icons.card_giftcard_rounded,
            minHeight: 44,
            onPressed: () async {
              final reward = await ref.read(dailyRewardProvider.notifier).claim();
              if (reward != null) {
                onRewardGranted(reward);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
      ],
    );
  }

  /// 0 = geçmiş/alındı, 1 = bugün, 2 = gelecek
  int _stateOf(int day, int streak, bool claimedToday) {
    if (day < streak) return 0;
    if (day == streak) return claimedToday ? 0 : 1;
    return 2;
  }

  Color _rewardColor(DailyRewardItem item) => item.isSpecial
      ? AppColors.rarePurple
      : (item.gems > 0 ? AppColors.cyanText : AppColors.goldText);

  IconData _rewardIcon(DailyRewardItem item) => item.isSpecial
      ? Icons.inventory_2_rounded
      : (item.gems > 0 ? Icons.diamond_rounded : Icons.monetization_on_rounded);

  Widget _dayTile(DailyRewardItem item,
      {required bool isEn, required int state}) {
    final bool done = state == 0;
    final bool today = state == 1;
    final Color c = _rewardColor(item);
    final int amount = item.gems > 0 ? item.gems : item.gold;
    final String unit = item.gems > 0
        ? (isEn ? 'Gems' : 'Elmas')
        : (isEn ? 'Gold' : 'Altın');

    return Opacity(
      opacity: done ? 0.55 : 1,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: today
                ? [
                    AppColors.lavaOrange.withValues(alpha: 0.30),
                    const Color(0xFF1A1512),
                  ]
                : [const Color(0xFF23262D), const Color(0xFF16181C)],
          ),
          border: Border.all(
            color: today
                ? AppColors.lavaOrange
                : (done ? AppColors.neonGreen.withValues(alpha: 0.5) : AppColors.outline),
            width: today ? 2 : 1,
          ),
          boxShadow: today
              ? [
                  BoxShadow(
                    color: AppColors.lavaOrange.withValues(alpha: 0.45),
                    blurRadius: 16,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isEn ? 'DAY ${item.day}' : 'GÜN ${item.day}',
              style: AppTheme.label.copyWith(
                color: today ? AppColors.lavaGlow : AppColors.secondaryText,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (done ? AppColors.neonGreen : c).withValues(alpha: 0.16),
                border: Border.all(
                  color: (done ? AppColors.neonGreen : c).withValues(alpha: 0.7),
                ),
              ),
              child: Icon(
                done ? Icons.check_rounded : _rewardIcon(item),
                size: 20,
                color: done ? AppColors.neonGreen : c,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$amount',
              style: AppTheme.cardTitle.copyWith(
                fontSize: 20,
                color: AppColors.primaryText,
                height: 1.0,
              ),
            ),
            Text(
              unit,
              style: AppTheme.label.copyWith(color: AppColors.secondaryText),
            ),
            if (today) ...[
              const SizedBox(height: 6),
              StatBadge(isEn ? 'TODAY' : 'BUGÜN', color: AppColors.lavaGlow),
            ],
          ],
        ),
      ),
    );
  }

  Widget _chestTile(DailyRewardItem item,
      {required bool isEn, required int state}) {
    final bool done = state == 0;
    final bool today = state == 1;
    const Color c = AppColors.rarePurple;

    return Opacity(
      opacity: done ? 0.6 : 1,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              c.withValues(alpha: today ? 0.38 : 0.22),
              const Color(0xFF16121C),
            ],
          ),
          border: Border.all(
            color: today ? AppColors.lavaOrange : c.withValues(alpha: 0.7),
            width: today ? 2 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: (today ? AppColors.lavaOrange : c).withValues(alpha: 0.35),
              blurRadius: 18,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: c.withValues(alpha: 0.2),
                border: Border.all(color: c),
              ),
              child: Icon(
                done ? Icons.check_rounded : Icons.inventory_2_rounded,
                color: done ? AppColors.neonGreen : c,
                size: 30,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEn ? 'DAY 7 · GRAND REWARD' : 'GÜN 7 · BÜYÜK ÖDÜL',
                    style: AppTheme.label.copyWith(
                      color: c,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  Text(
                    isEn ? item.labelEn : item.labelTr,
                    style: AppTheme.cardTitle.copyWith(fontSize: 20),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.monetization_on_rounded,
                          size: 14, color: AppColors.goldText),
                      const SizedBox(width: 3),
                      Text('${item.gold}',
                          style: AppTheme.label.copyWith(
                              color: AppColors.goldText,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(width: 10),
                      const Icon(Icons.diamond_rounded,
                          size: 14, color: AppColors.cyanText),
                      const SizedBox(width: 3),
                      Text('${item.gems}',
                          style: AppTheme.label.copyWith(
                              color: AppColors.cyanText,
                              fontWeight: FontWeight.w800)),
                    ],
                  ),
                ],
              ),
            ),
            if (today) StatBadge(isEn ? 'TODAY' : 'BUGÜN', color: AppColors.lavaGlow),
          ],
        ),
      ),
    );
  }
}
