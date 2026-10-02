# Provenderie La Grâce — Inventory & POS

Mobile UI for an internal inventory and point-of-sale application for the animal
feed business **Provenderie La Grâce**. This repository currently contains the
**frontend only** (Flutter). The backend (Firestore) is not implemented yet.

- **Target device:** 390 × 844 mobile screen
- **Currency:** XAF (FCFA)
- **Quantities:** Kilograms (KG)

## Design system

| Token | Value | Use |
| --- | --- | --- |
| Primary | `#1B4D3E` deep forest green | Agriculture / livestock feed, primary actions |
| Accent | `#F59E0B` soft amber | Warnings, pending actions, peak bar in charts |
| Alert | `#EF4444` vivid red | Low stock / critical inventory |
| Background | `#F8FAFC` slate light | Screen background (cards are pure white) |
| Text | `#0F172A` dark charcoal | Body and headings |

Tokens live in `lib/theme/` (`app_colors.dart`, `app_spacing.dart`,
`app_typography.dart`, `app_theme.dart`). No third-party UI or state package is
used — the app builds and runs fully offline.

## Screens

1. **Home** (`lib/features/home`) — business header with date and operator,
   2 × 2 metric grid (sales today, stock KG, low-stock count, profit today),
   a red low-stock alert banner, and quick actions.
2. **Inventory** (`lib/features/inventory`) — search field, category filter
   chips (All / Poultry / Cattle / Concentrates), product cards showing the
   thumbnail, KG stock badge and price per KG. Product cards turn red when
   stock falls under the minimum threshold.
3. **New Sale / POS** (`lib/features/pos`) — product grid with inline ± KG
   controls, cart lines with an editable price (unit price ⇄ line total kept in
   sync in a bottom sheet), payment-method selection (MTN MoMo, Orange Money,
   Cash, Bank Transfer), running totals and the full-width
   *Confirm Sale & Print Receipt* action.
4. **Reports** (`lib/features/reports`) — Daily / Weekly / Monthly / Yearly
   tabs, a revenue bar chart in XAF, PDF and Excel export actions, and the
   recent-transactions audit log (timestamp, user, action, total).
5. **Profile** (`lib/features/profile`) — changeable avatar, operator name,
   role, telephone, online/offline indicator, today's sales and log out.

The **bottom navigation bar** (`lib/components/bottom_nav_bar.dart`) is shared
by all five screens: Home, Inventory, Reports and Profile are equal-width items
and the centre *New Sale* action is a larger circular button raised above the
bar with its label underneath.

## Project structure

```
lib/
  app.dart                 MaterialApp + navigation shell
  main.dart                entry point
  components/              shared widgets (nav bar, badges, thumbnails…)
  data/mock_data.dart      placeholder data used by every screen
  features/<feature>/      one folder per screen + its private widgets
  models/                  plain data classes
  navigation/              AppSection enum
  theme/                   colours, spacing, typography, ThemeData
  utils/                   currency and date formatting helpers
```

`lib/data/mock_data.dart` is the single seam for the future Firestore layer:
each screen takes its data as a constructor argument defaulting to the mock
source, so wiring a repository later requires no widget changes.

## Running

```bash
flutter pub get
flutter run                 # device or emulator
flutter run -d chrome       # browser preview
```

If the Flutter tool hangs on its version check in a restricted network, add
`--no-version-check`.

## Tests

```bash
flutter analyze
flutter test
```

`test/widget_test.dart` boots the app, exercises bottom-bar navigation, and
renders every screen at the target 390 × 844 size asserting that no layout
overflows.

## Not yet implemented

- Firestore persistence, authentication and the actual sale/stock writes.
- Real PDF/Excel generation behind the Reports export buttons.
- Receipt printing.
