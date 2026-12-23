import 'package:arrow_escape/ads/ad_manager.dart';
import 'package:arrow_escape/screens/settings/ad_diagnostics_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Ad diagnostics can be opened, scrolled and closed on a small screen',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final ads = AdManager();
    addTearDown(ads.dispose);
    ads.recordDiagnostic(
      'Banner',
      List.filled(30, 'The ad request returned no fill.').join(' '),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: ads,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => const AdDiagnosticsScreen()),
                ),
                child: const Text('Open diagnostics'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open diagnostics'));
    await tester.pumpAndSettle();
    expect(find.byType(AdDiagnosticsScreen), findsOneWidget);
    expect(find.text('Ad Diagnostics'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byWidgetPredicate((widget) =>
          widget is SelectableText &&
          widget.data?.startsWith('Google test banner:') == true),
      180,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Open diagnostics'), findsOneWidget);
  });
}
