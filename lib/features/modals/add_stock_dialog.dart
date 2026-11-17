import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../components/app_button.dart';
import '../../components/modal_shell.dart';
import '../../models/app_toast.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/currency.dart';

/// Dialog for adding stock to an existing reference.
///
/// Mirrors the wireframe's "Entrée de Stock" modal: a product picker, a KG
/// field with quick presets, and a cancel / confirm pair.
class AddStockDialog extends StatefulWidget {
  const AddStockDialog({super.key});

  /// Preset quantities offered under the field.
  static const List<int> presets = <int>[50, 100, 250, 500];

  @override
  State<AddStockDialog> createState() => _AddStockDialogState();
}

class _AddStockDialogState extends State<AddStockDialog> {
  /// Chosen product; null until the operator changes the dropdown, in which
  /// case the product the caller pre-selected is used.
  ///
  /// Deliberately not resolved in `initState` — reading an inherited widget
  /// there is illegal, so the default is derived during `build` instead.
  String? _productId;

  final TextEditingController _quantityController =
      TextEditingController(text: '100');

  @override
  void initState() {
    super.initState();
    // A controller built with text leaves the caret at the very start, which
    // makes the opening amount read as a stray digit; park it at the end.
    _quantityController.selection = TextSelection.collapsed(
      offset: _quantityController.text.length,
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  /// Replaces the field's contents, leaving the caret after the last digit.
  void _setQuantity(int value) {
    final String text = '$value';
    _quantityController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final List<Product> products = state.products;
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }
    final String? requested = _productId ?? state.stockProductId;
    final String selectedId =
        products.any((Product p) => p.id == requested)
            ? requested!
            : products.first.id;

    return ModalShell(
      title: 'Entrée de stock (+ KG)',
      icon: Icons.inventory_2_outlined,
      onClose: state.closeAddStock,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const _FieldLabel('PRODUIT À RÉAPPROVISIONNER'),
          DropdownButtonFormField<String>(
            initialValue: selectedId,
            isExpanded: true,
            items: products
                .map(
                  (Product product) => DropdownMenuItem<String>(
                    value: product.id,
                    child: Text(
                      '${product.name} '
                      '(${formatQuantityValue(product.stockKg)} KG)',
                      style: AppText.bodyStrong,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (String? value) {
              if (value != null) {
                HapticFeedback.selectionClick();
                setState(() => _productId = value);
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          const _FieldLabel('QUANTITÉ À AJOUTER (KG)'),
          TextField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            style: AppText.money,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              suffixText: 'KG',
              suffixStyle: AppText.caption,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: AddStockDialog.presets.map((int preset) {
              final bool isSelected = _quantityController.text == '$preset';
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _setQuantity(preset);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryTintStrong
                            : AppColors.chipBackground,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '+${preset}kg',
                        style: AppText.codeChip.copyWith(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textStrong,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  label: 'Annuler',
                  variant: AppButtonVariant.secondary,
                  onPressed: state.closeAddStock,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'Confirmer',
                  onPressed: () {
                    final int kg =
                        int.tryParse(_quantityController.text) ?? 0;
                    if (kg <= 0) {
                      state.showToast(
                        'Veuillez saisir une quantité supérieure à zéro.',
                        kind: ToastKind.alert,
                      );
                      return;
                    }
                    HapticFeedback.lightImpact();
                    state.addStock(selectedId, kg.toDouble());
                    state.closeAddStock();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Small uppercase field label used inside dialogs.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(
        text,
        style: AppText.sectionLabel.copyWith(color: AppColors.textSubtle),
      ),
    );
  }
}
