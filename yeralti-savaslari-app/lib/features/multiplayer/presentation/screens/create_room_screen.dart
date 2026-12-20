import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../application/lobby_notifier.dart';
import 'lobby_screen.dart';
import '../../../../core/localization/game_text.dart';
import '../../../mining/application/game_notifier.dart';

class CreateRoomScreen extends ConsumerStatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  ConsumerState<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends ConsumerState<CreateRoomScreen> {
  int _playerCount = 4; // Dokümanda önerilen varsayılan değer: 4

  Widget _buildPlayerCounter(bool isEn) {
    return Center(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.panelBox,
                ),
                icon: const Icon(Icons.remove, color: AppColors.primaryText),
                onPressed: _playerCount > 1
                    ? () => setState(() => _playerCount--)
                    : null,
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.shopPanel,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.goldText, width: 2),
                ),
                child: Text(
                  '$_playerCount ${tx(isEn, 'oyuncu', 'players')}',
                  style: const TextStyle(
                    color: AppColors.goldText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.panelBox,
                ),
                icon: const Icon(Icons.add, color: AppColors.primaryText),
                onPressed: _playerCount < 10
                    ? () => setState(() => _playerCount++)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: _playerCount.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            activeColor: AppColors.goldText,
            inactiveColor: AppColors.outline,
            onChanged: (val) => setState(() => _playerCount = val.round()),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBox(bool isEn) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.shopPanel,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.lavaOrange, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _playerCount >= 8
                  ? tx(
                      isEn,
                      'Büyük Grup (17×31 Izgara & %35 Takım Bonusu)',
                      'Large group (17×31 grid, 35% team bonus)',
                    )
                  : _playerCount >= 6
                  ? tx(
                      isEn,
                      'Genişletilmiş Grup (17×27 Izgara & %25 Takım Bonusu)',
                      'Extended group (17×27 grid, 25% team bonus)',
                    )
                  : tx(
                      isEn,
                      'Standart Grup (13×23 Izgara & Katkı Oranlı Kazanç)',
                      'Standard group (13×23 grid, earnings by contribution)',
                    ),
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateButton(BuildContext context, bool isEn) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lavaOrange,
          foregroundColor: AppColors.onLava,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        onPressed: () {
          ref
              .read(lobbyNotifierProvider.notifier)
              .createRoom(maxPlayers: _playerCount);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (ctx) => const LobbyScreen()),
          );
        },
        icon: const Icon(Icons.meeting_room, size: 20),
        label: Text(
          tx(
            isEn,
            'Odayı oluştur ve lobiye geç',
            'Create room and go to lobby',
          ),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn = ref.watch(gameNotifierProvider).player.languageCode == 'en';
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          tx(isEn, 'Ekip kazısı oluştur', 'Create team dig'),
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.hudPanel,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.outline, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.groups, color: AppColors.goldText, size: 28),
                    SizedBox(width: 10),
                    Text(
                      tx(isEn, 'Oda Ayarları', 'Room settings'),
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tx(
                    isEn,
                    'Odanıza katılacak maksimum oyuncu sayısını belirleyin (1 - 10 Oyuncu):',
                    'Choose the maximum number of players for your room (1 - 10):',
                  ),
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 24),

                // Oyuncu Sayısı Sayacı & Slider
                _buildPlayerCounter(isEn),
                const SizedBox(height: 16),

                // Bilgilendirme Kutusu
                _buildInfoBox(isEn),
                const SizedBox(height: 28),

                // Oda Oluştur Butonu
                _buildCreateButton(context, isEn),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
