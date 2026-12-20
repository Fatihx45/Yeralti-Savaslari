import 'package:derin_kazi/core/audio/audio_service.dart';
import 'package:derin_kazi/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:derin_kazi/features/onboarding/presentation/screens/username_screen.dart';
import 'package:derin_kazi/features/multiplayer/presentation/screens/main_menu_screen.dart';
import 'package:derin_kazi/features/splash/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => AudioService.isTestMode = true);

  for (final seen in [false, true]) {
    testWidgets('First launch respects completed introduction: $seen', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        if (seen) 'has_seen_onboarding': true,
        'daily_reward_last_claim_ymd': DateTime.now()
            .toIso8601String()
            .split('T')
            .first,
        'daily_reward_streak': 1,
      });
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(640, 360);
      addTearDown(tester.view.reset);
      final container = ProviderContainer();
      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: SplashScreen()),
          ),
        );
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(
          find.byType(seen ? MainMenuScreen : OnboardingScreen),
          findsOneWidget,
        );
        if (!seen) {
          final introduction = find.byType(OnboardingScreen);
          expect(introduction, findsOneWidget);
          for (var page = 0; page < 3; page++) {
            await tester.tap(
              find.text('Next').evaluate().isNotEmpty
                  ? find.text('Next')
                  : find.text('İleri'),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 500));
          }
          await tester.tap(
            find.text('Start adventure').evaluate().isNotEmpty
                ? find.text('Start adventure')
                : find.text('Maceraya başla'),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
          expect(find.byType(UsernameScreen), findsOneWidget);
          await tester.enterText(find.byType(TextField), 'Miner123');
          await tester.tap(
            find.text('Start game').evaluate().isNotEmpty
                ? find.text('Start game')
                : find.text('Oyuna başla'),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
          await tester.pump(const Duration(milliseconds: 600));
          expect(find.byType(MainMenuScreen), findsOneWidget);
          expect(
            (await SharedPreferences.getInstance()).getBool(
              'has_seen_onboarding',
            ),
            true,
          );
        }
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
      }
    });
  }
}
