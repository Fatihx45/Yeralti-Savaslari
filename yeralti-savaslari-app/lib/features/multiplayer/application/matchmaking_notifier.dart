import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/cpanel_api_service.dart';
import '../../../core/network/session_service.dart';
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

  // Boş koltuklar için bekleme süresi: her aramada farklı (12-17 sn),
  // botlar tek tek ve düzensiz aralıklarla odaya "katılır".
  int _fillDeadlineSeconds = 15;
  List<int> _botArrivalSeconds = [];

  // Ülke koduna göre doğal görünen takma ad kökleri.
  static const Map<String, List<String>> _nameStems = {
    'TR': ['Kaya', 'Demir', 'Bora', 'Tuna', 'Mert', 'Yigit', 'Deniz', 'Efe', 'Arda', 'Cem', 'Ece', 'Selin'],
    'US': ['Iron', 'Dusty', 'Jake', 'Maverick', 'Rocky', 'Tyler', 'Ashley', 'Chase', 'Hunter', 'Blake'],
    'JP': ['Sakura', 'Kenji', 'Haru', 'Ryu', 'Yuki', 'Taro', 'Akira', 'Hiro'],
    'BR': ['Lucas', 'Gabriel', 'Vulcao', 'Pedro', 'Bruna', 'Thiago', 'Rafa', 'Caio'],
    'DE': ['Nord', 'Jonas', 'Felix', 'Lukas', 'Hanna', 'Stein', 'Bergmann', 'Leon'],
    'EG': ['Omar', 'Karim', 'Sand', 'Youssef', 'Nour', 'Hassan'],
    'ES': ['Matador', 'Diego', 'Carlos', 'Alvaro', 'Pablo', 'Lola'],
    'KR': ['Seoul', 'Minjun', 'Jiho', 'Hana', 'Doyun', 'Seojun'],
    'CA': ['Frost', 'Liam', 'Noah', 'Maple', 'Ethan', 'Claire'],
    'FR': ['Louis', 'Hugo', 'Camille', 'Jules', 'Lea', 'Mathis'],
    'PL': ['Kuba', 'Marek', 'Ola', 'Piotr', 'Kasia', 'Bartek'],
    'GL': ['Miner', 'Digger', 'Stone', 'Gold', 'Pickaxe', 'Deep'],
  };
  static const List<String> _nameTails = [
    'Dig', 'Miner', 'Pick', 'X', 'Pro', 'Gold', 'Rock', 'Deep', 'Kazici', 'Forge', 'Core',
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
    _planBotArrivals(maxPlayers - 1);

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
      statusMessage: 'Rakip madenciler aranıyor...',
    );

    // 1. Oturum aç (token güvenli depoda tutulur), sonra küresel kuyruğa katıl.
    // Sunucuya ulaşılamazsa çevrimdışı akış (bot tamamlama) devam eder.
    final session = SessionService();
    final loggedIn = await session.ensureSession(_api, username: me.name);
    if (!mounted) return;
    if (loggedIn) {
      _localPlayerId = await session.readPlayerId() ?? _localPlayerId;
    }

    final res = loggedIn
        ? await _api.enqueueGlobalMatch(
            playerId: _localPlayerId,
            username: me.name,
            countryCode: countryCode,
            maxPlayers: maxPlayers,
          )
        : const ApiResponse<Map<String, dynamic>>(success: false, message: 'offline');
    if (!mounted) return;

    final int? serverRoomId =
        res.success && res.data != null ? int.tryParse('${res.data!['room_id']}') : null;

    // Yalnızca sunucu gerçekten bir oda döndürdüyse çevrimiçi sayılır.
    if (serverRoomId != null) {
      final data = res.data!;
      final roomId = serverRoomId;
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

      // Sunucu erişilemezse planlanan (rastgele) saniyelerde oyuncular odaya katılır
      List<MatchmakingPlayer> updatedPlayers = List.of(state.players);
      if (!state.isOnlineServer &&
          updatedPlayers.length < state.maxPlayers &&
          _botArrivalSeconds.contains(nextSec)) {
        updatedPlayers.add(_createNextGlobalBot(updatedPlayers));
      }

      state = state.copyWith(
        elapsedSeconds: nextSec,
        players: updatedPlayers,
      );

      if (updatedPlayers.length >= state.maxPlayers) {
        _beginMatch();
      } else if (nextSec >= _fillDeadlineSeconds) {
        // Süre doldu: kalan boş koltukları küresel botlarla tamamla ve başlat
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

  /// Botların odaya katılacağı saniyeleri rastgele ve birbirinden ayrık seçer.
  void _planBotArrivals(int count) {
    _fillDeadlineSeconds = 12 + _rnd.nextInt(6); // 12-17 sn
    final seconds = <int>{};
    final latest = max(3, _fillDeadlineSeconds - 2);
    var guard = 0;
    while (seconds.length < count && guard++ < 50) {
      seconds.add(2 + _rnd.nextInt(latest - 1));
    }
    _botArrivalSeconds = seconds.toList()..sort();
  }

  String _generateName(String country) {
    final stems = _nameStems[country] ?? _nameStems['GL']!;
    final stem = stems[_rnd.nextInt(stems.length)];
    switch (_rnd.nextInt(5)) {
      case 0:
        return '$stem${_rnd.nextInt(99) + 1}';
      case 1:
        return '${stem}_${_nameTails[_rnd.nextInt(_nameTails.length)]}';
      case 2:
        return '$stem${_nameTails[_rnd.nextInt(_nameTails.length)]}';
      case 3:
        return '${stem.toLowerCase()}${1980 + _rnd.nextInt(30)}';
      default:
        return '${stem}_${_rnd.nextInt(999)}';
    }
  }

  MatchmakingPlayer _createNextGlobalBot(List<MatchmakingPlayer> current) {
    final usedNames = current.map((e) => e.name).toSet();
    // Ülke dağılımı: oyuncunun kendi ülkesi daha olası, diğerleri karışık.
    final countries = _nameStems.keys.where((c) => c != 'GL').toList();
    final myCountry = current.isNotEmpty ? current.first.countryCode : 'TR';
    final country = _rnd.nextDouble() < 0.4 && _nameStems.containsKey(myCountry)
        ? myCountry
        : countries[_rnd.nextInt(countries.length)];

    var name = _generateName(country);
    var tries = 0;
    while (usedNames.contains(name) && tries++ < 10) {
      name = _generateName(country);
    }

    return MatchmakingPlayer(
      uid: 'global_bot_${current.length}_${_rnd.nextInt(999)}',
      name: name,
      countryCode: country,
      isBot: true, // yalnızca dahili işaret; arayüzde gösterilmez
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
