import 'package:derin_kazi/core/audio/audio_service.dart';
import 'package:derin_kazi/core/theme/app_theme.dart';
import 'package:derin_kazi/features/mining/application/game_notifier.dart';
import 'package:derin_kazi/features/multiplayer/presentation/screens/main_menu_screen.dart';
import 'package:derin_kazi/features/multiplayer/presentation/widgets/main_menu_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final size in const [
    Size(568, 320),
    Size(640, 360),
    Size(800, 360),
    Size(873, 393),
    Size(915, 412),
    Size(1024, 600),
  ]) {
    for (final lang in ['tr', 'en']) {
      for (final ad in [0.0, 50.0]) {
        testWidgets('Menu $size $lang banner $ad', (tester) async {
          AudioService.isTestMode = true;
          SharedPreferences.setMockInitialValues({
            'daily_reward_last_claim_ymd': DateTime.now()
                .toIso8601String()
                .split('T')
                .first,
            'daily_reward_streak': 1,
          });
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          addTearDown(tester.view.reset);
          final scope = ProviderContainer();
          try {
            final game = scope.read(gameNotifierProvider.notifier);
            await tester.pump();
            game.setLanguage(lang);
            final inset = size.width == 873 ? 34.0 : 0.0;
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: scope,
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.darkTheme,
                  home: MediaQuery(
                    data: MediaQueryData(
                      size: size,
                      padding: EdgeInsets.only(left: inset),
                    ),
                    child: MainMenuScreen(
                      banner: SizedBox(width: 320, height: ad),
                    ),
                  ),
                ),
              ),
            );
            await tester.pump(const Duration(milliseconds: 200));
            final cards = find.byType(MainMenuActionButton);
            expect(cards, findsNWidgets(7));
            for (final element in cards.evaluate()) {
              final rect = tester.getRect(find.byWidget(element.widget));
              expect(rect.bottom, lessThanOrEqualTo(size.height - ad));
              expect(rect.height, greaterThanOrEqualTo(48));
            }
            expect(
              find
                  .text(lang == 'tr' ? 'Çok Oyunculu' : 'Multiplayer')
                  .hitTestable(),
              findsOneWidget,
            );
            for (final state in tester.stateList<ScrollableState>(
              find.byType(Scrollable),
            )) {
              expect(state.position.maxScrollExtent, closeTo(0, .01));
            }
          } finally {
            await tester.pumpWidget(const SizedBox.shrink());
            scope.dispose();
          }
        });
      }
    }
  }
}
