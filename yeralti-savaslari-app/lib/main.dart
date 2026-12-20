import 'core/audio/audio_service.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/ads/ad_service.dart';
import 'core/analytics/analytics_service.dart';
import 'core/notifications/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AudioService().initialize();
  AppTheme.registerFontLicenses();
  await AnalyticsService.instance.init();
  await AdService.instance.initialize();
  await NotificationService.instance.init();
  // Reklam SDK'sı açılışı bekletmesin diye await edilmez
  unawaited(AdService.instance.initialize());

  // Oyunu telefonlarda otomatik olarak yatay (Landscape) moda kitle
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Tam ekran oyun deneyimi (Notch & Immersive Mode)
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(
    const ProviderScope(
      child: DerinKaziApp(),
    ),
  );
}

class DerinKaziApp extends StatelessWidget {
  const DerinKaziApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yeraltı Savaşları',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
