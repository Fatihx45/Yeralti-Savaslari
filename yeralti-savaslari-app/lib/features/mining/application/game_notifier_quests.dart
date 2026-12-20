// Kademeli görev işlemleri. GameNotifier ile aynı kütüphanedir (part), davranış aynıdır.
// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member

part of 'game_notifier.dart';

extension GameNotifierQuests on GameNotifier {
  void claimQuestReward(String questId) {
    final questIdx = state.quests.indexWhere((q) => q.id == questId);
    if (questIdx < 0) return;

    final quest = state.quests[questIdx];
    if (!quest.isCompleted || quest.isClaimed) return;

    AudioService().cue("quest");
    _triggerHaptic('heavy');
    final updatedQuests = List<DailyQuestModel>.from(state.quests);
    updatedQuests[questIdx] = quest.copyWith(isClaimed: true);

    state = state.copyWith(
      player: state.player.copyWith(
        gold: state.player.gold + quest.rewardGold,
        gems: state.player.gems + quest.rewardGems,
      ),
      quests: updatedQuests,
      lastMessage: 'Görev Tamamlandı! +${quest.rewardGold} Altın +${quest.rewardGems} Elmas',
    );
    _advanceQuestTierIfDone();
    _saveState();
  }

  /// Mevcut kademenin tüm görevlerinin ödülü alındıysa bir sonraki kademeyi
  /// açar. Efsanevi kademe bitince Kolay'dan, daha zor bir turla yeniden başlar.
  void _advanceQuestTierIfDone() {
    if (state.quests.isEmpty || !state.quests.every((q) => q.isClaimed)) return;
    final next = nextQuestTier(state.quests.first.difficulty, state.questRound);
    state = state.copyWith(
      quests: questsForTier(next.tier, next.round),
      questRound: next.round,
    );
  }

  void _trackQuestProgress({
    int tiles = 0,
    int gold = 0,
    int potions = 0,
    int tools = 0,
    int combo = 0,
    int emeralds = 0,
    int tnt = 0,
    int chests = 0,
    int pvp = 0,
    int boss = 0,
    int depth = 0,
    int prestige = 0,
  }) {
    final updatedQuests = state.quests.map((q) {
      if (q.isClaimed) return q;

      int addVal = 0;
      if (q.actionType == QuestActionType.dig && tiles > 0) addVal = tiles;
      if (q.actionType == QuestActionType.gold && gold > 0) addVal = gold;
      if (q.actionType == QuestActionType.potion && potions > 0) addVal = potions;
      if (q.actionType == QuestActionType.tool && tools > 0) addVal = tools;
      if (q.actionType == QuestActionType.combo && combo > 0) {
        if (combo > q.current) return q.copyWith(current: combo);
        return q;
      }
      if (q.actionType == QuestActionType.emerald && emeralds > 0) addVal = emeralds;
      if (q.actionType == QuestActionType.tnt && tnt > 0) addVal = tnt;
      if (q.actionType == QuestActionType.chest && chests > 0) addVal = chests;
      if (q.actionType == QuestActionType.pvp && pvp > 0) addVal = pvp;
      if (q.actionType == QuestActionType.boss && boss > 0) addVal = boss;
      if (q.actionType == QuestActionType.depth && depth > 0) {
        if (depth > q.current) return q.copyWith(current: depth);
        return q;
      }
      if (q.actionType == QuestActionType.prestige && prestige > 0) addVal = prestige;

      if (addVal > 0) {
        return q.copyWith(current: q.current + addVal);
      }
      return q;
    }).toList();

    state = state.copyWith(quests: updatedQuests);
    _saveState();
  }
}
