import '../../../../core/widgets/game_layout_metrics.dart';
import '../../../../core/game_art/miner_portrait.dart';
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

    final small = MediaQuery.sizeOf(context).height < 350;
    final settings = <Widget>[
      // A. Ekip büyüklüğü
      _buildTeamSizePanel(context, lang, isEn, small),
      const SizedBox(height: 6),

      // B. Harita ve takım bonusu
      _buildBonusPanel(
        aiTeamState.teamBonusPercentage,
        unlockedStage,
        stageConfig,
        lang,
        isEn,
      ),

      // C. Lobideki madenciler
    ];
    final heading = _buildMinersHeading(context, lang);
    final members = <Widget>[
      _buildMinerCard(
        name: gameState.player.playerName,
        skin: gameState.player.equippedSkinId,
        icon: Icons.workspace_premium_rounded,
        color: AppColors.goldText,
        specialty:
            "${AppStrings.tr('captain', lang: lang)} · ${gameState.player.playerTag}",
        isUser: true,
        isEn: isEn,
      ),
      ...aiTeamState.activeMiners.map((bot) {
        final isFriend = bot.name.contains('#');
        return _buildMinerCard(
          name: bot.name,
          icon: isFriend ? Icons.person_rounded : _specialtyIcon(bot.specialty),
          color: isFriend ? AppColors.lavaOrange : bot.color,
          specialty: isFriend
              ? (isEn ? 'Invited Friend' : 'Davet Edilen Arkadaş')
              : _getSpecialtyTitle(bot.specialty, isEn),
          isUser: false,
          isEn: isEn,
        );
      }),
      if (aiTeamState.activeMiners.length < _selectedTeamSize - 1)
        _buildInviteSlot(context, lang),
    ];
    return CaveScaffold(
      compact: true,
      title: isEn ? 'Team dig lobby' : 'Ekip kazısı lobisi',
      subtitle: isEn ? '1-10 player team dig' : '1-10 kişilik ekip kazısı',
      icon: Icons.groups_rounded,
      accent: AppColors.lavaOrange,
      body: LayoutBuilder(
        builder: (context, box) {
          final m = GameLayoutMetrics(context);
          if (m.columns(box.maxWidth, 250) < 2) {
            return ListView(
              padding: const EdgeInsets.all(8),
              children: [...settings, heading, ...members],
            );
          }
          return Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: ListView(children: settings)),
                const SizedBox(width: 8),
                Expanded(
                  flex: 6,
                  child: LayoutBuilder(
                    builder: (context, right) {
                      final count = m.columns(right.maxWidth, 155);
                      return Column(
                        children: [
                          heading,
                          Expanded(
                            child: SingleChildScrollView(
                              child: Wrap(
                                spacing: 6,
                                children: [
                                  for (final member in members)
                                    SizedBox(
                                      width:
                                          (right.maxWidth - 6 * (count - 1)) /
                                          count,
                                      child: member,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottom: _buildStartBar(context, isEn),
    );
  }

  Widget _buildTeamSizePanel(
    BuildContext context,
    String lang,
    bool isEn,
    bool small,
  ) {
    return GlassPanel(
      padding: const EdgeInsets.all(7),
      accent: AppColors.lavaOrange,
      glow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(
            AppStrings.tr('team_capacity', lang: lang),
            accent: AppColors.lavaOrange,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.panelBox,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.outline),
              ),
              child: Text(
                '$_selectedTeamSize',
                style: AppTheme.screenTitle.copyWith(
                  color: AppColors.lavaOrange,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              activeTrackColor: AppColors.lavaOrange,
              inactiveTrackColor: AppColors.panelBox,
              thumbColor: Colors.white,
              overlayColor: AppColors.lavaOrange.withValues(alpha: 0.2),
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
          if (!small)
            Wrap(
              spacing: 3,
              children: List.generate(10, (i) {
                final bool on = i < _selectedTeamSize;
                return Icon(
                  Icons.person_rounded,
                  size: 15,
                  color: on
                      ? (i == 0 ? AppColors.goldText : AppColors.lavaOrange)
                      : AppColors.outline,
                );
              }),
            ),
          const SizedBox(height: 6),
          Text(
            isEn
                ? '1 Player (You) + ${_selectedTeamSize - 1} bot miners'
                : '1 Oyuncu (Sen) + ${_selectedTeamSize - 1} bot madenci',
            style: AppTheme.label.copyWith(color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }

  Widget _buildBonusPanel(
    double teamBonus,
    int unlockedStage,
    StageConfig stageConfig,
    String lang,
    bool isEn,
  ) {
    return GlassPanel(
      padding: const EdgeInsets.all(7),
      accent: AppColors.goldText,
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.panelBox,
              border: Border.all(color: AppColors.outline),
            ),
            child: const Icon(
              Icons.military_tech_rounded,
              color: AppColors.goldText,
              size: 18,
            ),
          ),
          const SizedBox(width: AppTheme.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${tx(isEn, 'Ekip bonusu', 'Team bonus')} +${(teamBonus * 100).toInt()}%',
                  style: AppTheme.cardTitle.copyWith(
                    color: AppColors.goldText,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${AppStrings.tr('stage', lang: lang)} $unlockedStage • ${biomeLabel(stageConfig.biomeName, isEn)} (${stageConfig.rows}x${stageConfig.columns})',
                  style: AppTheme.label.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMinersHeading(BuildContext context, String lang) {
    return SectionLabel(
      AppStrings.tr('lobby_miners_ready', lang: lang),
      accent: AppColors.lavaOrange,
      trailing: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => FriendInviteDialog.show(context),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.panelBox,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.person_add_rounded,
                  size: 15,
                  color: AppColors.lavaOrange,
                ),
                const SizedBox(width: 5),
                Text(
                  AppStrings.tr('invite_friend_id', lang: lang),
                  style: AppTheme.label.copyWith(
                    color: AppColors.lavaOrange,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInviteSlot(BuildContext context, String lang) {
    return InkWell(
      onTap: () => FriendInviteDialog.show(context),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.lavaOrange.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.lavaOrange,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              AppStrings.tr('invite_to_slot', lang: lang),
              style: AppTheme.label.copyWith(
                color: AppColors.lavaOrange,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartBar(BuildContext context, bool isEn) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        border: Border(
          top: BorderSide(color: AppColors.lavaOrange.withValues(alpha: 0.35)),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        child: GlowButton(
          minHeight: 42,
          icon: Icons.play_arrow_rounded,
          label: isEn
              ? 'Start $_selectedTeamSize-player team dig'
              : '$_selectedTeamSize kişilik ekip kazısını başlat',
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
    );
  }

  Widget _buildMinerCard({
    required String name,
    String skin = "default_blue",
    required IconData icon,
    required Color color,
    required String specialty,
    required bool isUser,
    required bool isEn,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GlassPanel(
        accent: color,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.panelBox,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.outline, width: 1.6),
              ),
              child: MinerPortrait(skin, uniform: isUser ? null : color),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body.copyWith(
                      color: isUser
                          ? AppColors.goldText
                          : AppColors.primaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    specialty,
                    style: AppTheme.label.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            if (MediaQuery.sizeOf(context).width >= 700)
              Tooltip(
                message: tx(isEn, 'Hazır', 'Ready'),
                child: Icon(icon, color: color, size: 16),
              ),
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
        return tx(
          isEn,
          'Dinamit & Alan Temizleyici',
          'Dynamite & Area Clearer',
        );
      case AiMinerSpecialty.speedDigger:
        return tx(isEn, 'Hızlı Tünel Açıcı', 'Fast Tunneler');
    }
  }
}
