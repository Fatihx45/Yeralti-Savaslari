import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../core/utils/log.dart';

/// Uygulama arka planda / kapalıyken gelen Firebase push bildirimlerini karşılar.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (e) { logError('notification_service', e); }
}

class _SmartReminderTemplate {
  final int dayOffset;
  final int hour;
  final int minute;
  final String titleTr;
  final String bodyTr;
  final String titleEn;
  final String bodyEn;

  const _SmartReminderTemplate({
    required this.dayOffset,
    required this.hour,
    required this.minute,
    required this.titleTr,
    required this.bodyTr,
    required this.titleEn,
    required this.bodyEn,
  });
}

/// Akıllı 7 günlük kişiselleştirilmiş yerel bildirim + Firebase Cloud Messaging (FCM) servisi.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int _baseSmartId = 2000;
  static const String _channelId = 'yeralti_daily_reminders';
  static const String _channelName = 'Yeraltı Savaşları Bildirimleri';
  static const String _channelDesc =
      'Firebase duyuruları ve günlük maden hatırlatmaları';
  static const String _globalTopic = 'all_players';

  static const List<_SmartReminderTemplate> _sevenDayTemplates = [
    _SmartReminderTemplate(
      dayOffset: 1,
      hour: 19,
      minute: 30,
      titleTr: 'Yeraltı Savaşları',
      bodyTr: '{name}bugün Yeraltı Savaşları\'na girdin mi? Madende seni bekleyen sandıklar var.',
      titleEn: 'Underground Wars',
      bodyEn: '{name}did you enter Underground Wars today? Chests are waiting in the mine.',
    ),
    _SmartReminderTemplate(
      dayOffset: 2,
      hour: 18,
      minute: 30,
      titleTr: 'Günlük Ödülün Hazır!',
      bodyTr: 'Serini bozmadan bugünkü giriş ödülünü kap ve kazmaya devam et.',
      titleEn: 'Daily Reward Ready!',
      bodyEn: 'Keep your streak alive and claim today\'s login reward.',
    ),
    _SmartReminderTemplate(
      dayOffset: 3,
      hour: 20,
      minute: 0,
      titleTr: 'Yeni Bölüm Seni Bekliyor',
      bodyTr: 'Bir sonraki derinliğe inip yeni biyomları ve hazineleri keşfet!',
      titleEn: 'Next Stage Awaits',
      bodyEn: 'Descend to the next depth and uncover new biomes and treasures!',
    ),
    _SmartReminderTemplate(
      dayOffset: 4,
      hour: 19,
      minute: 0,
      titleTr: 'Haftalık Görevlerini Kontrol Et',
      bodyTr: 'Tamamlanmaya yakın görevlerin var. Ödüllerini toplamayı unutma!',
      titleEn: 'Check Your Weekly Quests',
      bodyEn: 'You have quests close to completion. Don\'t forget your rewards!',
    ),
    _SmartReminderTemplate(
      dayOffset: 5,
      hour: 19,
      minute: 30,
      titleTr: 'Derinliklerde Boss Kıpırdanıyor',
      bodyTr: '{name}kazmanı ve silahını kuşan, yeni bir boss savaşı seni bekliyor!',
      titleEn: 'A Boss Stirs Below',
      bodyEn: '{name}grab your pickaxe and weapon, a boss fight awaits!',
    ),
    _SmartReminderTemplate(
      dayOffset: 6,
      hour: 18,
      minute: 30,
      titleTr: 'Atölyede Güçlenme Zamanı',
      bodyTr: 'Kazman bir sonraki yükseltmeye çok yakın. Kısa bir tur atıp güçlen!',
      titleEn: 'Time to Upgrade',
      bodyEn: 'Your pickaxe is close to the next upgrade. Jump in for a quick run!',
    ),
    _SmartReminderTemplate(
      dayOffset: 7,
      hour: 19,
      minute: 0,
      titleTr: 'Maden Sessizleşti...',
      bodyTr: '{name}geri dön, yeraltında keşfedilmeyi bekleyen yeni hazineler var!',
      titleEn: 'The Mine Misses You...',
      bodyEn: '{name}come back, hidden treasures are waiting underground!',
    ),
  ];

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _firebaseReady = false;
  String _lastLang = 'tr';
  String? _lastPlayerName;

  Future<void> init({String languageCode = 'tr'}) async {
    if (_initialized || kIsWeb) return;
    if (!Platform.isAndroid && !Platform.isIOS) return;

    try {
      tz.initializeTimeZones();

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      await _plugin.initialize(
        const InitializationSettings(android: androidInit, iOS: iosInit),
      );

      // İlk açılışta (oyuncu daha oyunu görmeden) izin isteme; 2. oturumda iste
      final prefs = await SharedPreferences.getInstance();
      final int sessions = prefs.getInt('app_session_count') ?? 1;
      if (Platform.isAndroid && sessions >= 2) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidImpl?.requestNotificationsPermission();
      }

      _initialized = true;
      _lastLang = languageCode;
      await _initFirebaseMessaging();
      await scheduleSmart7DaySequence(languageCode: languageCode);
    } catch (e) {
      debugPrint('NotificationService init error: $e');
    }
  }

  Future<void> _initFirebaseMessaging() async {
    try {
      await Firebase.initializeApp();
      _firebaseReady = true;

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      await messaging.subscribeToTopic(_globalTopic);

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final notification = message.notification;
        if (notification == null) return;
        _showForegroundNotification(
          title: notification.title ?? 'Yeraltı Savaşları',
          body: notification.body ?? '',
        );
      });

      final token = await messaging.getToken();
      if (kDebugMode && token != null) {
        debugPrint('[FCM Token] $token');
      }
    } catch (e) {
      _firebaseReady = false;
      debugPrint('Firebase Messaging init skipped/error: $e');
    }
  }

  Future<void> _showForegroundNotification({
    required String title,
    required String body,
  }) async {
    if (!_initialized) return;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }

  /// Ayarlar ekranındaki anahtarlara göre bildirimleri (7 günlük yerel + FCM konusu) aç/kapa
  Future<void> syncSettings({
    required bool enabled,
    required String languageCode,
    String? playerName,
  }) async {
    _lastLang = languageCode;
    if (playerName != null && playerName.trim().isNotEmpty) {
      _lastPlayerName = playerName.trim();
    }
    if (!_initialized) return;

    if (enabled) {
      await scheduleSmart7DaySequence(
        languageCode: _lastLang,
        playerName: _lastPlayerName,
      );
      if (_firebaseReady) {
        await FirebaseMessaging.instance.subscribeToTopic(_globalTopic);
      }
    } else {
      await cancelAll();
      if (_firebaseReady) {
        await FirebaseMessaging.instance.unsubscribeFromTopic(_globalTopic);
      }
    }
  }

  /// Uygulama açıldığında eski kuyruğu sıfırlar ve yarından itibaren 7 gün boyunca
  /// her gün farklı, kişiselleştirilmiş (oyuncu isimli) 1 bildirim planlar.
  Future<void> scheduleSmart7DaySequence({
    required String languageCode,
    String? playerName,
  }) async {
    _lastLang = languageCode;
    if (playerName != null && playerName.trim().isNotEmpty) {
      _lastPlayerName = playerName.trim();
    }
    if (!_initialized) return;

    // Eski 7 günlük bildirimleri temizle (bugün zaten girdiği için bugün tekrar gitmez)
    for (int i = 1; i <= _sevenDayTemplates.length; i++) {
      await _plugin.cancel(_baseSmartId + i);
    }

    final bool isEn = languageCode == 'en';
    final String namePrefix =
        (_lastPlayerName != null && _lastPlayerName!.isNotEmpty)
            ? '${_lastPlayerName!}, '
            : '';

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );

    final now = tz.TZDateTime.now(tz.local);

    for (final tpl in _sevenDayTemplates) {
      final targetDate = now.add(Duration(days: tpl.dayOffset));
      final scheduled = tz.TZDateTime(
        tz.local,
        targetDate.year,
        targetDate.month,
        targetDate.day,
        tpl.hour,
        tpl.minute,
      );

      final String title = isEn ? tpl.titleEn : tpl.titleTr;
      final String rawBody = isEn ? tpl.bodyEn : tpl.bodyTr;
      final String body = rawBody.replaceAll('{name}', namePrefix);

      try {
        await _plugin.zonedSchedule(
          _baseSmartId + tpl.dayOffset,
          title,
          body,
          scheduled,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (e) {
        debugPrint('NotificationService schedule day ${tpl.dayOffset} error: $e');
      }
    }
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }
}
