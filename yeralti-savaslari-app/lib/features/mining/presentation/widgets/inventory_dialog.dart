import '../../../../core/localization/game_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/cave_scaffold.dart';
import '../../../../core/widgets/forge_components.dart';
import '../../../../core/widgets/game_icons.dart';
import '../../application/game_notifier.dart';

class InventoryDialog extends ConsumerWidget {
  const InventoryDialog({super.key});

  static void showInventoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const InventoryDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameNotifierProvider);
    final player = gameState.player;
    final bool en = player.languageCode == 'en';

    final int totalSaleValue = (player.copper * 15) + (player.iron * 35) + (player.emeralds * 100);

    return ForgeDialog(
      accentColor: AppColors.lavaOrange,
      title: tx(en, 'MADENCİ ÇANTASI', 'MINER\'S BACKPACK'),
      icon: Icons.backpack_rounded,
      maxWidth: 480,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildItemCard(
            icon: Icons.circle,
            iconColor: resourceColor(Resource.copper),
            name: tx(en, 'Bakır Cevheri', 'Copper Ore'),
            count: player.copper,
            unitPrice: tx(en, '15 altın / adet', '15 gold each'),
            desc: tx(en, 'Kaya bloklarından çıkan temel maden.', 'Basic ore from rock blocks.'),
          ),
          const SizedBox(height: 8),
          _buildItemCard(
            icon: Icons.square_rounded,
            iconColor: resourceColor(Resource.iron),
            name: tx(en, 'Demir & Gümüş Külçesi', 'Iron & Silver Ingot'),
            count: player.iron,
            unitPrice: tx(en, '35 altın / adet', '35 gold each'),
            desc: tx(en, 'Sert katmanlardan elde edilen dayanıklı metal.', 'Durable metal from hard layers.'),
          ),
          const SizedBox(height: 8),
          _buildItemCard(
            icon: Icons.diamond_rounded,
            iconColor: AppColors.neonGreen,
            name: tx(en, 'Ham Zümrüt & Yakut', 'Raw Emerald & Ruby'),
            count: player.emeralds,
            unitPrice: tx(en, '100 altın + 1 elmas / adet', '100 gold + 1 gem each'),
            desc: tx(en, 'Mücevher damarlarından çıkan nadir taşlar.', 'Rare stones from gem veins.'),
          ),
          const SizedBox(height: 8),
          _buildItemCard(
            icon: Icons.whatshot_rounded,
            iconColor: AppColors.badgeRed,
            name: tx(en, 'Dinamit', 'Dynamite'),
            count: player.dynamites,
            unitPrice: tx(en, '3x3 patlayıcı', '3x3 explosive'),
            desc: tx(en, 'Hedeflenen 3x3 alanı anında temizler.', 'Instantly clears the targeted 3x3 area.'),
            actionWidget: player.dynamites > 0
                ? GlowButton(
                    label: tx(en, 'PATLAT', 'DETONATE'),
                    icon: Icons.flash_on_rounded,
                    color: AppColors.badgeRed,
                    minHeight: 36,
                    onPressed: () {
                      ref.read(gameNotifierProvider.notifier).useDynamite();
                      Navigator.of(context).pop();
                    },
                  )
                : null,
          ),
          const SizedBox(height: 8),
          _buildItemCard(
            icon: Icons.account_balance_rounded,
            iconColor: AppColors.goldText,
            name: tx(en, 'Antik Fosil & Eser', 'Ancient Fossil & Relic'),
            count: player.fossils,
            unitPrice: tx(en, 'Koleksiyon', 'Collection'),
            desc: tx(en, 'Derin kazılarda bulunan tarihi eserler.', 'Historic relics found in deep digs.'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx(en, 'Madenlerin toplam değeri', 'Total ore value'),
                        style: AppTheme.label
                            .copyWith(color: AppColors.secondaryText)),
                    const SizedBox(height: 2),
                    CostLabel(totalSaleValue, Resource.gold,
                        textColor: AppColors.goldText, size: 18),
                  ],
                ),
              ),
              GlowButton(
                label: tx(en, 'HEPSİNİ SAT', 'SELL ALL'),
                icon: Icons.sell_rounded,
                color: AppColors.neonGreen,
                minHeight: 44,
                onPressed: totalSaleValue > 0
                    ? () => ref.read(gameNotifierProvider.notifier).sellAllOres()
                    : null,
              ),
            ],
          ),
        ],
      ),
      actions: [
        ForgeSecondaryButton(
          label: tx(en, 'Kapat', 'Close'),
          minHeight: 40,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _buildItemCard({
    required IconData icon,
    required Color iconColor,
    required String name,
    required int count,
    required String unitPrice,
    required String desc,
    Widget? actionWidget,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.panelBox,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: count > 0 ? AppColors.outlineStrong : AppColors.outline,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: iconColor.withValues(alpha: 0.6), width: 1),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'x$count',
                      style: TextStyle(
                        color: count > 0 ? AppColors.neonGreen : AppColors.disabledText,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      desc,
                      style: const TextStyle(color: AppColors.secondaryText, fontSize: 10),
                    ),
                    Text(
                      unitPrice,
                      style: const TextStyle(
                        color: AppColors.goldText,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (actionWidget != null) ...[
            const SizedBox(width: 8),
            actionWidget,
          ],
        ],
      ),
    );
  }
}

