import 'package:flutter/material.dart';

import 'components/app_scaffold.dart';
import 'data/mock_data.dart';
import 'features/home/home_screen.dart';
import 'features/inventory/inventory_screen.dart';
import 'features/pos/pos_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/reports/reports_screen.dart';
import 'navigation/app_section.dart';
import 'theme/app_theme.dart';

/// Root application widget: theme, navigation and the five top-level screens.
class ProvenderieApp extends StatefulWidget {
  const ProvenderieApp({super.key});

  @override
  State<ProvenderieApp> createState() => _ProvenderieAppState();
}

class _ProvenderieAppState extends State<ProvenderieApp> {
  AppSection _section = AppSection.home;

  void _select(AppSection section) {
    if (section == _section) return;
    setState(() => _section = section);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Provenderie La Grâce',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: AppScaffold(
        current: _section,
        onSelect: _select,
        child: IndexedStack(
          index: _section.index,
          children: <Widget>[
            HomeScreen(onNavigate: _select),
            const InventoryScreen(),
            PosScreen(products: MockData.products.sublist(0, 3)),
            const ReportsScreen(),
            const ProfileScreen(),
          ],
        ),
      ),
    );
  }
}
