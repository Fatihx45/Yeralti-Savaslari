import 'package:derin_kazi/features/mining/domain/models/tile_model.dart';
import 'package:derin_kazi/core/audio/audio_service.dart';
import 'package:derin_kazi/features/mining/application/game_notifier.dart';
import 'package:derin_kazi/features/mining/domain/models/grid_model.dart';
import 'package:derin_kazi/features/mining/domain/services/grid_generator.dart';
import 'package:derin_kazi/features/mining/presentation/painters/tile_grid_painter.dart';
import 'package:derin_kazi/features/mining/presentation/screens/mining_screen.dart';
import 'package:derin_kazi/features/mining/presentation/screens/stage_select_screen.dart';
import 'package:derin_kazi/features/mining/presentation/screens/forge_screen.dart';
import 'package:derin_kazi/features/mining/presentation/screens/weapon_shop_screen.dart';
import 'package:derin_kazi/features/multiplayer/presentation/screens/main_menu_screen.dart';
import 'package:derin_kazi/features/mining/presentation/widgets/mining_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    AudioService.isTestMode = true;
    SharedPreferences.setMockInitialValues({});
  });
  test('Turning reuses the terrain, but new tiles invalidate it', () {
    final grid = GridGenerator.generateStage(seed: 24);
    final old = TileGridPainter(grid: grid, terrain: true);
    expect(
      TileGridPainter(
        grid: grid.copyWith(playerFacing: PlayerDirection.left),
        terrain: true,
      ).shouldRepaint(old),
      isFalse,
    );
    expect(
      TileGridPainter(
        grid: grid.copyWith(tiles: List.of(grid.tiles)),
        terrain: true,
      ).shouldRepaint(old),
      isTrue,
    );
    expect(
      TileGridPainter(
        grid: grid,
        swing: .5,
      ).shouldRepaint(TileGridPainter(grid: grid)),
      isTrue,
    );
  });
  testWidgets(
    'Rapid mining updates the swing without blocking inputs and reactions expire',
    (tester) async {
      final scope = ProviderContainer();
      final game = scope.read(gameNotifierProvider.notifier);
      await tester.pump();
      final grid = GridGenerator.generateStage(seed: 24);
      final cell = grid.targetCellPosition;
      final tiles = [
        for (final row in grid.tiles) [...row],
      ];
      tiles[cell.row][cell.col] = const TileModel(
        id: 'test-rock',
        type: TileType.rock,
        maxHp: 1000,
        currentHp: 1000,
      );
      game.state = game.state.copyWith(
        grid: grid.copyWith(tiles: tiles, enemies: []),
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: scope,
          child: const MaterialApp(home: MiningGridView()),
        ),
      );
      for (int i = 0; i < 3; i++) {
        final hp = game.state.grid.tiles[cell.row][cell.col].currentHp;
        game.digTargetTile();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 70));
        expect(
          game.state.grid.tiles[cell.row][cell.col].currentHp,
          lessThan(hp),
        );
        final painters = tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((w) => w.painter)
            .whereType<TileGridPainter>();
        expect(painters.any((p) => p.swing > 0), isTrue);
      }
      game.sendReaction('💎');
      await tester.pump(const Duration(seconds: 1));
      game.sendReaction('💎');
      await tester.pump(const Duration(milliseconds: 1100));
      expect(game.state.activeReactionEmoji, '💎');
      await tester.pump(const Duration(seconds: 1));
      expect(game.state.activeReactionEmoji, isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      scope.dispose();
    },
  );
  for (final size in [const Size(640, 320), const Size(915, 412)]) {
    for (final screen in const <Widget>[
      MainMenuScreen(),
      StageSelectScreen(),
      MiningScreen(),
      ForgeScreen(),
      WeaponShopScreen(),
    ]) {
      testWidgets('${screen.runtimeType} fits $size', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        final scope = ProviderContainer();

        final game = scope.read(gameNotifierProvider.notifier);
        await tester.pump();
        if (size.width > 700) game.setLanguage('en');
        if (screen is StageSelectScreen) {
          game.state = game.state.copyWith(
            player: game.state.player.copyWith(unlockedStage: 498),
          );
        }
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: scope,
            child: MaterialApp(home: screen),
          ),
        );
        await tester.pump(const Duration(milliseconds: 80));
        if (screen is StageSelectScreen) {
          expect(find.text('498'), findsOneWidget);
        }
        if (screen is MiningScreen) {
          expect(find.byType(MiningGridView), findsOneWidget);
          expect(
            tester.getRect(find.byType(MiningGridView)),
            Offset.zero & size,
          );
          final fire = find.text(size.width > 700 ? 'FIRE' : 'ATEŞ ET');
          expect(fire, findsOneWidget);
          final ammo = game.state.player.currentAmmo;
          await tester.tap(fire);
          expect(game.state.player.currentAmmo, ammo - 1);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));
          final painters = tester
              .widgetList<CustomPaint>(find.byType(CustomPaint))
              .map((w) => w.painter)
              .whereType<TileGridPainter>();
          expect(painters.any((p) => p.recoil > 0), isTrue);
          game.startTeamMiningStage(10);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 160));
          expect(game.state.grid.otherPlayers, isNotEmpty);
          game.startBattleRoyaleMatch();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 160));
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 2));
        scope.dispose();
      });
    }
  }
}
