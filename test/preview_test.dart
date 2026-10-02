// Temporary visual-preview harness.
//
// Renders a screen into a PNG so the full page (including content below the
// device fold) can be inspected. Run with:
//   flutter test --update-goldens test/preview_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:provenderie_la_grace/features/pos/pos_screen.dart';
import 'package:provenderie_la_grace/theme/app_theme.dart';

void main() {
  testWidgets('pos full page preview', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        debugShowCheckedModeBanner: false,
        home: const Scaffold(backgroundColor: Color(0xFFF8FAFC), body: PosScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Put two products in the cart and override one price.
    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add').at(1));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(PosScreen),
      matchesGoldenFile('goldens/pos_full.png'),
    );
  });
}
