import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/forge_components.dart';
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

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLG),
          child: Column(
            children: [
              // Üst Başlık Satırı
              Row(
                children: [
                  const Icon(
                    Icons.travel_explore_rounded,
                    color: AppColors.cyanText,
                    size: 24,
                  ),
                  const SizedBox(width: AppTheme.spaceSM),
                  Text(
                    isEn ? 'GLOBAL MATCHMAKING' : 'KÜRESEL EŞLEŞME',
                    style: AppTheme.screenTitle,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceSM,
                      vertical: AppTheme.spaceXS,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.panelBox,
                      borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Text(
                      _formatElapsed(matchState.elapsedSeconds),
                      style: AppTheme.body.copyWith(
                        color: AppColors.goldText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceMD),

              // Orta Alan: Sol Radar | Sağ 4 Oyuncu Yuvası
              Expanded(
                child: Row(
                  children: [
                    // Sol: Radar Animasyonu
                    Expanded(
                      flex: 4,
                      child: ForgeCard(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            RotationTransition(
                              turns: _radarController,
                              child: Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.panelBox,
                                  border: Border.all(
                                    color: matchState.status ==
                                            MatchmakingStatus.starting
                                        ? AppColors.neonGreen
                                        : AppColors.lavaOrange,
                                    width: 2.5,
                                  ),
                                ),
                                child: Icon(
                                  matchState.status == MatchmakingStatus.starting
                                      ? Icons.check_circle_rounded
                                      : Icons.radar_rounded,
                                  size: 46,
                                  color: matchState.status ==
                                          MatchmakingStatus.starting
                                      ? AppColors.neonGreen
                                      : AppColors.lavaGlow,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceMD),
                            Text(
                              matchState.status == MatchmakingStatus.starting
                                  ? (isEn
                                      ? 'Match Found! Entering mine...'
                                      : 'Eşleşme Tamam! Madene iniliyor...')
                                  : (isEn
                                      ? 'Searching players worldwide...'
                                      : 'Dünyanın her yerinden oyuncular aranıyor...'),
                              textAlign: TextAlign.center,
                              style: AppTheme.body.copyWith(
                                color: AppColors.primaryText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXS),
                            Text(
                              '${matchState.players.length} / ${matchState.maxPlayers}',
                              style: AppTheme.cardTitle.copyWith(
                                color: AppColors.goldText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMD),

                    // Sağ: 4 Oyuncu Yuvası
                    Expanded(
                      flex: 6,
                      child: ForgeCard(
                        child: ListView.separated(
                          itemCount: matchState.maxPlayers,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppTheme.spaceSM),
                          itemBuilder: (context, index) {
                            final bool hasPlayer =
                                index < matchState.players.length;
                            final player =
                                hasPlayer ? matchState.players[index] : null;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.spaceMD,
                                vertical: AppTheme.spaceSM,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.panelBox,
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusChip),
                                border: Border.all(
                                  color: hasPlayer
                                      ? AppColors.outlineStrong
                                      : AppColors.outline,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    hasPlayer
                                        ? Icons.person_rounded
                                        : Icons.hourglass_empty_rounded,
                                    size: 18,
                                    color: hasPlayer
                                        ? AppColors.neonGreen
                                        : AppColors.disabledText,
                                  ),
                                  const SizedBox(width: AppTheme.spaceSM),
                                  Expanded(
                                    child: Text(
                                      hasPlayer
                                          ? player!.name
                                          : (isEn
                                              ? 'Searching...'
                                              : 'Oyuncu bekleniyor...'),
                                      style: AppTheme.body.copyWith(
                                        color: hasPlayer
                                            ? AppColors.primaryText
                                            : AppColors.disabledText,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (hasPlayer) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.hudPanel,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: AppColors.outline,
                                        ),
                                      ),
                                      child: Text(
                                        player!.countryCode,
                                        style: AppTheme.label.copyWith(
                                          color: AppColors.cyanText,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppTheme.spaceSM),
                                    const Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: 16,
                                      color: AppColors.neonGreen,
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spaceMD),

              // Alt: İptal Butonu
              Align(
                alignment: Alignment.centerRight,
                child: ForgeDangerButton(
                  label: isEn ? 'Cancel Search' : 'Aramayı İptal Et',
                  icon: Icons.close_rounded,
                  minHeight: 44,
                  onPressed: matchState.status == MatchmakingStatus.starting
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
      ),
    );
  }
}
