import 'package:flutter/material.dart';

class AppTypography {
  static const String primaryFont = 'Inter';
  static const String dataFont = 'JetBrainsMono';

  // ===========================================================================
  // 6-LEVEL TYPOGRAPHY SYSTEM (Mapped to Flutter TextTheme)
  // ===========================================================================
  static const TextTheme textTheme = TextTheme(
    // 1. Display (Balance / Key Numbers) -> Mono
    // Use for main balance, very important numbers (First thing users see)
    displayLarge: TextStyle(
      fontFamily: dataFont,
      fontSize: 30,
      fontWeight: FontWeight.w500, // Medium
      height: 1.2,
    ),
    
    // 2. Heading (Screen Titles) -> Inter
    // Use for onboarding titles, page headers
    headlineLarge: TextStyle(
      fontFamily: primaryFont,
      fontSize: 24,
      fontWeight: FontWeight.w600, // SemiBold
      height: 1.25,
    ),
    
    // 3. Subheading (Section Titles) -> Inter
    // Use for "Spending Breakdown", "Insights", card titles
    titleMedium: TextStyle(
      fontFamily: primaryFont,
      fontSize: 16,
      fontWeight: FontWeight.w500, // Medium
      height: 1.3,
    ),
    
    // 4. Body (Primary Text) -> Inter
    // Use for descriptions, onboarding body text, general content
    bodyMedium: TextStyle(
      fontFamily: primaryFont,
      fontSize: 14,
      fontWeight: FontWeight.w400, // Regular
      height: 1.5,
    ),
    
    // 5. Label (Secondary Info) -> Inter
    // Use for labels, hints, category names, metadata
    labelMedium: TextStyle(
      fontFamily: primaryFont,
      fontSize: 12,
      fontWeight: FontWeight.w400, // Regular
      height: 1.4,
    ),
    
    // 6. Micro (Tiny UI Text) -> Inter
    // Use for very small captions, timestamps, secondary indicators
    labelSmall: TextStyle(
      fontFamily: primaryFont,
      fontSize: 10,
      fontWeight: FontWeight.w400, // Regular
      height: 1.4,
    ),
  );

  // ===========================================================================
  // DATA SPECIFIC STYLES (JetBrains Mono)
  // ===========================================================================
  
  // Important Numbers
  // Use for balance (₦45,000), comparisons (+32%), key financial stats
  static const TextStyle numberImportant = TextStyle(
    fontFamily: dataFont,
    fontSize: 24,
    fontWeight: FontWeight.w500, // Medium
    height: 1.2,
  );

  // Secondary Numbers
  // Use for small values, labels with numbers, secondary stats
  static const TextStyle numberSecondary = TextStyle(
    fontFamily: dataFont,
    fontSize: 14,
    fontWeight: FontWeight.w400, // Regular
    height: 1.2,
  );

  // ===========================================================================
  // CORE WEIGHTS / HELPERS
  // ===========================================================================
  
  // Inter Base Styles
  static const TextStyle interRegular = TextStyle(
    fontFamily: primaryFont, 
    fontWeight: FontWeight.w400,
  );
  static const TextStyle interMedium = TextStyle(
    fontFamily: primaryFont, 
    fontWeight: FontWeight.w500,
  );
  static const TextStyle interSemiBold = TextStyle(
    fontFamily: primaryFont, 
    fontWeight: FontWeight.w600,
  );
  
  // JetBrains Mono Base Styles
  static const TextStyle monoRegular = TextStyle(
    fontFamily: dataFont, 
    fontWeight: FontWeight.w400,
  );
  static const TextStyle monoMedium = TextStyle(
    fontFamily: dataFont, 
    fontWeight: FontWeight.w500,
  );
}
