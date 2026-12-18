import 'package:flutter/material.dart';
import '../../../../core/localization/game_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/cave_scaffold.dart';
import '../../../mining/application/game_notifier.dart';

class SkinOption {
  final String id;
  final String name;
  final String iconEmoji;
  final Color shirtColor;
  final Color pantsColor;
  final Color helmetColor;
  final int costGems;

  const SkinOption({
    required this.id,
    required this.name,
    required this.iconEmoji,
    required this.shirtColor,
    required this.pantsColor,
    required this.helmetColor,
    this.costGems = 0,
  });
}

const availableSkins = [
  SkinOption(
    id: 'default_blue',
    name: 'Klasik Madenci',
    iconEmoji: '👷',
    shirtColor: Color(0xFF1E88E5),
    pantsColor: Color(0xFFE53935),
    helmetColor: AppColors.goldText,
    costGems: 0,
  ),
  SkinOption(
    id: 'gold_knight',
    name: 'Altın Muhafız',
    iconEmoji: '🛡️',
    shirtColor: AppColors.goldText,
    pantsColor: Color(0xFFB8860B),
    helmetColor: Color(0xFFFFF8DC),
    costGems: 5,
  ),
  SkinOption(
    id: 'lava_miner',
    name: 'Lav Savaşçısı',
    iconEmoji: '🔥',
    shirtColor: AppColors.lavaDeep,
    pantsColor: Color(0xFF212121),
    helmetColor: AppColors.lavaGlow,
    costGems: 10,
  ),
  SkinOption(
    id: 'emerald_guardian',
    name: 'Zümrüt Ustası',
    iconEmoji: '🟢',
    shirtColor: AppColors.neonGreen,
    pantsColor: Color(0xFF1B5E20),
    helmetColor: AppColors.neonGreenAccent,
    costGems: 15,
  ),
  SkinOption(
    id: 'crystal_lord',
    name: 'Kristal Lordu',
    iconEmoji: '💎',
    shirtColor: AppColors.cyanText,
    pantsColor: Color(0xFF006064),
    helmetColor: Color(0xFFE0F7FA),
    costGems: 25,
  ),
];

String skinName(SkinOption s, bool en) {
  if (!en) return s.name;
  const names = {
    'default_blue': 'Classic Miner',
    'gold_knight': 'Golden Guard',
    'lava_miner': 'Lava Warrior',
    'emerald_guardian': 'Emerald Master',
    'crystal_lord': 'Crystal Lord',
  };
  return names[s.id] ?? s.name;
}

class CosmeticsScreen extends ConsumerWidget {
  const CosmeticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameNotifierProvider);
    final activeSkinId = gameState.player.equippedSkinId;
    final bool en = gameState.player.languageCode == 'en';
    final SkinOption active = availableSkins.firstWhere(
      (s) => s.id == activeSkinId,
      orElse: () => availableSkins.first,
    );

    return CaveScaffold(
      title: tx(en, 'KOSTÜMLER & SKİNLER', 'COSTUMES & SKINS'),
      subtitle: tx(en, 'Madencini kişiselleştir', 'Customize your miner'),
      icon: Icons.checkroom_rounded,
      accent: AppColors.goldText,
      actions: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cyanText.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.diamond_rounded,
                  size: 16, color: AppColors.cyanText),
              const SizedBox(width: 6),
              Text(
                '${gameState.player.gems}',
                style: AppTheme.body.copyWith(
                  color: AppColors.primaryText,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
      body: LayoutBuilder(
        builder: (context, c) {
          final bool wide = c.maxWidth > 620;
          final preview = _buildPreview(active, en);
          final list = GridView.builder(
            padding: const EdgeInsets.all(AppTheme.spaceLG),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 230,
              mainAxisExtent: 216,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: availableSkins.length,
            itemBuilder: (context, index) {
              final skin = availableSkins[index];
              return _buildSkinCard(ref, skin, skin.id == activeSkinId, en);
            },
          );
          if (wide) {
            return Row(
              children: [
                SizedBox(width: c.maxWidth * 0.32, child: preview),
                Expanded(child: list),
              ],
            );
          }
          return list;
        },
      ),
    );
  }

  Widget _buildPreview(SkinOption skin, bool en) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      child: GlassPanel(
        accent: skin.shirtColor,
        glow: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      skin.shirtColor.withValues(alpha: 0.35),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Center(
                  child: FittedBox(child: _MinerFigure(skin: skin, scale: 2.4)),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            Text(
              skinName(skin, en),
              textAlign: TextAlign.center,
              style: AppTheme.screenTitle.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 4),
            StatBadge(tx(en, 'AKTİF KOSTÜM', 'ACTIVE COSTUME'),
                color: AppColors.neonGreen, icon: Icons.check_circle_rounded),
          ],
        ),
      ),
    );
  }

  Widget _buildSkinCard(WidgetRef ref, SkinOption skin, bool isEquipped, bool en) {
    return GlassPanel(
      accent: isEquipped ? AppColors.lavaOrange : skin.shirtColor,
      glow: isEquipped,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: RadialGradient(
                  colors: [
                    skin.shirtColor.withValues(alpha: 0.28),
                    Colors.black.withValues(alpha: 0.2),
                  ],
                ),
                border: Border.all(color: skin.shirtColor.withValues(alpha: 0.4)),
              ),
              child: Center(child: _MinerFigure(skin: skin)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            skinName(skin, en),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.cardTitle.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 8),
          GlowButton(
            minHeight: 38,
            color: isEquipped ? AppColors.neonGreen : AppColors.lavaOrange,
            icon: isEquipped
                ? Icons.check_circle_rounded
                : (skin.costGems == 0
                    ? Icons.checkroom_rounded
                    : Icons.diamond_rounded),
            label: isEquipped
                ? tx(en, 'KUŞANILDI', 'EQUIPPED')
                : (skin.costGems == 0 ? tx(en, 'KUŞAN', 'EQUIP') : '${skin.costGems} ${tx(en, 'AL', 'BUY')}'),
            onPressed: isEquipped
                ? null
                : () => ref
                    .read(gameNotifierProvider.notifier)
                    .equipSkin(skin.id, skin.costGems),
          ),
        ],
      ),
    );
  }
}

/// Basit madenci figürü: baret, yüz, gövde ve pantolon skin renkleriyle çizilir.
class _MinerFigure extends StatelessWidget {
  final SkinOption skin;
  final double scale;

  const _MinerFigure({required this.skin, this.scale = 1.0});

  @override
  Widget build(BuildContext context) {
    final double u = 14.0 * scale;
    return SizedBox(
      width: u * 5,
      height: u * 7.2,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Bacaklar
          Positioned(
            top: u * 4.6,
            child: Row(
              children: [
                _block(u * 1.1, u * 2.4, skin.pantsColor, 5),
                SizedBox(width: u * 0.2),
                _block(u * 1.1, u * 2.4, skin.pantsColor, 5),
              ],
            ),
          ),
          // Gövde
          Positioned(
            top: u * 2.3,
            child: _block(u * 2.6, u * 2.5, skin.shirtColor, 8),
          ),
          // Kollar
          Positioned(
            top: u * 2.4,
            left: u * 0.15,
            child: _block(u * 0.7, u * 2.0, skin.shirtColor, 5),
          ),
          Positioned(
            top: u * 2.4,
            right: u * 0.15,
            child: _block(u * 0.7, u * 2.0, skin.shirtColor, 5),
          ),
          // Kafa
          Positioned(
            top: u * 0.7,
            child: Container(
              width: u * 1.7,
              height: u * 1.7,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFF1C9A5),
              ),
            ),
          ),
          // Baret
          Positioned(
            top: 0,
            child: Container(
              width: u * 2.1,
              height: u * 1.1,
              decoration: BoxDecoration(
                color: skin.helmetColor,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(u * 1.1),
                  bottom: Radius.circular(3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: skin.helmetColor.withValues(alpha: 0.5),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
          ),
          // Baret lambası
          Positioned(
            top: u * 0.3,
            child: Container(
              width: u * 0.5,
              height: u * 0.4,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _block(double w, double h, Color color, double r) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(r),
        border: Border.all(color: Colors.black.withValues(alpha: 0.25)),
      ),
    );
  }
}
