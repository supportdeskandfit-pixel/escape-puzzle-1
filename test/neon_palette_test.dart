import 'package:arrow_escape/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Stable arrow colors and distinct sparse pairs across themes', () {
    final ranks = AppColors.groupRanks([91, 3, null, 3, 42, 81, 12, 76, 7]);
    expect(ranks.length, 7);
    for (var level = 1; level <= 250; level++) {
      AppColors.updateTheme(true);
      Color pair(int group) => AppColors.getGroupColor(group,
          level: level, rank: ranks[group]);
      final colors = ranks.keys.map(pair).toSet();
      expect(colors, unorderedEquals(AppColors.neon));
      final arrow = AppColors.arrowColor(level, 'arrow-17');
      final first = pair(3);
      expect(first, AppColors.getGroupColor(0, level: level));
      AppColors.updateTheme(false);
      expect(AppColors.getGroupColor(0), const Color(0xFFE11D48));
      AppColors.updateTheme(true);
      expect(pair(3), first);
      expect(AppColors.arrowColor(level, 'arrow-17'), arrow);
    }
  });
}
