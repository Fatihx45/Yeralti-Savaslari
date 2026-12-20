import 'package:derin_kazi/core/audio/audio_service.dart';
import 'package:derin_kazi/core/widgets/cave_scaffold.dart';
import 'package:derin_kazi/core/theme/app_theme.dart';
import 'package:derin_kazi/features/mining/application/game_notifier.dart';
import 'package:derin_kazi/features/multiplayer/presentation/screens/main_menu_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:derin_kazi/features/ai_team/presentation/screens/team_lobby_screen.dart';
import 'package:derin_kazi/features/quests/presentation/widgets/quest_dialog.dart';
import 'package:derin_kazi/features/mining/presentation/screens/weapon_shop_screen.dart';
import 'package:derin_kazi/features/mining/presentation/screens/forge_screen.dart';
import 'package:derin_kazi/features/friends/presentation/screens/friends_screen.dart';
import 'package:derin_kazi/features/cosmetics/presentation/screens/cosmetics_screen.dart';

void main() {
  const pages = [
    ('Ekip Kazısı', 'Team Dig', TeamLobbyScreen),
    ('Görevler', 'Quests', QuestDialog),
    ('Mağaza', 'Shop', WeaponShopScreen),
    ('Atölye', 'Forge', ForgeScreen),
    ('Arkadaş', 'Friends', FriendsScreen),
    ('Kostüm', 'Skins', CosmeticsScreen),
  ];
  for (final size in const [
    Size(568, 320),
    Size(640, 360),
    Size(800, 360),
    Size(873, 393),
    Size(915, 412),
    Size(1024, 600),
  ]) {
    for (final lang in ['tr', 'en']) {
      for (final page in pages) {
        final label = lang == 'tr' ? page.$1 : page.$2;
        testWidgets('$label $size', (tester) async {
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
          tester.view.padding = FakeViewPadding(
            left: size.width == 873 ? 34 : 0,
          );
          addTearDown(tester.view.reset);
          final scope = ProviderContainer();
          try {
            final game = scope.read(gameNotifierProvider.notifier);
            await tester.pump();
            game.setLanguage(lang);
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: scope,
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.darkTheme,
                  home: const MainMenuScreen(banner: SizedBox(height: 50)),
                ),
              ),
            );
            await tester.pump(const Duration(milliseconds: 200));
            await tester.tap(find.text(label));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 550));
            await tester.pump(const Duration(milliseconds: 200));
            expect(find.byType(page.$3), findsOneWidget);
            if (size.width == 873) {
              if (page.$3 == QuestDialog) {
                expect(
                  find.byType(FilledButton).hitTestable().evaluate().length,
                  greaterThanOrEqualTo(4),
                );
              }
              if (page.$3 == WeaponShopScreen || page.$3 == ForgeScreen) {
                final cards = find.descendant(
                  of: find.byType(page.$3),
                  matching: find.byType(GlassPanel),
                );
                final visible = cards
                    .evaluate()
                    .map(
                      (element) =>
                          tester.getRect(find.byWidget(element.widget)),
                    )
                    .where(
                      (rect) => rect.top >= 0 && rect.bottom <= size.height,
                    )
                    .toList();
                expect(visible.length, greaterThanOrEqualTo(4));
                expect(visible.first.top, visible[1].top);
              }
            }
            if (page.$3 == CosmeticsScreen) {
              for (final skin in availableSkins) {
                expect(
                  find.text(skinName(skin, lang == 'en')).last.hitTestable(),
                  findsOneWidget,
                );
              }
            }
            if (page.$3 == TeamLobbyScreen) {
              expect(find.byType(GlowButton).hitTestable(), findsWidgets);
              expect(find.byType(Slider).hitTestable(), findsOneWidget);
              await tester.drag(find.byType(Slider), const Offset(330, 0));
              await tester.pump();
            }
            if (page.$3 == FriendsScreen ||
                page.$3 == ForgeScreen ||
                page.$3 == WeaponShopScreen) {
              final tabs = find.byType(Tab);
              for (int i = 1; i < tabs.evaluate().length; i++) {
                await tester.tap(tabs.at(i));
                await tester.pump();
                await tester.pump(const Duration(milliseconds: 500));
                await tester.pump(const Duration(milliseconds: 400));
                if (page.$3 == FriendsScreen && i == 1) {
                  await tester.showKeyboard(find.byType(TextField));
                  tester.view.viewInsets = FakeViewPadding(
                    bottom: size.height * .65,
                  );
                  await tester.pump();
                  tester.view.resetViewInsets();
                  await tester.pump();
                }
              }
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
