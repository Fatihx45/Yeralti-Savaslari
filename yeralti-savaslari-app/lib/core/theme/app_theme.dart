import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'app_colors.dart';

/// Yeraltı Savaşları — Tipografi, Köşe Yarıçapı ve Boşluk Ölçeği
class AppTheme {
  AppTheme._();

  static void registerFontLicenses() {
    LicenseRegistry.addLicense(() async* {
      for (final font in ['Rubik', 'Oswald']) {
        final license = await rootBundle.loadString(
          'assets/fonts/$font-OFL.txt',
        );
        yield LicenseEntryWithLineBreaks([font], license);
      }
    });
  }

  // Köşe yarıçapları (yalnızca 3 değer)
  static const double radiusChip = 6.0;
  static const double radiusCard = 10.0;
  static const double radiusDialog = 16.0;

  // Boşluk ölçeği
  static const double spaceXS = 4.0;
  static const double spaceSM = 8.0;
  static const double spaceMD = 12.0;
  static const double spaceLG = 16.0;
  static const double spaceXL = 24.0;

  // Tipografi ölçeği (yalnızca 5 boy: 11, 13, 15, 20, 28)
  static TextStyle get label => const TextStyle(
    fontFamily: 'Rubik',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.secondaryText,
  );

  static TextStyle get body => const TextStyle(
    fontFamily: 'Rubik',
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.primaryText,
  );

  static TextStyle get cardTitle => const TextStyle(
    fontFamily: 'Oswald',
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    color: AppColors.primaryText,
  );

  static TextStyle get screenTitle => const TextStyle(
    fontFamily: 'Oswald',
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: AppColors.primaryText,
  );

  static TextStyle get resultTitle => const TextStyle(
    fontFamily: 'Oswald',
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.0,
    color: AppColors.primaryText,
  );

  static ThemeData get darkTheme {
    final baseText = ThemeData(brightness: Brightness.dark, fontFamily: 'Rubik')
        .textTheme
        .apply(
          bodyColor: AppColors.primaryText,
          displayColor: AppColors.primaryText,
        );

    return ThemeData(
      fontFamily: 'Rubik',
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.lavaOrange,
      dividerColor: AppColors.outline,
      textTheme: baseText.copyWith(
        displaySmall: resultTitle,
        headlineSmall: screenTitle,
        titleMedium: cardTitle,
        bodyMedium: body,
        labelSmall: label,
      ),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.lavaOrange,
        onPrimary: AppColors.onLava,
        secondary: AppColors.goldText,
        onSecondary: AppColors.onGold,
        error: AppColors.badgeRed,
        surface: AppColors.hudPanel,
        onSurface: AppColors.primaryText,
        outline: AppColors.outline,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.shopPanel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusDialog),
          side: const BorderSide(color: AppColors.outline, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.shopPanel,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: const BorderSide(color: AppColors.outline, width: 1),
        ),
      ),
    );
  }
}
