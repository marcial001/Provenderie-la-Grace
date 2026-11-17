import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';

/// Compact square block dialog for calculating cash tendered and change to return.
///
/// Features a real-time calculator that computes the exact change due when the
/// cashier enters the amount of cash given by the customer, with quick CFA banknote
/// chips for instant one-tap calculation.
class ChangeCalculatorDialog extends StatefulWidget {
  const ChangeCalculatorDialog({
    super.key,
    required this.totalXaf,
    this.initialCashGiven,
    required this.onApply,
  });

  final int totalXaf;
  final int? initialCashGiven;
  final ValueChanged<int> onApply;

  @override
  State<ChangeCalculatorDialog> createState() => _ChangeCalculatorDialogState();
}

class _ChangeCalculatorDialogState extends State<ChangeCalculatorDialog> {
  late final TextEditingController _controller;
  int _cashGiven = 0;

  @override
  void initState() {
    super.initState();
    final int initial = widget.initialCashGiven ?? 0;
    _cashGiven = initial;
    _controller = TextEditingController(
      text: initial > 0 ? initial.toString() : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onAmountChanged(String value) {
    final String clean = value.replaceAll(RegExp(r'[^0-9]'), '');
    final int parsed = int.tryParse(clean) ?? 0;
    setState(() {
      _cashGiven = parsed;
    });
  }

  void _selectPreset(int amount) {
    HapticFeedback.selectionClick();
    setState(() {
      _cashGiven = amount;
      _controller.text = amount.toString();
    });
  }

  List<int> _generatePresets(int total) {
    final Set<int> presets = <int>{};
    presets.add(total); // Montant exact

    // Common West/Central African CFA banknotes and coins
    const List<int> standardBills = <int>[
      500,
      1000,
      2000,
      5000,
      10000,
      20000,
    ];

    for (final int bill in standardBills) {
      if (bill >= total) {
        presets.add(bill);
      }
    }

    // Add next 5,000 or 10,000 round up if total is large
    final int nextFiveThousand = ((total / 5000).ceil()) * 5000;
    if (nextFiveThousand > total) {
      presets.add(nextFiveThousand);
    }
    final int nextTenThousand = ((total / 10000).ceil()) * 10000;
    if (nextTenThousand > total) {
      presets.add(nextTenThousand);
    }

    final List<int> sorted = presets.toList()..sort();
    return sorted.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    final int total = widget.totalXaf;
    final int change = _cashGiven - total;
    final bool isSufficient = _cashGiven >= total;
    final List<int> presets = _generatePresets(total);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: Container(
          width: 340,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(AppRadius.lg - 1),
                    topRight: Radius.circular(AppRadius.lg - 1),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.calculate,
                      color: AppColors.accentBright,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Calculateur de Monnaie',
                        style: AppText.itemTitle.copyWith(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.close,
                          size: 18,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Total Order Banner
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: AppRadius.controlBorder,
                        border: Border.all(color: AppColors.primaryTintStrong),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Total à payer :',
                              style: AppText.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            formatXaf(total),
                            style: AppText.total.copyWith(
                              color: AppColors.primary,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Amount Given Input
                    Text(
                      'Montant remis par le client (FCFA)',
                      style: AppText.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textStrong,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    TextField(
                      controller: _controller,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      onChanged: _onAmountChanged,
                      style: AppText.itemTitle.copyWith(
                        fontSize: 20,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.payments_outlined,
                          size: 20,
                          color: AppColors.primary,
                        ),
                        suffixText: 'FCFA',
                        suffixStyle: AppText.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                        ),
                        hintText: 'Ex: ${presets.length > 1 ? presets[1] : total}',
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.controlBorder,
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppRadius.controlBorder,
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppRadius.controlBorder,
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),

                    // Quick Billets / Presets
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: presets.map((int amount) {
                        final bool isSelected = _cashGiven == amount;
                        final bool isExact = amount == total;
                        return InkWell(
                          onTap: () => _selectPreset(amount),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : (isExact
                                      ? AppColors.accentBright.withValues(alpha: 0.2)
                                      : AppColors.chipBackground),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : (isExact
                                        ? AppColors.accent
                                        : AppColors.border),
                              ),
                            ),
                            child: Text(
                              isExact ? 'Exact (${formatXaf(amount)})' : formatXaf(amount),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : (isExact
                                        ? AppColors.accentText
                                        : AppColors.textStrong),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Auto Calculation Result Box
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: _cashGiven == 0
                            ? AppColors.chipBackground
                            : (isSufficient
                                ? const Color(0xFFECFDF5)
                                : const Color(0xFFFEF2F2)),
                        borderRadius: AppRadius.controlBorder,
                        border: Border.all(
                          color: _cashGiven == 0
                              ? AppColors.border
                              : (isSufficient
                                  ? const Color(0xFF10B981)
                                  : AppColors.alert),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            _cashGiven == 0
                                ? 'EN ATTENTE DE SAISIE'
                                : (isSufficient
                                    ? 'MONNAIE À RENDRE'
                                    : 'MONTANT INSUFFISANT'),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: _cashGiven == 0
                                  ? AppColors.textMuted
                                  : (isSufficient
                                      ? const Color(0xFF047857)
                                      : AppColors.alert),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _cashGiven == 0
                                ? 'Saisir les espèces reçues'
                                : (isSufficient
                                    ? formatXaf(change)
                                    : 'Manque ${formatXaf(-change)}'),
                            style: AppText.total.copyWith(
                              fontSize: 22,
                              color: _cashGiven == 0
                                  ? AppColors.textMuted
                                  : (isSufficient
                                      ? const Color(0xFF047857)
                                      : AppColors.alert),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Buttons
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textMuted,
                              side: const BorderSide(color: AppColors.border),
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.xs,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadius.controlBorder,
                              ),
                            ),
                            child: const Text('Fermer'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.check, size: 16),
                            label: const Text('Appliquer'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.xs,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadius.controlBorder,
                              ),
                            ),
                            onPressed: isSufficient
                                ? () {
                                    HapticFeedback.lightImpact();
                                    widget.onApply(_cashGiven);
                                    Navigator.of(context).pop();
                                  }
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
