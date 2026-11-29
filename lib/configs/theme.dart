import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sama_budget/theme/app_colors.dart';

/// Classe centralisant la palette de couleurs, les ombres et les styles typographiques
/// de l'application SamaBudget.
class AppTheme {
  /// Constructeur privé empêchant l'instanciation de cette classe utilitaire.
  AppTheme._();

  // --- Couleurs (centralisées dans AppColors) ---
  static const Color background = AppColors.background;
  static const Color foreground = AppColors.foreground;
  static const Color card = AppColors.card;
  static const Color primary = AppColors.primary;
  static const Color primaryForeground = AppColors.primaryForeground;
  static const Color secondary = AppColors.secondary;
  static const Color sage = AppColors.accent;
  static const Color muted = AppColors.muted;
  static const Color mutedForeground = AppColors.mutedForeground;
  static const Color warning = AppColors.warning;
  static const Color destructive = AppColors.destructive;
  static const Color border = AppColors.border;
  static const Color primaryDeep = AppColors.primaryDeep;
  static const Color heroText = AppColors.heroText;
  static const Color paleSage = AppColors.paleIcon;

  static const Color chartFood = AppColors.chartFood;
  static const Color chartHousing = AppColors.chartHousing;
  static const Color chartStudy = AppColors.chartStudy;
  static const Color chartOther = AppColors.chartOther;

  // --- Ombres portées (bleues) ---
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.12),
          blurRadius: 34,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> get floatingShadow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.28),
          blurRadius: 30,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> get bottomNavShadow => cardShadow;

  // --- Polices de caractères ---
  /// Style typographique utilisant la police Space Grotesk pour les titres et montants.
  static TextStyle displayStyle({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w600,
    Color color = foreground,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Style typographique utilisant la police Inter pour les textes courants et labels.
  static TextStyle sansStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = foreground,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  // --- Configuration du thème Material 3 ---
  /// Construit le [ThemeData] clair appliqué à l'ensemble de l'application.
  static ThemeData get lightTheme {
    // Initialise le thème de texte de base avec la police Inter.
    final baseTextTheme = GoogleFonts.interTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: card,
      // Définition du schéma de couleurs Material à partir de notre palette.
      colorScheme: const ColorScheme.light(
        primary: primary,
        onPrimary: primaryForeground,
        secondary: secondary,
        onSecondary: primary,
        surface: card,
        onSurface: foreground,
        error: destructive,
        onError: primaryForeground,
      ),
      textTheme: baseTextTheme.apply(
        bodyColor: foreground,
        displayColor: foreground,
      ),
      dividerColor: border,
      // Style par défaut des champs de formulaire TextField et TextFormField.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.45),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        hintStyle: sansStyle(
          fontSize: 12,
          color: mutedForeground.withValues(alpha: 0.75),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.75)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: sage, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: destructive),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: destructive, width: 2),
        ),
      ),
    );
  }
}
