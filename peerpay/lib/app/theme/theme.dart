import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'colors.dart';
import 'typography.dart';

class AppTheme {
  // ===========================================================================
  // LIGHT MODE THEME (Default)
  // ===========================================================================
  static ThemeData get light {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.backgroundLight,
      primaryColor: AppColors.primaryTextLight, // Using soft black for primary to maintain 90% monochrome balance
      cardColor: AppColors.surfaceLight,
      dividerColor: AppColors.dividerLight,
      
      // Typography Integration
      textTheme: AppTypography.textTheme.apply(
        bodyColor: AppColors.primaryTextLight,
        displayColor: AppColors.primaryTextLight,
      ),
      
      // App Bar
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.backgroundLight,
        surfaceTintColor: AppColors.backgroundLight,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.primaryTextLight),
        titleTextStyle: AppTypography.textTheme.headlineLarge?.copyWith(
          color: AppColors.primaryTextLight,
        ),
      ),
      
      // Bottom App Bar
      bottomAppBarTheme: const BottomAppBarThemeData(
        color: AppColors.backgroundLight,
        elevation: 0,
        shape: CircularNotchedRectangle(),
        surfaceTintColor: AppColors.backgroundLight,
        shadowColor: Colors.transparent,
      ),
      
      // Core Colors
      colorScheme: const ColorScheme.light(
        surface: AppColors.surfaceLight,
        primary: AppColors.primaryTextLight, // Monochrome primary for clean UI
        secondary: AppColors.infoLight, // Neutral blue for optional accents
        error: AppColors.negativeLight, // Red for destructive actions
      ),
      
      // Icons
      iconTheme: const IconThemeData(color: AppColors.primaryTextLight),
      
      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryTextLight, // Dark button on light bg
          foregroundColor: AppColors.surfaceLight, // White text on dark button
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          textStyle: AppTypography.interMedium.copyWith(fontSize: 16.sp),
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 24.w),
        ),
      ),
      
      // Inputs & Forms
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.dividerLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.dividerLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.primaryTextLight),
        ),
        hintStyle: AppTypography.interRegular.copyWith(
          color: AppColors.secondaryTextLight,
          fontSize: 14.sp,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
      ),
    );
  }

  // ===========================================================================
  // DARK MODE THEME (System Adaptive Backup)
  // ===========================================================================
  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      primaryColor: AppColors.primaryTextDark,
      cardColor: AppColors.surfaceDark,
      dividerColor: AppColors.dividerDark,
      
      // Typography Integration
      textTheme: AppTypography.textTheme.apply(
        bodyColor: AppColors.primaryTextDark,
        displayColor: AppColors.primaryTextDark,
      ),
      
      // App Bar
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.backgroundDark,
        surfaceTintColor: AppColors.backgroundDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.primaryTextDark),
        titleTextStyle: AppTypography.textTheme.headlineLarge?.copyWith(
          color: AppColors.primaryTextDark,
        ),
      ),
      
      // Bottom App Bar
      bottomAppBarTheme: const BottomAppBarThemeData(
        color: AppColors.backgroundDark,
        elevation: 0,
        shape: CircularNotchedRectangle(),
        surfaceTintColor: AppColors.backgroundDark,
        shadowColor: Colors.transparent,
      ),
      
      // Core Colors
      colorScheme: const ColorScheme.dark(
        surface: AppColors.surfaceDark,
        primary: AppColors.primaryTextDark,
        secondary: AppColors.infoDark,
        error: AppColors.negativeDark,
      ),
      
      // Icons
      iconTheme: const IconThemeData(color: AppColors.primaryTextDark),
      
      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryTextDark, // Light button on dark bg
          foregroundColor: AppColors.surfaceDark, // Dark text on light button
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          textStyle: AppTypography.interMedium.copyWith(fontSize: 16.sp),
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 24.w),
        ),
      ),
      
      // Inputs & Forms
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.dividerDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.dividerDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.primaryTextDark),
        ),
        hintStyle: AppTypography.interRegular.copyWith(
          color: AppColors.secondaryTextDark,
          fontSize: 14.sp,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
      ),
    );
  }
}