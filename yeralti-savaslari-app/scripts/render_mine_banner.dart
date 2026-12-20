// flutter test --no-pub scripts/render_mine_banner.dart --dart-define=BANNER_FONT=<path to a bold display font>
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:derin_kazi/core/game_art/mine_art.dart';
import 'package:derin_kazi/features/mining/domain/models/tile_model.dart';
import 'package:derin_kazi/features/mining/domain/models/grid_model.dart';
import 'package:derin_kazi/features/mining/presentation/painters/tile_grid_painter.dart';

void main() {
  test('Render feature art from the live board painters', () async {
    const path = String.fromEnvironment('BANNER_FONT');
    final bytes = await File(path).readAsBytes();
    await (FontLoader(
      'Display',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    const map = [
      '##xx##xxx####xx##x',
      '#x##...xx.....###x',
      'xx..............##',
      '#................x',
      '#................x',
      '#............xxxxx',
      '#....x..........##',
      'xx###xx....##x###x',
      '#x##xx###xx###xx##',
    ];
    final grid = GridModel(
      stage: 1,
      depth: 1,
      biomeName: 'Kızıl Toprak Vadisi',
      rows: 9,
      columns: 18,
      playerPosition: const Position(5, 3),
      tilesClearedInStage: 0,
      totalTilesInStage: 162,
      tiles: List.generate(
        9,
        (r) => List.generate(
          18,
          (k) => TileModel(
            id: '$r-$k',
            maxHp: 4,
            currentHp: r == 6 && k == 5 ? 1 : 4,
            type: switch (map[r][k]) {
              'x' => TileType.rock,
              '.' => TileType.empty,
              _ => TileType.soil,
            },
          ),
        ),
      ),
    );
    c.save();
    c.translate(-10, -11);
    c.scale(2);
    TileGridPainter(grid: grid, terrain: true).paint(c, const Size(522, 261));
    c.restore();
    final p = Paint();
    c.drawCircle(
      const Offset(173, 266),
      155,
      p
        ..shader = const RadialGradient(
          colors: [Color(0x60ff9020), Colors.transparent],
        ).createShader(const Rect.fromLTWH(18, 111, 310, 310)),
    );
    p.shader = null;
    miner(c, const Offset(168, 284), 10, outfit('default_blue'), swing: 1.15);
    creature(
      c,
      const Offset(856, 211),
      6.3,
      'Haydut Kazıcı',
      boss: false,
      elite: false,
    );
    creature(
      c,
      const Offset(841, 363),
      4.6,
      'Maden Sıçanı',
      boss: false,
      elite: false,
    );
    for (final d in [
      const Offset(302, 319),
      const Offset(308, 345),
      const Offset(313, 285),
    ]) {
      c.drawRect(
        Rect.fromCenter(center: d, width: 8, height: 8),
        p..color = brass,
      );
    }
    void title(String text, double y, double fontSize, Color color) {
      final tp = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Display',
            height: 1,
            fontSize: fontSize,
            letterSpacing: 1.4,
            color: color,
            shadows: const [
              Shadow(color: Color(0xff733618), offset: Offset(0, 5)),
            ],
          ),
        ),
      )..layout();
      tp.paint(c, Offset(534 - tp.width / 2, y));
      tp.dispose();
    }

    title('YERALTI', 123, 115, const Color(0xfffff2d6));
    title('SAVAŞLARI', 244, 92, brass);
    final picture = rec.endRecording();
    final img = await picture.toImage(1024, 500);
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    await File('build/mine-banner.png').writeAsBytes(png!.buffer.asUint8List());
    img.dispose();
    picture.dispose();
  });
}
