import 'package:flutter/material.dart';

class AppColors {
  // Primary colors as requested
  static const Color primaryTeal = Color(0xFF0D5466); // Deep Teal
  static const Color primaryAccent = Color(0xFF0D5466); // Replacing Gold with Teal
  static const Color accentGold = Color(0xFFBC832A);  // Re-adding Gold for icons
  static const Color backgroundCream = Color(0xFFFFFCED); // Off-white/Cream

  // Functional Assignments
  static const Color primaryNavy = primaryTeal;
  static const Color accentGreen = Color(0xFF2E7D30);
  
  // Background Colors
  static const Color backgroundDark = backgroundCream;
  static const Color backgroundGradientStart = backgroundCream;
  static const Color backgroundGradientEnd = Color(0xFFF7F5E6); // Slightly darker cream
  
  // Text Colors
  static const Color textPrimary = primaryTeal;
  static const Color textSecondary = Color(0xFF263238); // Dark Blue Grey
  static const Color textMuted = Color(0xFF546E7A);
  static const Color textDisabled = Color(0xFFAAAAAA);
  
  // UI Element Colors
  static const Color cardBackground = Colors.white; 
  static const Color cardBackgroundMuted = primaryAccent; // Teal background for highlights
  static const Color borderColor = Color(0xFFE0E0E0);
  static const Color borderColorHighlight = primaryAccent;
  static const Color shadowColor = Color(0x1A000000);
  
  // Status Colors
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFEF6C00);
  static const Color error = Color(0xFFC62828);
  static const Color info = primaryTeal;
  
  // Prayer Status Colors
  static const Color prayerNext = Colors.white; // White text on teal background
  static const Color prayerPast = Color(0xFF9E9E9E);
  static const Color prayerCurrent = primaryAccent;
  
  // Gradient Definitions
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      backgroundGradientStart,
      backgroundGradientEnd,
    ],
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.white,
      backgroundCream,
    ],
  );
  
  // Shadow Definitions
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0D000000),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];
  
  static const List<BoxShadow> highlightShadow = [
    BoxShadow(
      color: Color(0x330D5466),
      blurRadius: 15,
      spreadRadius: 2,
    ),
  ];
}
