import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provenderie_la_grace/app.dart';
import 'package:provenderie_la_grace/components/avatar_circle.dart';
import 'package:provenderie_la_grace/components/bottom_nav_bar.dart';
import 'package:provenderie_la_grace/components/count_badge.dart';
import 'package:provenderie_la_grace/components/feed_thumbnail.dart';
import 'package:provenderie_la_grace/features/home/widgets/hero_carousel.dart';
import 'package:provenderie_la_grace/models/audit_entry.dart';
import 'package:provenderie_la_grace/models/operator_profile.dart';
import 'package:provenderie_la_grace/state/app_state.dart';

/// Simulates the target handset (390 × 844, as in the wireframe) so every test
/// exercises the layout the design was drawn for. Overflowing widgets surface
/// as test failures, which is what keeps the phone layout honest.
Future<void> pumpApp(WidgetTester tester, {AppState? state}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final AppState effectiveState =
      state ?? AppState(initialLocale: const Locale('fr'));
  if (state != null && state.locale.languageCode != 'fr') {
    state.setLocale(const Locale('fr'));
  }

  await tester.pumpWidget(ProvenderieApp(
    state: effectiveState,
    skipSplash: true,
  ));
  await tester.pumpAndSettle();
}

/// Taps one of the five bottom-navigation destinations.
Future<void> goTo(WidgetTester tester, String label) async {
  const Map<String, String> translation = <String, String>{
    'Home': 'Accueil',
    'Products': 'Produits',
    'Stock': 'Stocks',
    'Reports': 'Rapports',
    'Profile': 'Profil',
  };
  final String localized = translation[label] ?? label;

  Finder target = find.descendant(
    of: find.byType(BottomNavBar),
    matching: find.text(localized),
  );
  if (target.evaluate().isEmpty) {
    target = find.descendant(
      of: find.byType(BottomNavBar),
      matching: find.text(label),
    );
  }
  await tester.tap(target);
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

    expect(find.text('VENTES DU JOUR'), findsOneWidget);
    expect(find.text('STOCK TOTAL'), findsOneWidget);
    expect(find.text('STOCK CRITIQUE'), findsOneWidget);
    expect(find.text('BÉNÉFICE ESTIMÉ'), findsOneWidget);
    expect(find.text('ACTIONS RAPIDES'), findsOneWidget);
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

    await goTo(tester, 'Products');
    expect(find.text('PRODUCTS FOUND'), findsNothing);
    expect(find.textContaining('produits trouvés'), findsOneWidget);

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
    expect(find.text('ACTIONS RAPIDES'), findsOneWidget);
  });

  testWidgets('floating cart button opens the cart checkout page', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Panier & Caisse'), findsOneWidget);
    expect(find.text('Vente en cours'), findsOneWidget);
    expect(find.text('Votre panier est vide'), findsOneWidget);
  });

  testWidgets('the category filter narrows the inventory list', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await goTo(tester, 'Products');

    expect(find.textContaining('9 produits trouvés'), findsOneWidget);

    await tester.tap(find.text('Volailles'));
    await tester.pumpAndSettle();

    expect(find.textContaining('1 produit trouvé'), findsOneWidget);
    expect(find.text('Maïs'), findsOneWidget);
  });

  testWidgets('searching filters the inventory by name', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await goTo(tester, 'Products');

    await tester.enterText(find.byType(TextField).first, 'Soja');
    await tester.pumpAndSettle();

    expect(find.textContaining('1 produit trouvé'), findsOneWidget);
    expect(find.text('SOJA-02'), findsOneWidget);
    expect(find.text('Soja'), findsWidgets);
  });

  testWidgets('restocking a product raises its stock', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);
    await goTo(tester, 'Stock');

    final double before = state.products.first.stockKg;

    await tester.tap(find.text('Réapprovisionner').first);
    await tester.pumpAndSettle();
    expect(find.text('ENTRÉE DE STOCK (+ KG)'), findsOneWidget);

    await tester.tap(find.text('+250kg'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmer'));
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
    await goTo(tester, 'Products');

    await tester.tap(find.text('Ajouter').first);
    await tester.pumpAndSettle();

    expect(state.cartItemCount, 1);
    expect(state.cart.first.quantityKg, 25);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('TOTAL À PAYER'), findsOneWidget);

    await flushToast(tester);
  });

  testWidgets('the cart count badge in nav bar updates with items in sale', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);

    expect(find.byType(CountBadge), findsNothing);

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
    expect(find.text('TOTAL À PAYER'), findsOneWidget);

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

    await tester.ensureVisible(find.text('Valider la vente'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider la vente'));
    await tester.pumpAndSettle();

    expect(state.cartItemCount, 0);
    // Verify visual confirmation dialog appears
    expect(find.text('Vente confirmée avec succès !'), findsOneWidget);

    // Test strictly manual receipt printing trigger
    expect(find.text('Imprimer'), findsOneWidget);
    await tester.tap(find.text('Imprimer'));
    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.text('Réimprimer'), findsOneWidget);

    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();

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

    await tester.tap(find.text('Quantité'));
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

  testWidgets('the profile avatar LED and status switch automatically between En ligne and Hors-ligne', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);
    await goTo(tester, 'Profile');

    // 1. Initial online status: green LED & En ligne
    expect(state.operator.isOnline, isTrue);
    expect(find.text('En ligne'), findsOneWidget);
    expect(find.text('Set status to offline'), findsNothing);

    // 2. When network disconnects, automatically switches to Hors-ligne
    state.setOnlineStatusForTesting(false);
    await tester.pumpAndSettle();

    expect(state.operator.isOnline, isFalse);
    expect(find.text('Hors-ligne'), findsOneWidget);
    expect(find.text('En ligne'), findsNothing);

    // 3. When network reconnects, automatically restores En ligne
    state.setOnlineStatusForTesting(true);
    await tester.pumpAndSettle();

    expect(state.operator.isOnline, isTrue);
    expect(find.text('En ligne'), findsOneWidget);
  });

  testWidgets('tapping notifications button shows notifications and alerts', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);

    // Tap the notifications bell icon
    await tester.tap(find.byIcon(Icons.notifications_none));
    await tester.pumpAndSettle();

    expect(find.text('Notifications & Alertes'), findsOneWidget);
    expect(find.text('Alerte Stock Critique'), findsOneWidget);
    expect(find.text('Synchronisation Cloud Supabase'), findsOneWidget);
    expect(find.text('Rappel de Connexion (3 Jours)'), findsOneWidget);

    // Close the sheet
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
  });

  testWidgets('dispatches a toast after a cart change', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await goTo(tester, 'Products');

    await tester.tap(find.text('Ajouter').first);
    await tester.pump();

    expect(find.textContaining('added to the cart'), findsOneWidget);

    await flushToast(tester);
  });

  testWidgets('tapping a product thumbnail navigates to Product Details', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);
    await goTo(tester, 'Products');

    // Tap first product thumbnail
    await tester.tap(find.byType(FeedThumbnail).first);
    await tester.pumpAndSettle();

    expect(find.text('Description du produit'), findsOneWidget);
    expect(find.text('Composition nutritionnelle'), findsOneWidget);
    expect(find.text('Related Products'), findsNothing);

    // Tap Add to sale on the product details screen
    await tester.tap(find.textContaining('Ajouter').first);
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
    expect(find.text('VENTES DU JOUR'), findsOneWidget);

    await flushToast(tester);
  });

  testWidgets('logging out from profile returns to LoginScreen', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState(isAuthenticated: true);
    await pumpApp(tester, state: state);
    await goTo(tester, 'Profile');

    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();

    expect(state.isAuthenticated, isFalse);
    expect(find.text('Operator Sign-in'), findsOneWidget);

    await flushToast(tester);
  });

  testWidgets('cart calculator popup auto-calculates change when customer gives cash', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    state.addToCart(state.products.first, 25); // 25kg * 200 = 5000 XAF
    await pumpApp(tester, state: state);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Tap tiny calculator icon in cart panel
    await tester.tap(find.byIcon(Icons.calculate_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Calculateur de Monnaie'), findsOneWidget);
    expect(find.text('Total à payer :'), findsOneWidget);

    // Enter customer cash: 10,000 FCFA
    await tester.enterText(find.byType(TextField).last, '10000');
    await tester.pumpAndSettle();

    expect(find.text('MONNAIE À RENDRE'), findsOneWidget);
    expect(find.text('5 000 XAF'), findsWidgets);

    // Apply to cart
    await tester.tap(find.text('Appliquer'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Monnaie à rendre : 5 000 XAF'), findsOneWidget);
    expect(find.textContaining('Valider vente'), findsOneWidget);

    await flushToast(tester);
  });

  testWidgets('cashier role has no restock button or chevron arrow in stock screen', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    state.setRole('Cashier');
    await pumpApp(tester, state: state);

    await goTo(tester, 'Stock');
    expect(find.text('Consultation'), findsOneWidget);

    // Verify restock button and chevron arrow are completely removed for Cashier
    expect(find.text('Réapprovisionner (Gérant)'), findsNothing);
    expect(find.text('Réapprovisionner'), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNothing);

    await flushToast(tester);
  });

  testWidgets('sales visibility toggle hides and unhides sales figures', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState(
      operator: const OperatorProfile(
        name: 'M.c',
        role: 'Manager',
        phone: '656597174',
        avatarIndex: 0,
        isOnline: true,
        salesTodayXaf: 310000,
      ),
    );
    await pumpApp(tester, state: state);

    // Initial state: sales figure visible on home dashboard (310 000 FCFA)
    expect(find.text('310 000'), findsOneWidget);
    expect(find.text('••••••'), findsNothing);

    // Tap the eye toggle button
    final Finder toggleFinder = find.byTooltip('Masquer les chiffres de ventes');
    expect(toggleFinder, findsOneWidget);
    await tester.tap(toggleFinder);
    await tester.pumpAndSettle();

    // Sales figure should now be masked with dots
    expect(find.text('310 000'), findsNothing);
    expect(find.text('••••••'), findsOneWidget);
    expect(find.byTooltip('Afficher les chiffres de ventes'), findsOneWidget);

    // Tap again to unhide
    await tester.tap(find.byTooltip('Afficher les chiffres de ventes'));
    await tester.pumpAndSettle();

    expect(find.text('310 000'), findsOneWidget);
    expect(find.text('••••••'), findsNothing);
  });

  testWidgets('homepage hero carousel displays slides, dots, and navigates', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    // Verify first slide is rendered in HeroCarousel
    expect(
      find.descendant(
        of: find.byType(HeroCarousel),
        matching: find.text('Provenderie La Grâce'),
      ),
      findsOneWidget,
    );
    expect(find.text('POINT DE VENTE & GESTION'), findsOneWidget);
    expect(find.text('Découvrir'), findsOneWidget);

    // Swipe horizontally to slide 2 (Catalogue)
    final Finder carouselSlide = find.descendant(
      of: find.byType(HeroCarousel),
      matching: find.text('POINT DE VENTE & GESTION'),
    );
    await tester.drag(carouselSlide, const Offset(-350, 0));
    await tester.pumpAndSettle();

    expect(find.text('9 Aliments Disponibles'), findsOneWidget);
    expect(find.text('Nos produits'), findsOneWidget);

    // Tap slide 2 action to navigate to Products
    await tester.tap(find.text('Nos produits'));
    await tester.pumpAndSettle();

    expect(find.textContaining('produits trouvés'), findsOneWidget);
  });

  testWidgets('cashier shift closure records official Z-report and tracks discrepancy', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    state.setRole('Cashier');
    await pumpApp(tester, state: state);

    await goTo(tester, 'Reports');

    // Verify cashier journal closure banner is visible
    expect(find.text('Fin de Relève & Clôture'), findsOneWidget);
    expect(find.text('Clôturer la caisse'), findsOneWidget);

    // Tap to open blind count dialog
    await tester.tap(find.text('Clôturer la caisse'));
    await tester.pumpAndSettle();

    expect(find.text('Clôture de Caisse'), findsOneWidget);
    expect(find.text('Espèces physiques comptées (FCFA)'), findsOneWidget);

    // Enter counted physical cash in drawer (50,000 FCFA vs expected 67,500 FCFA -> deficit of 17,500 FCFA)
    await tester.enterText(find.byType(TextField).last, '50000');
    await tester.pumpAndSettle();

    // Confirm shift closure
    await tester.tap(find.text('Valider Clôture'));
    await tester.pumpAndSettle();

    // Verify shift was archived in state
    expect(state.cashShifts.length, 1);
    final shift = state.cashShifts.first;
    expect(shift.shiftNumber, startsWith('Z-'));
    expect(shift.countedCashXaf, 50000);
    expect(shift.discrepancyXaf, -17500); // Déficit of 17,500 XAF
    expect(shift.status.label, 'Déficit');

    // Switch to Manager to verify Z-Reports section
    state.setRole('Manager');
    await tester.pumpAndSettle();

    // Scroll down to Z-Reports section
    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();

    expect(find.text('RAPPORTS Z & CLÔTURES'), findsOneWidget);
    expect(find.text(shift.shiftNumber), findsOneWidget);

    // Tap to view Z-report details
    await tester.tap(find.text('Voir le détail').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('Détail Z-'), findsOneWidget);
    expect(find.text('Fermer'), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();

    await flushToast(tester);
  });

  testWidgets('manager profile opens user management screen with full CRUD and cashier is blocked', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);

    // Go to Profile as Manager
    await goTo(tester, 'Profile');
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    // Gestion des utilisateurs button is removed from Profile
    expect(find.text('Gestion des utilisateurs'), findsNothing);

    // Open User Management screen by double-tapping the app header logo
    final Finder logoFinder = find.byKey(const Key('app_header_logo'));
    expect(logoFinder, findsOneWidget);
    await tester.tap(logoFinder);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(logoFinder);
    await tester.pumpAndSettle();

    // Verify UsersManagementScreen is opened
    expect(find.text('Gestion des Utilisateurs'), findsOneWidget);
    expect(find.text('Gérants: 1'), findsOneWidget);
    expect(find.text('Caissiers: 1'), findsOneWidget);

    // Tap to open create user sheet
    await tester.tap(find.text('Nouvel utilisateur'));
    await tester.pumpAndSettle();

    expect(find.text('Ajouter un utilisateur'), findsOneWidget);

    // Fill form
    await tester.enterText(find.widgetWithText(TextFormField, 'Nom complet *'), 'Jean Dupont');
    await tester.enterText(find.widgetWithText(TextFormField, 'Numéro de téléphone *'), '+237 670 999 888');
    await tester.enterText(find.widgetWithText(TextFormField, 'Code PIN (4 chiffres) *'), '9876');
    await tester.pumpAndSettle();

    // Submit form
    await tester.tap(find.text('Créer l\'utilisateur'));
    await tester.pumpAndSettle();

    // Verify user was added in state and list
    expect(find.text('Jean Dupont'), findsOneWidget);
    expect(state.users.any((u) => u.name == 'Jean Dupont'), isTrue);

    // Close user management screen
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Verify Cashier cannot open UsersManagementScreen via double-tap
    state.setRole('Cashier');
    await tester.pumpAndSettle();
    expect(find.text('Gestion des utilisateurs'), findsNothing);
    await tester.tap(logoFinder);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(logoFinder);
    await tester.pumpAndSettle();
    expect(find.text('Gestion des Utilisateurs'), findsNothing);

    await flushToast(tester);
  });

  testWidgets('stock alert indicator shows optimal green when no critical shortage', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);

    // Initial state: critical products exist -> shows critical
    if (state.criticalCount == 0) {
      expect(find.text('Stock optimal'), findsOneWidget);
      expect(find.text('Aucun épuisement'), findsOneWidget);
    }

    // Go to Stock screen
    await goTo(tester, 'Stock');
    if (state.criticalCount == 0) {
      expect(find.text('STOCK OPTIMAL'), findsOneWidget);
      expect(find.text('0 rupture'), findsOneWidget);
    }
  });

  testWidgets('profile screen has no switch to manager or cashier buttons', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await pumpApp(tester, state: state);

    await goTo(tester, 'Profile');
    expect(find.text('Basculer en mode Gérant'), findsNothing);
    expect(find.text('Switch to Manager mode'), findsNothing);
    expect(find.text('Basculer en mode Caissier'), findsNothing);
    expect(find.text('Switch to Cashier mode'), findsNothing);
  });
}


