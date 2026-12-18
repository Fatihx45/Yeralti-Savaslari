import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/cave_scaffold.dart';
import '../../../mining/application/game_notifier.dart';
import '../../../mining/domain/models/stage_config_model.dart';
import '../../../mining/presentation/screens/mining_screen.dart';
import 'package:derin_kazi/features/ai_team/application/ai_team_engine.dart';
import 'package:derin_kazi/features/ai_team/domain/models/ai_miner_model.dart';
import '../../../multiplayer/presentation/widgets/friend_invite_dialog.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/game_text.dart';

class TeamLobbyScreen extends ConsumerStatefulWidget {
  const TeamLobbyScreen({super.key});

  @override
  ConsumerState<TeamLobbyScreen> createState() => _TeamLobbyScreenState();
}

class _TeamLobbyScreenState extends ConsumerState<TeamLobbyScreen> {
  int _selectedTeamSize = 4;

  @override
  Widget build(BuildContext context) {
    final aiTeamState = ref.watch(aiTeamNotifierProvider);
    final gameState = ref.watch(gameNotifierProvider);
    final int unlockedStage = gameState.player.unlockedStage;
    final stageConfig = StageConfigService.getConfig(unlockedStage);

    final String lang = gameState.player.languageCode;
    final bool isEn = lang == 'en';

    return CaveScaffold(
      title: isEn ? 'TEAM DIG LOBBY' : 'EKİP KAZISI LOBİSİ',
      subtitle: isEn
          ? '1-10 player team dig'
          : '1-10 kişilik ekip kazısı',
      icon: Icons.groups_rounded,
      accent: AppColors.neonGreen,
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spaceLG),
        children: [
          // A. Ekip büyüklüğü
          GlassPanel(
            accent: AppColors.neonGreen,
            glow: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel(
                  AppStrings.tr('team_capacity', lang: lang),
                  accent: AppColors.neonGreen,
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.neonGreen.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.neonGreen),
                    ),
                    child: Text(
                      '$_selectedTeamSize',
                      style: AppTheme.screenTitle.copyWith(
                        color: AppColors.neonGreen,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 6,
                    activeTrackColor: AppColors.neonGreen,
                    inactiveTrackColor: const Color(0xFF1C2A20),
                    thumbColor: Colors.white,
                    overlayColor: AppColors.neonGreen.withValues(alpha: 0.2),
                    activeTickMarkColor: Colors.transparent,
                    inactiveTickMarkColor: Colors.transparent,
                  ),
                  child: Slider(
                    value: _selectedTeamSize.toDouble(),
                    min: 1,
                    max: 10,
                    divisions: 9,
                    onChanged: (val) {
                      setState(() {
                        _selectedTeamSize = val.round();
                      });
                      ref
                          .read(aiTeamNotifierProvider.notifier)
                          .setTeamSize(_selectedTeamSize);
                    },
                  ),
                ),
                // Kişi ikonları: dolu = ekipte
                Wrap(
                  spacing: 6,
                  children: List.generate(10, (i) {
                    final bool on = i < _selectedTeamSize;
                    return Icon(
                      Icons.person_rounded,
                      size: 18,
                      color: on
                          ? (i == 0 ? AppColors.goldText : AppColors.neonGreen)
                          : AppColors.outline,
                    );
                  }),
                ),
                const SizedBox(height: 6),
                Text(
                  isEn
                      ? '1 Player (You) + ${_selectedTeamSize - 1} AI Miner Bots'
                      : '1 Oyuncu (Sen) + ${_selectedTeamSize - 1} Sistem Madenci Botu',
                  style: AppTheme.label.copyWith(color: AppColors.secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),

          // B. Harita ve takım bonusu
          GlassPanel(
            accent: AppColors.goldText,
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.goldText.withValues(alpha: 0.15),
                    border: Border.all(color: AppColors.goldText),
                  ),
                  child: const Icon(Icons.military_tech_rounded,
                      color: AppColors.goldText, size: 26),
                ),
                const SizedBox(width: AppTheme.spaceMD),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${AppStrings.tr('team_bonus', lang: lang)} +${(aiTeamState.teamBonusPercentage * 100).toInt()}%',
                        style: AppTheme.cardTitle.copyWith(
                          color: AppColors.goldText,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        '${AppStrings.tr('stage', lang: lang)} $unlockedStage • ${stageConfig.biomeName} (${stageConfig.rows}x${stageConfig.columns})',
                        style: AppTheme.label
                            .copyWith(color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceLG),

          // C. Lobideki madenciler
          SectionLabel(
            AppStrings.tr('lobby_miners_ready', lang: lang),
            accent: AppColors.cyanText,
            trailing: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => FriendInviteDialog.show(context),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.cyanText.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cyanText),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.person_add_rounded,
                          size: 15, color: AppColors.cyanText),
                      const SizedBox(width: 5),
                      Text(
                        AppStrings.tr('invite_friend_id', lang: lang),
                        style: AppTheme.label.copyWith(
                          color: AppColors.cyanText,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          _buildMinerCard(
            name:
                '${gameState.player.playerName} (${AppStrings.tr('captain', lang: lang)}) [${gameState.player.playerTag}]',
            icon: Icons.workspace_premium_rounded,
            color: AppColors.goldText,
            specialty: isEn ? 'Team Leader' : 'Takım Lideri',
            isUser: true,
            isEn: isEn,
          ),
          ...aiTeamState.activeMiners.map((bot) {
            final isFriend = bot.name.contains('#');
            return _buildMinerCard(
              name: bot.name,
              icon: isFriend
                  ? Icons.person_rounded
                  : _specialtyIcon(bot.specialty),
              color: isFriend ? AppColors.cyanText : bot.color,
              specialty: isFriend
                  ? (isEn ? 'Invited Friend' : 'Davet Edilen Arkadaş')
                  : _getSpecialtyTitle(bot.specialty, isEn),
              isUser: false,
              isEn: isEn,
            );
          }),
          if (aiTeamState.activeMiners.length < _selectedTeamSize - 1)
            InkWell(
              onTap: () => FriendInviteDialog.show(context),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.cyanText.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_circle_outline_rounded,
                        color: AppColors.cyanText, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      AppStrings.tr('invite_to_slot', lang: lang),
                      style: AppTheme.label.copyWith(
                        color: AppColors.cyanText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottom: Container(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          border: Border(
            top: BorderSide(
              color: AppColors.lavaOrange.withValues(alpha: 0.35),
            ),
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          child: GlowButton(
            icon: Icons.play_arrow_rounded,
            label: isEn
                ? 'START $_selectedTeamSize-PLAYER TEAM DIG'
                : '$_selectedTeamSize KİŞİLİK EKİP KAZISINI BAŞLAT',
            onPressed: () {
              ref.read(aiTeamNotifierProvider.notifier).startSimulation();
              ref
                  .read(gameNotifierProvider.notifier)
                  .startTeamMiningStage(_selectedTeamSize);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (ctx) => const MiningScreen()),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMinerCard({
    required String name,
    required IconData icon,
    required Color color,
    required String specialty,
    required bool isUser,
    required bool isEn,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceSM),
      child: GlassPanel(
        accent: color,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 1.6),
                boxShadow: [
                  BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 10),
                ],
              ),
              child: Center(
                child: Icon(icon, size: 22, color: color),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body.copyWith(
                      color: isUser ? AppColors.goldText : AppColors.primaryText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    specialty,
                    style: AppTheme.label
                        .copyWith(color: AppColors.secondaryText),
                  ),
                ],
              ),
            ),
            StatBadge(tx(isEn, 'HAZIR', 'READY'),
                color: AppColors.neonGreen, icon: Icons.check_circle_rounded),
          ],
        ),
      ),
    );
  }

  IconData _specialtyIcon(AiMinerSpecialty specialty) {
    switch (specialty) {
      case AiMinerSpecialty.goldHunter:
        return Icons.search_rounded;
      case AiMinerSpecialty.bossBreaker:
        return Icons.shield_rounded;
      case AiMinerSpecialty.dynamiteExpert:
        return Icons.local_fire_department_rounded;
      case AiMinerSpecialty.speedDigger:
        return Icons.bolt_rounded;
    }
  }

  String _getSpecialtyTitle(AiMinerSpecialty specialty, bool isEn) {
    switch (specialty) {
      case AiMinerSpecialty.goldHunter:
        return tx(isEn, 'Değerli Maden Arayıcısı', 'Ore Prospector');
      case AiMinerSpecialty.bossBreaker:
        return tx(isEn, 'Boss ve Sert Kaya Kırıcı', 'Boss & Hard Rock Breaker');
      case AiMinerSpecialty.dynamiteExpert:
        return tx(isEn, 'Dinamit & Alan Temizleyici', 'Dynamite & Area Clearer');
      case AiMinerSpecialty.speedDigger:
        return tx(isEn, 'Hızlı Tünel Açıcı', 'Fast Tunneler');
    }
  }
}
