import '../audio/audio_service.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../analytics/analytics_service.dart';
import '../../core/utils/log.dart';

class AdService {
  static final AdService instance = AdService._internal();
  AdService._internal();

  bool _isInitialized = false;
  InterstitialAd? _interstitialAd;
  bool _isInterstitialLoading = false;
  RewardedAd? _rewardedAd;
  bool _isRewardedLoading = false;

  // Geçiş reklamı kuralları: en çok 3 dakikada bir, ilk oturumda hiç gösterilmez
  DateTime? _lastInterstitialShownAt;
  bool _isFirstSession = true;
  static const Duration _interstitialCooldown = Duration(minutes: 3);

  // GERÇEK REKLAM BİRİMİ ID'LERİ
  static const String _prodAndroidBannerId = 'ca-app-pub-8174961205373924/5366016780';
  static const String _prodAndroidInterstitialId = 'ca-app-pub-8174961205373924/6379715559';
  static const String _prodAndroidRewardedId = 'ca-app-pub-8174961205373924/7633087478';
  static const String _prodiOSBannerId = '';
  static const String _prodiOSInterstitialId = '';
  static const String _prodiOSRewardedId = '';

  // Google Resmi Test Reklam ID'leri
  static const String _testAndroidBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testAndroidInterstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const String _testAndroidRewardedId = 'ca-app-pub-3940256099942544/5224354917';
  static const String _testiOSBannerId = 'ca-app-pub-3940256099942544/2934735716';
  static const String _testiOSInterstitialId = 'ca-app-pub-3940256099942544/4411468910';
  static const String _testiOSRewardedId = 'ca-app-pub-3940256099942544/1712485313';

  static String get bannerAdUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) {
      return (kReleaseMode && _prodAndroidBannerId.isNotEmpty)
          ? _prodAndroidBannerId
          : _testAndroidBannerId;
    } else if (Platform.isIOS) {
      return (kReleaseMode && _prodiOSBannerId.isNotEmpty)
          ? _prodiOSBannerId
          : _testiOSBannerId;
    }
    return '';
  }

  static String get interstitialAdUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) {
      return (kReleaseMode && _prodAndroidInterstitialId.isNotEmpty)
          ? _prodAndroidInterstitialId
          : _testAndroidInterstitialId;
    } else if (Platform.isIOS) {
      return (kReleaseMode && _prodiOSInterstitialId.isNotEmpty)
          ? _prodiOSInterstitialId
          : _testiOSInterstitialId;
    }
    return '';
  }

  static String get rewardedAdUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) {
      return (kReleaseMode && _prodAndroidRewardedId.isNotEmpty)
          ? _prodAndroidRewardedId
          : _testAndroidRewardedId;
    } else if (Platform.isIOS) {
      return (kReleaseMode && _prodiOSRewardedId.isNotEmpty)
          ? _prodiOSRewardedId
          : _testiOSRewardedId;
    }
    return '';
  }

  bool get isRewardedReady => _rewardedAd != null;

  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int sessions = (prefs.getInt('app_session_count') ?? 0) + 1;
      await prefs.setInt('app_session_count', sessions);
      _isFirstSession = sessions <= 1;
    } catch (e) { logError('ad_service', e); }

    if (kIsWeb) return;
    if (!Platform.isAndroid && !Platform.isIOS) return;

    try {
      // Avrupa (EEA) GDPR / UMP reklam onay akışı
      final params = ConsentRequestParameters();
      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () {
          ConsentForm.loadAndShowConsentFormIfRequired((FormError? formError) {
            if (formError != null) {
              debugPrint('UMP ConsentForm error: ${formError.message}');
            }
          });
        },
        (FormError error) {
          debugPrint('UMP ConsentInfo error: ${error.message}');
        },
      );

      await MobileAds.instance.initialize();
      _isInitialized = true;
      loadInterstitialAd();
      loadRewardedAd();
    } catch (e) {
      debugPrint('AdMob initialization error: $e');
    }
  }

  BannerAd? createBannerAd({
    required void Function(Ad) onAdLoaded,
    required void Function(Ad, LoadAdError) onAdFailedToLoad,
    AdSize adSize = AdSize.banner,
  }) {
    if (!_isInitialized || bannerAdUnitId.isEmpty) return null;

    final bannerAd = BannerAd(
      adUnitId: bannerAdUnitId,
      size: adSize,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: onAdFailedToLoad,
      ),
    );

    bannerAd.load();
    return bannerAd;
  }

  void loadInterstitialAd() {
    if (!_isInitialized || _isInterstitialLoading || interstitialAdUnitId.isEmpty) return;
    _isInterstitialLoading = true;

    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialLoading = false;
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
          _isInterstitialLoading = false;
          debugPrint('Interstitial ad failed to load: $error');
        },
      ),
    );
  }

  /// Kural: İlk oturumda hiç gösterilmez; en çok 3 dakikada bir gösterilir.
  void showInterstitialAd({VoidCallback? onDismissed}) {
    if (_isFirstSession) {
      onDismissed?.call();
      return;
    }
    if (_lastInterstitialShownAt != null &&
        DateTime.now().difference(_lastInterstitialShownAt!) < _interstitialCooldown) {
      onDismissed?.call();
      return;
    }

    if (_interstitialAd != null) {
      _lastInterstitialShownAt = DateTime.now();
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (_) => AudioService().setAdVisible(true),
        onAdDismissedFullScreenContent: (ad) {
          AudioService().setAdVisible(false);
          ad.dispose();
          _interstitialAd = null;
          loadInterstitialAd();
          onDismissed?.call();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          AudioService().setAdVisible(false);
          ad.dispose();
          _interstitialAd = null;
          loadInterstitialAd();
          onDismissed?.call();
        },
      );
      _interstitialAd!.show();
    } else {
      loadInterstitialAd();
      onDismissed?.call();
    }
  }

  /// Ödüllü (Rewarded) Reklam Yükle
  void loadRewardedAd() {
    if (!_isInitialized || _isRewardedLoading || rewardedAdUnitId.isEmpty) return;
    _isRewardedLoading = true;

    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedLoading = false;
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
          _isRewardedLoading = false;
          debugPrint('Rewarded ad failed to load: $error');
        },
      ),
    );
  }

  /// Ödüllü (Rewarded) Reklam Göster (isteyene: canlanma, 2x altın, enerji, seri kurtarma)
  void showRewardedAd({
    required String placement,
    required VoidCallback onRewarded,
    VoidCallback? onUnavailable,
  }) {
    if (_rewardedAd != null) {
      bool rewarded = false;
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (_) => AudioService().setAdVisible(true),
        onAdDismissedFullScreenContent: (ad) {
          AudioService().setAdVisible(false);
          ad.dispose();
          _rewardedAd = null;
          loadRewardedAd();
          if (rewarded) {
            AnalyticsService.instance.logRewardedAdWatch(placement);
            onRewarded();
          }
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          AudioService().setAdVisible(false);
          ad.dispose();
          _rewardedAd = null;
          loadRewardedAd();
          onUnavailable?.call();
        },
      );
      _rewardedAd!.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
          rewarded = true;
        },
      );
    } else {
      loadRewardedAd();
      // Debug modda geliştirme/test kolaylığı için ödülü doğrudan ver
      if (kDebugMode) {
        AnalyticsService.instance.logRewardedAdWatch('${placement}_debug');
        onRewarded();
      } else {
        onUnavailable?.call();
      }
    }
  }
}
