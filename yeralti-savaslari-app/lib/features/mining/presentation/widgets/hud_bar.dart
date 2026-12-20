import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/forge_components.dart';
import '../../../../core/localization/game_text.dart';
import '../../application/game_notifier.dart';
import '../screens/weapon_shop_screen.dart';
import '../../../quests/presentation/widgets/quest_dialog.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';

/// Üst oyun HUD çubuğu:
/// Sol: profil · para | Orta: BÖLÜM X · Biyom · düşman/cephane | Sağ: mağaza · görev · ayarlar (max 3 ikon)
/// "SIFIRLA", ses ve kostüm buradan kaldırılıp Ayarlar / Profil içine taşındı.
class HudBar extends ConsumerWidget {
  const HudBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameNotifierProvider);
    final player = gameState.player;
    final grid = gameState.grid;
    final int aliveEnemies = grid.enemies.where((e) => e.isAlive).length;
    final bool isEn = player.languageCode == 'en';

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSM),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x99070a12), Color(0x00070a12)],
        ),
      ),
      child: Row(
        children: [
          // Sol: Profil + Altın
          _HudIconButton(
            icon: Icons.person_rounded,
            tooltip: isEn ? 'Profile' : 'Profil',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
          const SizedBox(width: AppTheme.spaceXS),
          CurrencyChip(
            icon: Icons.monetization_on_rounded,
            iconColor: AppColors.goldText,
            value: '${player.gold}',
          ),

          const SizedBox(width: AppTheme.spaceSM),

          // Orta: Bölüm · Biyom · Düşman · Cephane
          Expanded(
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceSM,
                  vertical: AppTheme.spaceXS,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x8a141720),
                  borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        isEn
                            ? 'STAGE ${grid.stage} · ${biomeLabel(grid.biomeName, true)}'
                            : 'BÖLÜM ${grid.stage} · ${grid.biomeName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.label.copyWith(
                          color: AppColors.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 13,
                      color: aliveEnemies > 0
                          ? AppColors.badgeRed
                          : AppColors.disabledText,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '$aliveEnemies',
                      style: AppTheme.label.copyWith(
                        color: AppColors.primaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    Icon(
                      Icons.gps_fixed_rounded,
                      size: 13,
                      color: player.currentAmmo > 0
                          ? AppColors.lavaGlow
                          : AppColors.disabledText,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${player.currentAmmo}',
                      style: AppTheme.label.copyWith(
                        color: AppColors.primaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: AppTheme.spaceSM),

          // Sağ: En fazla 3 ikon (Mağaza · Görev · Ayarlar)
          _HudIconButton(
            icon: Icons.storefront_rounded,
            iconColor: AppColors.goldText,
            tooltip: isEn ? 'Shop' : 'Mağaza',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WeaponShopScreen()),
            ),
          ),
          const SizedBox(width: AppTheme.spaceXS),
          _HudIconButton(
            icon: Icons.assignment_turned_in_rounded,
            iconColor: AppColors.neonGreen,
            tooltip: isEn ? 'Quests' : 'Görevler',
            onTap: () => showDialog(
              context: context,
              builder: (_) => const QuestDialog(),
            ),
          ),
          const SizedBox(width: AppTheme.spaceXS),
          _HudIconButton(
            icon: Icons.settings_rounded,
            tooltip: isEn ? 'Settings' : 'Ayarlar',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _HudIconButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onTap;

  const _HudIconButton({
    required this.icon,
    this.iconColor = AppColors.primaryText,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0x8a141720),
        borderRadius: BorderRadius.circular(AppTheme.radiusChip),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusChip),
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusChip),
              border: Border.all(color: AppColors.outline),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
        ),
      ),
    );
  }
}
