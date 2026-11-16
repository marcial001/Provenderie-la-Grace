import 'package:flutter/material.dart';

import '../../../state/app_state.dart';
import '../../../state/app_state_scope.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';

/// Cash shift closure dialog for reconciling physical cash at the end of a shift.
class CashShiftClosureDialog extends StatefulWidget {
  const CashShiftClosureDialog({
    super.key,
    required this.theoreticalSalesXaf,
  });

  final int theoreticalSalesXaf;

  static Future<void> show({
    required BuildContext context,
    required int theoreticalSalesXaf,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext ctx) => CashShiftClosureDialog(
        theoreticalSalesXaf: theoreticalSalesXaf,
      ),
    );
  }

  @override
  State<CashShiftClosureDialog> createState() => _CashShiftClosureDialogState();
}

class _CashShiftClosureDialogState extends State<CashShiftClosureDialog> {
  final TextEditingController _countedController = TextEditingController();
  int _countedAmount = 0;

  @override
  void dispose() {
    _countedController.dispose();
    super.dispose();
  }

  void _onCountedChanged(String val) {
    final String clean = val.replaceAll(RegExp(r'[^0-9]'), '');
    final int parsed = int.tryParse(clean) ?? 0;
    setState(() {
      _countedAmount = parsed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final int theoretical = widget.theoreticalSalesXaf;
    final int discrepancy = _countedAmount - theoretical;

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
                      Icons.point_of_sale,
                      color: AppColors.accentBright,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Clôture de Caisse',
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
                    // Theoretical Total Box
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.chipBackground,
                        borderRadius: AppRadius.controlBorder,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Ventes enregistrées :',
                              style: AppText.caption,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            formatXaf(theoretical),
                            style: AppText.figure.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Physical Cash Counted Input
                    Text(
                      'Espèces physiques comptées (FCFA)',
                      style: AppText.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textStrong,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    TextField(
                      controller: _countedController,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      onChanged: _onCountedChanged,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.payments_outlined,
                          size: 20,
                          color: AppColors.primary,
                        ),
                        suffixText: 'FCFA',
                        hintText: 'Ex: ${theoretical > 0 ? theoretical : 50000}',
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
                    const SizedBox(height: AppSpacing.md),

                    // Discrepancy indicator
                    if (_countedAmount > 0) ...<Widget>[
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: discrepancy == 0
                              ? const Color(0xFFECFDF5)
                              : (discrepancy > 0
                                  ? const Color(0xFFEFF6FF)
                                  : const Color(0xFFFEF2F2)),
                          borderRadius: AppRadius.controlBorder,
                          border: Border.all(
                            color: discrepancy == 0
                                ? const Color(0xFF10B981)
                                : (discrepancy > 0
                                    ? const Color(0xFF3B82F6)
                                    : AppColors.alert),
                          ),
                        ),
                        child: Column(
                          children: <Widget>[
                            Text(
                              discrepancy == 0
                                  ? 'CAISSE PARFAITEMENT ÉQUILIBRÉE'
                                  : (discrepancy > 0
                                      ? 'EXCÉDENT DE CAISSE'
                                      : 'DÉFICIT DE CAISSE'),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: discrepancy == 0
                                    ? const Color(0xFF047857)
                                    : (discrepancy > 0
                                        ? const Color(0xFF1D4ED8)
                                        : AppColors.alert),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              discrepancy == 0
                                  ? 'Écart : 0 FCFA'
                                  : (discrepancy > 0
                                      ? '+${formatXaf(discrepancy)}'
                                      : formatXaf(discrepancy)),
                              style: AppText.total.copyWith(
                                fontSize: 17,
                                color: discrepancy == 0
                                    ? const Color(0xFF047857)
                                    : (discrepancy > 0
                                        ? const Color(0xFF1D4ED8)
                                        : AppColors.alert),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textMuted,
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadius.controlBorder,
                              ),
                            ),
                            child: const Text('Annuler'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.check_circle_outline, size: 16),
                            label: const Text('Valider Clôture'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadius.controlBorder,
                              ),
                            ),
                            onPressed: _countedAmount > 0
                                ? () {
                                    state.recordShiftClosure(
                                      declaredCashXaf: _countedAmount,
                                      theoreticalSalesXaf: theoretical,
                                    );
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
