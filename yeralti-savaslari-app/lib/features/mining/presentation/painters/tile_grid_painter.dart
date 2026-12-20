import '../../../../core/game_art/mine_art.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/grid_model.dart';
import '../../domain/models/tile_model.dart';
import '../../domain/models/enemy_model.dart';
import 'package:derin_kazi/features/multiplayer/domain/models/remote_player_model.dart';

class TileGridPainter extends CustomPainter {
  final GridModel grid;
  final bool terrain;
  final double swing, step, recoil;

  final String equippedSkinId;
  final String? activeReactionEmoji;

  TileGridPainter({
    required this.grid,
    this.terrain = false,
    this.swing = 0,
    this.step = 0,
    this.recoil = 0,

    this.equippedSkinId = 'default_blue',
    this.activeReactionEmoji,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final int rows = grid.rows;
    final int cols = grid.columns;

    final double cellWidth = size.width / cols;
    final double cellHeight = size.height / rows;

    if (terrain) {
      // 1. 10 Biyoma Özel Zemin Dokusu & Renk Paleti (düz ve sakin, seyrek nokta)
      final Color groundColor = _getBiomeGroundColor(grid.biomeName);
      final Paint soilPaint = Paint()..color = groundColor;
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), soilPaint);

      final Paint dotPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.20)
        ..strokeWidth = 1.0;

      for (double x = 8; x < size.width; x += 20) {
        for (double y = 8; y < size.height; y += 20) {
          canvas.drawCircle(Offset(x, y), 0.7, dotPaint);
        }
      }

      // 2. Hücreleri Çiz
      for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
          final TileModel tile = grid.tiles[r][c];
          final Rect cellRect = Rect.fromLTWH(
            c * cellWidth,
            r * cellHeight,
            cellWidth,
            cellHeight,
          );

          _drawTile(canvas, tile, cellRect, r, c);
        }
      }

      return;
    }
    // 3. Düşmanları / Canavarları Çiz
    _drawEnemies(canvas, grid.enemies, cellWidth, cellHeight);

    // 4. Hedeflenen Hücre Çerçevesi (Target Reticle)
    _drawTargetReticle(canvas, grid.targetCellPosition, cellWidth, cellHeight);

    // 5. Diğer Çoklu Oyuncuları Çiz (Ekip Kazısı)
    _drawOtherPlayers(canvas, grid.otherPlayers, cellWidth, cellHeight);

    // 6. Oyuncu Karakterini Çiz
    _drawPlayer(canvas, grid.playerPosition, cellWidth, cellHeight);
  }

  void _drawEnemies(
    Canvas canvas,
    List<EnemyModel> enemies,
    double cellWidth,
    double cellHeight,
  ) {
    for (final enemy in enemies) {
      if (!enemy.isAlive) continue;

      final double cx = enemy.position.col * cellWidth + cellWidth / 2;
      final double cy = enemy.position.row * cellHeight + cellHeight / 2;
      final double scale = min(cellWidth, cellHeight) / 24.0;
      final double radius = min(cellWidth, cellHeight) * 0.45;

      // 1. Düşman Tehlike Aurası
      final Paint auraPaint = Paint()
        ..color = enemy.isBoss
            ? AppColors.goldText.withValues(alpha: 0.45)
            : AppColors.badgeRed.withValues(alpha: 0.35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, enemy.isBoss ? 6 : 3);
      canvas.drawCircle(Offset(cx, cy), radius, auraPaint);

      // Boss Çerçeve Parıltısı
      if (enemy.isBoss) {
        final Paint bossRing = Paint()
          ..color = AppColors.goldText
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        canvas.drawCircle(Offset(cx, cy), radius + 2, bossRing);
      }

      creature(
        canvas,
        Offset(cx, cy),
        scale,
        enemy.name,
        boss: enemy.isBoss,
        elite: enemy.category == EnemyCategory.elite,
      );
      // 3. Baş Üstü Mini Can Barı (HP Bar)
      final double barWidth = min(cellWidth * 0.9, 28 * scale);
      final double barHeight = 3.5 * scale;
      final double barLeft = cx - barWidth / 2;
      final double barTop = cy - radius - 5 * scale;

      final double hpRatio = (enemy.currentHp / max(1, enemy.maxHp)).clamp(
        0.0,
        1.0,
      );

      // Can Barı Arka Planı (Koyu Kırmızı/Siyah)
      final Paint bgPaint = Paint()..color = const Color(0xFF2E0808);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(barLeft, barTop, barWidth, barHeight),
          const Radius.circular(2),
        ),
        bgPaint,
      );

      // Can Barı Doluluk (Düşmanlar için Kırmızı)
      final Paint fillPaint = Paint()..color = AppColors.badgeRed;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(barLeft, barTop, barWidth * hpRatio, barHeight),
          const Radius.circular(2),
        ),
        fillPaint,
      );

      // Can Barı Çerçevesi
      final Paint borderPaint = Paint()
        ..color = AppColors.badgeRed.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(barLeft, barTop, barWidth, barHeight),
          const Radius.circular(2),
        ),
        borderPaint,
      );

      // 4. Canavar Tehdit Etiketi (DÜŞMAN GÖSTERGESİ)
      final String enemyLabel = enemy.name;
      final nameSpan = TextSpan(
        text: enemyLabel.length > 14
            ? '${enemyLabel.substring(0, 12)}..'
            : enemyLabel,
        style: TextStyle(
          color: enemy.isBoss ? AppColors.goldText : const Color(0xFFFF8A80),
          fontFamily: 'Rubik',
          fontSize: (7.5 * scale).clamp(6.0, 12.0),
          fontWeight: FontWeight.bold,
          shadows: const [Shadow(color: Colors.black, blurRadius: 3)],
        ),
      );
      final namePainter = TextPainter(
        text: nameSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      final double badgeWidth = namePainter.width + 4;
      final double badgeHeight = namePainter.height + 2;
      final double badgeLeft = (cx - badgeWidth / 2).clamp(
        0.0,
        max(0.0, grid.columns * cellWidth - badgeWidth),
      );
      final double badgeTop = barTop - badgeHeight - 1;

      final Paint enemyBadgeBg = Paint()
        ..color = const Color(0xFF280808).withValues(alpha: 0.85);
      final Paint enemyBadgeBorder = Paint()
        ..color = AppColors.badgeRed.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(badgeLeft, badgeTop, badgeWidth, badgeHeight),
          const Radius.circular(3),
        ),
        enemyBadgeBg,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(badgeLeft, badgeTop, badgeWidth, badgeHeight),
          const Radius.circular(3),
        ),
        enemyBadgeBorder,
      );

      namePainter.paint(canvas, Offset(badgeLeft + 2, badgeTop + 1));
    }
  }

  void _drawOtherPlayers(
    Canvas canvas,
    List<RemotePlayerModel> players,
    double cellWidth,
    double cellHeight,
  ) {
    const List<Color> playerShirtColors = [
      AppColors.neonGreen, // Neon Yeşil
      AppColors.cyanText, // Cyan
      AppColors.goldText, // Altın Sarısı
      Color(0xFFFF9100), // Turuncu
      AppColors.rarePurple, // Mor
      AppColors.badgeRed, // Kırmızı
      Color(0xFF1DE9B6), // Turkuaz
      Color(0xFF448AFF), // Mavi
      Color(0xFFB388FF), // Eflatun
      Color(0xFFFF4081), // Pembe
    ];

    const List<Color> playerPantsColors = [
      Color(0xFF004D40),
      Color(0xFF006064),
      Color(0xFFF57F17),
      Color(0xFFE65100),
      Color(0xFF4A148C),
      Color(0xFFB71C1C),
      Color(0xFF004D40),
      Color(0xFF0D47A1),
      Color(0xFF311B92),
      Color(0xFF880E4F),
    ];

    for (final p in players) {
      final Color shirtColor =
          playerShirtColors[p.colorIndex % playerShirtColors.length];
      final Color pantsColor =
          playerPantsColors[p.colorIndex % playerPantsColors.length];
      final double cx = p.position.col * cellWidth + cellWidth / 2;
      final double cy = p.position.row * cellHeight + cellHeight / 2;
      final double scale = min(cellWidth, cellHeight) / 24.0;

      // 1. Ayak Altı Dost Takım Madencisi Işıltılı Yeşil/Mavi Halkası (DOST GÖSTERGESİ)
      final Paint allyRing = Paint()
        ..color = AppColors.neonGreen.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      canvas.drawCircle(Offset(cx, cy + 6 * scale), 9 * scale, allyRing);

      final Paint allyGlow = Paint()
        ..color = AppColors.neonGreen.withValues(alpha: 0.2)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(cx, cy + 6 * scale), 8 * scale, allyGlow);

      _drawMinerCharacter(
        canvas,
        Offset(cx, cy),
        scale,
        shirtColor: shirtColor,
        pantsColor: pantsColor,
        helmetColor: AppColors.goldText, // Parlak Sarı Madenci Bareti
        nameLabel: p.displayName.isNotEmpty ? p.displayName : 'Madenci',
        hp: p.hp,
        maxHp: p.maxHp,
        isAlly: true,
      );
    }
  }

  void _drawTargetReticle(
    Canvas canvas,
    Position targetPos,
    double cellWidth,
    double cellHeight,
  ) {
    final Rect targetRect = Rect.fromLTWH(
      targetPos.col * cellWidth,
      targetPos.row * cellHeight,
      cellWidth,
      cellHeight,
    );

    // Yalnızca 4 köşe, lav parıltısı (#FFA24D)
    final double cornerLen = min(cellWidth, cellHeight) * 0.28;
    final Paint cornerPaint = Paint()
      ..color = AppColors.lavaGlow
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.square;

    final Rect r = targetRect.deflate(1.2);

    // Sol-Üst
    canvas.drawLine(
      Offset(r.left, r.top),
      Offset(r.left + cornerLen, r.top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(r.left, r.top),
      Offset(r.left, r.top + cornerLen),
      cornerPaint,
    );

    // Sağ-Üst
    canvas.drawLine(
      Offset(r.right, r.top),
      Offset(r.right - cornerLen, r.top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(r.right, r.top),
      Offset(r.right, r.top + cornerLen),
      cornerPaint,
    );

    // Sol-Alt
    canvas.drawLine(
      Offset(r.left, r.bottom),
      Offset(r.left + cornerLen, r.bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(r.left, r.bottom),
      Offset(r.left, r.bottom - cornerLen),
      cornerPaint,
    );

    // Sağ-Alt
    canvas.drawLine(
      Offset(r.right, r.bottom),
      Offset(r.right - cornerLen, r.bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(r.right, r.bottom),
      Offset(r.right, r.bottom - cornerLen),
      cornerPaint,
    );
  }

  bool _isWallAt(int row, int col) {
    if (row < 0 || row >= grid.rows || col < 0 || col >= grid.columns) {
      return false;
    }
    final t = grid.tiles[row][col];
    return !t.isCleared && t.type != TileType.empty;
  }

  void _drawTile(Canvas canvas, TileModel tile, Rect rect, int row, int col) {
    if (tile.isCleared || tile.type == TileType.empty) {
      // Kazılmış boş tünel (#08080A)
      final Paint emptyPaint = Paint()..color = AppColors.emptyTile;
      canvas.drawRect(rect, emptyPaint);

      // Komşu duvar tarafında 3 px iç gölge
      final Paint shadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.55);
      const double shadowDepth = 3.0;
      if (_isWallAt(row - 1, col)) {
        canvas.drawRect(
          Rect.fromLTWH(rect.left, rect.top, rect.width, shadowDepth),
          shadowPaint,
        );
      }
      if (_isWallAt(row + 1, col)) {
        canvas.drawRect(
          Rect.fromLTWH(
            rect.left,
            rect.bottom - shadowDepth,
            rect.width,
            shadowDepth,
          ),
          shadowPaint,
        );
      }
      if (_isWallAt(row, col - 1)) {
        canvas.drawRect(
          Rect.fromLTWH(rect.left, rect.top, shadowDepth, rect.height),
          shadowPaint,
        );
      }
      if (_isWallAt(row, col + 1)) {
        canvas.drawRect(
          Rect.fromLTWH(
            rect.right - shadowDepth,
            rect.top,
            shadowDepth,
            rect.height,
          ),
          shadowPaint,
        );
      }
      return;
    }

    switch (tile.type) {
      case TileType.solidGold:
        _drawSolidGoldTile(canvas, rect, tile);
        break;
      case TileType.rock:
      case TileType.chest: // Dışarıdan kapalı kaya kutusu görünür (Gizli)
      case TileType.emeraldOre: // Dışarıdan kapalı kaya kutusu görünür (Gizli)
      case TileType.goldOre: // Dışarıdan kapalı kaya kutusu görünür (Gizli)
        _drawRockTile(canvas, rect, row, col);
        break;
      case TileType.soil:
      case TileType
          .hiddenMine: // Dışarıdan normal toprak gibi görünür (Gizli Mayın)
      case TileType.tnt: // Dışarıdan normal toprak gibi görünür (Gizli)
      case TileType.potion: // Dışarıdan normal toprak gibi görünür (Gizli)
      case TileType.specialItem: // Dışarıdan normal toprak gibi görünür (Gizli)
        _drawSoilTile(canvas, rect, tile, row, col);
        break;
      case TileType.bossCore:
        _drawBossCoreTile(canvas, rect, tile);
        break;
      case TileType.empty:
        break;
    }

    // Hasar / Çatlak Çizimi (Yalnızca kırılabilir bloklar için)
    if (!tile.isUnbreakable && tile.currentHp < tile.maxHp && tile.maxHp > 0) {
      final double damageRatio = 1.0 - (tile.currentHp / tile.maxHp);
      _drawCracks(canvas, rect, damageRatio);
    }
  }

  void _drawBossCoreTile(Canvas canvas, Rect rect, TileModel tile) {
    // Boss çekirdeği: rarePurple gövde, lav çatlağı, yumuşak dış parıltı
    final Paint outerGlow = Paint()
      ..color = AppColors.rarePurple.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawRect(rect.inflate(1.5), outerGlow);

    final Paint baseFill = Paint()..color = AppColors.rarePurple;
    final RRect rrect = RRect.fromRectAndRadius(
      rect.deflate(1),
      const Radius.circular(4),
    );
    canvas.drawRRect(rrect, baseFill);

    // Lav çatlağı
    final Paint lavaCrack = Paint()
      ..color = AppColors.lavaGlow
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final center = rect.center;
    final Path crackPath = Path()
      ..moveTo(rect.left + 3, rect.top + 3)
      ..lineTo(center.dx, center.dy)
      ..lineTo(rect.right - 3, rect.bottom - 3)
      ..moveTo(rect.right - 4, rect.top + 4)
      ..lineTo(center.dx, center.dy)
      ..lineTo(rect.left + 4, rect.bottom - 4);
    canvas.drawPath(crackPath, lavaCrack);

    final Paint centerShine = Paint()..color = AppColors.primaryText;
    canvas.drawCircle(center, 2.5, centerShine);

    final Paint borderPaint = Paint()
      ..color = AppColors.onPurple
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(rrect, borderPaint);
  }

  void _drawSolidGoldTile(Canvas canvas, Rect rect, TileModel tile) {
    // Kırılmaz dövme demir blok (#2F333A) + dört perçin (#8A929E)
    final Rect inner = rect.deflate(0.6);
    final RRect rrect = RRect.fromRectAndRadius(
      inner,
      const Radius.circular(2),
    );

    final Paint ironFill = Paint()..color = AppColors.ironBlock;
    canvas.drawRRect(rrect, ironFill);

    // Dış çerçeve
    final Paint borderPaint = Paint()
      ..color = AppColors.rockShadow
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawRRect(rrect, borderPaint);

    // Üst hafif metalik kenar
    final Paint topEdge = Paint()
      ..color = AppColors.outlineStrong.withValues(alpha: 0.6)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(inner.left + 1, inner.top + 1),
      Offset(inner.right - 1, inner.top + 1),
      topEdge,
    );

    // Dört köşe perçin
    final Paint rivetPaint = Paint()..color = AppColors.ironRivet;
    final double inset = max(3.0, min(inner.width, inner.height) * 0.2);
    final double rivetR = max(1.1, min(inner.width, inner.height) * 0.065);
    canvas.drawCircle(
      Offset(inner.left + inset, inner.top + inset),
      rivetR,
      rivetPaint,
    );
    canvas.drawCircle(
      Offset(inner.right - inset, inner.top + inset),
      rivetR,
      rivetPaint,
    );
    canvas.drawCircle(
      Offset(inner.left + inset, inner.bottom - inset),
      rivetR,
      rivetPaint,
    );
    canvas.drawCircle(
      Offset(inner.right - inset, inner.bottom - inset),
      rivetR,
      rivetPaint,
    );
  }

  void _drawRockTile(Canvas canvas, Rect rect, int row, int col) {
    // Biyomdan bağımsız gri taş (#4A4F58), üst kenar (#6B727D), alt kenar (#2B2E35), köşeli çatlak
    final Rect inner = rect.deflate(0.8);
    final RRect rrect = RRect.fromRectAndRadius(
      inner,
      const Radius.circular(2),
    );

    final Paint rockFill = Paint()..color = AppColors.tileRock;
    canvas.drawRRect(rrect, rockFill);

    // Üst kenar ışığı (Kömür ve Demir biyomlarında ayrım için belirgin)
    final Paint topHighlight = Paint()
      ..color = AppColors.rockHighlight
      ..strokeWidth = 2.0;
    canvas.drawLine(
      Offset(inner.left + 1, inner.top + 1),
      Offset(inner.right - 1, inner.top + 1),
      topHighlight,
    );

    // Alt kenar gölgesi
    final Paint bottomShadow = Paint()
      ..color = AppColors.rockShadow
      ..strokeWidth = 2.0;
    canvas.drawLine(
      Offset(inner.left + 1, inner.bottom - 1),
      Offset(inner.right - 1, inner.bottom - 1),
      bottomShadow,
    );

    // Hidden drops use the same location-based facets as ordinary rock.
    final variant = (row * 11 + col * 5 + row * col) % 7;
    final w = inner.width, h = inner.height;
    final x = inner.left + w * (.24 + .075 * variant);
    final y = inner.top + h * (.32 + .08 * (variant % 4));
    canvas.drawPath(
      Path()
        ..moveTo(inner.left, inner.bottom - 2)
        ..lineTo(x, y)
        ..lineTo(inner.right, y - .17 * h)
        ..lineTo(inner.right, inner.bottom - 2)
        ..close(),
      rockFill..color = const Color(0x32081220),
    );
    canvas.drawPath(
      Path()
        ..moveTo(inner.left + 1, inner.top + 2)
        ..lineTo(x, y - .09 * h)
        ..lineTo(x + .17 * w, inner.top + 2)
        ..close(),
      rockFill..color = const Color(0x18f2ffff),
    );
    if (variant.isEven) {
      canvas.drawCircle(
        Offset(x + w * .09, y + h * .17),
        w * .055,
        rockFill..color = AppColors.rockShadow,
      );
    }
    // İnce dış çerçeve
    final Paint borderPaint = Paint()
      ..color = AppColors.rockShadow
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRRect(rrect, borderPaint);
  }

  bool _hasAdjacentHiddenMine(int row, int col) {
    const dirs = [
      [-1, 0],
      [1, 0],
      [0, -1],
      [0, 1],
    ];
    for (final d in dirs) {
      final nr = row + d[0];
      final nc = col + d[1];
      if (nr >= 0 && nr < grid.rows && nc >= 0 && nc < grid.columns) {
        final t = grid.tiles[nr][nc];
        if (!t.isCleared && t.type == TileType.hiddenMine) return true;
      }
    }
    return false;
  }

  void _drawSoilTile(
    Canvas canvas,
    Rect rect,
    TileModel tile,
    int row,
    int col,
  ) {
    final seed = (row * 31 + col * 17 + row * col * 7) % 23;
    final w = rect.width, h = rect.height;
    final stone = Paint()..color = const Color(0x26ffa45b);
    canvas.drawRect(Rect.fromLTWH(rect.left, rect.top, w, h * .08), stone);
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.bottom - h * .14, w, h * .14),
      stone..color = const Color(0x370e080e),
    );
    final dx = rect.left + w * (.14 + .12 * (seed % 5)),
        dy = rect.top + h * (.22 + .15 * (seed % 4));
    canvas.drawPath(
      Path()
        ..moveTo(dx, dy)
        ..lineTo(dx + .1 * w, dy - .06 * h)
        ..lineTo(dx + w * .22, dy + h * .06)
        ..lineTo(dx + w * .04, dy + h * .1)
        ..close(),
      stone
        ..color = seed.isEven
            ? const Color(0x35ffb476)
            : const Color(0x460f0808),
    );
    if (seed % 3 == 0) {
      canvas.drawCircle(
        Offset(rect.left + w * .68, rect.top + h * .61),
        w * .055,
        stone,
      );
    }
    final Paint borderPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    canvas.drawRect(rect.deflate(0.3), borderPaint);

    // Komşuda gizli mayın varsa ince çatlak / duman uyarısı (haksızlık hissini azaltır)
    if (_hasAdjacentHiddenMine(row, col)) {
      final Paint hintPaint = Paint()
        ..color = AppColors.badgeRed.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawLine(
        Offset(rect.center.dx - 3, rect.center.dy + 2),
        Offset(rect.center.dx + 2, rect.center.dy - 3),
        hintPaint,
      );
    }
  }

  void _drawCracks(Canvas canvas, Rect rect, double ratio) {
    final Paint crackPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.7)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final Path path = Path();
    final center = rect.center;
    path.moveTo(center.dx, center.dy);
    path.lineTo(
      center.dx - rect.width * 0.3 * ratio,
      center.dy - rect.height * 0.3 * ratio,
    );
    path.moveTo(center.dx, center.dy);
    path.lineTo(
      center.dx + rect.width * 0.35 * ratio,
      center.dy + rect.height * 0.25 * ratio,
    );

    if (ratio >= .75) {
      path.lineTo(center.dx + .12 * rect.width, rect.bottom);
      path.moveTo(center.dx, center.dy);
      path.lineTo(rect.left, center.dy + .22 * rect.height);
    }
    if (ratio >= 0.5) {
      path.moveTo(center.dx, center.dy);
      path.lineTo(
        center.dx + rect.width * 0.25 * ratio,
        center.dy - rect.height * 0.35 * ratio,
      );
    }

    canvas.drawPath(path, crackPaint);
  }

  void _drawPlayer(
    Canvas canvas,
    Position pos,
    double cellWidth,
    double cellHeight,
  ) {
    final double left = pos.col * cellWidth;
    final double top = pos.row * cellHeight;
    final Rect pRect = Rect.fromLTWH(left, top, cellWidth, cellHeight);
    final center = pRect.center;
    final double scale = min(cellWidth, cellHeight) / 24.0;

    final suit = outfit(equippedSkinId);
    // Kaptan Madenci Ayak Altı Parıltı Halkası
    final Paint leaderRing = Paint()
      ..color = AppColors.goldText.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(
      Offset(center.dx, center.dy + 6 * scale),
      9.5 * scale,
      leaderRing,
    );

    _drawMinerCharacter(
      canvas,
      center,
      scale,
      shirtColor: suit.shirt,
      pantsColor: suit.pants,
      helmetColor: suit.helmet,
      isAlly: false,
    );

    // Kafa Üstü Emoji Baloncuğu
    if (activeReactionEmoji != null) {
      final bubbleCenter = Offset(center.dx, center.dy - 18 * scale);
      final bubblePaint = Paint()..color = AppColors.hudPanel;
      final borderPaint = Paint()
        ..color = AppColors.outlineStrong
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: bubbleCenter,
            width: 22 * scale,
            height: 16 * scale,
          ),
          const Radius.circular(6),
        ),
        bubblePaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: bubbleCenter,
            width: 22 * scale,
            height: 16 * scale,
          ),
          const Radius.circular(6),
        ),
        borderPaint,
      );

      final textSpan = TextSpan(
        text: activeReactionEmoji,
        style: TextStyle(fontSize: 10 * scale),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(
          bubbleCenter.dx - textPainter.width / 2,
          bubbleCenter.dy - textPainter.height / 2,
        ),
      );
    }
  }

  void _drawMinerCharacter(
    Canvas canvas,
    Offset center,
    double scale, {
    required Color shirtColor,
    required Color pantsColor,
    required Color helmetColor,
    String? nameLabel,
    int hp = 100,
    int maxHp = 100,
    bool isAlly = false,
  }) {
    miner(
      canvas,
      center,
      scale,
      (shirt: shirtColor, pants: pantsColor, helmet: helmetColor),
      left: !isAlly && grid.playerFacing == PlayerDirection.left,
      swing: isAlly ? 0 : swing,
      step: isAlly ? 0 : step,
      recoil: isAlly ? 0 : recoil,
    );
    // 6. Baş Üstü Dost Can Barı (HP Bar)
    if (isAlly) {
      final double barWidth = 24 * scale;
      final double barHeight = 2.8 * scale;
      final double barLeft = center.dx - barWidth / 2;
      final double barTop = center.dy - 14 * scale;

      // Arka plan
      final Paint hpBg = Paint()..color = const Color(0xFF0F1B12);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(barLeft, barTop, barWidth, barHeight),
          const Radius.circular(2),
        ),
        hpBg,
      );

      // Doluluk (Parlak Yeşil Dostluk Barı)
      final double hpRatio = (hp / max(1, maxHp)).clamp(0.0, 1.0);
      final Paint hpFill = Paint()..color = AppColors.neonGreen;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(barLeft, barTop, barWidth * hpRatio, barHeight),
          const Radius.circular(2),
        ),
        hpFill,
      );
    }

    // 7. Baş Üstü İsim Rozeti (Dost Madenci Etiketi)
    if (nameLabel != null && nameLabel.isNotEmpty) {
      final String shortName = nameLabel.length > 8
          ? nameLabel.substring(0, 7)
          : nameLabel;
      final textSpan = TextSpan(
        text: shortName,
        style: TextStyle(
          color: const Color(0xFFE0FFE5),
          fontFamily: 'Rubik',
          fontSize: (7.5 * scale).clamp(6.0, 12.0),
          fontWeight: FontWeight.bold,
          shadows: const [Shadow(color: Colors.black, blurRadius: 3)],
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      final double badgeWidth = textPainter.width + 4;
      final double badgeHeight = textPainter.height + 2;
      final double badgeLeft = center.dx - badgeWidth / 2;
      final double badgeTop = center.dy - (isAlly ? 21 : 16) * scale;

      final Paint badgeBg = Paint()
        ..color = const Color(0xFF0C1810).withValues(alpha: 0.85);
      final Paint badgeBorder = Paint()
        ..color = AppColors.neonGreen.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(badgeLeft, badgeTop, badgeWidth, badgeHeight),
          const Radius.circular(3),
        ),
        badgeBg,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(badgeLeft, badgeTop, badgeWidth, badgeHeight),
          const Radius.circular(3),
        ),
        badgeBorder,
      );

      textPainter.paint(
        canvas,
        Offset(center.dx - textPainter.width / 2, badgeTop + 1),
      );
    }
  }

  Color _getBiomeGroundColor(String biomeName) {
    if (biomeName.contains('Kızıl Toprak')) return AppColors.soilGround;
    if (biomeName.contains('Bakır Yamaç')) return const Color(0xFF5C3620);
    if (biomeName.contains('Kömür')) return const Color(0xFF23242A);
    if (biomeName.contains('Demir')) return const Color(0xFF353B44);
    if (biomeName.contains('Zümrüt')) return const Color(0xFF15352A);
    if (biomeName.contains('Obsidyen')) return const Color(0xFF221A33);
    if (biomeName.contains('Ejder')) return const Color(0xFF47161A);
    if (biomeName.contains('Buzul')) return const Color(0xFF1A3448);
    if (biomeName.contains('Volkanik')) return const Color(0xFF531C0E);
    if (biomeName.contains('Titan')) return const Color(0xFF2D1B42);
    return AppColors.soilGround;
  }

  @override
  bool shouldRepaint(covariant TileGridPainter oldDelegate) {
    if (terrain != oldDelegate.terrain) return true;
    if (terrain) {
      return grid.tiles != oldDelegate.grid.tiles ||
          grid.biomeName != oldDelegate.grid.biomeName;
    }
    return grid.playerPosition != oldDelegate.grid.playerPosition ||
        grid.playerFacing != oldDelegate.grid.playerFacing ||
        grid.rows != oldDelegate.grid.rows ||
        grid.columns != oldDelegate.grid.columns ||
        grid.otherPlayers != oldDelegate.grid.otherPlayers ||
        grid.enemies != oldDelegate.grid.enemies ||
        equippedSkinId != oldDelegate.equippedSkinId ||
        activeReactionEmoji != oldDelegate.activeReactionEmoji ||
        swing != oldDelegate.swing ||
        recoil != oldDelegate.recoil ||
        step != oldDelegate.step;
  }
}
