import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import 'add_stock_dialog.dart';
import 'new_product_dialog.dart';
import 'profile_dialog.dart';

/// Hosts the app's three modal dialogs.
///
/// Mirrors the wireframe's `ModalsContainer`: a single place that decides which
/// dialog is visible, driven entirely by [AppState]. Renders nothing at all when
/// no dialog is open.
class ModalsContainer extends StatelessWidget {
  const ModalsContainer({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);

    if (state.isAddStockOpen) {
      return const AddStockDialog();
    }
    if (state.isNewProductOpen) {
      return const NewProductDialog();
    }
    if (state.isProfileOpen) {
      return const ProfileDialog();
    }
    return const SizedBox.shrink();
  }
}
