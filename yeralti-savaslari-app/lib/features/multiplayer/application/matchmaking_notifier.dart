import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/cpanel_api_service.dart';
import '../../mining/domain/models/grid_model.dart';
import '../domain/models/remote_player_model.dart';

enum MatchmakingStatus {
  idle,
  searching,
  starting,
  cancelled,
}

class MatchmakingPlayer {
  final String uid;
  final String name;
  final String countryCode;
  final bool isBot;
  final int colorIndex;

  const MatchmakingPlayer({
    required this.uid,
    required this.name,
    required this.countryCode,
    this.isBot = false,
    required this.colorIndex,
  });
}

class MatchmakingState {
  final MatchmakingStatus status;
  final int? roomId;
  final String? roomCode;
  final int gridSeed;
  final int maxPlayers;
  final int elapsedSeconds;
  final List<MatchmakingPlayer> players;
  final bool isOnlineServer;
  final String? statusMessage;

  const MatchmakingState({
    this.status = MatchmakingStatus.idle,
    this.roomId,
    this.roomCode,
    this.gridSeed = 0,
    this.maxPlayers = 4,
    this.elapsedSeconds = 0,
    this.players = const [],
    this.isOnlineServer = false,
    this.statusMessage,
  });

  MatchmakingState copyWith({
    MatchmakingStatus? status,
    int? roomId,
    String? roomCode,
    int? gridSeed,
    int? maxPlayers,
    int? elapsedSeconds,
    List<MatchmakingPlayer>? players,
    bool? isOnlineServer,
    String? statusMessage,
  }) {
    return MatchmakingState(
      status: status ?? this.status,
      roomId: roomId ?? this.roomId,
      roomCode: roomCode ?? this.roomCode,
      gridSeed: gridSeed ?? this.gridSeed,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      players: players ?? this.players,
      isOnlineServer: isOnlineServer ?? this.isOnlineServer,
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }

  /// Mining ekranına aktarılacak diğer oyuncular (RemotePlayerModel)
  List<RemotePlayerModel> toRemoteOtherPlayers(String myUid) {
    final others = players.where((p) => p.uid != myUid).toList();
    return List.generate(others.length, (i) {
      final p = others[i];
      return RemotePlayerModel(
        uid: p.uid,
        displayName: '${p.name} [${p.countryCode}]',
        colorIndex: p.colorIndex,
        position: const Position(2, 2),
        isReady: true,
        isHost: false,
      );
    });
  }
}

class MatchmakingNotifier extends StateNotifier<MatchmakingState> {
  final CPanelApiService _api;
  final Random _rnd = Random();
  Timer? _elapsedTimer;
  Timer? _pollTimer;
  int _localPlayerId = 0;

  static const int _hybridTimeoutSeconds = 15;

  static const List<(String, String)> _globalBotPool = [
    ('KayaKıran', 'TR'),
    ('IronForge', 'US'),
    ('SakuraDig', 'JP'),
    ('Volkano', 'BR'),
    ('NordMiner', 'DE'),
    ('SandsOfGold', 'EG'),
    ('ElMatador', 'ES'),
    ('SeoulPick', 'KR'),
    ('FrostBite', 'CA'),
    ('LavaKing', 'TR'),
  ];

  MatchmakingNotifier({CPanelApiService? api})
      : _api = api ?? CPanelApiService(),
        super(const MatchmakingState());

  Future<void> startSearch({
    required String playerName,
    required String countryCode,
    int maxPlayers = 4,
  }) async {
    _stopTimers();
    _localPlayerId = 100000 + _rnd.nextInt(899999);
    final int fallbackSeed = _rnd.nextInt(999999);

    final me = MatchmakingPlayer(
      uid: 'player_$_localPlayerId',
      name: playerName.isEmpty ? 'Madenci' : playerName,
      countryCode: countryCode,
      isBot: false,
      colorIndex: 0,
    );

    state = MatchmakingState(
      status: MatchmakingStatus.searching,
      gridSeed: fallbackSeed,
      maxPlayers: maxPlayers,
      elapsedSeconds: 0,
      players: [me],
      isOnlineServer: false,
      statusMessage: 'Dünyanın her yerinden madenciler aranıyor...',
    );

    // 1. Sunucuya küresel kuyruk isteği at
    final res = await _api.enqueueGlobalMatch(
      playerId: _localPlayerId,
      username: me.name,
      countryCode: countryCode,
      maxPlayers: maxPlayers,
    );

    if (res.success && res.data != null) {
      final data = res.data!;
      final int? roomId = int.tryParse('${data['room_id']}');
      final int seed = int.tryParse('${data['grid_seed']}') ?? fallbackSeed;
      final String? code = data['room_code']?.toString();
      final parsedPlayers = _parsePlayers(data['players'], me);

      state = state.copyWith(
        roomId: roomId,
        roomCode: code,
        gridSeed: seed,
        players: parsedPlayers,
        isOnlineServer: true,
      );

      if (parsedPlayers.length >= maxPlayers) {
        _beginMatch();
        return;
      }

      _pollTimer = Timer.periodic(AppConfig.lobbyPollingInterval, (_) {
        _pollServer(me);
      });
    }

    // 2. Saniye sayacı + 15 sn hibrit akıllı bot tamamlama
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.status != MatchmakingStatus.searching) return;
      final nextSec = state.elapsedSeconds + 1;

      // Sunucu erişilemezse 3., 6., 9. saniyelerde doğal şekilde küresel botlar eklenir
      List<MatchmakingPlayer> updatedPlayers = List.of(state.players);
      if (!state.isOnlineServer &&
          updatedPlayers.length < state.maxPlayers &&
          (nextSec == 3 || nextSec == 6 || nextSec == 9)) {
        updatedPlayers.add(_createNextGlobalBot(updatedPlayers));
      }

      state = state.copyWith(
        elapsedSeconds: nextSec,
        players: updatedPlayers,
      );

      if (updatedPlayers.length >= state.maxPlayers) {
        _beginMatch();
      } else if (nextSec >= _hybridTimeoutSeconds) {
        // 15 sn doldu: kalan boş koltukları küresel botlarla tamamla ve başlat
        while (updatedPlayers.length < state.maxPlayers) {
          updatedPlayers.add(_createNextGlobalBot(updatedPlayers));
        }
        state = state.copyWith(players: updatedPlayers);
        _beginMatch();
      }
    });
  }

  Future<void> _pollServer(MatchmakingPlayer me) async {
    if (state.status != MatchmakingStatus.searching || state.roomId == null) return;
    final res = await _api.pollGlobalMatch(
      roomId: state.roomId!,
      playerId: _localPlayerId,
    );
    if (!res.success || res.data == null) return;

    final data = res.data!;
    final parsedPlayers = _parsePlayers(data['players'], me);
    state = state.copyWith(players: parsedPlayers);

    if (parsedPlayers.length >= state.maxPlayers ||
        data['status']?.toString() == 'started') {
      _beginMatch();
    }
  }

  List<MatchmakingPlayer> _parsePlayers(dynamic raw, MatchmakingPlayer me) {
    if (raw is! List) return [me];
    final List<MatchmakingPlayer> list = [];
    for (int i = 0; i < raw.length; i++) {
      final item = raw[i];
      if (item is Map) {
        list.add(
          MatchmakingPlayer(
            uid: 'player_${item['player_id'] ?? i}',
            name: item['username']?.toString() ?? 'Madenci',
            countryCode: item['country_code']?.toString() ?? 'GL',
            isBot: false,
            colorIndex: i % 10,
          ),
        );
      }
    }
    return list.isEmpty ? [me] : list;
  }

  MatchmakingPlayer _createNextGlobalBot(List<MatchmakingPlayer> current) {
    final usedNames = current.map((e) => e.name).toSet();
    final available =
        _globalBotPool.where((b) => !usedNames.contains(b.$1)).toList();
    final pick = available.isNotEmpty
        ? available[_rnd.nextInt(available.length)]
        : ('Miner${_rnd.nextInt(99)}', 'GL');

    return MatchmakingPlayer(
      uid: 'global_bot_${current.length}_${_rnd.nextInt(999)}',
      name: pick.$1,
      countryCode: pick.$2,
      isBot: true,
      colorIndex: current.length % 10,
    );
  }

  void _beginMatch() {
    _stopTimers();
    state = state.copyWith(
      status: MatchmakingStatus.starting,
      statusMessage: 'Eşleşme tamamlandı! Madene iniliyor...',
    );
  }

  Future<void> cancelSearch() async {
    _stopTimers();
    if (state.isOnlineServer && state.roomId != null) {
      await _api.leaveGlobalMatch(
        roomId: state.roomId!,
        playerId: _localPlayerId,
      );
    }
    state = const MatchmakingState(status: MatchmakingStatus.cancelled);
  }

  void _stopTimers() {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  @override
  void dispose() {
    _stopTimers();
    super.dispose();
  }
}

final matchmakingProvider =
    StateNotifierProvider.autoDispose<MatchmakingNotifier, MatchmakingState>(
        (ref) {
  return MatchmakingNotifier();
});
