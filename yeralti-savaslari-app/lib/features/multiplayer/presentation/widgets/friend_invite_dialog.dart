import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../mining/application/game_notifier.dart';
import '../../../friends/domain/models/friend_model.dart';
import '../../../cosmetics/presentation/screens/cosmetics_screen.dart';
import '../../../ai_team/application/ai_team_engine.dart';
import '../../../../core/localization/game_text.dart';

class FriendInviteDialog extends ConsumerStatefulWidget {
  const FriendInviteDialog({super.key});

  static void show(BuildContext context) {
    showDialog(context: context, builder: (ctx) => const FriendInviteDialog());
  }

  @override
  ConsumerState<FriendInviteDialog> createState() => _FriendInviteDialogState();
}

class _FriendInviteDialogState extends ConsumerState<FriendInviteDialog> {
  final TextEditingController _idSearchController = TextEditingController();
  FriendModel? _foundFriend;

  @override
  void dispose() {
    _idSearchController.dispose();
    super.dispose();
  }

  void _searchFriendById() {
    final query = _idSearchController.text.trim();
    if (query.isEmpty) return;

    final allFriends = ref.read(gameNotifierProvider).player.friends;
    final found = allFriends
        .where(
          (f) =>
              f.playerTag.toLowerCase() == query.toLowerCase() ||
              f.name.toLowerCase() == query.toLowerCase() ||
              f.playerTag.toLowerCase() == '#$query'.toLowerCase(),
        )
        .firstOrNull;

    setState(() {
      if (found != null) {
        _foundFriend = found;
      } else {
        // Yeni bir oyuncu oluşturup davet etme seçeneği
        final cleanTag = query.startsWith('#') ? query : '#$query';
        _foundFriend = FriendModel(
          uid: 'friend_${DateTime.now().millisecondsSinceEpoch}',
          name: query.replaceAll('#', 'Madenci_'),
          playerTag: cleanTag,
          stage: 15,
          trophies: 250,
          equippedSkinId: 'skin_cyber_digger',
          status: FriendStatus.online,
          hasGiftAvailable: true,
        );
      }
    });
  }

  void _inviteToRoom(FriendModel friend) {
    // AI Ekip Lobisine arkadaşı dahil et
    ref
        .read(aiTeamNotifierProvider.notifier)
        .inviteFriendToTeam(friend.name, friend.playerTag);

    // Arkadaş listesine de ekle (eğer yoksa)
    final existing = ref
        .read(gameNotifierProvider)
        .player
        .friends
        .any((f) => f.uid == friend.uid);
    if (!existing) {
      ref
          .read(gameNotifierProvider.notifier)
          .acceptFriendRequest('${friend.name} ${friend.playerTag}');
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.shopPanel,
        content: Row(
          children: [
            const Icon(
              Icons.check_circle,
              color: AppColors.lavaOrange,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              tx(
                ref.read(gameNotifierProvider).player.languageCode == 'en',
                '${friend.name} ${friend.playerTag} odaya katıldı',
                '${friend.name} ${friend.playerTag} joined the room',
              ),
              style: const TextStyle(
                color: AppColors.primaryText,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isEn) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.hudPanel,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
        ),
        border: Border(
          bottom: BorderSide(color: AppColors.outline, width: 1.5),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.person_add_alt_1,
            color: AppColors.lavaOrange,
            size: 22,
          ),
          const SizedBox(width: 8),
          Text(
            tx(isEn, 'Arkadaşını odaya çağır', 'Invite a friend to the room'),
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white70, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildOwnIdStrip(BuildContext context, String playerTag, bool isEn) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.panelBox,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.goldText.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tx(isEn, 'Senin oyuncu ID numaran:', 'Your player ID:'),
                style: TextStyle(color: Colors.white60, fontSize: 10),
              ),
              Text(
                playerTag,
                style: const TextStyle(
                  color: AppColors.goldText,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.goldText,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.copy, size: 14),
            label: Text(
              tx(isEn, 'Kopyala', 'Copy'),
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: playerTag));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    tx(
                      isEn,
                      'ID numaranız panoya kopyalandı! Arkadaşınıza gönderin.',
                      'ID copied to clipboard! Send it to your friend.',
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isEn) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: AppColors.hudPanel,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.outline),
              ),
              child: TextField(
                controller: _idSearchController,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  hintText: tx(
                    isEn,
                    'Arkadaşının ID (#1042) veya İsmini Yaz...',
                    'Type your friend\'s ID (#1042) or name...',
                  ),
                  hintStyle: TextStyle(color: Colors.white38, fontSize: 11),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
                onSubmitted: (_) => _searchFriendById(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.lavaOrange,
              foregroundColor: AppColors.primaryText,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: _searchFriendById,
            child: Text(
              tx(isEn, 'Bul', 'Find'),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoundCard(bool isEn) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.panelBox,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.lavaOrange),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.person_rounded,
            size: 22,
            color: AppColors.steelLight,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _foundFriend!.name,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Text(
                  'ID: ${_foundFriend!.playerTag} • ${_foundFriend!.trophies} ${tx(isEn, 'Kupa', 'Trophies')}',
                  style: const TextStyle(
                    color: AppColors.goldText,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.lavaOrange,
              foregroundColor: AppColors.primaryText,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => _inviteToRoom(_foundFriend!),
            child: Text(
              tx(isEn, 'Odaya al', 'Add to room'),
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFriendRow(FriendModel friend, Color skinColor, bool isEn) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.hudPanel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          Icon(Icons.person_rounded, size: 20, color: skinColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  friend.name,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      friend.playerTag,
                      style: const TextStyle(
                        color: AppColors.goldText,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      friend.status.displayName,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.panelBox,
              foregroundColor: AppColors.lavaOrange,
              side: const BorderSide(color: AppColors.lavaOrange, width: 1),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            onPressed: () => _inviteToRoom(friend),
            child: Text(
              tx(isEn, 'Çağır', 'Invite'),
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(gameNotifierProvider.select((s) => s.player));
    final isEn = player.languageCode == 'en';
    final friends = player.friends;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 600),
        decoration: BoxDecoration(
          color: AppColors.hudPanel,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.lavaOrange, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Üst Başlık & Kapat Butonu
            _buildHeader(context, isEn),

            // 2. Kendi ID'ni Paylaşma Şeridi
            _buildOwnIdStrip(context, player.playerTag, isEn),

            // 3. ID ile Arkadaş Arama & Ekleme Çubuğu
            _buildSearchBar(isEn),

            // Arama Sonucu Kartı (Varsa)
            if (_foundFriend != null) _buildFoundCard(isEn),

            const SizedBox(height: 6),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                tx(isEn, 'Kayıtlı arkadaşların:', 'Your friends:'),
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),

            // 4. Mevcut Arkadaşlar Listesi
            Expanded(
              child: friends.isEmpty
                  ? Center(
                      child: Text(
                        tx(
                          isEn,
                          'Henüz arkadaşınız yok. Yukarıdan ID ile arayın',
                          'No friends yet. Search by ID above',
                        ),
                        style: TextStyle(color: Colors.white38, fontSize: 11),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      itemCount: friends.length,
                      itemBuilder: (context, index) {
                        final friend = friends[index];
                        final skin = availableSkins.firstWhere(
                          (s) => s.id == friend.equippedSkinId,
                          orElse: () => availableSkins.first,
                        );

                        return _buildFriendRow(friend, skin.shirtColor, isEn);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
