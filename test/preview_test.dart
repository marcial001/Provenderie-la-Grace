import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provenderie_la_grace/app.dart';
import 'package:provenderie_la_grace/components/avatar_circle.dart';
import 'package:provenderie_la_grace/components/feed_thumbnail.dart';
import 'package:provenderie_la_grace/state/app_state.dart';

/// Renders every screen and dialog at the exact design size.
///
/// This is the overflow net: Flutter reports a `RenderFlex` overflow as a test
/// failure, so simply laying each view out at 390 × 844 catches any content that
/// does not fit the handset the wireframe was drawn for.
const Size kPhoneSize = Size(390, 844);

Future<void> pumpAtPhoneSize(
  WidgetTester tester, {
  required Size size,
  AppState? state,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(ProvenderieApp(
    state: state ?? AppState(),
    skipSplash: true,
  ));
  await tester.pumpAndSettle();
}

Future<void> goTo(WidgetTester tester, String label) async {
  Finder target = find.text(label);
  if (target.evaluate().isEmpty) {
    const Map<String, String> translation = <String, String>{
      'Home': 'Accueil',
      'Products': 'Produits',
      'Stock': 'Stocks',
      'Reports': 'Rapports',
      'Profile': 'Profil',
    };
    final String? alt = translation[label];
    if (alt != null) {
      target = find.text(alt);
    }
  }
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('every screen renders at 390 x 844 without overflowing', (
    WidgetTester tester,
  ) async {
    await pumpAtPhoneSize(tester, size: kPhoneSize);

    for (final String section in <String>[
      'Home',
      'Products',
      'Stock',
      'Reports',
      'Profile',
    ]) {
      await goTo(tester, section);
      // Anything that overflows would already have failed the test here.
      expect(tester.takeException(), isNull, reason: '$section overflows');
    }
  });

  testWidgets('a populated cart renders at 390 x 844', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    state.addToCart(state.products[0], 25);
    state.addToCart(state.products[1], 50);

    await pumpAtPhoneSize(tester, size: kPhoneSize, state: state);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(state.cartItemCount, greaterThan(0));
    expect(find.text('TOTAL À PAYER'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Run past the toast's dismiss timer so none is left pending.
    await tester.pumpAndSettle(
      AppState.toastDuration + const Duration(seconds: 1),
    );
  });

  testWidgets('each dialog renders at 390 x 844', (
    WidgetTester tester,
  ) async {
    await pumpAtPhoneSize(tester, size: kPhoneSize);

    // Stock entry.
    await goTo(tester, 'Stock');
    await tester.tap(find.text('Réapprovisionner').first);
    await tester.pumpAndSettle();
    expect(find.text('ENTRÉE DE STOCK (+ KG)'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    // New product.
    await goTo(tester, 'Products');
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    expect(find.text('NOUVEAU PRODUIT ALIMENT'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    // Profile dialog, opened from the header's avatar chip.
    await goTo(tester, 'Home');
    await tester.tap(find.byType(AvatarCircle).first);
    await tester.pumpAndSettle();
    expect(find.text('OPERATOR PROFILE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the toast renders at 390 x 844', (
    WidgetTester tester,
  ) async {
    await pumpAtPhoneSize(tester, size: kPhoneSize);
    await goTo(tester, 'Products');

    await tester.tap(find.text('Ajouter').first);
    await tester.pump();

    expect(find.textContaining('added to the cart'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Let the 3.5 s dismissal timer fire so no timer outlives the test.
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(find.textContaining('added to the cart'), findsNothing);
  });

  testWidgets('the layout survives a narrow handset', (
    WidgetTester tester,
  ) async {
    await pumpAtPhoneSize(tester, size: const Size(320, 568));

    for (final String section in <String>[
      'Home',
      'Products',
      'Stock',
      'Reports',
      'Profile',
    ]) {
      await goTo(tester, section);
      expect(
        tester.takeException(),
        isNull,
        reason: '$section overflows on a 320-wide screen',
      );
    }
  });

  testWidgets('login screen renders at 390 x 844 without overflowing', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState(isAuthenticated: false);
    await pumpAtPhoneSize(tester, size: kPhoneSize, state: state);

    expect(find.text('Operator Sign-in'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('product details screen renders at 390 x 844 without overflowing', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpAtPhoneSize(tester, size: kPhoneSize, state: state);
    await goTo(tester, 'Products');

    // Tap first product thumbnail
    await tester.tap(find.byType(FeedThumbnail).first);
    await tester.pumpAndSettle();

    expect(find.text('Description du produit'), findsOneWidget);
    expect(find.text('Related Products'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
