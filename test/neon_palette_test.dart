import 'package:arrow_escape/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Stable arrow colors and distinct sparse pairs across themes', () {
    addTearDown(() => AppColors.updateTheme(true));
    final ranks = AppColors.groupRanks([91, 3, null, 3, 42, 81, 12, 76, 7]);
    expect(ranks.length, 7);
    for (var level = 1; level <= 250; level++) {
      AppColors.updateTheme(true);
      Color pair(int group) => AppColors.getGroupColor(group,
          level: level, rank: ranks[group]);
      final darkPairs = ranks.keys.map(pair).toList();
      final colors = darkPairs.toSet();
      expect(AppColors.blockedArrow, Colors.white);
      expect(colors, unorderedEquals(AppColors.neon));
      final arrow = AppColors.arrowColor(level, 'arrow-17');
      final first = pair(3);
      expect(first, AppColors.getGroupColor(0, level: level));
      AppColors.updateTheme(false);
      expect(AppColors.blockedArrow, const Color(0xFF111111));
      expect(AppColors.lightArrows.indexOf(AppColors.arrowColor(level, 'arrow-17')),
          AppColors.neon.indexOf(arrow));
      final lightPairs = ranks.keys.map(pair).toList();
      expect(lightPairs, unorderedEquals(AppColors.lightArrows));
      for (var i = 0; i < lightPairs.length; i++) {
        expect(AppColors.lightArrows.indexOf(lightPairs[i]),
            AppColors.neon.indexOf(darkPairs[i]));
      }
      expect(pair(3), AppColors.getGroupColor(0, level: level));
      AppColors.updateTheme(true);
      expect(pair(3), first);
      expect(AppColors.arrowColor(level, 'arrow-17'), arrow);
    }
  });
}
