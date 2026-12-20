import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/game_art/mine_art.dart';
import '../../application/game_notifier.dart';
import '../../domain/models/grid_model.dart';
import '../../domain/models/tile_model.dart';
import '../painters/tile_grid_painter.dart';

enum _Kind { dig, walk, shot, gold, hurt, blast, emerald, boss }

class _Effect {
  final _Kind kind;
  final Position cell;
  final int start;
  final int amount;
  final Color color;
  final int combo;
  const _Effect(
    this.kind,
    this.cell,
    this.start, {
    this.amount = 0,
    this.color = brass,
    this.combo = 0,
  });
  int get duration => switch (kind) {
    _Kind.gold || _Kind.hurt => 720,
    _Kind.walk || _Kind.shot => 140,
    _Kind.boss => 540,
    _ => 320,
  };
  double progress(int now) => ((now - start) / duration).clamp(0.0, 1.0);
}

/// One clock for the entire board. Stopped between inputs.
class JuiceEffectsLayer extends ConsumerStatefulWidget {
  final Widget terrain;
  final GridModel grid;
  final String skin;
  final String? reaction;
  const JuiceEffectsLayer({
    super.key,
    required this.terrain,
    required this.grid,
    required this.skin,
    this.reaction,
  });
  @override
  ConsumerState<JuiceEffectsLayer> createState() => _JuiceState();
}

class _JuiceState extends ConsumerState<JuiceEffectsLayer>
    with SingleTickerProviderStateMixin {
  final _events = <_Effect>[];
  int _now = 0;
  late final Ticker _clock;
  @override
  void initState() {
    super.initState();
    _clock = createTicker((elapsed) {
      setState(() {
        _now = elapsed.inMilliseconds;
        _events.removeWhere((e) => e.progress(_now) >= 1);
        if (_events.isEmpty) {
          _clock.stop();
          _now = 0;
        }
      });
    });
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _change(GameState? before, GameState after, bool reduced) {
    if (before == null) return;
    final old = before.grid, g = after.grid;
    if (old.stage != g.stage ||
        old.gridSeed != g.gridSeed ||
        old.rows != g.rows ||
        old.columns != g.columns) {
      _events.clear();
      return;
    }
    final player = g.playerPosition;
    final hit = after.lastDamagedTile;
    final dig = hit != null && !identical(hit, before.lastDamagedTile);
    final shot = before.player.currentAmmo > after.player.currentAmmo;
    final damage = before.player.hp - after.player.hp;
    final gold = after.player.gold - before.player.gold;
    final blast = before.player.dynamites > after.player.dynamites;
    void add(_Kind kind, Position cell, {int amount = 0, Color color = brass}) {
      if (reduced && kind != _Kind.gold && kind != _Kind.hurt) return;
      final prev = _events.lastWhereOrNull(kind);
      if (prev != null &&
          (kind == _Kind.gold || kind == _Kind.hurt) &&
          _now - prev.start < 180 &&
          prev.cell == cell) {
        amount += prev.amount;
        _events.remove(prev);
      }
      if (_events.length >= 12) _events.removeAt(0);
      _events.add(
        _Effect(
          kind,
          cell,
          _now,
          amount: amount,
          color: color,
          combo: after.comboCount,
        ),
      );
    }

    if (dig) {
      final tile = old.tiles[hit.row][hit.col];
      final broken = g.tiles[hit.row][hit.col].isCleared;
      final rock = const {
        TileType.rock,
        TileType.goldOre,
        TileType.emeraldOre,
        TileType.chest,
      }.contains(tile.type);
      add(
        _Kind.dig,
        hit,
        amount: broken ? 6 : 3,
        color: rock ? const Color(0xffb3c1d2) : const Color(0xffe58a51),
      );
      if (broken &&
          (tile.type == TileType.hiddenMine || tile.type == TileType.tnt)) {
        add(_Kind.blast, hit);
      }
    } else if (player != old.playerPosition) {
      add(_Kind.walk, player);
    }
    if (blast) add(_Kind.blast, old.targetCellPosition);
    if (shot) add(_Kind.shot, player);
    if (damage > 0) {
      add(_Kind.hurt, player, amount: damage, color: const Color(0xffff6565));
    }
    Position rewardCell = dig ? hit : player;
    if (after.player.emeralds > before.player.emeralds) {
      add(_Kind.emerald, dig ? hit : player, color: Colors.greenAccent);
    }
    if (old.enemies != g.enemies) {
      for (final e in old.enemies.where((e) => e.isAlive)) {
        final other = g.enemies.where((n) => n.id == e.id).firstOrNull;
        if (other != null && other.currentHp < e.currentHp) {
          rewardCell = e.position;
          if (!shot && before.lastDigTimestamp != after.lastDigTimestamp) {
            add(_Kind.dig, e.position, amount: 4, color: Colors.orangeAccent);
          }
        }
        if (e.isBoss && (other == null || !other.isAlive)) {
          add(_Kind.boss, e.position);
        }
      }
    }
    if (gold > 0) add(_Kind.gold, rewardCell, amount: gold);
    if (_events.isNotEmpty && !_clock.isActive) _clock.start();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    ref.listen<GameState>(
      gameNotifierProvider,
      (a, b) => _change(a, b, reduced),
    );
    double pulse(_Kind kind, int ms) {
      final event = _events.lastWhereOrNull(kind);
      if (event == null || reduced) return 0;
      return math.sin(math.pi * ((_now - event.start) / ms).clamp(0, 1));
    }

    final g = widget.grid;
    final shake = pulse(_Kind.blast, 140) * 2;
    return Transform.translate(
      offset: Offset(shake * math.sin(_now * .13), shake * .5),
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.terrain,
          CustomPaint(
            painter: TileGridPainter(
              grid: g,
              equippedSkinId: widget.skin,
              activeReactionEmoji: widget.reaction,
              swing: pulse(_Kind.dig, 140),
              step: pulse(_Kind.walk, 140),
              recoil: pulse(_Kind.shot, 100),
            ),
          ),
          if (_events.isNotEmpty)
            IgnorePointer(
              child: CustomPaint(
                painter: _Particles(g, List.of(_events), _now, reduced),
              ),
            ),
        ],
      ),
    );
  }
}

extension on List<_Effect> {
  _Effect? lastWhereOrNull(_Kind kind) {
    for (final e in reversed) {
      if (e.kind == kind) return e;
    }
    return null;
  }
}

class _Particles extends CustomPainter {
  final GridModel grid;
  final List<_Effect> events;
  final int now;
  final bool reduced;
  _Particles(this.grid, this.events, this.now, this.reduced);
  @override
  void paint(Canvas c, Size size) {
    final w = size.width / grid.columns, h = size.height / grid.rows;
    final p = Paint();
    for (final e in events) {
      final t = e.progress(now);
      final at = Offset((e.cell.col + .5) * w, (e.cell.row + .5) * h);
      final hurt = e.kind == _Kind.hurt;
      if (e.kind == _Kind.gold || hurt) {
        if (hurt && !reduced && t < .24) {
          c.drawCircle(
            at,
            w * .48,
            p..color = e.color.withValues(alpha: .45 * (1 - t / .24)),
          );
        }
        final bonus = !hurt && e.combo >= 3 ? '  x${e.combo}' : '';
        final label = TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(
            text: "${hurt ? '-' : '+'}${e.amount}$bonus",
            style: TextStyle(
              color: e.color.withValues(alpha: (1 - t * t)),
              fontSize: 13,
              fontWeight: FontWeight.w900,
              shadows: const [
                Shadow(
                  blurRadius: 3,
                  color: Colors.black,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        )..layout();
        final x = (at.dx - label.width / 2).clamp(
          0.0,
          math.max(0.0, size.width - label.width),
        );
        final y =
            (at.dy +
                    (hurt ? 1 : -1) * (h * .68 + (reduced ? 0 : 16 * t)) -
                    label.height / 2)
                .clamp(0.0, math.max(0.0, size.height - label.height));
        label.paint(c, Offset(x.toDouble(), y.toDouble()));
        label.dispose();
        continue;
      }
      if (reduced || e.kind == _Kind.walk) continue;
      if (e.kind == _Kind.shot) {
        final direction = switch (grid.playerFacing) {
          PlayerDirection.up => const Offset(0, -1),
          PlayerDirection.down => const Offset(0, 1),
          PlayerDirection.left => const Offset(-1, 0),
          PlayerDirection.right => const Offset(1, 0),
        };
        c.drawCircle(
          at + direction * w * (.5 + t * .5),
          w * .19 * (1 - t),
          p..color = Colors.amberAccent,
        );
        continue;
      }
      final big = e.kind == _Kind.blast || e.kind == _Kind.boss;
      if (big) {
        c.drawCircle(
          at,
          w * t * 1.5,
          p..color = brass.withValues(alpha: .28 * (1 - t)),
        );
      }
      final count = big
          ? 12
          : e.amount > 0
          ? e.amount
          : 5;
      for (int i = 0; i < count; i++) {
        final angle = i * 2 * math.pi / count + .4;
        final radius = w * (.15 + t * (big ? 1.65 : .64));
        final point =
            at +
            Offset(
              math.cos(angle) * radius,
              math.sin(angle) * radius + h * (t * t - .6 * t),
            );
        c.drawRect(
          Rect.fromCenter(
            center: point,
            width: 3 * (1 - t),
            height: 3 * (1 - t),
          ),
          p..color = e.color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Particles old) =>
      old.now != now || old.events != events || old.reduced != reduced;
}
