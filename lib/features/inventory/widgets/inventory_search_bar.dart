import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

/// The Inventory search row: a text field plus the "Create" action.
///
/// Owns its own [TextEditingController] so the caret behaves correctly while
/// typing, and reports every change to the parent screen, which does the
/// filtering. Matches the wireframe's search bar with its clear button and the
/// green square button that opens the new-product dialog.
class InventorySearchBar extends StatefulWidget {
  const InventorySearchBar({
    super.key,
    required this.onQueryChanged,
    required this.onCreateProduct,
  });

  /// Called with the new query each time the text changes.
  final ValueChanged<String> onQueryChanged;

  /// Opens the new-product dialog.
  final VoidCallback onCreateProduct;

  @override
  State<InventorySearchBar> createState() => _InventorySearchBarState();
}

class _InventorySearchBarState extends State<InventorySearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onQueryChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: TextField(
            controller: _controller,
            onChanged: (String value) {
              widget.onQueryChanged(value);
              setState(() {});
            },
            style: AppText.bodyStrong,
            decoration: InputDecoration(
              hintText: 'Rechercher (ex: Maïs, Soja, Conc...)',
              prefixIcon: const Icon(
                Icons.search,
                size: 18,
                color: AppColors.textMuted,
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 44,
                minHeight: 44,
              ),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        _clear();
                      },
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.close,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 44,
                minHeight: 44,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Tooltip(
          message: 'Nouveau produit',
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                widget.onCreateProduct();
              },
              borderRadius: AppRadius.controlBorder,
              child: Ink(
                padding: const EdgeInsets.all(AppSpacing.s10),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: AppRadius.controlBorder,
                  border: Border.all(color: AppColors.primaryDark),
                ),
                child: const Icon(
                  Icons.add,
                  size: 20,
                  color: AppColors.accentBright,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
