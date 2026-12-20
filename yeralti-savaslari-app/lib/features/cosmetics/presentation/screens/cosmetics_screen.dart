import '../../../../core/game_art/miner_portrait.dart';
import '../../../../core/widgets/game_layout_metrics.dart';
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
  final Color shirtColor;
  final Color pantsColor;
  final Color helmetColor;
  final int costGems;

  const SkinOption({
    required this.id,
    required this.name,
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
    shirtColor: Color(0xFF1E88E5),
    pantsColor: Color(0xFFE53935),
    helmetColor: AppColors.goldText,
    costGems: 0,
  ),
  SkinOption(
    id: 'gold_knight',
    name: 'Altın Muhafız',
    shirtColor: AppColors.goldText,
    pantsColor: Color(0xFFB8860B),
    helmetColor: Color(0xFFFFF8DC),
    costGems: 5,
  ),
  SkinOption(
    id: 'lava_miner',
    name: 'Lav Savaşçısı',
    shirtColor: AppColors.lavaDeep,
    pantsColor: Color(0xFF212121),
    helmetColor: AppColors.lavaGlow,
    costGems: 10,
  ),
  SkinOption(
    id: 'emerald_guardian',
    name: 'Zümrüt Ustası',
    shirtColor: AppColors.neonGreen,
    pantsColor: Color(0xFF1B5E20),
    helmetColor: AppColors.neonGreenAccent,
    costGems: 15,
  ),
  SkinOption(
    id: 'crystal_lord',
    name: 'Kristal Lordu',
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
      compact: true,
      title: tx(en, 'Kostümler & skinler', 'Costumes & skins'),
      subtitle: tx(en, 'Madencini kişiselleştir', 'Customize your miner'),
      icon: Icons.checkroom_rounded,
      accent: AppColors.goldText,
      actions: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.diamond_rounded,
                size: 16,
                color: AppColors.lavaOrange,
              ),
              const SizedBox(width: 6),
              Text(
                '${gameState.player.gems}',
                style: AppTheme.body.copyWith(
                  color: AppColors.primaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
      body: LayoutBuilder(
        builder: (context, c) {
          final m = GameLayoutMetrics(context);
          final wide = c.maxWidth >= 560 && c.maxHeight >= 240 && m.scale < 1.4;
          final previewWidth = wide ? c.maxWidth * .25 : 0.0;
          final cols = m.columns(c.maxWidth - previewWidth - 16, 126, limit: 3);
          final preview = _buildPreview(active, en);
          final list = GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              mainAxisExtent:
                  ((c.maxHeight - 22) / 2).clamp(118.0, 192.0) +
                  40 * (m.scale - 1).clamp(0.0, 2.0),
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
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
                SizedBox(width: previewWidth, child: preview),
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
      padding: const EdgeInsets.fromLTRB(8, 8, 0, 8),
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
                  color: AppColors.panelBox,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: 150,
                      maxWidth: 150,
                    ),
                    child: MinerPortrait(skin.id, animated: true),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            Text(
              skinName(skin, en),
              textAlign: TextAlign.center,
              style: AppTheme.screenTitle.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: StatBadge(
                tx(en, 'Aktif kostüm', 'Active costume'),
                color: AppColors.neonGreen,
                icon: Icons.check_circle_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkinCard(
    WidgetRef ref,
    SkinOption skin,
    bool isEquipped,
    bool en,
  ) {
    return GlassPanel(
      accent: isEquipped ? AppColors.lavaOrange : skin.shirtColor,
      glow: isEquipped,
      padding: const EdgeInsets.all(5),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.panelBox,
                border: Border.all(
                  color: skin.shirtColor.withValues(alpha: 0.4),
                ),
              ),
              child: MinerPortrait(skin.id),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            skinName(skin, en),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.cardTitle.copyWith(fontSize: 14, height: 1.1),
          ),
          const SizedBox(height: 3),
          GlowButton(
            minHeight: 38,
            outlined: true,
            color: isEquipped ? AppColors.neonGreen : AppColors.lavaOrange,
            icon: isEquipped
                ? Icons.check_circle_rounded
                : (skin.costGems == 0
                      ? Icons.checkroom_rounded
                      : Icons.diamond_rounded),
            label: isEquipped
                ? tx(en, 'Kuşanıldı', 'Equipped')
                : (skin.costGems == 0
                      ? tx(en, 'Kuşan', 'Equip')
                      : '${skin.costGems} ${tx(en, 'AL', 'BUY')}'),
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
