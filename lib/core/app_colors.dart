import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static bool isDark = false;

  static void updateTheme(bool dark) {
    isDark = dark;
  }

  // Brand
  static Color get primary => isDark ? const Color(0xFF8B79ED) : const Color(0xFF6C5CE7);      // Electric violet / light violet
  static Color get primaryLight => isDark ? const Color(0xFFA89BF2) : const Color(0xFF8B79ED);
  static Color get primaryDark => isDark ? const Color(0xFF5445C7) : const Color(0xFF18181B);
  static Color get accent => isDark ? const Color(0xFF8B79ED) : const Color(0xFF6C5CE7);
  static Color get accentGold => isDark ? const Color(0xFFFFD544) : const Color(0xFFF59E0B);   // Gold
  static Color get accentGreen => isDark ? const Color(0xFF8B79ED) : const Color(0xFF6C5CE7);
  static Color get accentOrange => isDark ? const Color(0xFFFFD544) : const Color(0xFFF59E0B);

  // Backgrounds
  static Color get background => isDark ? const Color(0xFF0E0E12) : const Color(0xFFF7F8F6);   // Porcelain / obsidian
  static Color get surface => isDark ? const Color(0xFF1A1A22) : const Color(0xFFFFFFFF);      // Light / dark card
  static Color get surfaceLight => isDark ? const Color(0xFF272733) : const Color(0xFFE4E2F5); // Violet border/detail
  static Color get gridBg => isDark ? const Color(0xFF0E0E12) : const Color(0xFFF7F8F6);       // Grid background

  // Arrow direction colors — electric violet in both themes
  static Color get arrowUp    => isDark ? const Color(0xFF9B8BF0) : const Color(0xFF5B4BDB);
  static Color get arrowDown  => isDark ? const Color(0xFF9B8BF0) : const Color(0xFF5B4BDB);
  static Color get arrowLeft  => isDark ? const Color(0xFF9B8BF0) : const Color(0xFF5B4BDB);
  static Color get arrowRight => isDark ? const Color(0xFF9B8BF0) : const Color(0xFF5B4BDB);

  // Difficulty colors
  static Color get easy => isDark ? const Color(0xFFA89BF2) : const Color(0xFF8B79ED);
  static Color get medium => isDark ? const Color(0xFF9B8BF0) : const Color(0xFF7C6CEB);
  static Color get hard => isDark ? const Color(0xFF8B79ED) : const Color(0xFF6C5CE7);
  static Color get expert => isDark ? const Color(0xFF6C5CE7) : const Color(0xFF5445C7);
  static Color get master => isDark ? const Color(0xFF5445C7) : const Color(0xFF18181B);

  // Text
  static Color get textPrimary => isDark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B);
  static Color get textSecondary => isDark ? const Color(0xFFA1A1AA) : const Color(0xFF52525B);
  static Color get textMuted => isDark ? const Color(0xFF71717A) : const Color(0xFF71717A);

  // UI Elements
  static Color get heartRed => isDark ? const Color(0xFFFF4757) : const Color(0xFFE11D48);
  static Color get heartEmpty => isDark ? const Color(0xFF272733) : const Color(0xFFD4D4D8);
  static Color get streakFire => isDark ? const Color(0xFFFFD544) : const Color(0xFFF59E0B);
  static Color get coinGold => isDark ? const Color(0xFFFFD544) : const Color(0xFFF59E0B);
  static Color get starYellow => isDark ? const Color(0xFFFFD544) : const Color(0xFFF59E0B);
  static Color get borderGlow => isDark ? const Color(0xFF8B79ED) : const Color(0xFF6C5CE7);

  // Arrow pairs use matching indices across light and dark themes.
  static const List<Color> _groupColorsLight = [
    Color(0xFFE11D48), // 0
    Color(0xFF2563EB), // 1
    Color(0xFF059669), // 2
    Color(0xFF7C3AED), // 3
    Color(0xFFEA580C), // 4
    Color(0xFF0891B2), // 5
    Color(0xFFDB2777), // 6
    Color(0xFFD97706), // 7
    Color(0xFF65A30D), // 8
    Color(0xFF0D9488), // 9
    Color(0xFF4F46E5), // 10
    Color(0xFF9333EA), // 11
  ];

  static const List<Color> _groupColorsDark = [
    Color(0xFFFF4757), // 0
    Color(0xFF3B82F6), // 1
    Color(0xFF10B981), // 2
    Color(0xFFA855F7), // 3
    Color(0xFFFB923C), // 4
    Color(0xFF22D3EE), // 5
    Color(0xFFF472B6), // 6
    Color(0xFFFFD544), // 7
    Color(0xFFA3E635), // 8
    Color(0xFF2DD4BF), // 9
    Color(0xFF818CF8), // 10
    Color(0xFFE879F9), // 11
  ];

  static Color getGroupColor(int groupIndex) {
    final list = isDark ? _groupColorsDark : _groupColorsLight;
    return list[groupIndex % list.length];
  }


  // Gradients
  static LinearGradient get primaryGradient => LinearGradient(
    colors: isDark 
      ? [const Color(0xFF6C5CE7), const Color(0xFF8B79ED)]
      : [const Color(0xFF6C5CE7), const Color(0xFF8B79ED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get secondaryGradient => LinearGradient(
    colors: isDark
      ? [const Color(0xFF272733), const Color(0xFF363646)]
      : [const Color(0xFFE4E2F5), const Color(0xFFD1CCF0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get bgGradient => LinearGradient(
    colors: isDark
      ? [const Color(0xFF0E0E12), const Color(0xFF07070A)]
      : [const Color(0xFFF7F8F6), const Color(0xFFECEEF2)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static LinearGradient get successGradient => LinearGradient(
    colors: isDark
      ? [const Color(0xFF10B981), const Color(0xFF059669)]
      : [const Color(0xFF10B981), const Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get dangerGradient => LinearGradient(
    colors: isDark
      ? [const Color(0xFFEF4444), const Color(0xFFB91C1C)]
      : [const Color(0xFFEF4444), const Color(0xFFDC2626)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
