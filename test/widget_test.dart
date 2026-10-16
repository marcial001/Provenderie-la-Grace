import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provenderie_la_grace/app.dart';
import 'package:provenderie_la_grace/components/avatar_circle.dart';
import 'package:provenderie_la_grace/features/pos/widgets/cart_basket_button.dart';
import 'package:provenderie_la_grace/models/audit_entry.dart';
import 'package:provenderie_la_grace/state/app_state.dart';

/// Simulates the target handset (390 × 844, as in the wireframe) so every test
/// exercises the layout the design was drawn for. Overflowing widgets surface
/// as test failures, which is what keeps the phone layout honest.
Future<void> pumpApp(WidgetTester tester, {AppState? state}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(ProvenderieApp(state: state ?? AppState()));
  await tester.pumpAndSettle();
}

/// Taps one of the five bottom-navigation destinations.
Future<void> goTo(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// Runs the clock past the toast's auto-dismiss timer.
///
/// A toast shown near the end of a test would otherwise leave a pending timer,
/// which the framework reports as a failure.
Future<void> flushToast(WidgetTester tester) async {
  await tester.pumpAndSettle(
    AppState.toastDuration + const Duration(seconds: 1),
  );
}

void main() {
  testWidgets('boots on the dashboard with today\'s figures', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('SALES TODAY'), findsOneWidget);
    expect(find.text('TOTAL STOCK'), findsOneWidget);
    expect(find.text('CRITICAL STOCK'), findsOneWidget);
    expect(find.text('ESTIMATED PROFIT'), findsOneWidget);
    expect(find.text('QUICK ACTIONS'), findsOneWidget);
  });

  testWidgets('the critical banner appears when stock is at the threshold', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('CRITICAL STOCK ALERT!'), findsOneWidget);
    expect(find.text('RESTOCK'), findsOneWidget);
  });

  testWidgets('navigates between all five sections', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    await goTo(tester, 'Inventory');
    expect(find.text('PRODUCTS FOUND'), findsNothing);
    expect(find.textContaining('products found'), findsOneWidget);

    await goTo(tester, 'POS');
    expect(find.text('Quick add (KG):'), findsOneWidget);
    expect(find.text('Current sale'), findsOneWidget);

    await goTo(tester, 'Reports');
    expect(find.text('Revenue trend'), findsOneWidget);
    // The audit log card sits below the fold; scroll the screen to its end.
    // `SectionHeading` uppercases its title, so match the rendered casing.
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('AUDIT LOG'), findsOneWidget);

    await goTo(tester, 'Profile');
    expect(find.text('M.c'), findsOneWidget);
    expect(find.text('Manager'), findsWidgets);

    await goTo(tester, 'Home');
    expect(find.text('QUICK ACTIONS'), findsOneWidget);
  });

  testWidgets('the category filter narrows the inventory list', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await goTo(tester, 'Inventory');

    expect(find.textContaining('8 products found'), findsOneWidget);

    await tester.tap(find.text('Poultry Feed'));
    await tester.pumpAndSettle();

    expect(find.textContaining('3 products found'), findsOneWidget);
    expect(find.text('Aliment Pondeuse Phase 1'), findsOneWidget);
  });

  testWidgets('searching filters the inventory by name', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await goTo(tester, 'Inventory');

    await tester.enterText(find.byType(TextField).first, 'Pondeuse');
    await tester.pumpAndSettle();

    expect(find.textContaining('2 products found'), findsOneWidget);
    expect(find.text('Aliment Pondeuse Phase 1'), findsOneWidget);
  });

  testWidgets('restocking a product raises its stock', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);
    await goTo(tester, 'Inventory');

    final double before = state.products.first.stockKg;

    await tester.tap(find.text('Restock').first);
    await tester.pumpAndSettle();
    expect(find.text('STOCK ENTRY (+ KG)'), findsOneWidget);

    await tester.tap(find.text('+250kg'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(state.products.first.stockKg, before + 250);
    expect(
      state.auditLog.first.type,
      AuditActionType.stockAdd,
    );

    await flushToast(tester);
  });

  testWidgets('quick add puts the selected weight in the cart', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);
    await goTo(tester, 'POS');

    await tester.tap(find.text('+50'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('50kg').first);
    await tester.pumpAndSettle();

    expect(state.cartItemCount, 1);
    expect(state.cart.first.quantityKg, 50);
    expect(find.text('TOTAL TO PAY'), findsOneWidget);

    await flushToast(tester);
  });

  testWidgets('the basket button counts the lines in the sale', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);
    await goTo(tester, 'POS');

    // Nothing in the sale yet, so there is no basket to show.
    expect(find.byType(CartBasketButton), findsNothing);

    await tester.tap(find.text('25kg').first);
    await tester.pumpAndSettle();

    expect(find.byType(CartBasketButton), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CartBasketButton),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('25kg').at(1));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(CartBasketButton),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );

    // It belongs to the sale, so it goes away with the section.
    await goTo(tester, 'Home');
    expect(find.byType(CartBasketButton), findsNothing);

    await flushToast(tester);
  });

  testWidgets('overriding a price recalculates the line total', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);
    await goTo(tester, 'POS');

    await tester.tap(find.text('25kg').first);
    await tester.pumpAndSettle();

    final int defaultPrice = state.cart.first.unitPriceXaf;
    expect(state.cart.first.totalXaf, defaultPrice * 25);

    // The cart sits below the product list, so bring the row into view first.
    await tester.ensureVisible(find.text('$defaultPrice XAF/KG'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('$defaultPrice XAF/KG'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, '500');
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();

    expect(state.cart.first.unitPriceXaf, 500);
    expect(state.cart.first.hasCustomPrice, isTrue);
    expect(state.cart.first.totalXaf, 500 * 25);

    await flushToast(tester);
  });

  testWidgets('confirming a sale empties the cart and logs the sale', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);
    await goTo(tester, 'POS');

    await tester.tap(find.text('25kg').first);
    await tester.pumpAndSettle();

    final double stockBefore = state.products.first.stockKg;

    await tester.ensureVisible(find.text('Confirm sale & print receipt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm sale & print receipt'));
    await tester.pumpAndSettle();

    expect(state.cartItemCount, 0);
    // Stock never goes negative: selling more than the shelf holds empties it.
    expect(
      state.products.first.stockKg,
      stockBefore >= 25 ? stockBefore - 25 : 0,
    );
    expect(state.products.first.stockKg, greaterThanOrEqualTo(0));
    expect(state.auditLog.first.type, AuditActionType.sale);

    await goTo(tester, 'Reports');
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.textContaining('POS sale -'), findsOneWidget);

    await flushToast(tester);
  });

  testWidgets('the reports metric toggle switches the plotted series', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await goTo(tester, 'Reports');

    expect(find.text('Revenue trend'), findsOneWidget);

    await tester.tap(find.text('Quantity'));
    await tester.pumpAndSettle();

    expect(find.text('Volume trend'), findsOneWidget);
  });

  testWidgets('the header avatar opens the profile dialog', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    // The header shows the operator as an avatar chip, not as text.
    await tester.tap(find.byType(AvatarCircle).first);
    await tester.pumpAndSettle();

    expect(find.text('OPERATOR PROFILE'), findsOneWidget);
    expect(find.text('656597174'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('OPERATOR PROFILE'), findsNothing);
  });

  testWidgets('the avatar picker applies a new preset', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);
    await goTo(tester, 'Profile');

    expect(state.operator.avatarIndex, 0);

    await tester.tap(find.text('Change avatar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Amber'));
    await tester.pumpAndSettle();

    expect(state.operator.avatarIndex, 1);
  });

  testWidgets('the online toggle flips the operator status', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);
    await goTo(tester, 'Profile');

    expect(state.operator.isOnline, isTrue);

    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set status to offline'));
    await tester.pumpAndSettle();

    expect(state.operator.isOnline, isFalse);
    expect(find.text('Offline'), findsOneWidget);
  });

  testWidgets('dispatches a toast after a cart change', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await goTo(tester, 'POS');

    await tester.tap(find.text('25kg').first);
    await tester.pump();

    expect(find.textContaining('added to the cart'), findsOneWidget);

    await flushToast(tester);
  });
}
