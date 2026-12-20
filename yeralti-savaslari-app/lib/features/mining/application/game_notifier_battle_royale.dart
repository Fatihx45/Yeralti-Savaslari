// Battle Royale maç akışı: başlatma, toplama, deathmatch ve bitiş kontrolü. GameNotifier ile aynı kütüphanedir (part), davranış aynıdır.
// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member

part of 'game_notifier.dart';

extension GameNotifierBattleRoyale on GameNotifier {
  void startBattleRoyaleMatch() {
    _battleTimer?.cancel();

    // 1. 3 Saniyelik Geri Sayım Fazı
    state = state.copyWith(
      gameMode: GameMode.battleRoyale,
      battlePhase: const BattlePhaseState(
        phase: BattlePhase.countdown,
        countdownSeconds: 3,
        phaseSecondsRemaining: 180,
      ),
      lastMessage: '3 Saniye İçinde Başlıyor!',
    );

    int count = 3;
    _battleTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      count--;
      if (count > 0) {
        state = state.copyWith(
          battlePhase: state.battlePhase.copyWith(countdownSeconds: count),
          lastMessage: '$count...',
        );
      } else {
        timer.cancel();
        _startScavengePhase();
      }
    });
  }

  void _startScavengePhase() {
    state = state.copyWith(
      battlePhase: state.battlePhase.copyWith(
        phase: BattlePhase.scavenge,
        phaseSecondsRemaining: 180, // 3 Dakika
      ),
      lastMessage: 'OYUN BAŞLADI! Kutuları kır, alet ve can topla!',
    );

    int remaining = 180;
    _battleTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      remaining--;
      if (remaining > 0) {
        state = state.copyWith(
          battlePhase: state.battlePhase.copyWith(phaseSecondsRemaining: remaining),
        );
        // Her 2 saniyede bir diğer oyuncular hareket etsin/kazsın
        if (remaining % 2 == 0) {
          simulateTeammatesAction();
        }
      } else {
        timer.cancel();
        _triggerDeathmatch();
      }
    });
  }

  void _triggerDeathmatch() {
    // 3 Dakika Bitti: Tüm kutular kalkar, sadece oyuncular kalır!
    final clearedTiles = [
      for (int r = 0; r < state.grid.rows; r++)
        [
          for (int c = 0; c < state.grid.columns; c++)
            state.grid.tiles[r][c].isUnbreakable
                ? state.grid.tiles[r][c]
                : state.grid.tiles[r][c].copyWith(
                    type: TileType.empty,
                    currentHp: 0,
                    isCleared: true,
                  )
        ]
    ];

    state = state.copyWith(
      grid: state.grid.copyWith(tiles: clearedTiles),
      battlePhase: state.battlePhase.copyWith(
        phase: BattlePhase.deathmatch,
        phaseSecondsRemaining: 60, // 1 Dakika Serbest Dövüş
      ),
      lastMessage: '3 DAKİKA DOLDU! Bütün kutular kalktı! SERBEST DÖVÜŞ BAŞLADI!',
    );

    int deathmatchRemaining = 60;
    _battleTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      deathmatchRemaining--;
      if (deathmatchRemaining > 0) {
        state = state.copyWith(
          battlePhase: state.battlePhase.copyWith(phaseSecondsRemaining: deathmatchRemaining),
        );
        simulateTeammatesAction();
      } else {
        timer.cancel();
        _checkBattleRoyaleStatus(forceEnd: true);
      }
    });
  }

  void _checkBattleRoyaleStatus({bool forceEnd = false}) {
    final List<String> alivePlayerNames = [];
    if (state.player.isAlive) {
      alivePlayerNames.add('Siz (Madenci)');
    }
    for (final p in state.grid.otherPlayers) {
      if (p.isAlive) {
        alivePlayerNames.add(p.displayName);
      }
    }

    if (alivePlayerNames.length == 1) {
      _battleTimer?.cancel();
      final winner = alivePlayerNames.first;
      state = state.copyWith(
        battlePhase: state.battlePhase.copyWith(
          phase: BattlePhase.finished,
          winnerName: winner,
          isDraw: false,
        ),
        lastMessage: '$winner KAZANDI! TEK HAYATTA KALAN!',
      );
    } else if (alivePlayerNames.isEmpty) {
      _battleTimer?.cancel();
      state = state.copyWith(
        battlePhase: state.battlePhase.copyWith(
          phase: BattlePhase.finished,
          isDraw: true,
        ),
        lastMessage: 'Oyun Berabere Bitti!',
      );
    } else if (forceEnd) {
      _battleTimer?.cancel();
      state = state.copyWith(
        battlePhase: state.battlePhase.copyWith(
          phase: BattlePhase.finished,
          isDraw: true,
        ),
        lastMessage: 'Süre Bitti! Oyun Berabere Kaldı!',
      );
    }
  }
}
