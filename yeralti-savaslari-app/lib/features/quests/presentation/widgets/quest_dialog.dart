import '../../../../core/widgets/game_layout_metrics.dart';
import 'package:flutter/material.dart';
import '../../../../core/localization/game_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

import '../../../mining/application/game_notifier.dart';
import '../../../mining/presentation/screens/mining_screen.dart';
import '../../domain/models/daily_quest_model.dart';
import '../../../multiplayer/presentation/screens/matchmaking_screen.dart';

IconData _questIcon(QuestActionType t) {
  switch (t) {
    case QuestActionType.dig:
      return Icons.hardware_rounded;
    case QuestActionType.gold:
      return Icons.monetization_on_rounded;
    case QuestActionType.potion:
      return Icons.science_rounded;
    case QuestActionType.tool:
      return Icons.build_rounded;
    case QuestActionType.combo:
      return Icons.bolt_rounded;
    case QuestActionType.emerald:
      return Icons.hexagon_rounded;
    case QuestActionType.tnt:
      return Icons.local_fire_department_rounded;
    case QuestActionType.chest:
      return Icons.inventory_2_rounded;
    case QuestActionType.pvp:
      return Icons.sports_martial_arts_rounded;
    case QuestActionType.boss:
      return Icons.workspace_premium_rounded;
    case QuestActionType.depth:
      return Icons.south_rounded;
    case QuestActionType.prestige:
      return Icons.military_tech_rounded;
  }
}

class QuestDialog extends ConsumerStatefulWidget {
  const QuestDialog({super.key});

  static void showQuestDialog(BuildContext context) {
    showDialog(context: context, builder: (ctx) => const QuestDialog());
  }

  @override
  ConsumerState<QuestDialog> createState() => _QuestDialogState();
}

class _QuestDialogState extends ConsumerState<QuestDialog> {
  bool get en => ref.watch(gameNotifierProvider).player.languageCode == 'en';

  QuestDifficulty? _selectedDifficulty; // null = Tümü

  String _formatRemainingTime(int lastResetTimestamp) {
    if (lastResetTimestamp <= 0) return tx(en, '7 gün', '7 days');
    const int sevenDaysMs = 7 * 24 * 60 * 60 * 1000;
    final int nextReset = lastResetTimestamp + sevenDaysMs;
    final int diffMs = nextReset - DateTime.now().millisecondsSinceEpoch;

    if (diffMs <= 0) return tx(en, 'Yenileniyor...', 'Refreshing...');

    final duration = Duration(milliseconds: diffMs);
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;

    if (days > 0) {
      return tx(en, '$days gün $hours saat', '${days}d ${hours}h');
    } else {
      return tx(en, '$hours saat $minutes dakika', '${hours}h ${minutes}m');
    }
  }

  Color _getDifficultyColor(QuestDifficulty difficulty) {
    switch (difficulty) {
      case QuestDifficulty.easy:
        return AppColors.neonGreen;
      case QuestDifficulty.medium:
        return AppColors.goldText;
      case QuestDifficulty.hard:
        return AppColors.badgeRed;
      case QuestDifficulty.legendary:
        return AppColors.rarePurple;
    }
  }

  String _getDifficultyLabel(QuestDifficulty difficulty) {
    switch (difficulty) {
      case QuestDifficulty.easy:
        return tx(en, 'Kolay', 'Easy');
      case QuestDifficulty.medium:
        return tx(en, 'Orta', 'Medium');
      case QuestDifficulty.hard:
        return tx(en, 'Zor', 'Hard');
      case QuestDifficulty.legendary:
        return tx(en, 'Efsanevi', 'Legendary');
    }
  }

  void _handleDoQuest(BuildContext context, DailyQuestModel quest) {
    Navigator.pop(context); // Diyalogu kapat

    if (quest.actionType == QuestActionType.pvp) {
      // Gerçek Küresel Eşleşme Ekranına Yönlendir
      Navigator.push(
        context,
        MaterialPageRoute(builder: (ctx) => const MatchmakingScreen()),
      );
    } else {
      // Solo Madencilik Başlat & Yönlendir
      ref.read(gameNotifierProvider.notifier).startSoloGame();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (ctx) => const MiningScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameNotifierProvider);
    final allQuests = gameState.quests;
    final filteredQuests = _selectedDifficulty == null
        ? allQuests
        : allQuests.where((q) => q.difficulty == _selectedDifficulty).toList();

    final completedCount = allQuests.where((q) => q.isCompleted).length;
    final totalCount = allQuests.length;
    final String remainingTimeStr = _formatRemainingTime(
      gameState.lastQuestResetTimestamp,
    );

    final double overall = totalCount == 0 ? 0 : completedCount / totalCount;

    final metrics = GameLayoutMetrics(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 520),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.shopPanel,
          border: Border.all(
            color: AppColors.goldText.withValues(alpha: 0.6),
            width: 1.4,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 12, right: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.assignment_turned_in_rounded,
                      color: AppColors.goldText,
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tx(en, 'Haftalık görevler', 'Weekly quests'),
                        style: AppTheme.screenTitle.copyWith(
                          fontSize: metrics.heading,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '$completedCount / $totalCount',
                      style: AppTheme.label,
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.timer_outlined,
                      color: AppColors.cyanText,
                      size: 14,
                    ),
                    const SizedBox(width: 3),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 165),
                      child: Text(
                        tx(
                          en,
                          'Kalan: $remainingTimeStr',
                          'Left: $remainingTimeStr',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.label.copyWith(
                          color: AppColors.cyanText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.diamond_rounded,
                      color: AppColors.cyanText,
                      size: 14,
                    ),
                    Text(' ${gameState.player.gems}', style: AppTheme.label),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
              ),
              LinearProgressIndicator(
                value: overall,
                minHeight: 3,
                color: AppColors.goldText,
                backgroundColor: AppColors.background,
              ),
              // 3. Zorluk filtreleri
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                child: Row(
                  children: [
                    _buildFilterChip(
                      '${tx(en, 'TÜMÜ', 'ALL')} (${allQuests.length})',
                      null,
                      AppColors.goldText,
                    ),
                    _buildFilterChip(
                      tx(en, 'Kolay', 'Easy'),
                      QuestDifficulty.easy,
                      AppColors.neonGreen,
                    ),
                    _buildFilterChip(
                      tx(en, 'Orta', 'Medium'),
                      QuestDifficulty.medium,
                      AppColors.goldText,
                    ),
                    _buildFilterChip(
                      tx(en, 'Zor', 'Hard'),
                      QuestDifficulty.hard,
                      AppColors.badgeRed,
                    ),
                    _buildFilterChip(
                      tx(en, 'Efsanevi', 'Legendary'),
                      QuestDifficulty.legendary,
                      AppColors.rarePurple,
                    ),
                  ],
                ),
              ),

              // 4. Görev listesi
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(8, 2, 8, 6),
                  itemCount: filteredQuests.length,
                  itemBuilder: (context, index) =>
                      _buildQuestCard(context, filteredQuests[index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestCard(BuildContext context, DailyQuestModel quest) {
    final diffColor = _getDifficultyColor(quest.difficulty);
    final diffLabel = _getDifficultyLabel(quest.difficulty);
    final bool ready = quest.isCompleted && !quest.isClaimed;
    final Color border = quest.isCompleted
        ? (quest.isClaimed ? AppColors.outline : AppColors.neonGreen)
        : diffColor.withValues(alpha: 0.45);

    return Container(
      margin: const EdgeInsets.only(bottom: 3),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      decoration: BoxDecoration(
        color: AppColors.panelBox,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(_questIcon(quest.actionType), size: 19, color: diffColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        quest.title,
                        style: AppTheme.cardTitle.copyWith(
                          fontSize: 14,
                          height: 1.15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      diffLabel,
                      style: AppTheme.label.copyWith(
                        color: diffColor,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                if (quest.description.isNotEmpty)
                  Text(
                    quest.description,
                    style: AppTheme.label.copyWith(
                      fontSize: 10,
                      height: 1.15,
                      color: AppColors.secondaryText,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 76,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${quest.current}/${quest.target}',
                    style: AppTheme.label,
                  ),
                ),
                const SizedBox(height: 3),
                LinearProgressIndicator(
                  value: quest.progress.clamp(0.0, 1.0),
                  minHeight: 5,
                  color: quest.isCompleted ? AppColors.neonGreen : diffColor,
                  backgroundColor: AppColors.outline,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 103,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  const Icon(
                    Icons.diamond_rounded,
                    size: 13,
                    color: AppColors.cyanText,
                  ),
                  Text(
                    ' +${quest.rewardGems}  ',
                    style: AppTheme.label.copyWith(color: AppColors.cyanText),
                  ),
                  const Icon(
                    Icons.monetization_on_rounded,
                    size: 13,
                    color: AppColors.goldText,
                  ),
                  Text(
                    ' +${quest.rewardGold}',
                    style: AppTheme.label.copyWith(color: AppColors.goldText),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 93,
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                backgroundColor: ready
                    ? AppColors.neonGreen
                    : AppColors.panelBox,
                foregroundColor: ready
                    ? AppColors.onLava
                    : AppColors.lavaOrange,
                side: ready
                    ? null
                    : const BorderSide(color: AppColors.lavaOrange),
                textStyle: AppTheme.label.copyWith(fontWeight: FontWeight.bold),
              ),
              onPressed: quest.isClaimed
                  ? null
                  : ready
                  ? () => ref
                        .read(gameNotifierProvider.notifier)
                        .claimQuestReward(quest.id)
                  : () => _handleDoQuest(context, quest),
              child: Text(
                quest.isClaimed
                    ? tx(en, 'Ödül alındı', 'Claimed')
                    : ready
                    ? tx(en, 'Ödülü al', 'Claim')
                    : tx(en, 'Görevi yap', 'GO'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    QuestDifficulty? difficulty,
    Color color,
  ) {
    final bool isSelected = _selectedDifficulty == difficulty;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _selectedDifficulty = difficulty),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isSelected
                ? color.withValues(alpha: 0.22)
                : AppColors.panelBox,
            border: Border.all(
              color: isSelected ? color : AppColors.outline,
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Text(
            label,
            style: AppTheme.label.copyWith(
              color: isSelected ? color : AppColors.secondaryText,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ),
    );
  }
}
