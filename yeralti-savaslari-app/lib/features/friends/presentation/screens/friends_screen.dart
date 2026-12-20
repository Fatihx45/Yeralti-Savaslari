import 'package:derin_kazi/core/audio/audio_service.dart';
import '../../../../core/widgets/game_layout_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../mining/application/game_notifier.dart';
import '../../domain/models/friend_model.dart';
import '../../../cosmetics/presentation/screens/cosmetics_screen.dart';
import '../../../multiplayer/presentation/screens/create_room_screen.dart';
import '../../../../core/localization/game_text.dart';

class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen>
    with SingleTickerProviderStateMixin {
  bool get isEn => ref.read(gameNotifierProvider).player.languageCode == 'en';

  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showFriendProfileModal(BuildContext context, FriendModel friend) {
    final skin = availableSkins.firstWhere(
      (s) => s.id == friend.equippedSkinId,
      orElse: () => availableSkins.first,
    );

    showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            // Avatar ve İsim
            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppColors.shopPanel,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.goldText, width: 2),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.person_rounded,
                      size: 28,
                      color: skin.shirtColor,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            friend.name,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            friend.playerTag,
                            style: const TextStyle(
                              color: AppColors.goldText,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        friend.status.displayName,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // İstatistik Kartları
            Row(
              children: [
                _buildModalStat(
                  'Kupa',
                  '${friend.trophies}',
                  AppColors.goldText,
                ),
                const SizedBox(width: 8),
                _buildModalStat(
                  tx(isEn, 'Bölüm', 'Stage'),
                  '${friend.stage}',
                  AppColors.neonGreen,
                ),
                const SizedBox(width: 8),
                _buildModalStat(
                  'Canavar',
                  '${friend.enemiesKilled}',
                  AppColors.badgeRed,
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Aksiyon Butonları
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.goldText,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (c) => const CreateRoomScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.videogame_asset, size: 18),
                    label: Text(
                      tx(isEn, 'Odaya Çağır / Oyna', 'Invite to room / Play'),
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(
                    Icons.person_remove,
                    color: AppColors.badgeRed,
                  ),
                  onPressed: () {
                    ref
                        .read(gameNotifierProvider.notifier)
                        .removeFriend(friend.uid);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          tx(
                            isEn,
                            '${friend.name} arkadaş listenizden çıkarıldı.',
                            '${friend.name} was removed from your friends.',
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModalStat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.hudPanel,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 10),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String playerTag) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      decoration: const BoxDecoration(
        color: AppColors.hudPanel,
        border: Border(
          bottom: BorderSide(color: AppColors.outline, width: 1.5),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.primaryText,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.people_alt, color: AppColors.lavaOrange, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              tx(isEn, 'Sosyal & arkadaşlar', 'Social & friends'),
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
            ),
          ),
          // Oyuncu Etiket Çipi
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.panelBox,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.goldText.withValues(alpha: 0.6),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'ID: $playerTag',
                  style: const TextStyle(
                    color: AppColors.goldText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: playerTag));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          tx(
                            isEn,
                            'Oyuncu etiketiniz panoya kopyalandı',
                            'Your player tag was copied',
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Icon(
                    Icons.copy,
                    size: 13,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(
    GameLayoutMetrics metrics,
    int friendCount,
    int requestCount,
  ) {
    return Container(
      color: AppColors.hudPanel,
      child: TabBar(
        onTap: (_) => AudioService().playClick(),
        controller: _tabController,
        indicatorColor: AppColors.lavaOrange,
        indicatorWeight: 3,
        labelColor: AppColors.lavaOrange,
        unselectedLabelColor: Colors.white60,
        labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        tabs: [
          Tab(
            height: metrics.tabHeight,
            text: tx(
              isEn,
              'Arkadaşlar ($friendCount)',
              'Friends ($friendCount)',
            ),
          ),
          Tab(
            height: metrics.tabHeight,
            text: tx(isEn, 'Ara / ekle', 'Find / add'),
          ),
          Tab(
            height: metrics.tabHeight,
            text: tx(
              isEn,
              'İstekler ($requestCount)',
              'Requests ($requestCount)',
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameNotifierProvider);
    final player = gameState.player;
    final notifier = ref.read(gameNotifierProvider.notifier);

    final metrics = GameLayoutMetrics(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            if (!keyboard)
              // 1. Üst Başlık & Profil Etiketi
              _buildHeader(context, player.playerTag),

            // 2. Sekmeler (Tabs)
            _buildTabBar(
              metrics,
              player.friends.length,
              player.friendRequests.length,
            ),

            // 3. Sekme İçerikleri
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // SEKME 1: ARKADAŞ LİSTESİ
                  _buildFriendsListTab(player.friends, notifier),

                  // SEKME 2: ARKADAŞ ARA & EKLE
                  _buildAddFriendTab(notifier),

                  // SEKME 3: GELEN İSTEKLER
                  _buildRequestsTab(player.friendRequests, notifier),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SEKME 1: ARKADAŞ LİSTESİ
  Widget _buildFriendsListTab(
    List<FriendModel> friends,
    GameNotifier notifier,
  ) {
    if (friends.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.people_outline, color: Colors.white24, size: 40),
              const SizedBox(height: 12),
              Text(
                tx(isEn, 'Henüz arkadaşınız yok.', 'You have no friends yet.'),
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                tx(
                  isEn,
                  'Diğer madencileri ekleyerek birlikte kazı yapın',
                  'Add other miners to dig together',
                ),
                style: TextStyle(color: Colors.white38, fontSize: 12),
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.goldText,
                  foregroundColor: Colors.black,
                ),
                onPressed: () => _tabController.animateTo(1),
                icon: const Icon(Icons.person_add, size: 16),
                label: Text(
                  tx(isEn, 'Arkadaş Ekle', 'Add friend'),
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: friends.length,
      itemBuilder: (context, index) {
        final friend = friends[index];
        final skin = availableSkins.firstWhere(
          (s) => s.id == friend.equippedSkinId,
          orElse: () => availableSkins.first,
        );

        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppColors.shopPanel,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: friend.status == FriendStatus.online
                  ? AppColors.neonGreen.withValues(alpha: 0.6)
                  : AppColors.panelBox,
              width: friend.status == FriendStatus.online ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              // Avatar
              InkWell(
                onTap: () => _showFriendProfileModal(context, friend),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.goldText.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.person_rounded,
                      size: 22,
                      color: skin.shirtColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Bilgiler
              Expanded(
                child: InkWell(
                  onTap: () => _showFriendProfileModal(context, friend),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              friend.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            friend.playerTag,
                            style: const TextStyle(
                              color: AppColors.goldText,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        friend.status.displayName,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Hediye Al Butonu
              if (friend.hasGiftAvailable)
                IconButton(
                  tooltip: tx(
                    isEn,
                    'Hediyeyi Kabul Et (+15 Enerji, +50 Altın)',
                    'Accept gift (+15 energy, +50 gold)',
                  ),
                  icon: const Icon(
                    Icons.card_giftcard,
                    color: AppColors.neonGreen,
                    size: 22,
                  ),
                  onPressed: () {
                    notifier.claimFriendGift(friend.uid);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          tx(
                            isEn,
                            '${friend.name}\'ın hediyesi alındı',
                            '${friend.name}\'s gift was accepted',
                          ),
                        ),
                      ),
                    );
                  },
                )
              // Hediye Gönder Butonu
              else if (!friend.giftSentToday)
                IconButton(
                  tooltip: tx(
                    isEn,
                    'Hediye Gönder (+15 Enerji)',
                    'Send gift (+15 energy)',
                  ),
                  icon: const Icon(
                    Icons.send_rounded,
                    color: AppColors.goldText,
                    size: 20,
                  ),
                  onPressed: () {
                    notifier.sendFriendGift(friend.uid);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          tx(
                            isEn,
                            '${friend.name}\'a hediye gönderildi',
                            'Gift sent to ${friend.name}',
                          ),
                        ),
                      ),
                    );
                  },
                ),

              // Odaya Çağır Butonu
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.shopPanel,
                  foregroundColor: AppColors.goldText,
                  side: const BorderSide(color: AppColors.goldText, width: 1),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (c) => const CreateRoomScreen()),
                  );
                },
                child: Text(
                  tx(isEn, 'Davet et', 'Invite'),
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // SEKME 2: ARKADAŞ ARA & EKLE
  Widget _buildAddFriendTab(GameNotifier notifier) {
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        // Arama Kutusu
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.hudPanel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            children: [
              const Icon(Icons.search, color: AppColors.goldText, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 13,
                  ),
                  decoration: InputDecoration(
                    hintText: tx(
                      isEn,
                      'Oyuncu Adı veya #Etiket yazın...',
                      'Type a player name or #tag...',
                    ),
                    hintStyle: TextStyle(color: Colors.white38, fontSize: 12),
                    border: InputBorder.none,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.goldText,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  final text = _searchController.text.trim();
                  if (text.isNotEmpty) {
                    final success = notifier.sendFriendRequest(text);
                    if (success) {
                      _searchController.clear();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            tx(
                              isEn,
                              '$text oyuncusuna istek gönderildi',
                              'Request sent to $text',
                            ),
                          ),
                        ),
                      );
                    }
                  }
                },
                child: Text(
                  tx(isEn, 'Ekle', 'Add'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // SEKME 3: GELEN İSTEKLER
  Widget _buildRequestsTab(List<String> requests, GameNotifier notifier) {
    if (requests.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.mark_email_read_outlined,
                color: Colors.white24,
                size: 36,
              ),
              SizedBox(height: 12),
              Text(
                tx(
                  isEn,
                  'Bekleyen arkadaşlık isteği yok.',
                  'No pending friend requests.',
                ),
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final req = requests[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppColors.shopPanel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.goldText.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.shopPanel,
                child: Icon(
                  Icons.hardware_rounded,
                  size: 18,
                  color: AppColors.steelLight,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      req,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tx(
                        isEn,
                        'Sana arkadaşlık isteği gönderdi',
                        'Sent you a friend request',
                      ),
                      style: TextStyle(color: Colors.white54, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.check_circle,
                  color: AppColors.neonGreen,
                  size: 26,
                ),
                onPressed: () {
                  notifier.acceptFriendRequest(req);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        tx(
                          isEn,
                          '$req arkadaş olarak eklendi',
                          '$req was added as a friend',
                        ),
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.cancel,
                  color: AppColors.badgeRed,
                  size: 26,
                ),
                onPressed: () {
                  notifier.rejectFriendRequest(req);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
