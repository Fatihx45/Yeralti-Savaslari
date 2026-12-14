import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/ads/ad_service.dart';
import '../../core/analytics/analytics_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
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

    return ForgeDialog(
      accentColor: AppColors.goldText,
      title: isEn ? 'DAILY REWARDS' : 'GÜNLÜK GİRİŞ ÖDÜLÜ',
      icon: Icons.calendar_month_rounded,
      maxWidth: 500,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: AppTheme.spaceSM,
            runSpacing: AppTheme.spaceSM,
            alignment: WrapAlignment.center,
            children: kDailyRewards.map((item) {
              final bool isToday = item.day == rewardState.currentStreak;
              final bool isPast = item.day < rewardState.currentStreak;
              return Container(
                width: item.isSpecial ? 132 : 84,
                padding: const EdgeInsets.all(AppTheme.spaceSM),
                decoration: BoxDecoration(
                  color: isToday ? AppColors.panelBox : AppColors.hudPanel,
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                  border: Border.all(
                    color: isToday
                        ? AppColors.lavaOrange
                        : (item.isSpecial ? AppColors.rarePurple : AppColors.outline),
                    width: isToday ? 2 : 1,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isEn ? 'DAY ${item.day}' : 'GÜN ${item.day}',
                      style: AppTheme.label.copyWith(
                        color: isToday ? AppColors.lavaGlow : AppColors.secondaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Icon(
                      isPast
                          ? Icons.check_circle_rounded
                          : (item.isSpecial
                              ? Icons.inventory_2_rounded
                              : (item.gems > 0
                                  ? Icons.diamond_rounded
                                  : Icons.monetization_on_rounded)),
                      size: 20,
                      color: isPast
                          ? AppColors.neonGreen
                          : (item.isSpecial
                              ? AppColors.rarePurple
                              : (item.gems > 0
                                  ? AppColors.cyanText
                                  : AppColors.goldText)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isEn ? item.labelEn : item.labelTr,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.label.copyWith(
                        color: AppColors.primaryText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          if (rewardState.canRescueStreak) ...[
            const SizedBox(height: AppTheme.spaceMD),
            Text(
              isEn
                  ? 'You missed yesterday! Watch a short ad to keep your streak.'
                  : 'Dünü kaçırdın! Serini korumak için kısa bir ödüllü reklam izleyebilirsin.',
              textAlign: TextAlign.center,
              style: AppTheme.label.copyWith(color: AppColors.lavaGlow),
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
          ForgePrimaryButton(
            label: isEn ? 'CLAIM' : 'ÖDÜLÜ AL',
            expand: false,
            minHeight: 40,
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
}
