import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/forge_components.dart';
import '../../../../core/widgets/cave_scaffold.dart';
import '../../../mining/application/game_notifier.dart';
import '../../../mining/presentation/screens/mining_screen.dart';
import '../../application/matchmaking_notifier.dart';

class MatchmakingScreen extends ConsumerStatefulWidget {
  const MatchmakingScreen({super.key});

  @override
  ConsumerState<MatchmakingScreen> createState() => _MatchmakingScreenState();
}

class _MatchmakingScreenState extends ConsumerState<MatchmakingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _radarController;
  bool _navigatedToGame = false;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final player = ref.read(gameNotifierProvider).player;
      final country = player.languageCode == 'en' ? 'EN' : 'TR';
      ref.read(matchmakingProvider.notifier).startSearch(
            playerName: player.playerName,
            countryCode: country,
            maxPlayers: 4,
          );
    });
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  void _launchMatchedGame(MatchmakingState matchState) {
    if (_navigatedToGame || !mounted) return;
    _navigatedToGame = true;

    final myUid = matchState.players.isNotEmpty ? matchState.players.first.uid : '';
    final otherPlayers = matchState.toRemoteOtherPlayers(myUid);

    ref.read(gameNotifierProvider.notifier).initMultiplayerTeam(
          otherPlayers,
          seed: matchState.gridSeed,
        );

    Future.delayed(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MiningScreen()),
      );
    });
  }

  String _formatElapsed(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final matchState = ref.watch(matchmakingProvider);
    final isEn =
        ref.watch(gameNotifierProvider.select((s) => s.player.languageCode)) ==
            'en';

    ref.listen<MatchmakingState>(matchmakingProvider, (prev, next) {
      if (next.status == MatchmakingStatus.starting &&
          prev?.status != MatchmakingStatus.starting) {
        _launchMatchedGame(next);
      }
    });

    final bool found = matchState.status == MatchmakingStatus.starting;
    final Color stateColor = found ? AppColors.neonGreen : AppColors.cyanText;

    return CaveScaffold(
      showBack: false,
      title: isEn ? 'GLOBAL MATCHMAKING' : 'KÜRESEL EŞLEŞME',
      subtitle: isEn ? 'Battle royale arena' : 'Battle Royale arenası',
      icon: Icons.travel_explore_rounded,
      accent: AppColors.cyanText,
      actions: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.goldText.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.timer_outlined,
                  size: 16, color: AppColors.goldText),
              const SizedBox(width: 6),
              Text(
                _formatElapsed(matchState.elapsedSeconds),
                style: AppTheme.body.copyWith(
                  color: AppColors.goldText,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
      body: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLG),
        child: Row(
          children: [
            // Sol: Radar
            Expanded(
              flex: 4,
              child: GlassPanel(
                accent: stateColor,
                glow: true,
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 150,
                          height: 150,
                          child: AnimatedBuilder(
                            animation: _radarController,
                            builder: (context, _) => CustomPaint(
                              painter: _RadarPainter(
                                progress: _radarController.value,
                                color: stateColor,
                                found: found,
                              ),
                              child: Center(
                                child: Icon(
                                  found
                                      ? Icons.check_circle_rounded
                                      : Icons.public_rounded,
                                  size: 40,
                                  color: stateColor,
                                  shadows: [
                                    Shadow(color: stateColor, blurRadius: 14),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceMD),
                        Text(
                          found
                              ? (isEn
                                  ? 'Match Found! Entering mine...'
                                  : 'Eşleşme Tamam! Madene iniliyor...')
                              : (isEn
                                  ? 'Searching for opponents...'
                                  : 'Rakip oyuncular aranıyor...'),
                          textAlign: TextAlign.center,
                          style: AppTheme.body.copyWith(
                            color: AppColors.primaryText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceSM),
                        Text(
                          '${matchState.players.length} / ${matchState.maxPlayers}',
                          style: AppTheme.screenTitle.copyWith(
                            color: AppColors.goldText,
                            fontSize: 30,
                          ),
                        ),
                        Text(
                          isEn ? 'PLAYERS' : 'OYUNCU',
                          style: AppTheme.label.copyWith(
                            color: AppColors.secondaryText,
                            letterSpacing: 1.6,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spaceMD),

            // Sağ: Oyuncu yuvaları + iptal
            Expanded(
              flex: 6,
              child: Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      itemCount: matchState.maxPlayers,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppTheme.spaceSM),
                      itemBuilder: (context, index) {
                        final bool hasPlayer = index < matchState.players.length;
                        final player =
                            hasPlayer ? matchState.players[index] : null;
                        final Color c = hasPlayer
                            ? (index == 0
                                ? AppColors.goldText
                                : AppColors.neonGreen)
                            : AppColors.outline;
                        return GlassPanel(
                          accent: c,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spaceMD,
                            vertical: AppTheme.spaceSM + 2,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: c.withValues(alpha: 0.16),
                                  border: Border.all(color: c),
                                ),
                                child: hasPlayer
                                    ? Center(
                                        child: Text(
                                          player!.name.isEmpty
                                              ? '?'
                                              : player.name.characters.first
                                                  .toUpperCase(),
                                          style: AppTheme.cardTitle
                                              .copyWith(color: c, fontSize: 17),
                                        ),
                                      )
                                    : const Padding(
                                        padding: EdgeInsets.all(9),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.disabledText,
                                        ),
                                      ),
                              ),
                              const SizedBox(width: AppTheme.spaceMD),
                              Expanded(
                                child: Text(
                                  hasPlayer
                                      ? player!.name
                                      : (isEn
                                          ? 'Searching...'
                                          : 'Oyuncu bekleniyor...'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.body.copyWith(
                                    color: hasPlayer
                                        ? AppColors.primaryText
                                        : AppColors.disabledText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (hasPlayer) ...[
                                StatBadge(player!.countryCode,
                                    color: AppColors.cyanText),
                                const SizedBox(width: AppTheme.spaceSM),
                                const Icon(Icons.check_circle_rounded,
                                    size: 20, color: AppColors.neonGreen),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceSM),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ForgeDangerButton(
                      label: isEn ? 'Cancel Search' : 'Aramayı İptal Et',
                      icon: Icons.close_rounded,
                      minHeight: 44,
                      onPressed: found
                          ? null
                          : () async {
                              await ref
                                  .read(matchmakingProvider.notifier)
                                  .cancelSearch();
                              if (context.mounted) Navigator.pop(context);
                            },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dönen tarama ışınlı radar.
class _RadarPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool found;

  const _RadarPainter({
    required this.progress,
    required this.color,
    required this.found,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.18), Colors.transparent],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    final ring = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final f in [1.0, 0.72, 0.44]) {
      canvas.drawCircle(c, (r - 1.5) * f, ring);
    }
    canvas.drawLine(Offset(c.dx - r, c.dy), Offset(c.dx + r, c.dy), ring);
    canvas.drawLine(Offset(c.dx, c.dy - r), Offset(c.dx, c.dy + r), ring);

    if (!found) {
      final rect = Rect.fromCircle(center: c, radius: r);
      canvas.drawCircle(
        c,
        r - 1.5,
        Paint()
          ..shader = SweepGradient(
            colors: [
              Colors.transparent,
              color.withValues(alpha: 0.55),
            ],
            stops: const [0.75, 1.0],
            transform: GradientRotation(progress * 2 * math.pi),
          ).createShader(rect),
      );
      // Beliren noktalar
      final dot = Paint()..color = color;
      for (int i = 0; i < 3; i++) {
        final a = (i * 2.1 + 0.7);
        final d = r * (0.35 + 0.2 * i);
        final phase = ((progress + i * 0.3) % 1.0);
        dot.color = color.withValues(alpha: (1 - phase) * 0.9);
        canvas.drawCircle(
          Offset(c.dx + d * _cos(a), c.dy + d * _sin(a)),
          3 + 2 * (1 - phase),
          dot,
        );
      }
    }

    canvas.drawCircle(
      c,
      r - 1.5,
      Paint()
        ..color = color.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  static double _cos(double a) => math.cos(a);
  static double _sin(double a) => math.sin(a);

  @override
  bool shouldRepaint(covariant _RadarPainter old) =>
      old.progress != progress || old.found != found || old.color != color;
}
