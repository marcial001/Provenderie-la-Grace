import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:provenderie_la_grace/app.dart';
import 'package:provenderie_la_grace/components/bottom_nav_bar.dart';
import 'package:provenderie_la_grace/features/home/home_screen.dart';
import 'package:provenderie_la_grace/features/inventory/inventory_screen.dart';
import 'package:provenderie_la_grace/features/pos/pos_screen.dart';
import 'package:provenderie_la_grace/features/profile/profile_screen.dart';
import 'package:provenderie_la_grace/features/reports/reports_screen.dart';
import 'package:provenderie_la_grace/navigation/app_section.dart';

/// Target device size from the brief.
const Size _phoneSize = Size(390, 844);

/// Pins the test surface to 390 x 844 and resets it afterwards.
void _usePhoneSurface(WidgetTester tester) {
  tester.view.physicalSize = _phoneSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Pumps a screen at the target size and returns any layout exception.
Future<Object?> _pumpScreen(WidgetTester tester, Widget screen) async {
  _usePhoneSurface(tester);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: screen)));
  await tester.pumpAndSettle();
  return tester.takeException();
}

void main() {
  testWidgets('app boots on the dashboard', (WidgetTester tester) async {
    _usePhoneSurface(tester);
    await tester.pumpWidget(const ProvenderieApp());
    await tester.pumpAndSettle();

    expect(find.text('Provenderie La Grâce'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bottom bar switches to the POS screen',
      (WidgetTester tester) async {
    _usePhoneSurface(tester);
    await tester.pumpWidget(const ProvenderieApp());
    await tester.pumpAndSettle();

    // The centre "New Sale" label sits under the raised circular button.
    // Scoped to the nav bar, since the POS screen title uses the same text.
    await tester.tap(
      find.descendant(
        of: find.byType(AppBottomNavBar),
        matching: find.text('New Sale'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Point of Sale · Checkout'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home screen lays out at 390x844', (WidgetTester tester) async {
    expect(
      await _pumpScreen(tester, HomeScreen(onNavigate: (AppSection _) {})),
      isNull,
    );
  });

  testWidgets('inventory screen lays out at 390x844',
      (WidgetTester tester) async {
    expect(await _pumpScreen(tester, const InventoryScreen()), isNull);
  });

  testWidgets('pos screen lays out at 390x844', (WidgetTester tester) async {
    expect(await _pumpScreen(tester, const PosScreen()), isNull);
  });

  testWidgets('pos screen lays out with an item in the cart',
      (WidgetTester tester) async {
    _usePhoneSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: PosScreen())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();

    // Cart line rendered, no overflow.
    expect(find.text('Line total'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reports screen lays out at 390x844',
      (WidgetTester tester) async {
    expect(await _pumpScreen(tester, const ReportsScreen()), isNull);
  });

  testWidgets('profile screen lays out at 390x844',
      (WidgetTester tester) async {
    expect(await _pumpScreen(tester, const ProfileScreen()), isNull);
  });
}
