import 'package:flutter/material.dart';
import '../../../../core/localization/game_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/cave_scaffold.dart';
import '../../../mining/presentation/screens/mining_screen.dart';
import '../../../mining/application/game_notifier.dart';
import '../../application/lobby_notifier.dart';
import '../../domain/models/remote_player_model.dart';
import '../widgets/friend_invite_dialog.dart';

class LobbyScreen extends ConsumerWidget {
  const LobbyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lobbyState = ref.watch(lobbyNotifierProvider);
    final bool en = ref.watch(gameNotifierProvider).player.languageCode == 'en';
    final room = lobbyState.currentRoom;

    if (room == null) {
      return CaveScaffold(
        title: tx(en, 'Bekleme odası', 'Waiting room'),
        icon: Icons.meeting_room_rounded,
        accent: AppColors.lavaOrange,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tx(en, 'Aktif bir oda bulunamadı.', 'No active room found.'),
                  style: AppTheme.body.copyWith(color: AppColors.primaryText)),
              const SizedBox(height: 16),
              GlowButton(
                label: tx(en, 'Geri dön', 'Go back'),
                icon: Icons.arrow_back_rounded,
                color: AppColors.lavaOrange,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      );
    }

    final isHost = room.hostUid == lobbyState.myUid;
    final myPlayer = room.players.firstWhere(
      (p) => p.uid == lobbyState.myUid,
      orElse: () => room.players.first,
    );

    return CaveScaffold(
      title: tx(en, 'Bekleme odası', 'Waiting room'),
      subtitle: '${room.players.length} / ${room.maxPlayers} ${tx(en, 'oyuncu', 'players')}',
      icon: Icons.meeting_room_rounded,
      accent: AppColors.lavaOrange,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassPanel(
                  accent: AppColors.goldText,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tx(en, 'Oda kodu', 'Room code'),
                              style: AppTheme.label.copyWith(
                                  color: AppColors.secondaryText,
                                  fontWeight: FontWeight.w700)),
                          Text(
                            room.roomId,
                            style: AppTheme.screenTitle.copyWith(
                                fontSize: 28,
                                color: AppColors.goldText,
                                letterSpacing: 4),
                          ),
                        ],
                      ),
                      const Spacer(),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.goldText,
                          side: const BorderSide(color: AppColors.goldText),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: room.roomId));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(tx(en, 'Oda kodu panoya kopyalandı!', 'Room code copied!'))),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: Text(tx(en, 'Kopyala', 'Copy')),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.lavaOrange,
                    side: const BorderSide(color: AppColors.lavaOrange),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => FriendInviteDialog.show(context),
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                  label: Text(tx(en, 'Arkadaş çağır / ID ile ekle', 'Invite friend / add by ID')),
                ),
                const SizedBox(height: 16),
                SectionLabel(
                  tx(en, 'Katılan madenciler', 'Miners joined'),
                  accent: AppColors.lavaOrange,
                  trailing: StatBadge(
                    '${room.players.length} / ${room.maxPlayers}',
                    color: AppColors.neonGreen,
                  ),
                ),
                const SizedBox(height: 10),
                for (final player in room.players)
                  _buildPlayerLobbyCard(player,
                      isCurrent: player.uid == lobbyState.myUid, en: en),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: myPlayer.isReady
                              ? AppColors.neonGreen
                              : AppColors.secondaryText,
                          side: BorderSide(
                            color: myPlayer.isReady
                                ? AppColors.neonGreen
                                : AppColors.outlineStrong,
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () =>
                            ref.read(lobbyNotifierProvider.notifier).toggleReady(),
                        icon: Icon(
                            myPlayer.isReady
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 18),
                        label: Text(myPlayer.isReady ? tx(en, 'Hazırsın', 'Ready') : tx(en, 'Hazır değil', 'Not ready')),
                      ),
                    ),
                    if (isHost) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlowButton(
                          label: tx(en, 'Kazıya başla', 'Start dig'),
                          icon: Icons.play_arrow_rounded,
                          color: AppColors.neonGreen,
                          onPressed: () {
                            ref.read(lobbyNotifierProvider.notifier).startMission();
                            ref.read(gameNotifierProvider.notifier).initMultiplayerTeam(
                                  room.players,
                                  seed: room.gridSeed,
                                  stage: room.stage,
                                );
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (ctx) => const MiningScreen()),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerLobbyCard(RemotePlayerModel player, {required bool isCurrent, required bool en}) {
    const List<Color> playerColors = [
      AppColors.lavaOrange,
      AppColors.badgeRed,
      AppColors.neonGreen,
      AppColors.goldText,
      AppColors.rarePurple,
      AppColors.lavaGlow,
    ];
    final color = playerColors[player.colorIndex % playerColors.length];

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassPanel(
        accent: isCurrent ? AppColors.neonGreen : AppColors.outlineStrong,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                player.displayName.isNotEmpty
                    ? player.displayName[0].toUpperCase()
                    : 'M',
                style: AppTheme.label.copyWith(
                    color: AppColors.onLava, fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      player.displayName,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.label.copyWith(
                          color: AppColors.primaryText,
                          fontSize: 14,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (player.isHost) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.workspace_premium_rounded,
                        size: 15, color: AppColors.goldText),
                  ],
                  if (isCurrent) ...[
                    const SizedBox(width: 6),
                    Text(tx(en, '(Sen)', '(You)'),
                        style: AppTheme.label.copyWith(color: AppColors.neonGreen)),
                  ],
                ],
              ),
            ),
            StatBadge(
              player.isReady ? tx(en, 'Hazır', 'Ready') : tx(en, 'Bekliyor', 'Waiting'),
              color: player.isReady ? AppColors.neonGreen : AppColors.badgeRed,
            ),
          ],
        ),
      ),
    );
  }
}
