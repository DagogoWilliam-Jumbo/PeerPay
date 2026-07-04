import 'package:flutter/material.dart';

class AppColors {
  // ===========================================================================
  // LIGHT MODE COLORS (Default monochrome foundation with 10% semantic accents)
  // ===========================================================================
  
  // Base (Monochrome Foundation)
  static const backgroundLight = Color(0xFFFAFAFB); // Off-white background reduces eye strain
  static const surfaceLight = Color(0xFFFFFFFF);    // Pure white creates subtle elevation without shadows
  static const primaryTextLight = Color(0xFF111113); // Soft black, more comfortable to read
  static const secondaryTextLight = Color(0xFF6E6E80); // Muted secondary text
  static const dividerLight = Color(0xFFE6E6EF);     // Very light line for clean, uncluttered structure

  // Semantic Accent Colors (Slightly Tuned)
  static const positiveLight = Color(0xFF22C55E);
  static const warningLight = Color(0xFFF59E0B);
  static const negativeLight = Color(0xFFEF4444);
  static const infoLight = Color(0xFF3B82F6);

  // ===========================================================================
  // DARK MODE COLORS (System adaptive backup)
  // ===========================================================================
  
  // Base (Monochrome Foundation)
  static const backgroundDark = Color(0xFF0E0E12);  // Deep slate background for a distraction-free UI
  static const surfaceDark = Color(0xFF1A1A24);     // Surface color for cards to float on background
  static const primaryTextDark = Color(0xFFF5F5F7);  // Soft white primary text to reduce glow/glare
  static const secondaryTextDark = Color(0xFF8E8EA0); // Muted dark text
  static const dividerDark = Color(0xFF2A2A35);      // Muted dark line

  // Semantic Accent Colors
  static const positiveDark = Color(0xFF4ADE80);
  static const warningDark = Color(0xFFFBBF24);
  static const negativeDark = Color(0xFFF87171);
  static const infoDark = Color(0xFF60A5FA);

  // ===========================================================================
  // DEFAULT GETTERS (Defaults to Light Mode)
  // ===========================================================================
  static const background = backgroundLight;
  static const surface = surfaceLight;
  static const primaryText = primaryTextLight;
  static const secondaryText = secondaryTextLight;
  static const divider = dividerLight;
  static const positive = positiveLight;
  static const warning = warningLight;
  static const negative = negativeLight;
  static const info = infoLight;

  // ===========================================================================
  // DYNAMIC HELPERS (Automatically resolves based on current BuildContext brightness)
  // ===========================================================================
  static Color getBackground(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? backgroundLight : backgroundDark;

  static Color getSurface(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? surfaceLight : surfaceDark;

  static Color getPrimaryText(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? primaryTextLight : primaryTextDark;

  static Color getSecondaryText(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? secondaryTextLight : secondaryTextDark;

  static Color getDivider(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? dividerLight : dividerDark;

  static Color getPositive(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? positiveLight : positiveDark;

  static Color getWarning(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? warningLight : warningDark;

  static Color getNegative(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? negativeLight : negativeDark;

  static Color getInfo(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? infoLight : infoDark;

  static String getLogoPath(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light
          ? "assets/icons/app_icons/peerpay_logo.png"
          : "assets/icons/app_icons/peerpay_logo_dark.png";
}
