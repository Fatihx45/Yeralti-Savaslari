import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';

/// Merkezi analitik ve çökme raporlama servisi.
/// Firebase Analytics / Crashlytics eklendiğinde yalnızca bu sınıfın içi bağlanır.
class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      recordError(details.exception, details.stack, fatal: true);
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      recordError(error, stack, fatal: true);
      return true;
    };

    logEvent('app_open');
  }

  void logEvent(String name, {Map<String, Object?> parameters = const {}}) {
    if (kDebugMode) {
      dev.log(
        '[Analytics] $name ${parameters.isEmpty ? '' : parameters}',
        name: 'AnalyticsService',
      );
    }
  }

  void recordError(Object error, StackTrace? stack, {bool fatal = false}) {
    if (kDebugMode) {
      dev.log(
        '[Crash${fatal ? ' FATAL' : ''}] $error',
        name: 'AnalyticsService',
        error: error,
        stackTrace: stack,
      );
    }
  }

  // Standart oyun olayları
  void logTutorialStep(int step, String stepName) =>
      logEvent('tutorial_step', parameters: {'step': step, 'name': stepName});

  void logTutorialComplete() => logEvent('tutorial_complete');

  void logStageStart(int stage) =>
      logEvent('stage_start', parameters: {'stage': stage});

  void logStageComplete(int stage, int goldEarned) => logEvent(
        'stage_complete',
        parameters: {'stage': stage, 'gold': goldEarned},
      );

  void logStageFail(int stage) =>
      logEvent('stage_fail', parameters: {'stage': stage});

  void logUpgradeBuy(String upgradeId, int level) => logEvent(
        'upgrade_buy',
        parameters: {'upgrade_id': upgradeId, 'level': level},
      );

  void logRewardedAdWatch(String placement) =>
      logEvent('ad_rewarded_watch', parameters: {'placement': placement});

  void logDailyRewardClaim(int day, {bool rescued = false}) => logEvent(
        'daily_reward_claim',
        parameters: {'day': day, 'rescued': rescued},
      );
}
