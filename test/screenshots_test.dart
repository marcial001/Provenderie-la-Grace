import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provenderie_la_grace/app.dart';
import 'package:provenderie_la_grace/components/avatar_circle.dart';
import 'package:provenderie_la_grace/state/app_state.dart';

/// Writes a PNG of every screen to `build/preview/`.
///
/// This is the design-review harness: it renders each screen at the handset
/// size the wireframe was drawn for, with the app's own bundled fonts loaded,
/// so the images can be inspected (or diffed) without a device. It asserts
/// nothing about appearance on purpose — the overflow guarantees live in
/// `preview_test.dart`. Regenerate the images with:
///
/// ```
/// flutter test test/screenshots_test.dart
/// ```
const Size kPhoneSize = Size(390, 844);

/// Where the PNGs are written, relative to the project root.
const String kOutputDir = 'build/preview';

/// Registers the fonts the app ships, plus the Material icon font, so the
/// images show real glyphs instead of the test font's blank boxes.
Future<void> _loadFonts() async {
  const List<(String, String)> fonts = <(String, String)>[
    ('PlusJakartaSans', 'assets/fonts/PlusJakartaSans-Variable.ttf'),
    ('JetBrainsMono', 'assets/fonts/JetBrainsMono-Variable.ttf'),
  ];
  for (final (String family, String path) in fonts) {
    final FontLoader loader = FontLoader(family);
    loader.addFont(rootBundle.load(path));
    await loader.load();
  }

  // `uses-material-design` bundles the icon font into a real build, but the
  // test harness reads it straight out of the SDK, so it has to be loaded by
  // hand or every icon paints as an empty box.
  final String? flutterRoot = Platform.environment['FLUTTER_ROOT'];
  final File iconFont = File(
    '${flutterRoot ?? ''}/bin/cache/artifacts/material_fonts/'
    'MaterialIcons-Regular.otf',
  );
  if (iconFont.existsSync()) {
    final Uint8List bytes = await iconFont.readAsBytes();
    final FontLoader loader = FontLoader('MaterialIcons');
    loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
}

Future<void> _pumpApp(WidgetTester tester, {AppState? state}) async {
  tester.view.physicalSize = kPhoneSize * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProvenderieApp(
      state: state ?? AppState(isAuthenticated: true),
      skipSplash: true,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _goTo(WidgetTester tester, String label) async {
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

/// Captures the current frame and writes it to `build/preview/<name>.png`.
///
/// Mirrors what the framework's golden capture does: walk up to the nearest
/// repaint boundary (the root view) and rasterise its layer.
///
/// The rasterising and the file write both run inside [WidgetTester.runAsync]:
/// they depend on the engine's own asynchronous work (and real file I/O), which
/// never completes under the test's fake clock.
Future<void> _capture(WidgetTester tester, String name) async {
  RenderObject renderObject =
      tester.element(find.byType(MaterialApp)).renderObject!;
  while (!renderObject.isRepaintBoundary) {
    renderObject = renderObject.parent!;
  }
  final OffsetLayer layer = renderObject.debugLayer! as OffsetLayer;
  final Rect bounds = renderObject.paintBounds;

  await tester.runAsync(() async {
    final ui.Image image = await layer.toImage(bounds, pixelRatio: 2);
    final ByteData? data = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    image.dispose();

    final File file = File('$kOutputDir/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(data!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('writes a PNG of every screen', (WidgetTester tester) async {
    final AppState state = AppState();
    await _pumpApp(tester, state: state);

    await _capture(tester, '01_home');

    await _goTo(tester, 'Products');
    await _capture(tester, '02_inventory');

    await _goTo(tester, 'Stock');
    await _capture(tester, '03_stock');

    // A populated cart, opened via the Floating Action Button.
    state.addToCart(state.products.first, 25);
    state.addToCart(state.products[1], 50);
    state.dismissToast();
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await _capture(tester, '04_pos_cart');

    // Pop back from POS screen
    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();

    await _goTo(tester, 'Reports');
    await _capture(tester, '05_reports');

    await _goTo(tester, 'Profile');
    await _capture(tester, '06_profile');

    // The remaining scroll of the profile, including the sign-out action.
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await _capture(tester, '07_profile_actions');

    // Run past the toast timer so no timer outlives the test.
    await tester.pumpAndSettle(
      AppState.toastDuration + const Duration(seconds: 1),
    );
  });

  testWidgets('writes a PNG of every dialog', (WidgetTester tester) async {
    await _pumpApp(tester);

    await _goTo(tester, 'Stock');
    await tester.tap(find.text('Réapprovisionner').first);
    await tester.pumpAndSettle();
    await _capture(tester, '08_dialog_add_stock');
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    await _goTo(tester, 'Products');
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    await _capture(tester, '09_dialog_new_product');
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    await _goTo(tester, 'Home');
    await tester.tap(find.byType(AvatarCircle).first);
    await tester.pumpAndSettle();
    await _capture(tester, '10_dialog_profile');
  });
}
