import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/mining/domain/models/weapon_model.dart';
import '../../features/mining/domain/models/tile_model.dart';
import '../../core/utils/log.dart';

class _Voice {
  final AudioPlayer player = AudioPlayer();
  bool busy = false;
  double gain = 1;
  _Voice() {
    player.onPlayerComplete.listen((_) => busy = false);
  }
}

class AudioService with WidgetsBindingObserver {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();
  static bool isTestMode = false;
  static void Function(String soundName, double gain)? onTestSfx;
  static void Function(String? scene, int? biome)? onTestBgm;
  bool _initialized = false;
  void initialize() {
    _initialized = true;
    _observe();
  }

  void resetForTest({int seed = 1}) {
    _random = Random(seed);
    _variants.clear();
    _last.clear();
    _scene = null;
    _biome = null;
  }

  bool soundEnabled = true;
  double sfxVolume = 1;
  double musicVolume = .8;
  final _voices = <_Voice>[];
  final _clock = Stopwatch()..start();
  final _last = <String, int>{};
  final _variants = <String, int>{};
  Random _random = Random();
  AudioPlayer? _music;
  AudioPlayer? _ambient;
  String? _scene;
  int? _biome;
  bool _foreground = true;
  bool _adVisible = false;

  void setAdVisible(bool visible) {
    _adVisible = visible;
    if (visible && !isTestMode) {
      for (final voice in _voices) {
        unawaited(voice.player.setVolume(0));
      }
    }
    _refreshMusic();
  }

  bool _observing = false;
  int _revision = 0;
  Future<void> _musicQueue = Future.value();

  void _observe() {
    if (!_initialized || _observing || isTestMode) return;
    WidgetsBinding.instance.addObserver(this);
    _observing = true;
    unawaited(_preload());
  }

  Future<void> _preload() async {
    try {
      await AudioCache.instance.loadAll([
        for (final group in ['soil', 'rock', 'break'])
          for (var i = 1; i <= 4; i++) 'sounds/sfx_${group}_$i.wav',
        'sounds/sfx_gold.wav',
        'sounds/sfx_click.wav',
        'sounds/sfx_hurt.wav',
        'sounds/sfx_pistol.wav',
        'sounds/sfx_rifle.wav',
      ]);
    } catch (error) {
      logError('audio_service', error);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) {
      for (final voice in _voices) {
        unawaited(voice.player.stop());
        voice.busy = false;
      }
    }
    _refreshMusic();
  }

  void updateSettings({
    required bool enabled,
    required double sfxVol,
    required double musicVol,
  }) {
    soundEnabled = enabled;
    sfxVolume = sfxVol.clamp(0.0, 1.0);
    musicVolume = musicVol.clamp(0.0, 1.0);
    if (isTestMode || !_initialized) return;
    for (final voice in _voices) {
      unawaited(
        voice.player.setVolume(
          enabled && !_adVisible && _foreground ? sfxVolume * voice.gain : 0,
        ),
      );
    }
    _refreshMusic();
  }

  Future<void> playSfx(
    String soundName, {
    double gain = .6,
    String? group,
    int gap = 85,
  }) async {
    if (isTestMode) {
      if (soundEnabled && sfxVolume > 0 && !_adVisible) {
        onTestSfx?.call(soundName, gain * sfxVolume);
      }
      return;
    }
    if (!soundEnabled ||
        sfxVolume <= 0 ||
        !_initialized ||
        !_foreground ||
        _adVisible) {
      return;
    }
    _observe();
    final key = group ?? soundName;
    final now = _clock.elapsedMilliseconds;
    if (now - (_last[key] ?? -gap) < gap) return;
    _Voice? voice;
    for (final candidate in _voices) {
      if (!candidate.busy) {
        voice = candidate;
        break;
      }
    }
    if (voice == null && _voices.length < 8) {
      voice = _Voice();
      _voices.add(voice);
    }
    if (voice == null) return;
    _last[key] = now;
    voice.busy = true;
    voice.gain = gain;
    try {
      await voice.player.setVolume(sfxVolume * gain);
      if (!soundEnabled || !_foreground || _adVisible) {
        voice.busy = false;
        return;
      }
      await voice.player.play(AssetSource('sounds/$soundName'));
    } catch (error) {
      voice.busy = false;
      logError('audio_service', error);
    }
  }

  void _variant(String group, int count, {double gain = .6, int gap = 110}) {
    var index = _random.nextInt(count);
    final previous = _variants[group];
    if (index == previous) index = (index + 1) % count;
    _variants[group] = index;
    playSfx(
      'sfx_${group}_${index + 1}.wav',
      gain: gain,
      group: group,
      gap: gap,
    );
  }

  void cue(String name, {double gain = .65, int gap = 150}) =>
      playSfx('sfx_$name.wav', gain: gain, gap: gap);
  void playDig({TileType type = TileType.soil, bool broken = false}) {
    if (broken) {
      _variant('break', 4, gain: .7);
      if (type == TileType.emeraldOre || type == TileType.goldOre) {
        _variant('crystal', 3, gain: .36);
      }
      return;
    }
    switch (type) {
      case TileType.rock:
      case TileType.goldOre:
      case TileType.emeraldOre:
      case TileType.chest:
      case TileType.bossCore:
        _variant('rock', 4);
      case TileType.solidGold:
        _variant('metal', 3, gain: .4);
        _variant('blocked', 2, gain: .4);
      default:
        _variant('soil', 4);
    }
  }

  void playCombo(int combo) {
    if ([3, 5, 10, 15].contains(combo)) cue('combo$combo', gain: .45);
  }

  void playShoot(WeaponType weapon) {
    final name = switch (weapon) {
      WeaponType.pistol => 'pistol',
      WeaponType.rifle => 'rifle',
      WeaponType.shotgun => 'shotgun',
      WeaponType.laserGun => 'laser',
      WeaponType.rocketLauncher => 'rocket',
    };
    cue(name, gain: .62, gap: 105);
  }

  void playExplosion() => cue('explosion', gain: .65, gap: 400);
  void playGold() => cue('gold', gap: 180);
  void playHit() => _variant('hit', 3);
  void playEnemyRoar() => cue('defeat');
  void playUpgrade() => cue('upgrade');
  void playStageClear() => cue('stage');
  void playHurt() => cue('hurt', gain: .7, gap: 300);
  void playClick() => cue('click', gain: .35, gap: 70);

  Future<void> startBgm({String scene = 'mine', int? biome}) async {
    if (isTestMode) {
      if (_scene == scene && _biome == biome) return;
      _scene = scene;
      _biome = biome;
      onTestBgm?.call(scene, biome);
      return;
    }
    if (!_initialized || (_scene == scene && _biome == biome)) {
      return;
    }
    _observe();
    _scene = scene;
    _biome = biome;
    await _refreshMusic();
  }

  Future<void> stopBgm() async {
    _scene = null;
    _biome = null;
    if (isTestMode) {
      onTestBgm?.call(null, null);
      return;
    }
    await _refreshMusic();
  }

  Future<void> _refreshMusic() {
    if (isTestMode || !_initialized) return Future.value();
    final revision = ++_revision;
    _musicQueue = _musicQueue.then((_) async {
      if (revision != _revision) return;
      try {
        final enabled =
            soundEnabled &&
            musicVolume > 0 &&
            _foreground &&
            !_adVisible &&
            _scene != null;
        if (!enabled) {
          await _music?.pause();
          await _ambient?.pause();
          return;
        }
        _music ??= AudioPlayer();
        _ambient ??= AudioPlayer();
        final source = 'sounds/music_${_scene!}.wav';
        final ambience = _biome == null
            ? null
            : 'sounds/ambience_${_biome!}.wav';
        await _playLoop(_music!, source, musicVolume * .32);
        if (ambience != null) {
          await _playLoop(_ambient!, ambience, musicVolume * .18);
        } else {
          await _ambient!.stop();
        }
      } catch (error) {
        logError('audio_service', error);
      }
    });
    return _musicQueue;
  }

  final _sources = <AudioPlayer, String>{};
  Future<void> _playLoop(
    AudioPlayer player,
    String source,
    double volume,
  ) async {
    if (_sources[player] == source && player.state == PlayerState.playing) {
      await player.setVolume(volume);
      return;
    }
    if (_sources[player] == source && player.state == PlayerState.paused) {
      await player.setVolume(volume);
      await player.resume();
      return;
    }
    if (player.state == PlayerState.playing) {
      await player.setVolume(volume * .45);
      await Future<void>.delayed(const Duration(milliseconds: 70));
      await player.setVolume(0);
      await Future<void>.delayed(const Duration(milliseconds: 70));
    }
    await player.setReleaseMode(ReleaseMode.loop);
    await player.setVolume(0);
    await player.play(AssetSource(source));
    _sources[player] = source;
    for (var step = 1; step <= 4; step++) {
      await player.setVolume(volume * step / 4);
      await Future<void>.delayed(const Duration(milliseconds: 45));
    }
  }

  void dispose() {
    if (_observing) WidgetsBinding.instance.removeObserver(this);
    _observing = false;
    _scene = null;
    _revision++;
    for (final voice in _voices) {
      unawaited(voice.player.dispose());
    }
    _voices.clear();
    unawaited(_music?.dispose() ?? Future.value());
    unawaited(_ambient?.dispose() ?? Future.value());
    _music = null;
    _ambient = null;
    _sources.clear();
  }
}

final audioServiceProvider = Provider<AudioService>((ref) => AudioService());
