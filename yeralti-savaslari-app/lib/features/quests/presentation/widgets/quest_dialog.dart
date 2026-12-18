import 'package:flutter/material.dart';
import '../../../../core/localization/game_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/cave_scaffold.dart';
import '../../../mining/application/game_notifier.dart';
import '../../../mining/presentation/screens/mining_screen.dart';
import '../../domain/models/daily_quest_model.dart';
import '../../../multiplayer/presentation/screens/matchmaking_screen.dart';

class QuestDialog extends ConsumerStatefulWidget {
  const QuestDialog({super.key});

  static void showQuestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const QuestDialog(),
    );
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
        return tx(en, 'KOLAY', 'EASY');
      case QuestDifficulty.medium:
        return tx(en, 'ORTA', 'MEDIUM');
      case QuestDifficulty.hard:
        return tx(en, 'ZOR', 'HARD');
      case QuestDifficulty.legendary:
        return tx(en, 'EFSANEVİ', 'LEGENDARY');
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
    final String remainingTimeStr = _formatRemainingTime(gameState.lastQuestResetTimestamp);

    final double overall = totalCount == 0 ? 0 : completedCount / totalCount;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 520),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1F2228), Color(0xFF121418)],
          ),
          border: Border.all(
            color: AppColors.goldText.withValues(alpha: 0.6),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.goldText.withValues(alpha: 0.22),
              blurRadius: 28,
              spreadRadius: -2,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Başlık şeridi
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.goldText.withValues(alpha: 0.20),
                      Colors.transparent,
                    ],
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.goldText.withValues(alpha: 0.3),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: AppColors.goldText.withValues(alpha: 0.16),
                        border: Border.all(color: AppColors.goldText),
                      ),
                      child: const Icon(Icons.assignment_turned_in_rounded,
                          color: AppColors.goldText, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tx(en, 'HAFTALIK GÖREVLER', 'WEEKLY QUESTS'),
                            style: AppTheme.screenTitle.copyWith(
                              fontSize: 21,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.timer_outlined,
                                  color: AppColors.cyanText, size: 13),
                              const SizedBox(width: 4),
                              Text(
                                tx(en, 'Yenilenmeye Kalan: $remainingTimeStr', 'Resets in: $remainingTimeStr'),
                                style: AppTheme.label.copyWith(
                                  color: AppColors.cyanText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded,
                          color: AppColors.secondaryText, size: 22),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // 2. Genel ilerleme
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          tx(en, 'Tamamlanan: $completedCount / $totalCount Görev', 'Completed: $completedCount / $totalCount quests'),
                          style: AppTheme.label.copyWith(
                            color: AppColors.primaryText,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.diamond_rounded,
                            size: 14, color: AppColors.cyanText),
                        const SizedBox(width: 4),
                        Text(
                          '${gameState.player.gems}',
                          style: AppTheme.label.copyWith(
                            color: AppColors.cyanText,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D0F12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: overall.clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: const LinearGradient(
                                colors: [AppColors.lavaDeep, AppColors.goldText],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 3. Zorluk filtreleri
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    _buildFilterChip('${tx(en, 'TÜMÜ', 'ALL')} (${allQuests.length})', null,
                        AppColors.goldText),
                    _buildFilterChip(
                        tx(en, 'KOLAY', 'EASY'), QuestDifficulty.easy, AppColors.neonGreen),
                    _buildFilterChip(
                        tx(en, 'ORTA', 'MEDIUM'), QuestDifficulty.medium, AppColors.goldText),
                    _buildFilterChip(
                        tx(en, 'ZOR', 'HARD'), QuestDifficulty.hard, AppColors.badgeRed),
                    _buildFilterChip(tx(en, 'EFSANEVİ', 'LEGENDARY'), QuestDifficulty.legendary,
                        AppColors.rarePurple),
                  ],
                ),
              ),

              // 4. Görev listesi
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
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

    return Opacity(
      opacity: quest.isClaimed ? 0.6 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(const Color(0xFF23262D), diffColor, 0.10)!,
              const Color(0xFF17191E),
            ],
          ),
          border: Border.all(color: border, width: ready ? 1.6 : 1),
          boxShadow: ready
              ? [
                  BoxShadow(
                    color: AppColors.neonGreen.withValues(alpha: 0.28),
                    blurRadius: 14,
                  ),
                ]
              : null,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Zorluk rengi şeridi
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: diffColor,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(14),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: diffColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: diffColor.withValues(alpha: 0.6),
                              ),
                            ),
                            child: Center(
                              child: Text(quest.iconEmoji,
                                  style: const TextStyle(fontSize: 21)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        quest.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.cardTitle
                                            .copyWith(fontSize: 16),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    StatBadge(diffLabel, color: diffColor),
                                  ],
                                ),
                                if (quest.description.isNotEmpty)
                                  Text(
                                    quest.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.label.copyWith(
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (!quest.isCompleted) ...[
                            const SizedBox(width: 8),
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => _handleDoQuest(context, quest),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.lavaOrange,
                                        AppColors.lavaDeep,
                                      ],
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        tx(en, 'GÖREVİ YAP', 'GO'),
                                        style: AppTheme.label.copyWith(
                                          color: AppColors.onLava,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      const Icon(Icons.arrow_forward_rounded,
                                          size: 14, color: AppColors.onLava),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 8,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D0F12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: quest.progress.clamp(0.0, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: quest.isCompleted
                                          ? AppColors.neonGreen
                                          : diffColor,
                                      boxShadow: [
                                        BoxShadow(
                                          color: (quest.isCompleted
                                                  ? AppColors.neonGreen
                                                  : diffColor)
                                              .withValues(alpha: 0.6),
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${quest.current}/${quest.target}',
                            style: AppTheme.label.copyWith(
                              color: AppColors.secondaryText,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.diamond_rounded,
                              size: 13, color: AppColors.cyanText),
                          const SizedBox(width: 2),
                          Text(
                            '+${quest.rewardGems}',
                            style: AppTheme.label.copyWith(
                              color: AppColors.cyanText,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.monetization_on_rounded,
                              size: 13, color: AppColors.goldText),
                          const SizedBox(width: 2),
                          Text(
                            '+${quest.rewardGold}',
                            style: AppTheme.label.copyWith(
                              color: AppColors.goldText,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      if (quest.isCompleted) ...[
                        const SizedBox(height: 10),
                        GlowButton(
                          minHeight: 38,
                          color: quest.isClaimed
                              ? AppColors.outline
                              : AppColors.neonGreen,
                          icon: quest.isClaimed
                              ? Icons.check_circle_rounded
                              : Icons.card_giftcard_rounded,
                          label: quest.isClaimed ? tx(en, 'ÖDÜL ALINDI', 'CLAIMED') : tx(en, 'ÖDÜLÜ AL', 'CLAIM'),
                          onPressed: quest.isClaimed
                              ? null
                              : () => ref
                                  .read(gameNotifierProvider.notifier)
                                  .claimQuestReward(quest.id),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, QuestDifficulty? difficulty, Color color) {
    final bool isSelected = _selectedDifficulty == difficulty;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _selectedDifficulty = difficulty),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isSelected
                ? color.withValues(alpha: 0.22)
                : Colors.white.withValues(alpha: 0.04),
            border: Border.all(
              color: isSelected ? color : AppColors.outline,
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Text(
            label,
            style: AppTheme.label.copyWith(
              color: isSelected ? color : AppColors.secondaryText,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ),
    );
  }
}
