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

/// Dialog for registering a new feed reference.
///
/// Mirrors the wireframe's "Nouveau Produit d'Alimentation" form: name,
/// category, unit price and opening stock.
class NewProductDialog extends StatefulWidget {
  const NewProductDialog({super.key});

  @override
  State<NewProductDialog> createState() => _NewProductDialogState();
}

class _NewProductDialogState extends State<NewProductDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController =
      TextEditingController(text: '350');
  final TextEditingController _stockController =
      TextEditingController(text: '500');

  ProductCategory _category = ProductCategory.poultryFeed;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);

    return ModalShell(
      title: 'Nouveau produit aliment',
      icon: Icons.add_circle_outline,
      iconColor: AppColors.accent,
      onClose: state.closeNewProduct,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const _DialogFieldLabel('NOM DU PRODUIT'),
          TextField(
            controller: _nameController,
            style: AppText.bodyStrong,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Ex: Aliment Porcelet Starter',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const _DialogFieldLabel('CATÉGORIE'),
          DropdownButtonFormField<ProductCategory>(
            initialValue: _category,
            isExpanded: true,
            items: ProductCategory.values
                .map(
                  (ProductCategory category) =>
                      DropdownMenuItem<ProductCategory>(
                    value: category,
                    child: Text(category.label, style: AppText.bodyStrong),
                  ),
                )
                .toList(),
            onChanged: (ProductCategory? value) {
              if (value != null) {
                HapticFeedback.selectionClick();
                setState(() => _category = value);
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const _DialogFieldLabel('PRIX UNITAIRE (FCFA/KG)'),
                    TextField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      style: AppText.figure,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const _DialogFieldLabel('STOCK INITIAL (KG)'),
                    TextField(
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      style: AppText.figure,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  label: 'Annuler',
                  variant: AppButtonVariant.secondary,
                  onPressed: state.closeNewProduct,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'Créer le produit',
                  onPressed: () {
                    final String name = _nameController.text.trim();
                    if (name.isEmpty) {
                      state.showToast(
                        'Veuillez saisir un nom pour le nouveau produit.',
                        kind: ToastKind.alert,
                      );
                      return;
                    }
                    HapticFeedback.lightImpact();
                    state.createProduct(
                      name: name,
                      category: _category,
                      pricePerKgXaf: int.tryParse(_priceController.text) ?? 0,
                      stockKg:
                          (int.tryParse(_stockController.text) ?? 0).toDouble(),
                    );
                    state.closeNewProduct();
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
class _DialogFieldLabel extends StatelessWidget {
  const _DialogFieldLabel(this.text);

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
