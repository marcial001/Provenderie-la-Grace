# Provenderie La Grâce — Inventory & POS

Mobile UI for an internal inventory and point-of-sale application for the animal
feed business **Provenderie La Grâce**. This repository contains the
**frontend only** (Flutter). The backend (Firestore) is not implemented yet.

- **Target device:** 390 × 844 mobile screen
- **Currency:** XAF (FCFA)
- **Quantities:** Kilograms (KG)
- **Language:** English UI copy (the design reference is drawn in French)

On viewports wider than 520 px the shell centres a 420 px phone column, so the
web build keeps the handset layout instead of stretching it.

## Design system

| Token | Value | Use |
| --- | --- | --- |
| Primary | `#1B4D3E` deep forest green | Agriculture / livestock feed, primary actions |
| Accent | `#F59E0B` soft amber | Warnings, pending actions, peak bar in charts |
| Alert | `#EF4444` vivid red | Critical stock, destructive actions |
| Background | `#F8FAFC` slate light | Screen background (cards are pure white) |
| Text | `#0F172A` dark charcoal | Body and headings |

Tokens live in `lib/theme/` (`app_colors.dart`, `app_spacing.dart`,
`app_typography.dart`, `app_theme.dart`).

Typography follows one rule carried over from the design: **sans for prose,
mono for numbers**. Both fonts are bundled as variable fonts under
`assets/fonts/` (Plus Jakarta Sans, JetBrains Mono — SIL Open Font License), so
the app renders identically offline and in tests.

No third-party UI or state package is used: `dependencies` lists only Flutter
and `cupertino_icons`. Charts are drawn with layout primitives rather than a
charting library.

## Screens

1. **Home** (`lib/features/home`) — business header with the date and the
   operator chip, a 2 × 2 metric grid (sales today, stock KG, critical count,
   estimated profit), the red critical-stock banner, quick actions (New Sale /
   Add Stock / Report) and a stock preview linking through to Inventory.
2. **Inventory** (`lib/features/inventory`) — search field, category filter
   chips (All plus the five categories), and one card per reference with its
   thumbnail, code, price per KG, available KG and *Restock* / quick-sell
   actions. A card turns red, with a banner naming its threshold, when stock is
   at or below that product's own minimum.
3. **New Sale / POS** (`lib/features/pos`) — quick-add weight selector (+10 /
   +25 / +50 / +100 KG), category filter, product list with a one-tap add at the
   selected weight, and the *Current sale* panel: cart lines with a ± 5 KG
   stepper and an inline editable unit price, running weight and total, and the
   full-width *Confirm sale & print receipt* action. A floating basket button
   appears in the corner as soon as the sale holds a line, carrying the live
   count and taking the operator down to the panel.

   **Payment is cash only.** The shop trades over a local counter, so there is
   no payment method to choose and none is recorded on the sale.
4. **Reports** (`lib/features/reports`) — Daily / Weekly / Monthly / Yearly
   tabs, a revenue-or-volume bar chart with the peak labelled, a KPI row
   (total, volume, best period), PDF and Excel export actions, and the audit log.
5. **Profile** (`lib/features/profile`) — changeable avatar, operator name,
   role, online/offline state, today's takings, account details (telephone,
   role, currency, stock unit, printer) and the status / log-out actions.

The **bottom navigation bar** (`lib/components/bottom_nav_bar.dart`) is a flat
bar of five equal items — Home, Inventory, POS, Reports, Profile — with the
selected item highlighted and the live cart count badged on POS.

Three modal dialogs live in `lib/features/modals/` (stock entry, new feed
product, operator profile). `ModalsContainer` renders at most one of them, and
the profile dialog is also reachable from the header avatar.

## State and traceability

`lib/state/app_state.dart` is a single `ChangeNotifier` holding the product
list, the cart, the audit log, the operator, toast feedback and the dialog
flags; `AppStateScope` publishes it through an `InheritedNotifier`. Every
mutation goes through it, which is what makes the audit trail a guarantee
rather than a convention: confirming a sale, a price override and a stock
movement each append an entry, and the Reports log reads that same list live.

Two rules are enforced centrally:

- **Critical stock** is `stockKg <= minThresholdKg`, evaluated per product, so
  the Home banner, the Inventory cards and the dashboard count can never
  disagree.
- **Sales never drive stock negative** — selling more than the shelf holds
  empties the product instead.

## Project structure

```
lib/
  app.dart                 MaterialApp, AppState owner, phone-column shell
  main.dart                entry point
  components/              shared widgets (header, nav bar, buttons, badges…)
  data/mock_data.dart      placeholder data used by every screen
  features/<feature>/      one folder per screen + its private widgets
  features/modals/         the three dialogs and their container
  models/                  plain data classes
  navigation/              AppSection enum (the five destinations)
  state/                   AppState + AppStateScope
  theme/                   colours, spacing, typography, ThemeData
  utils/                   currency and date formatting helpers
```

`lib/data/mock_data.dart` is the single seam for the future Firestore layer:
products, audit entries, operator and the chart series are shaped like the
documents they will become, so wiring a repository later is a drop-in change.

`Wireframe/` holds the original design reference (a Vite + React + Tailwind
prototype) that this app re-implements. It is not part of the build.

## Running

The project ships the **Android** and **web** platforms, so those are the two
targets that run without any extra setup.

```bash
flutter pub get          # once, and after any dependency change
flutter devices          # list what this machine can run on
flutter run -d chrome    # web, in Chrome
```

Other targets on this machine:

```bash
flutter run -d edge                    # web, in Edge
flutter emulators                      # list Android emulators
flutter emulators --launch Pixel_7     # boot the Pixel 7 AVD
flutter run                            # then run on the booted emulator
```

**Windows desktop** is not configured yet — there is no `windows/` folder. To
add it (needs Visual Studio with the *Desktop development with C++* workload):

```bash
flutter create --platforms=windows .
flutter run -d windows
```

To run the release build as a static site instead of through the tooling:

```bash
flutter build web
python -m http.server 8123 --directory build/web   # then open http://localhost:8123
```

The app is designed for a 390 × 844 handset. On anything wider it renders as a
centred 420 px phone column, so the browser view matches the phone layout rather
than stretching it.

### Android release APKs

One APK per CPU architecture, so each install is as small as it can be:

```bash
flutter build apk --split-per-abi
```

The three files land in `build/app/outputs/flutter-apk/`:

| File | For |
| --- | --- |
| `app-armeabi-v7a-release.apk` | older 32-bit phones |
| `app-arm64-v8a-release.apk` | every phone sold in the last several years |
| `app-x86_64-release.apk` | emulators and x86 tablets |

A phone picks the matching one automatically when you install it; for a shop
handset, `app-arm64-v8a-release.apk` is the one to copy across. The build is
signed with the debug key, which is fine for internal distribution but must be
replaced with a real keystore before publishing anywhere.

If the Flutter tool hangs on its version check in a restricted network, add
`--no-version-check`.

## Tests

```bash
flutter analyze
flutter test
```

- `test/widget_test.dart` boots the app and drives the real interactions at the
  target 390 × 844 size: navigation across all five sections, inventory search
  and category filtering, restocking, adding to the cart, overriding a price,
  confirming a sale (including that stock never goes negative and that the sale
  reaches the audit log), the chart metric toggle, the profile dialog, the
  avatar picker and the online toggle. Any layout overflow fails the test.
- `test/preview_test.dart` renders every screen at the design size as a
  standing overflow guard.
- `test/screenshots_test.dart` is the design-review harness: it writes a PNG of
  every screen and dialog to `build/preview/`, with the bundled fonts and the
  Material icon font loaded, so the UI can be inspected without a device.

## Not yet implemented

- Firestore persistence, authentication and the real sale/stock writes.
- Real PDF/Excel generation behind the Reports export buttons; the buttons
  currently acknowledge with a toast.
- Receipt printing.
