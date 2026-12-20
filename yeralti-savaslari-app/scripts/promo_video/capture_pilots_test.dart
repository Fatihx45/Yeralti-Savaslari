import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:derin_kazi/core/audio/audio_service.dart';
import 'package:derin_kazi/core/theme/app_theme.dart';
import 'package:derin_kazi/features/mining/application/game_notifier.dart';
import 'package:derin_kazi/features/mining/domain/models/player_state_model.dart';
import 'package:derin_kazi/features/mining/domain/services/grid_generator.dart';
import 'package:derin_kazi/features/mining/presentation/widgets/directional_pad.dart';
import 'package:derin_kazi/features/multiplayer/presentation/screens/main_menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int kFps = 60;
const Duration kFrameStep = Duration(microseconds: 16667);

Future<void> loadAppFonts() async {
  Future<void> loadOne(String family, String path) async {
    final file = File(path);
    if (!await file.exists()) return;
    final bytes = await file.readAsBytes();
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }

  await loadOne('Oswald', 'assets/fonts/Oswald.ttf');
  await loadOne('Rubik', 'assets/fonts/Rubik.ttf');
  const iconPaths = [
    r'C:\SRC\flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf',
    r'C:\src\flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf',
  ];
  for (final p in iconPaths) {
    if (await File(p).exists()) {
      await loadOne('MaterialIcons', p);
      break;
    }
  }
}

class CaptureSession {
  final WidgetTester tester;
  final ProviderContainer container;
  final GlobalKey boundaryKey;
  final Random botRng;
  final bool recordVideo;
  final double pixelRatio;
  final IOSink? eventSink;

  Process? _ffmpeg;
  int frame = 0;
  int segmentIndex = 0;
  int segmentFrame = 0;
  int videoWidth;
  int videoHeight;
  String currentScreen = 'main_menu';

  // Tarama istatistikleri
  int maxTilesBroken = 0;
  int startGold = 0;
  int maxGold = 0;
  int maxCombo = 0;
  int sfxCount = 0;
  int explosionCount = 0;
  int hitEnemyCount = 0;

  CaptureSession({
    required this.tester,
    required this.container,
    required this.boundaryKey,
    required this.botRng,
    required this.recordVideo,
    required this.pixelRatio,
    required this.videoWidth,
    required this.videoHeight,
    this.eventSink,
  });

  int get timeMs => (frame * 1000 / kFps).round();

  void logEvent(Map<String, dynamic> data) {
    final payload = <String, dynamic>{
      'frame': frame,
      'seg': segmentIndex,
      'seg_frame': segmentFrame,
      'time_ms': timeMs,
      ...data,
    };
    eventSink?.writeln(jsonEncode(payload));
  }

  Future<void> startSegment(String mp4Path, Size logicalSize) async {
    await stopSegment();
    tester.view.devicePixelRatio = pixelRatio;
    videoWidth = (logicalSize.width * pixelRatio).round();
    videoHeight = (logicalSize.height * pixelRatio).round();
    tester.view.physicalSize = Size(
      videoWidth.toDouble(),
      videoHeight.toDouble(),
    );
    await tester.pump(kFrameStep);
    segmentIndex++;
    segmentFrame = 0;

    logEvent({
      'type': 'segment_start',
      'file': mp4Path,
      'width': videoWidth,
      'height': videoHeight,
      'orientation': videoWidth > videoHeight ? 'landscape' : 'portrait',
    });

    if (recordVideo) {
      await tester.runAsync(() async {
        await File(mp4Path).parent.create(recursive: true);
        _ffmpeg = await Process.start('ffmpeg', [
          '-y',
          '-f',
          'rawvideo',
          '-pix_fmt',
          'rgba',
          '-s',
          '${videoWidth}x$videoHeight',
          '-r',
          '$kFps',
          '-i',
          '-',
          '-c:v',
          'libx264',
          '-pix_fmt',
          'yuv420p',
          '-preset',
          'fast',
          '-crf',
          '17',
          mp4Path,
        ]);
        _ffmpeg!.stderr.drain<void>();
      });
    }
  }

  Future<void> stopSegment() async {
    if (_ffmpeg != null) {
      final proc = _ffmpeg!;
      _ffmpeg = null;
      await tester.runAsync(() async {
        await proc.stdin.close();
        final code = await proc.exitCode;
        if (code != 0) {
          throw StateError('ffmpeg segment exited with code $code');
        }
      });
    }
  }

  void attachAudioHooks() {
    AudioService.onTestSfx = (soundName, gain) {
      sfxCount++;
      if (soundName.contains('explosion')) explosionCount++;
      if (soundName.contains('hit')) hitEnemyCount++;
      logEvent({'type': 'sfx', 'asset': soundName, 'gain': gain});
    };
    AudioService.onTestBgm = (scene, biome) {
      logEvent({'type': 'bgm', 'scene': scene, 'biome': biome});
    };
  }

  void detachAudioHooks() {
    AudioService.onTestSfx = null;
    AudioService.onTestBgm = null;
  }

  void recordStateSnapshot({bool force = false}) {
    final s = container.read(gameNotifierProvider);
    if (s.player.tilesBrokenTotal > maxTilesBroken) {
      maxTilesBroken = s.player.tilesBrokenTotal;
    }
    if (s.player.gold > maxGold) maxGold = s.player.gold;
    if (s.comboCount > maxCombo) maxCombo = s.comboCount;

    // Kazida kamera takibi icin her 3 karede, menulerde her 15 karede kaydet
    final int interval = currentScreen == 'mining' ? 3 : 15;
    if (force || frame % interval == 0) {
      logEvent({
        'type': 'state',
        'screen': currentScreen,
        'stage': s.grid.stage,
        'biome': s.grid.biomeName,
        'gold': s.player.gold,
        'gems': s.player.gems,
        'hp': s.player.hp,
        'max_hp': s.player.maxHp,
        'energy': s.player.energy,
        'ammo': s.player.currentAmmo,
        'tiles_broken': s.player.tilesBrokenTotal,
        'combo': s.comboCount,
        'enemies_alive': s.grid.enemies.where((e) => e.isAlive).length,
        'player_row': s.grid.playerPosition.row,
        'player_col': s.grid.playerPosition.col,
        'grid_rows': s.grid.rows,
        'grid_cols': s.grid.columns,
      });
    }
  }

  Future<void> captureOneFrame() async {
    recordStateSnapshot();
    if (recordVideo && _ffmpeg != null) {
      await tester.runAsync(() async {
        final boundary =
            boundaryKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: pixelRatio);
        final byteData = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        image.dispose();
        if (byteData != null) {
          _ffmpeg!.stdin.add(byteData.buffer.asUint8List());
        }
      });
    }
    frame++;
    segmentFrame++;
  }

  Future<void> waitMs(int ms) async {
    final frames = (ms * kFps / 1000).round().clamp(1, 6000);
    for (int i = 0; i < frames; i++) {
      await tester.pump(kFrameStep);
      await captureOneFrame();
    }
  }

  Offset _jitter(Offset center, {double maxPx = 4.0}) {
    final dx = (botRng.nextDouble() * 2 - 1) * maxPx;
    final dy = (botRng.nextDouble() * 2 - 1) * maxPx;
    return center + Offset(dx, dy);
  }

  Future<bool> humanTapFinder(
    Finder finder,
    String targetName, {
    int prePauseMs = 180,
    int holdMs = 75,
    int postPauseMs = 240,
  }) async {
    if (finder.evaluate().isEmpty) return false;
    if (prePauseMs > 0) {
      await waitMs(prePauseMs + botRng.nextInt(80));
    }
    final center = tester.getCenter(finder.first);
    final pos = _jitter(center);
    logEvent({
      'type': 'tap',
      'target': targetName,
      'x': (pos.dx * pixelRatio).round(),
      'y': (pos.dy * pixelRatio).round(),
    });
    final gesture = await tester.startGesture(pos);
    await waitMs(holdMs + botRng.nextInt(30));
    await gesture.up();
    if (postPauseMs > 0) {
      await waitMs(postPauseMs + botRng.nextInt(90));
    }
    return true;
  }

  Future<bool> humanHoldFinder(
    Finder finder,
    String targetName, {
    required int durationMs,
    int postPauseMs = 120,
  }) async {
    if (finder.evaluate().isEmpty) return false;
    final center = tester.getCenter(finder.first);
    final pos = _jitter(center, maxPx: 5.0);
    logEvent({
      'type': 'hold_start',
      'target': targetName,
      'x': (pos.dx * pixelRatio).round(),
      'y': (pos.dy * pixelRatio).round(),
    });
    final gesture = await tester.startGesture(pos);
    await waitMs(durationMs);
    await gesture.up();
    logEvent({
      'type': 'hold_end',
      'target': targetName,
      'x': (pos.dx * pixelRatio).round(),
      'y': (pos.dy * pixelRatio).round(),
    });
    if (postPauseMs > 0) {
      await waitMs(postPauseMs + botRng.nextInt(60));
    }
    return true;
  }

  Future<void> humanMoveDir(Offset dirUnit, {int holdMs = 260}) async {
    final pad = find.byType(DirectionalPad);
    if (pad.evaluate().isEmpty) return;
    final center = _jitter(tester.getCenter(pad.first), maxPx: 2.5);
    final target = center + dirUnit * 40.0;
    logEvent({
      'type': 'hold_start',
      'target': 'dpad',
      'x': (target.dx * pixelRatio).round(),
      'y': (target.dy * pixelRatio).round(),
    });
    final gesture = await tester.startGesture(center);
    await waitMs(40);
    await gesture.moveTo(target);
    await waitMs(holdMs + botRng.nextInt(70));
    await gesture.up();
    logEvent({
      'type': 'hold_end',
      'target': 'dpad',
      'x': (target.dx * pixelRatio).round(),
      'y': (target.dy * pixelRatio).round(),
    });
    await waitMs(80 + botRng.nextInt(50));
  }

  Future<void> close() async {
    detachAudioHooks();
    await stopSegment();
    if (eventSink != null) {
      await tester.runAsync(() async {
        await eventSink!.flush();
        await eventSink!.close();
      });
    }
  }
}

Future<CaptureSession> bootApp({
  required WidgetTester tester,
  required int seed,
  required Size initialLogicalSize,
  required double pixelRatio,
  required bool recordVideo,
  required PlayerStateModel initialPlayer,
  String? eventsPath,
}) async {
  tester.view.devicePixelRatio = pixelRatio;
  tester.view.physicalSize = Size(
    initialLogicalSize.width * pixelRatio,
    initialLogicalSize.height * pixelRatio,
  );

  AudioService.isTestMode = true;
  AudioService().resetForTest(seed: seed);
  GridGenerator.testSeedOverride = seed;
  GameNotifier.testRngSeed = seed;

  final now = DateTime.now();
  final ymd =
      '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  SharedPreferences.setMockInitialValues({
    'has_seen_onboarding': true,
    'interactive_tutorial_completed': true,
    'daily_reward_last_claim_ymd': ymd,
    'daily_reward_streak': 2,
    'derin_kazi_player_save_v1': jsonEncode(initialPlayer.toJson()),
  });

  final container = ProviderContainer();
  final boundaryKey = GlobalKey();

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: RepaintBoundary(
        key: boundaryKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: const MainMenuScreen(banner: SizedBox.shrink()),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 120));
  await tester.pump(const Duration(milliseconds: 120));

  IOSink? eventSink;
  if (eventsPath != null) {
    await tester.runAsync(() async {
      final f = File(eventsPath);
      await f.parent.create(recursive: true);
      eventSink = f.openWrite();
    });
  }

  final session = CaptureSession(
    tester: tester,
    container: container,
    boundaryKey: boundaryKey,
    botRng: Random(seed * 31 + 7),
    recordVideo: recordVideo,
    pixelRatio: pixelRatio,
    videoWidth: (initialLogicalSize.width * pixelRatio).round(),
    videoHeight: (initialLogicalSize.height * pixelRatio).round(),
    eventSink: eventSink,
  );
  session.startGold = container.read(gameNotifierProvider).player.gold;
  session.maxGold = session.startGold;
  session.attachAudioHooks();
  return session;
}

/// Pilot 1: Ana menu -> Magaza -> Ekip Kazisi -> Bolum Sec -> Kazi (kullanicinin istedigi akis)
Future<void> runPilot1Tour(CaptureSession s, String outDir) async {
  // Bolum 1: Dikey 1080x1920 menu turu
  await s.startSegment('$outDir/pilot1_seg1.mp4', const Size(450, 800));
  s.currentScreen = 'main_menu';
  s.recordStateSnapshot(force: true);
  await s.waitMs(950);

  // 1) Magaza
  await s.humanTapFinder(
    find.text('Mağaza'),
    'menu_shop',
    prePauseMs: 220,
    postPauseMs: 650,
  );
  s.currentScreen = 'weapon_shop';
  s.recordStateSnapshot(force: true);
  await s.waitMs(900);
  await s.humanTapFinder(
    find.text('Aletler'),
    'shop_tools_tab',
    prePauseMs: 180,
    postPauseMs: 850,
  );
  await s.humanTapFinder(
    find.byIcon(Icons.arrow_back_ios_new_rounded),
    'back_from_shop',
    prePauseMs: 180,
    postPauseMs: 420,
  );

  // 2) Ekip Kazisi
  s.currentScreen = 'main_menu';
  await s.humanTapFinder(
    find.text('Ekip Kazısı'),
    'menu_team',
    prePauseMs: 220,
    postPauseMs: 650,
  );
  s.currentScreen = 'team_lobby';
  s.recordStateSnapshot(force: true);
  await s.waitMs(1150);
  await s.humanTapFinder(
    find.byIcon(Icons.arrow_back_ios_new_rounded),
    'back_from_team',
    prePauseMs: 180,
    postPauseMs: 420,
  );

  // 3) Oyna -> Bolum Sec -> Devam et
  s.currentScreen = 'main_menu';
  await s.humanTapFinder(
    find.textContaining('Oyna:'),
    'menu_play',
    prePauseMs: 200,
    postPauseMs: 550,
  );
  s.currentScreen = 'stage_select';
  s.recordStateSnapshot(force: true);
  await s.waitMs(650);
  await s.humanTapFinder(
    find.textContaining('Devam et:'),
    'stage_continue',
    prePauseMs: 180,
    postPauseMs: 200,
  );

  // Bolum 2: Gercek yatay kazi ekrani (1920x1080 -> oyuncuya odakli 1080x1920)
  await s.startSegment('$outDir/pilot1_seg2.mp4', const Size(800, 450));
  s.currentScreen = 'mining';
  s.recordStateSnapshot(force: true);
  await s.waitMs(350);
  await _playMiningSequence(s, cycles: 5);
}

/// Pilot 2: 0. saniyede aksiyonla baslayan saf kazi/patlama/dusman anlari
Future<void> runPilot2PureMining(CaptureSession s, String outDir) async {
  // Kayda baslamadan once gercek dokunuslarla oyuna gir
  await s.humanTapFinder(
    find.textContaining('Oyna:'),
    'setup_play',
    prePauseMs: 60,
    postPauseMs: 120,
  );
  await s.humanTapFinder(
    find.textContaining('Devam et:'),
    'setup_continue',
    prePauseMs: 60,
    postPauseMs: 180,
  );

  // Tam oyunun icinde kaydi baslat (0. saniyede aksiyon)
  await s.startSegment('$outDir/pilot2_seg1.mp4', const Size(800, 450));
  s.currentScreen = 'mining';
  s.recordStateSnapshot(force: true);
  await s.waitMs(250);
  await _playMiningSequence(s, cycles: 7);
}

/// Pilot 3: Atolye'de ekipman yukseltip hemen kazida deneme
Future<void> runPilot3ForgeAndDig(CaptureSession s, String outDir) async {
  // Atolye ekranina gec, kaydi Atolye'de baslat
  await s.humanTapFinder(
    find.text('Atölye'),
    'setup_forge',
    prePauseMs: 60,
    postPauseMs: 180,
  );

  await s.startSegment('$outDir/pilot3_seg1.mp4', const Size(450, 800));
  s.currentScreen = 'forge';
  s.recordStateSnapshot(force: true);
  await s.waitMs(650);

  // Ilk yukselt butonuna dokun
  final upgradeBtn = find.textContaining('Yükselt');
  await s.humanTapFinder(
    upgradeBtn,
    'forge_upgrade',
    prePauseMs: 260,
    postPauseMs: 1050,
  );
  s.recordStateSnapshot(force: true);

  // Geri don ve hemen oyuna gir
  await s.humanTapFinder(
    find.byIcon(Icons.arrow_back_ios_new_rounded),
    'back_from_forge',
    prePauseMs: 180,
    postPauseMs: 320,
  );
  await s.humanTapFinder(
    find.textContaining('Oyna:'),
    'menu_play',
    prePauseMs: 180,
    postPauseMs: 360,
  );
  await s.humanTapFinder(
    find.textContaining('Devam et:'),
    'stage_continue',
    prePauseMs: 160,
    postPauseMs: 200,
  );

  // Kazida dene
  await s.startSegment('$outDir/pilot3_seg2.mp4', const Size(800, 450));
  s.currentScreen = 'mining';
  s.recordStateSnapshot(force: true);
  await s.waitMs(250);
  await _playMiningSequence(s, cycles: 5);
}

Future<void> _playMiningSequence(CaptureSession s, {required int cycles}) async {
  final dirs = [
    const Offset(1, 0),
    const Offset(0, 1),
    const Offset(1, 0),
    const Offset(0, 1),
    const Offset(1, 0),
    const Offset(-1, 0),
    const Offset(0, 1),
  ];
  for (int i = 0; i < cycles; i++) {
    // Eger loot penceresi ciktiysa gercek butonuna tikla
    final takeLoot = find.textContaining('Al');
    if (takeLoot.evaluate().isNotEmpty &&
        find.textContaining('Ganimet').evaluate().isNotEmpty) {
      await s.humanTapFinder(
        takeLoot,
        'loot_take',
        prePauseMs: 160,
        postPauseMs: 200,
      );
    }

    await s.humanMoveDir(dirs[i % dirs.length], holdMs: 210);

    await s.humanHoldFinder(
      find.textContaining('KAZ'),
      'dig_hold',
      durationMs: 720 + s.botRng.nextInt(240),
      postPauseMs: 130,
    );

    if (i % 2 == 1) {
      await s.humanTapFinder(
        find.text('ATEŞ ET'),
        'shoot_tap',
        prePauseMs: 110,
        holdMs: 70,
        postPauseMs: 160,
      );
    }

    if (i == 2) {
      await s.waitMs(220);
    }
  }
}

void main() {
  const mode = String.fromEnvironment('MODE', defaultValue: 'scan');
  const pilot = String.fromEnvironment('PILOT', defaultValue: 'pilot1');
  const seed = int.fromEnvironment('SEED', defaultValue: 105);
  const outDir = String.fromEnvironment(
    'OUT_DIR',
    defaultValue: 'TANITIM_VIDEOLARI/pilots/work',
  );

  testWidgets('Promo video capture runner ($mode / $pilot)', (tester) async {
    await tester.runAsync(loadAppFonts);

    final basePlayer = PlayerStateModel.initial().copyWith(
      playerName: 'MadenAvcisi',
      unlockedStage: 3,
      gold: 850,
      gems: 18,
      copper: 25,
      iron: 18,
      emeralds: 6,
      currentAmmo: 24,
      languageCode: 'tr',
    );

    if (mode == 'scan') {
      final results = <Map<String, dynamic>>[];
      for (int candidate = 101; candidate <= 115; candidate++) {
        final s = await bootApp(
          tester: tester,
          seed: candidate,
          initialLogicalSize: const Size(450, 800),
          pixelRatio: 2.4,
          recordVideo: false,
          initialPlayer: basePlayer,
        );
        if (pilot == 'pilot1') {
          await runPilot1Tour(s, outDir);
        } else if (pilot == 'pilot2') {
          await runPilot2PureMining(s, outDir);
        } else {
          await runPilot3ForgeAndDig(s, outDir);
        }
        final goldGain = s.maxGold - s.startGold;
        final score =
            s.maxTilesBroken * 5 +
            goldGain +
            s.maxCombo * 30 +
            s.explosionCount * 75 +
            s.hitEnemyCount * 40;
        results.add({
          'seed': candidate,
          'score': score,
          'tiles_broken': s.maxTilesBroken,
          'gold_gain': goldGain,
          'max_combo': s.maxCombo,
          'explosions': s.explosionCount,
          'enemy_hits': s.hitEnemyCount,
          'sfx_count': s.sfxCount,
          'frames': s.frame,
        });
        await s.close();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
        s.container.dispose();
      }
      results.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
      await tester.runAsync(() async {
        final f = File('$outDir/scan_$pilot.json');
        await f.parent.create(recursive: true);
        await f.writeAsString(
          const JsonEncoder.withIndent('  ').convert(results),
        );
      });
      return;
    }

    // MODE=record
    final s = await bootApp(
      tester: tester,
      seed: seed,
      initialLogicalSize: const Size(450, 800),
      pixelRatio: 2.4,
      recordVideo: true,
      initialPlayer: basePlayer,
      eventsPath: '$outDir/${pilot}_events.jsonl',
    );
    if (pilot == 'pilot1') {
      await runPilot1Tour(s, outDir);
    } else if (pilot == 'pilot2') {
      await runPilot2PureMining(s, outDir);
    } else {
      await runPilot3ForgeAndDig(s, outDir);
    }
    await s.close();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    s.container.dispose();
  });
}
