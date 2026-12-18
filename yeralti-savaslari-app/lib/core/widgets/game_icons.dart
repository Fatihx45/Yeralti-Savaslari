import 'package:flutter/material.dart';
import '../../features/mining/domain/models/tool_model.dart';
import '../../features/mining/domain/models/weapon_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Oyun nesneleri için emoji yerine tutarlı, her cihazda aynı görünen ikonlar.
IconData weaponIcon(WeaponType w) {
  switch (w) {
    case WeaponType.pistol:
      return Icons.gps_fixed_rounded;
    case WeaponType.rifle:
      return Icons.straighten_rounded;
    case WeaponType.shotgun:
      return Icons.scatter_plot_rounded;
    case WeaponType.laserGun:
      return Icons.flare_rounded;
    case WeaponType.rocketLauncher:
      return Icons.rocket_launch_rounded;
  }
}

IconData toolIcon(ToolType t) {
  switch (t) {
    case ToolType.screwdriver:
      return Icons.build_rounded;
    case ToolType.shovel:
      return Icons.landscape_rounded;
    case ToolType.pickaxe:
      return Icons.hardware_rounded;
    case ToolType.axe:
      return Icons.carpenter_rounded;
    case ToolType.baseballBat:
      return Icons.sports_baseball_rounded;
    case ToolType.diamondPick:
      return Icons.diamond_rounded;
  }
}

/// Kaynak türleri (para / maden) ve renkleri.
enum Resource { gold, gems, copper, iron, emerald, fossil }

IconData resourceIcon(Resource r) {
  switch (r) {
    case Resource.gold:
      return Icons.monetization_on_rounded;
    case Resource.gems:
      return Icons.diamond_rounded;
    case Resource.copper:
    case Resource.iron:
      return Icons.circle;
    case Resource.emerald:
      return Icons.hexagon_rounded;
    case Resource.fossil:
      return Icons.pest_control_rounded;
  }
}

Color resourceColor(Resource r) {
  switch (r) {
    case Resource.gold:
      return AppColors.goldText;
    case Resource.gems:
      return AppColors.cyanText;
    case Resource.copper:
      return const Color(0xFFD08A4E);
    case Resource.iron:
      return AppColors.steelLight;
    case Resource.emerald:
      return AppColors.neonGreen;
    case Resource.fossil:
      return AppColors.rarePurple;
  }
}

/// "ikon + sayı" biçiminde fiyat / miktar etiketi.
class CostLabel extends StatelessWidget {
  final int amount;
  final Resource resource;
  final Color? textColor;
  final double size;

  const CostLabel(
    this.amount,
    this.resource, {
    super.key,
    this.textColor,
    this.size = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(resourceIcon(resource), size: size, color: resourceColor(resource)),
        const SizedBox(width: 3),
        Text(
          '$amount',
          style: AppTheme.label.copyWith(
            color: textColor ?? AppColors.primaryText,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

/// İkonlu istatistik rozeti (hasar, şarjör vb.).
class IconStatBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const IconStatBadge(this.icon, this.text, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTheme.label.copyWith(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
