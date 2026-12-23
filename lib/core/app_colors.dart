import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static bool isDark = true;

  static void updateTheme(bool dark) {
    isDark = dark;
  }

  // Brand
  static Color get primary => isDark ? electric : const Color(0xFF6C5CE7);
  static Color get primaryLight => isDark ? const Color(0xFF5C85FF) : const Color(0xFF8B79ED);
  static Color get primaryDark => isDark ? const Color(0xFF0039CB) : const Color(0xFF18181B);
  static Color get accent => isDark ? electric : const Color(0xFF6C5CE7);
  static Color get accentGold => isDark ? const Color(0xFFFFF01F) : const Color(0xFFF59E0B);   // Gold
  static Color get accentGreen => isDark ? electric : const Color(0xFF6C5CE7);
  static Color get accentOrange => isDark ? const Color(0xFFFFF01F) : const Color(0xFFF59E0B);

  // Backgrounds
  static Color get background => isDark ? black : const Color(0xFFF7F8F6);
  static Color get surface => isDark ? card : const Color(0xFFFFFFFF);      // Light / dark card
  static Color get surfaceLight => isDark ? divider : const Color(0xFFE4E2F5);
  static Color get gridBg => isDark ? black : const Color(0xFFF7F8F6);       // Grid background


  static Color get arrowUp    => isDark ? const Color(0xFF1F8FFF) : const Color(0xFF5B4BDB);
  static Color get arrowDown  => isDark ? const Color(0xFF1F8FFF) : const Color(0xFF5B4BDB);
  static Color get arrowLeft  => isDark ? const Color(0xFF1F8FFF) : const Color(0xFF5B4BDB);
  static Color get arrowRight => isDark ? const Color(0xFF1F8FFF) : const Color(0xFF5B4BDB);

  // Difficulty colors
  static Color get easy => isDark ? const Color(0xFF5C85FF) : const Color(0xFF8B79ED);
  static Color get medium => isDark ? const Color(0xFF1F8FFF) : const Color(0xFF7C6CEB);
  static Color get hard => isDark ? electric : const Color(0xFF6C5CE7);
  static Color get expert => isDark ? electric : const Color(0xFF5445C7);
  static Color get master => isDark ? const Color(0xFF0039CB) : const Color(0xFF18181B);

  // Text
  static Color get textPrimary => isDark ? const Color(0xFFF5F5F5) : const Color(0xFF18181B);
  static Color get textSecondary => isDark ? const Color(0xFFB3B3B3) : const Color(0xFF52525B);
  static Color get textMuted => isDark ? const Color(0xFF7A7A7A) : const Color(0xFF71717A);

  // UI Elements
  static Color get heartRed => isDark ? const Color(0xFFFF3131) : const Color(0xFFE11D48);
  static Color get heartEmpty => isDark ? divider : const Color(0xFFD4D4D8);
  static Color get streakFire => isDark ? const Color(0xFFFFF01F) : const Color(0xFFF59E0B);
  static Color get coinGold => isDark ? const Color(0xFFFFF01F) : const Color(0xFFF59E0B);
  static Color get starYellow => isDark ? const Color(0xFFFFF01F) : const Color(0xFFF59E0B);
  static Color get borderGlow => isDark ? electric : const Color(0xFF6C5CE7);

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

  static const black = Color(0xFF000000);
  static const card = Color(0xFF0D0D0D);
  static const divider = Color(0xFF1F1F1F);
  static const electric = Color(0xFF2962FF);
  static const neon = [
    Color(0xFF39FF14), Color(0xFF1F8FFF), Color(0xFFFF3131),
    Color(0xFFFF10F0), Color(0xFFBC13FE), Color(0xFFFF6700),
    Color(0xFFFFF01F),
  ];
  static Color get onGold => isDark ? Colors.black : Colors.white;
  static Color get boss => isDark ? electric : const Color(0xFFD946EF);
  static Color get warning => isDark ? heartRed : const Color(0xFFDC2626);

  static int _hash(int level, String key) {
    var h = (level ^ 0x13579b) & 0x7fffffff;
    for (final unit in key.codeUnits) {
      h = ((h ^ unit) * 65599) & 0x7fffffff;
    }
    h = ((h ^ (h >> 16)) * 48271) & 0x7fffffff;
    return h ^ (h >> 13);
  }

  static Color arrowColor(int level, String id) =>
      neon[_hash(level, id) % neon.length];

  // Rank the original groups once, including sparse IDs. A nonzero stride
  // modulo seven gives a permutation, even when some arrows have exited.
  static Map<int, int> groupRanks(Iterable<int?> groups) {
    final ids = groups.whereType<int>().toSet().toList()..sort();
    return {for (var i = 0; i < ids.length; i++) ids[i]: i};
  }

  static Color getGroupColor(int groupIndex, {int level = 0, int? rank}) {
    if (!isDark) return _groupColorsLight[groupIndex % _groupColorsLight.length];
    final offset = _hash(level, 'offset') % neon.length;
    final stride = 1 + _hash(level, 'stride') % (neon.length - 1);
    return neon[(offset + stride * (rank ?? groupIndex)) % neon.length];
  }

  // Gradients
  static LinearGradient get primaryGradient => LinearGradient(
    colors: isDark 
      ? [electric, electric]
      : [const Color(0xFF6C5CE7), const Color(0xFF8B79ED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get secondaryGradient => LinearGradient(
    colors: isDark
      ? [card, divider]
      : [const Color(0xFFE4E2F5), const Color(0xFFD1CCF0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get bgGradient => LinearGradient(
    colors: isDark
      ? [black, black]
      : [const Color(0xFFF7F8F6), const Color(0xFFECEEF2)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static LinearGradient get successGradient => LinearGradient(
    colors: isDark
      ? [electric, electric]
      : [const Color(0xFF10B981), const Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get dangerGradient => LinearGradient(
    colors: isDark
      ? [heartRed, heartRed]
      : [const Color(0xFFEF4444), const Color(0xFFDC2626)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
