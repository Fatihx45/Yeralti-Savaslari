import 'models/daily_quest_model.dart';

/// Kademe başına 3 görev. Oyuncu bir kademenin tüm görevlerini tamamlayıp
/// ödüllerini alınca bir sonraki kademe açılır.
final List<DailyQuestModel> _questTemplates = [
  const DailyQuestModel(
    id: 'q_dig_30',
    title: 'Acemi Madenci',
    description: 'Yeraltında 30 kutu kaz',
    target: 30,
    rewardGold: 250,
    rewardGems: 3,
    difficulty: QuestDifficulty.easy,
    actionType: QuestActionType.dig,
  ),
  const DailyQuestModel(
    id: 'q_gold_500',
    title: 'Altın Avcısı',
    description: 'Kazılardan 500 altın topla',
    target: 500,
    rewardGold: 300,
    rewardGems: 4,
    difficulty: QuestDifficulty.easy,
    actionType: QuestActionType.gold,
  ),
  const DailyQuestModel(
    id: 'q_potion_2',
    title: 'Hayatta Kalma',
    description: '2 adet Can/Enerji iksiri bul',
    target: 2,
    rewardGold: 350,
    rewardGems: 5,
    difficulty: QuestDifficulty.easy,
    actionType: QuestActionType.potion,
  ),
  const DailyQuestModel(
    id: 'q_tool_3',
    title: 'Alet Koleksiyoneri',
    description: 'Kutulardan 3 farklı alet çıkar',
    target: 3,
    rewardGold: 600,
    rewardGems: 8,
    difficulty: QuestDifficulty.medium,
    actionType: QuestActionType.tool,
  ),
  const DailyQuestModel(
    id: 'q_combo_5',
    title: 'Seri Kazıcı',
    description: 'Kazıda 5x kombo serisine ulaş',
    target: 5,
    rewardGold: 750,
    rewardGems: 10,
    difficulty: QuestDifficulty.medium,
    actionType: QuestActionType.combo,
  ),
  const DailyQuestModel(
    id: 'q_emerald_3',
    title: 'Zümrüt Madencisi',
    description: '3 adet yeşil zümrüt damarı kır',
    target: 3,
    rewardGold: 900,
    rewardGems: 12,
    difficulty: QuestDifficulty.medium,
    actionType: QuestActionType.emerald,
  ),
  const DailyQuestModel(
    id: 'q_tnt_3',
    title: 'Patlama Uzmanı',
    description: '3 adet TNT kutusu veya dinamit patlat',
    target: 3,
    rewardGold: 1500,
    rewardGems: 18,
    difficulty: QuestDifficulty.hard,
    actionType: QuestActionType.tnt,
  ),
  const DailyQuestModel(
    id: 'q_chest_2',
    title: 'Hazine Avcısı',
    description: '2 adet gizli hazine sandığı aç',
    target: 2,
    rewardGold: 1800,
    rewardGems: 20,
    difficulty: QuestDifficulty.hard,
    actionType: QuestActionType.chest,
  ),
  const DailyQuestModel(
    id: 'q_pvp_1',
    title: 'Arena Savaşçısı',
    description: 'Multiplayer veya BR maçında rakip vur',
    target: 1,
    rewardGold: 2200,
    rewardGems: 25,
    difficulty: QuestDifficulty.hard,
    actionType: QuestActionType.pvp,
  ),
  const DailyQuestModel(
    id: 'q_boss_1',
    title: 'Titan Avcısı',
    description: '1 adet 500 HP Titan Boss Çekirdeğini yok et',
    target: 1,
    rewardGold: 3500,
    rewardGems: 35,
    difficulty: QuestDifficulty.legendary,
    actionType: QuestActionType.boss,
  ),
  const DailyQuestModel(
    id: 'q_depth_5',
    title: 'Derin Maden Fatihi',
    description: '5. Derinlik / Katman seviyesine ulaş',
    target: 5,
    rewardGold: 4000,
    rewardGems: 40,
    difficulty: QuestDifficulty.legendary,
    actionType: QuestActionType.depth,
  ),
  const DailyQuestModel(
    id: 'q_prestige_1',
    title: 'Kusursuz Madenci',
    description: 'Prestij yapıp rütbeni 1 seviye yükselt',
    target: 1,
    rewardGold: 5000,
    rewardGems: 50,
    difficulty: QuestDifficulty.legendary,
    actionType: QuestActionType.prestige,
  ),
];

/// Kademe sırası: Kolay → Orta → Zor → Efsanevi.
const List<QuestDifficulty> kQuestTiers = [
  QuestDifficulty.easy,
  QuestDifficulty.medium,
  QuestDifficulty.hard,
  QuestDifficulty.legendary,
];

/// Efsanevi kademe bitince döngü Kolay'dan yeniden başlar; her turda hedefler
/// ve ödüller bu oranda büyür (tur 2: x1.5, tur 3: x2, ...).
const double kQuestRoundGrowth = 0.5;

/// Verilen kademenin görevleri. [round] 1'den büyükse hedef ve ödüller büyür.
List<DailyQuestModel> questsForTier(QuestDifficulty tier, int round) {
  final int r = round < 1 ? 1 : round;
  final double scale = 1 + kQuestRoundGrowth * (r - 1);
  return _questTemplates.where((q) => q.difficulty == tier).map((q) {
    if (r == 1) return q;
    final int target = (q.target * scale).ceil();
    return DailyQuestModel(
      id: '${q.id}_r$r',
      title: q.title,
      description: _describeWithTarget(q.description, q.target, target),
      target: target,
      rewardGold: (q.rewardGold * scale).round(),
      rewardGems: (q.rewardGems * scale).round(),
      difficulty: q.difficulty,
      actionType: q.actionType,
    );
  }).toList();
}

String _describeWithTarget(String text, int oldTarget, int newTarget) {
  final pattern = RegExp('\\b$oldTarget\\b');
  if (pattern.hasMatch(text)) {
    return text.replaceFirst(pattern, '$newTarget');
  }
  return '$text ($newTarget)';
}

/// Oyunun ilk görev listesi: tur 1, Kolay kademe.
List<DailyQuestModel> initialQuests() =>
    questsForTier(QuestDifficulty.easy, 1);

/// [tier] kademesinden sonra gelen kademe ve tur numarası.
({QuestDifficulty tier, int round}) nextQuestTier(
  QuestDifficulty tier,
  int round,
) {
  final int i = kQuestTiers.indexOf(tier);
  if (i < 0 || i == kQuestTiers.length - 1) {
    return (tier: kQuestTiers.first, round: round + 1);
  }
  return (tier: kQuestTiers[i + 1], round: round);
}

/// Eski kayıtlar tüm kademeleri aynı anda tutuyordu. Yüklenen listeyi tek
/// kademeye indirir: ödülü alınmamış görevi olan en düşük kademe kalır.
/// Hepsinin ödülü alınmışsa bir sonraki kademe başlar.
({List<DailyQuestModel> quests, int round}) normalizeQuests(
  List<DailyQuestModel> loaded,
  int round,
) {
  if (loaded.isEmpty) return (quests: initialQuests(), round: 1);
  final tiers = loaded.map((q) => q.difficulty).toSet();
  if (tiers.length == 1) return (quests: loaded, round: round);
  for (final tier in kQuestTiers) {
    final inTier = loaded.where((q) => q.difficulty == tier).toList();
    if (inTier.isNotEmpty && inTier.any((q) => !q.isClaimed)) {
      return (quests: inTier, round: round);
    }
  }
  final next = nextQuestTier(kQuestTiers.last, round);
  return (quests: questsForTier(next.tier, next.round), round: next.round);
}
