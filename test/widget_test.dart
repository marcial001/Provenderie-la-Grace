import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provenderie_la_grace/app.dart';
import 'package:provenderie_la_grace/components/avatar_circle.dart';
import 'package:provenderie_la_grace/components/feed_thumbnail.dart';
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

    await goTo(tester, 'Stock');
    expect(find.text('Stock restant en magasin'), findsOneWidget);
    expect(find.text('TOTAL RESTANT'), findsOneWidget);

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

  testWidgets('floating cart button opens the cart checkout page', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Panier & Caisse'), findsOneWidget);
    expect(find.text('Current sale'), findsOneWidget);
    expect(find.text('Cart is empty'), findsWidgets);
  });

  testWidgets('the category filter narrows the inventory list', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await goTo(tester, 'Inventory');

    expect(find.textContaining('9 products found'), findsOneWidget);

    await tester.tap(find.text('Volailles'));
    await tester.pumpAndSettle();

    expect(find.textContaining('1 product found'), findsOneWidget);
    expect(find.text('Maïs'), findsOneWidget);
  });

  testWidgets('searching filters the inventory by name', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await goTo(tester, 'Inventory');

    await tester.enterText(find.byType(TextField).first, 'Soja');
    await tester.pumpAndSettle();

    expect(find.textContaining('1 product found'), findsOneWidget);
    expect(find.text('SOJA-02'), findsOneWidget);
    expect(find.text('Soja'), findsWidgets);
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

  testWidgets('adding a product to the cart from inventory updates totals', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);
    await goTo(tester, 'Inventory');

    await tester.tap(find.text('+ Sell (25 KG)').first);
    await tester.pumpAndSettle();

    expect(state.cartItemCount, 1);
    expect(state.cart.first.quantityKg, 25);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('TOTAL TO PAY'), findsOneWidget);

    await flushToast(tester);
  });

  testWidgets('the cart count badge in nav bar updates with items in sale', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);

    expect(find.text('0'), findsNothing);

    state.addToCart(state.products[0], 25);
    await tester.pumpAndSettle();
    expect(state.cartItemCount, 1);
    expect(find.text('1'), findsWidgets);

    state.addToCart(state.products[1], 25);
    await tester.pumpAndSettle();
    expect(state.cartItemCount, 2);
    expect(find.text('2'), findsWidgets);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('TOTAL TO PAY'), findsOneWidget);

    await flushToast(tester);
  });

  testWidgets('overriding a price recalculates the line total', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    state.addToCart(state.products.first, 25);
    await pumpApp(tester, state: state);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final int defaultPrice = state.cart.first.unitPriceXaf;
    expect(state.cart.first.totalXaf, defaultPrice * 25);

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
    state.addToCart(state.products.first, 25);
    await pumpApp(tester, state: state);
    await tester.tap(find.byType(FloatingActionButton));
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

    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();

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
    await goTo(tester, 'Inventory');

    await tester.tap(find.text('+ Sell (25 KG)').first);
    await tester.pump();

    expect(find.textContaining('added to the cart'), findsOneWidget);

    await flushToast(tester);
  });

  testWidgets('tapping a product thumbnail navigates to Product Details', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);
    await goTo(tester, 'Inventory');

    // Tap first product thumbnail
    await tester.tap(find.byType(FeedThumbnail).first);
    await tester.pumpAndSettle();

    expect(find.text('Product Description'), findsOneWidget);
    expect(find.text('Related Products'), findsOneWidget);
    expect(find.text('Nutritional Composition'), findsOneWidget);

    // Scroll down to bring Related Products Add button into view
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    // Tap Add on related product
    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();
    expect(state.cartItemCount, greaterThan(0));

    await flushToast(tester);
  });

  testWidgets('unauthenticated operator can sign in on LoginScreen', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState(isAuthenticated: false);
    await pumpApp(tester, state: state);

    expect(find.text('Operator Sign-in'), findsOneWidget);
    expect(find.text('Sign In to Terminal'), findsOneWidget);

    await tester.tap(find.text('Sign In to Terminal'));
    await tester.pumpAndSettle();

    expect(state.isAuthenticated, isTrue);
    expect(find.text('SALES TODAY'), findsOneWidget);

    await flushToast(tester);
  });

  testWidgets('logging out from profile returns to LoginScreen', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState(isAuthenticated: true);
    await pumpApp(tester, state: state);
    await goTo(tester, 'Profile');

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(state.isAuthenticated, isFalse);
    expect(find.text('Operator Sign-in'), findsOneWidget);

    await flushToast(tester);
  });
}
