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

  // Arrow direction colors — ink in light mode, off-white in dark mode
  static Color get arrowUp    => isDark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B);
  static Color get arrowDown  => isDark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B);
  static Color get arrowLeft  => isDark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B);
  static Color get arrowRight => isDark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B);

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

  // ── Theme-aware Arrow Pair / Group Colors (12 Maximally Distant, Unconfusable Colors) ───
  // Ordered around the color wheel with max hue separation so pairs 0..N receive zero-confusion colors:
  // 0: Crimson Red, 1: Cobalt Blue, 2: Emerald Green, 3: Royal Purple, 4: Tangerine Orange, 5: Aqua Cyan,
  // 6: Hot Pink, 7: Sunflower Yellow, 8: Neon Lime Green, 9: Vibrant Teal, 10: Deep Indigo, 11: Rose Magenta
  static const List<Color> _groupColorsLight = [
    Color(0xFFE50914), // 0: Pure Crimson Red (Hue 0°)
    Color(0xFF0055FF), // 1: Electric Cobalt Blue (Hue 215°)
    Color(0xFF00A859), // 2: Emerald Mint Green (Hue 140°)
    Color(0xFF8E24AA), // 3: Deep Royal Purple (Hue 285°)
    Color(0xFFFF6D00), // 4: Pure Tangerine Orange (Hue 30°)
    Color(0xFF00B4D8), // 5: Bright Aqua Cyan (Hue 175°)
    Color(0xFFFF2A8D), // 6: Hot Bubblegum Pink (Hue 320°)
    Color(0xFFFFA000), // 7: Golden Sunflower Yellow (Hue 55°)
    Color(0xFF558B2F), // 8: Neon Lime Green (Hue 90°)
    Color(0xFF00897B), // 9: Vibrant Teal (Hue 160°)
    Color(0xFF3D5AFE), // 10: Deep Indigo Periwinkle (Hue 250°)
    Color(0xFFC2185B), // 11: Rose Magenta (Hue 345°)
  ];

  static const List<Color> _groupColorsDark = [
    Color(0xFFFF2A4B), // 0: Pure Crimson Red (Hue 0°)
    Color(0xFF2979FF), // 1: Electric Cobalt Blue (Hue 215°)
    Color(0xFF00E676), // 2: Emerald Mint Green (Hue 140°)
    Color(0xFFD500F9), // 3: Deep Royal Purple (Hue 285°)
    Color(0xFFFF8B00), // 4: Pure Tangerine Orange (Hue 30°)
    Color(0xFF00E5FF), // 5: Bright Aqua Cyan (Hue 175°)
    Color(0xFFFF52A1), // 6: Hot Bubblegum Pink (Hue 320°)
    Color(0xFFFFD600), // 7: Bright Sunflower Yellow (Hue 55°)
    Color(0xFFAEEA00), // 8: Neon Lime Green (Hue 90°)
    Color(0xFF1DE9B6), // 9: Vibrant Teal (Hue 160°)
    Color(0xFF7575FF), // 10: Deep Indigo Periwinkle (Hue 250°)
    Color(0xFFFF4081), // 11: Rose Magenta (Hue 345°)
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
