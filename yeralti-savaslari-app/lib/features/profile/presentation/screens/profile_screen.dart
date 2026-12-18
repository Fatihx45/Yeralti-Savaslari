import 'package:flutter/material.dart';
import '../../../../core/localization/game_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/cave_scaffold.dart';
import '../../../../core/widgets/forge_components.dart';
import '../../../../core/widgets/game_icons.dart';
import '../../../mining/application/game_notifier.dart';
import '../../../mining/domain/models/player_state_model.dart';
import '../../../cosmetics/presentation/screens/cosmetics_screen.dart';
import '../../../../core/localization/app_strings.dart';

const Map<String, List<String>> _badgeEn = {
  'ach_first_dig': ['Rookie Digger', 'Dig your first block underground'],
  'ach_tiles_50': ['Rock Crusher', 'Break 50 blocks in total'],
  'ach_tiles_200': ['Deep Mine Conqueror', 'Dig 200 blocks in total'],
  'ach_tnt_master': ['Dynamite & TNT Expert', 'Use explosives on at least 3 bosses or hard layers'],
  'ach_stage_10': ['Mini-Boss Slayer', 'Reach stage 10'],
  'ach_stage_50': ['Red Earth Conqueror', 'Defeat the Red Earth Valley boss at stage 50'],
  'ach_stage_100': ['Copper Master', 'Reach stage 100, Copper Slopes'],
  'ach_stage_250': ['Emerald King', 'Defeat the Emerald Caves boss at stage 250'],
  'ach_stage_500': ['GREAT TITAN CONQUEROR', 'Reach stage 500 and destroy the legendary Titan Core'],
  'ach_gold_1000': ['Gold Hunter', 'Collect at least 1,000 gold in total'],
  'ach_gold_10000': ['Millionaire Miner', 'Earn 10,000 gold in total'],
  'ach_gems_50': ['Gem Collector', 'Hold at least 25 gems in your vault'],
  'ach_prestige_1': ['Flawless Prestige', 'Reset your rank to earn a Prestige level'],
  'ach_br_warrior': ['Arena Warrior', 'Join a Battle Royale or Team Dig match'],
  'ach_friend_1': ['Loyal Team Captain', 'Add at least 1 friend to your favorites'],
};

const Map<String, String> _catEn = {
  'TÜMÜ': 'ALL', 'KAZI': 'DIG', 'BOSS': 'BOSS', 'SERVET': 'WEALTH', 'EKİP': 'TEAM',
};

class BadgeItem {
  final String id;
  final String title;
  final String desc;
  final IconData icon;
  final int rewardGems;
  final String category;
  final int targetValue;
  final int Function(GameState) getCurrentValue;
  final bool Function(GameState) isUnlocked;

  const BadgeItem({
    required this.id,
    required this.title,
    required this.desc,
    required this.icon,
    required this.rewardGems,
    required this.category,
    required this.targetValue,
    required this.getCurrentValue,
    required this.isUnlocked,
  });
}

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String _selectedCategory = 'TÜMÜ';

  final List<BadgeItem> _allBadges = [
    // 1. KAZI & MADEN ROZETLERİ
    BadgeItem(
      id: 'ach_first_dig',
      title: 'Acemi Kazıcı',
      desc: 'Yeraltında ilk kutunu kaz',
      icon: Icons.hardware_rounded,
      rewardGems: 5,
      category: 'KAZI',
      targetValue: 1,
      getCurrentValue: (state) => state.player.tilesBrokenTotal.clamp(0, 1),
      isUnlocked: (state) => state.player.tilesBrokenTotal >= 1,
    ),
    BadgeItem(
      id: 'ach_tiles_50',
      title: 'Kaya Parçalayan',
      desc: 'Toplam 50 kutu kır',
      icon: Icons.grid_view_rounded,
      rewardGems: 15,
      category: 'KAZI',
      targetValue: 50,
      getCurrentValue: (state) => state.player.tilesBrokenTotal.clamp(0, 50),
      isUnlocked: (state) => state.player.tilesBrokenTotal >= 50,
    ),
    BadgeItem(
      id: 'ach_tiles_200',
      title: 'Derin Maden Fatihi',
      desc: 'Toplam 200 kutu kazarak derinliklere in',
      icon: Icons.landscape_rounded,
      rewardGems: 30,
      category: 'KAZI',
      targetValue: 200,
      getCurrentValue: (state) => state.player.tilesBrokenTotal.clamp(0, 200),
      isUnlocked: (state) => state.player.tilesBrokenTotal >= 200,
    ),
    BadgeItem(
      id: 'ach_tnt_master',
      title: 'Dinamit & TNT Uzmanı',
      desc: 'En az 3 Boss veya zorlu katmanda patlayıcı kullan',
      icon: Icons.local_fire_department_rounded,
      rewardGems: 20,
      category: 'KAZI',
      targetValue: 3,
      getCurrentValue: (state) => state.player.bossesDefeatedTotal.clamp(0, 3),
      isUnlocked: (state) => state.player.bossesDefeatedTotal >= 1 || state.player.dynamites > 0,
    ),

    // 2. BÖLÜM & BOSS ROZETLERİ
    BadgeItem(
      id: 'ach_stage_10',
      title: 'Mini-Boss Fatihi',
      desc: '10. Bölüm seviyesine ulaş',
      icon: Icons.military_tech_rounded,
      rewardGems: 10,
      category: 'BOSS',
      targetValue: 10,
      getCurrentValue: (state) => state.player.unlockedStage.clamp(0, 10),
      isUnlocked: (state) => state.player.unlockedStage >= 10,
    ),
    BadgeItem(
      id: 'ach_stage_50',
      title: 'Kızıl Toprak Fatihi',
      desc: '50. Bölüm Kızıl Toprak Vadisi Bossunu yen',
      icon: Icons.terrain_rounded,
      rewardGems: 25,
      category: 'BOSS',
      targetValue: 50,
      getCurrentValue: (state) => state.player.unlockedStage.clamp(0, 50),
      isUnlocked: (state) => state.player.unlockedStage >= 50,
    ),
    BadgeItem(
      id: 'ach_stage_100',
      title: 'Bakır Ustası',
      desc: '100. Bölüm Bakır Yamaçları seviyesine ulaş',
      icon: Icons.circle,
      rewardGems: 35,
      category: 'BOSS',
      targetValue: 100,
      getCurrentValue: (state) => state.player.unlockedStage.clamp(0, 100),
      isUnlocked: (state) => state.player.unlockedStage >= 100,
    ),
    BadgeItem(
      id: 'ach_stage_250',
      title: 'Zümrüt Kralı',
      desc: '250. Bölüm Zümrüt Mağaraları Bossunu yen',
      icon: Icons.hexagon_rounded,
      rewardGems: 50,
      category: 'BOSS',
      targetValue: 250,
      getCurrentValue: (state) => state.player.unlockedStage.clamp(0, 250),
      isUnlocked: (state) => state.player.unlockedStage >= 250,
    ),
    BadgeItem(
      id: 'ach_stage_500',
      title: 'BÜYÜK TİTAN FATİHİ',
      desc: '500. Bölüme ulaş ve efsanevi Titan Çekirdeğini yok et',
      icon: Icons.workspace_premium_rounded,
      rewardGems: 100,
      category: 'BOSS',
      targetValue: 500,
      getCurrentValue: (state) => state.player.unlockedStage.clamp(0, 500),
      isUnlocked: (state) => state.player.unlockedStage >= 500,
    ),

    // 3. SERVET & PRESTİJ ROZETLERİ
    BadgeItem(
      id: 'ach_gold_1000',
      title: 'Altın Avcısı',
      desc: 'Yaşam boyu en az 1.000 altın topla',
      icon: Icons.monetization_on_rounded,
      rewardGems: 10,
      category: 'SERVET',
      targetValue: 1000,
      getCurrentValue: (state) => state.player.lifetimeEarnings.clamp(0, 1000),
      isUnlocked: (state) => state.player.lifetimeEarnings >= 1000,
    ),
    BadgeItem(
      id: 'ach_gold_10000',
      title: 'Milyoner Madenci',
      desc: 'Yaşam boyu 10.000 altın kazanca ulaş',
      icon: Icons.savings_rounded,
      rewardGems: 30,
      category: 'SERVET',
      targetValue: 10000,
      getCurrentValue: (state) => state.player.lifetimeEarnings.clamp(0, 10000),
      isUnlocked: (state) => state.player.lifetimeEarnings >= 10000,
    ),
    BadgeItem(
      id: 'ach_gems_50',
      title: 'Elmas Koleksiyoneri',
      desc: 'Kasanda en az 25 elmas biriktir',
      icon: Icons.diamond_rounded,
      rewardGems: 20,
      category: 'SERVET',
      targetValue: 25,
      getCurrentValue: (state) => state.player.gems.clamp(0, 25),
      isUnlocked: (state) => state.player.gems >= 25,
    ),
    BadgeItem(
      id: 'ach_prestige_1',
      title: 'Kusursuz Prestij',
      desc: 'Rütbeni sıfırlayarak Prestij seviyesi kazan',
      icon: Icons.bolt_rounded,
      rewardGems: 40,
      category: 'SERVET',
      targetValue: 2,
      getCurrentValue: (state) => state.player.rank.clamp(0, 2),
      isUnlocked: (state) => state.player.rank >= 2,
    ),

    // 4. SAVAŞ & EKİP ROZETLERİ
    BadgeItem(
      id: 'ach_br_warrior',
      title: 'Arena Savaşçısı',
      desc: 'Battle Royale veya Ekip Kazısı mücadelesine katıl',
      icon: Icons.shield_rounded,
      rewardGems: 25,
      category: 'EKİP',
      targetValue: 1,
      getCurrentValue: (state) => 1,
      isUnlocked: (state) => true,
    ),
    BadgeItem(
      id: 'ach_friend_1',
      title: 'Sadık Takım Kaptanı',
      desc: 'Favori takımına en az 1 arkadaş ekle',
      icon: Icons.groups_rounded,
      rewardGems: 15,
      category: 'EKİP',
      targetValue: 1,
      getCurrentValue: (state) => state.player.favoriteFriends.length.clamp(0, 1),
      isUnlocked: (state) => state.player.favoriteFriends.isNotEmpty,
    ),
  ];

  String _getRankTitle(int rank, bool en) {
    if (rank >= 5) return tx(en, 'Efsanevi Titan Fatihi', 'Legendary Titan Conqueror');
    if (rank >= 4) return tx(en, 'Usta Kazıcı', 'Master Digger');
    if (rank >= 3) return tx(en, 'Kıdemli Madenci', 'Senior Miner');
    if (rank >= 2) return tx(en, 'Çırak Madenci', 'Apprentice Miner');
    return tx(en, 'Acemi Madenci', 'Rookie Miner');
  }

  Color _skinColor(String skinId) {
    switch (skinId) {
      case 'gold_knight':
        return AppColors.goldText;
      case 'lava_miner':
        return AppColors.lavaOrange;
      case 'emerald_guardian':
        return AppColors.neonGreen;
      case 'crystal_lord':
        return AppColors.cyanText;
      default:
        return AppColors.steelLight;
    }
  }

  void _showEditNameDialog(BuildContext context, String currentName, bool en) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => ForgeDialog(
        accentColor: AppColors.goldText,
        title: tx(en, 'MADENCİ ADINI DEĞİŞTİR', 'CHANGE MINER NAME'),
        icon: Icons.badge_rounded,
        maxWidth: 420,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tx(en, 'Yeni adın oyunda ve ekip odalarında görünür.', 'Your new name shows in game and team rooms.'),
              style: AppTheme.label.copyWith(color: AppColors.secondaryText),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              maxLength: 16,
              style: AppTheme.body.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                hintText: tx(en, 'Örn: EfsaneMadenci', 'e.g. LegendMiner'),
                hintStyle: AppTheme.body.copyWith(color: AppColors.disabledText),
                prefixIcon: const Icon(Icons.person_rounded,
                    color: AppColors.goldText, size: 20),
                filled: true,
                fillColor: AppColors.background,
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.outline),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.goldText, width: 1.6),
                ),
              ),
            ),
          ],
        ),
        actions: [
          ForgeSecondaryButton(
            label: tx(en, 'İptal', 'Cancel'),
            minHeight: 40,
            onPressed: () => Navigator.pop(ctx),
          ),
          GlowButton(
            label: tx(en, 'KAYDET', 'SAVE'),
            icon: Icons.check_rounded,
            color: AppColors.goldText,
            minHeight: 44,
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                ref.read(gameNotifierProvider.notifier).setPlayerName(newName);
              }
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameNotifierProvider);
    final player = gameState.player;
    final showcaseIds = player.showcaseBadgeIds;
    final bool en = player.languageCode == 'en';

    final filteredBadges = _selectedCategory == 'TÜMÜ'
        ? _allBadges
        : _allBadges.where((b) => b.category == _selectedCategory).toList();

    return CaveScaffold(
      title: tx(en, 'MADENCİ PROFİLİ', 'MINER PROFILE'),
      subtitle: tx(en, 'Rozetler ve kariyer', 'Badges and career'),
      icon: Icons.badge_rounded,
      accent: AppColors.goldText,
      actions: [
        CostLabel(player.gems, Resource.gems),
        const SizedBox(width: 10),
        CostLabel(player.gold, Resource.gold),
      ],
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _buildMinerIdCard(context, player, showcaseIds),
          const SizedBox(height: 12),
          _buildCareerStatsBar(player, gameState),
          const SizedBox(height: 14),
          _buildCategoryFilter(en),
          const SizedBox(height: 10),
          ...filteredBadges
              .map((badge) => _buildBadgeCard(badge, gameState, showcaseIds)),
        ],
      ),
    );
  }

  Widget _buildMinerIdCard(
      BuildContext context, PlayerStateModel player, List<String> showcaseIds) {
    final lang = player.languageCode;
    final isEn = lang == 'en';
    final Color skin = _skinColor(player.equippedSkinId);
    final String initial = player.playerName.trim().isEmpty
        ? 'M'
        : player.playerName.trim().characters.first.toUpperCase();

    return GlassPanel(
      accent: AppColors.goldText,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (ctx) => const CosmeticsScreen())),
                borderRadius: BorderRadius.circular(40),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [skin.withValues(alpha: 0.55), AppColors.background],
                    ),
                    border: Border.all(color: skin, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Text(initial,
                      style: AppTheme.screenTitle.copyWith(fontSize: 26)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            player.playerName,
                            style: AppTheme.cardTitle.copyWith(fontSize: 22),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () =>
                              _showEditNameDialog(context, player.playerName, isEn),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: AppColors.goldText.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: AppColors.goldText.withValues(alpha: 0.7)),
                            ),
                            child: const Icon(Icons.edit_rounded,
                                color: AppColors.goldText, size: 14),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          _getRankTitle(player.rank, isEn),
                          style: AppTheme.label.copyWith(
                              color: AppColors.goldText,
                              fontWeight: FontWeight.w700),
                        ),
                        InkWell(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: player.playerTag));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isEn
                                    ? 'Player tag copied!'
                                    : 'Oyuncu etiketi kopyalandı!'),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.panelBox,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.outlineStrong),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(player.playerTag,
                                    style: AppTheme.label.copyWith(
                                        color: AppColors.secondaryText,
                                        fontWeight: FontWeight.w700)),
                                const SizedBox(width: 3),
                                const Icon(Icons.copy_rounded,
                                    size: 11, color: AppColors.secondaryText),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SectionLabel(
            AppStrings.tr('badge_showcase', lang: lang),
            accent: AppColors.goldText,
            trailing: Text(
              '${showcaseIds.length} / 3 ${isEn ? 'Equipped' : 'Kuşanıldı'}',
              style: AppTheme.label.copyWith(
                  color: AppColors.goldText, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(3, (index) {
              final String? badgeId =
                  index < showcaseIds.length ? showcaseIds[index] : null;
              final BadgeItem? badge = badgeId != null
                  ? _allBadges.firstWhere((b) => b.id == badgeId,
                      orElse: () => _allBadges.first)
                  : null;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                  decoration: BoxDecoration(
                    color: badge != null
                        ? AppColors.goldText.withValues(alpha: 0.12)
                        : AppColors.background.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: badge != null
                          ? AppColors.goldText.withValues(alpha: 0.7)
                          : AppColors.outline,
                    ),
                  ),
                  child: badge != null
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(badge.icon, size: 16, color: AppColors.goldText),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                (isEn ? (_badgeEn[badge.id])?.first : null) ?? badge.title,
                                style: AppTheme.label.copyWith(
                                    color: AppColors.primaryText,
                                    fontWeight: FontWeight.w700),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        )
                      : Center(
                          child: Text(
                            isEn ? 'Empty slot' : 'Boş yuva',
                            style: AppTheme.label
                                .copyWith(color: AppColors.disabledText),
                          ),
                        ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCareerStatsBar(PlayerStateModel player, GameState state) {
    int totalClaimed = 0;
    for (final b in _allBadges) {
      if (player.achievementIds.contains(b.id)) totalClaimed++;
    }
    final isEn = player.languageCode == 'en';

    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          _buildMiniStat(isEn ? 'BLOCKS DUG' : 'KAZILAN KUTU',
              '${player.tilesBrokenTotal}', Icons.grid_view_rounded, AppColors.cyanText),
          _buildStatDivider(),
          _buildMiniStat(isEn ? 'STAGE' : 'BÖLÜM', '${player.unlockedStage}/500',
              Icons.terrain_rounded, AppColors.neonGreen),
          _buildStatDivider(),
          _buildMiniStat(isEn ? 'BOSS WINS' : 'BOSS ZAFERİ',
              '${player.bossesDefeatedTotal}', Icons.military_tech_rounded, AppColors.badgeRed),
          _buildStatDivider(),
          _buildMiniStat(isEn ? 'BADGES' : 'ROZETLER',
              '$totalClaimed/${_allBadges.length}', Icons.emoji_events_rounded, AppColors.goldText),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 4),
              Text(value,
                  style: AppTheme.cardTitle.copyWith(fontSize: 16, color: color)),
            ],
          ),
          const SizedBox(height: 2),
          Text(label,
              style: AppTheme.label
                  .copyWith(color: AppColors.secondaryText, fontSize: 9.5)),
        ],
      ),
    );
  }

  Widget _buildStatDivider() =>
      Container(width: 1, height: 26, color: AppColors.outline);

  Widget _buildCategoryFilter(bool en) {
    final categories = ['TÜMÜ', 'KAZI', 'BOSS', 'SERVET', 'EKİP'];
    return SizedBox(
      height: 34,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final bool sel = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => setState(() => _selectedCategory = cat),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: sel
                      ? AppColors.goldText.withValues(alpha: 0.18)
                      : AppColors.panelBox,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: sel ? AppColors.goldText : AppColors.outline),
                ),
                child: Text(
                  en ? (_catEn[cat] ?? cat) : cat,
                  style: AppTheme.label.copyWith(
                    color: sel ? AppColors.goldText : AppColors.secondaryText,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBadgeCard(
      BadgeItem badge, GameState gameState, List<String> showcaseIds) {
    final bool en = gameState.player.languageCode == 'en';
    final List<String>? be = en ? _badgeEn[badge.id] : null;
    final bool isClaimed = gameState.player.achievementIds.contains(badge.id);
    final bool isReady = !isClaimed && badge.isUnlocked(gameState);
    final bool inShowcase = showcaseIds.contains(badge.id);
    final int currentVal = badge.getCurrentValue(gameState);
    final double progress = (currentVal / badge.targetValue).clamp(0.0, 1.0);
    final bool active = isClaimed || isReady;
    final Color accent = isReady
        ? AppColors.neonGreen
        : (inShowcase ? AppColors.goldText : AppColors.outlineStrong);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassPanel(
        accent: accent,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: (active ? AppColors.goldText : AppColors.outline)
                    .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: active ? AppColors.goldText : AppColors.outline),
              ),
              child: Icon(badge.icon,
                  size: 24,
                  color: active ? AppColors.goldText : AppColors.disabledText),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          be?[0] ?? badge.title,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.label.copyWith(
                            color: active
                                ? AppColors.primaryText
                                : AppColors.secondaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CostLabel(badge.rewardGems, Resource.gems, size: 12),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(be?[1] ?? badge.desc,
                      style: AppTheme.label
                          .copyWith(color: AppColors.secondaryText, fontSize: 10.5)),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: AppColors.background,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          active ? AppColors.neonGreen : AppColors.goldText),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text('$currentVal / ${badge.targetValue}',
                        style: AppTheme.label.copyWith(
                            color: AppColors.disabledText, fontSize: 9.5)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (isReady)
              GlowButton(
                label: tx(en, 'AL', 'CLAIM'),
                icon: Icons.diamond_rounded,
                color: AppColors.neonGreen,
                minHeight: 38,
                onPressed: () => ref
                    .read(gameNotifierProvider.notifier)
                    .claimAchievement(badge.id, badge.rewardGems),
              )
            else if (isClaimed)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                      inShowcase ? AppColors.goldText : AppColors.secondaryText,
                  side: BorderSide(
                      color: inShowcase ? AppColors.goldText : AppColors.outlineStrong),
                  backgroundColor:
                      inShowcase ? AppColors.goldText.withValues(alpha: 0.15) : null,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => ref
                    .read(gameNotifierProvider.notifier)
                    .toggleShowcaseBadge(badge.id),
                icon: Icon(
                    inShowcase ? Icons.star_rounded : Icons.add_rounded,
                    size: 14),
                label: Text(inShowcase ? tx(en, 'VİTRİNDE', 'SHOWN') : tx(en, 'VİTRİNE TAK', 'SHOWCASE'),
                    style: AppTheme.label
                        .copyWith(fontWeight: FontWeight.w800, fontSize: 10)),
              )
            else
              const Icon(Icons.lock_rounded,
                  size: 18, color: AppColors.disabledText),
          ],
        ),
      ),
    );
  }
}
