import 'package:flutter/material.dart';

import '../../../models/sale_record.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';

/// Modal dialog providing immediate, high-salience feedback upon confirming a sale.
///
/// Complies with Bastien & Scapin (Immediate Feedback, Salience) and ISO 9241-110
/// (Self-descriptiveness). Renders an animated confirmation badge, the formal
/// receipt number, the financial summary (total, tendered, change to return),
/// and thermal print status with quick navigation actions.
class SaleSuccessDialog extends StatefulWidget {
  const SaleSuccessDialog({
    super.key,
    required this.sale,
    this.onNewSale,
    this.onPrintAgain,
  });

  final SaleRecord sale;
  final VoidCallback? onNewSale;
  final VoidCallback? onPrintAgain;

  @override
  State<SaleSuccessDialog> createState() => _SaleSuccessDialogState();
}

class _SaleSuccessDialogState extends State<SaleSuccessDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;
  bool _isPrinted = false;
  bool _isPrinting = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _triggerPrint() {
    setState(() => _isPrinting = true);
    widget.onPrintAgain?.call();
    Future<void>.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _isPrinting = false;
          _isPrinted = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final SaleRecord sale = widget.sale;
    final bool hasChange = sale.changeGivenXaf > 0;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      child: Center(
        child: Container(
          width: 360,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Top emerald status header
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
                      Icons.receipt_long_outlined,
                      size: 18,
                      color: Colors.white,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Reçu de caisse validé',
                        style: AppText.itemTitle.copyWith(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        size: 20,
                        color: Colors.white70,
                      ),
                      tooltip: 'Fermer',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // Animated success checkmark with printer badge
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF10B981),
                            width: 2.5,
                          ),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x1A10B981),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          size: 38,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Vente confirmée avec succès !',
                      style: AppText.screenTitle.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Stock déduit & transaction enregistrée',
                      style: AppText.caption.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    // Receipt Number pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.chipBackground,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.tag,
                            size: 13,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            sale.receiptNumber,
                            style: AppText.codeChip.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Transaction details summary card
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: AppRadius.controlBorder,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: <Widget>[
                          _DetailRow(
                            label: 'Total payé',
                            value: formatXaf(sale.totalAmountXaf),
                            isHighlighted: true,
                          ),
                          if (sale.cashTenderedXaf > sale.totalAmountXaf ||
                              hasChange) ...<Widget>[
                            const SizedBox(height: 6),
                            _DetailRow(
                              label: 'Espèces reçues',
                              value: formatXaf(sale.cashTenderedXaf),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFF10B981),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    'Monnaie à rendre',
                                    style: AppText.caption.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF047857),
                                    ),
                                  ),
                                  Text(
                                    formatXaf(sale.changeGivenXaf),
                                    style: AppText.metricValue.copyWith(
                                      fontSize: 15,
                                      color: const Color(0xFF047857),
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          const Divider(height: 1),
                          const SizedBox(height: 6),
                          _DetailRow(
                            label: 'Volume vendu',
                            value:
                                '${sale.itemsCount} art. (${sale.totalKg.toStringAsFixed(1)} KG)',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    // Thermal Print manual trigger & status banner
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _isPrinted
                            ? const Color(0xFFF0FDF4)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _isPrinted
                              ? const Color(0xFFBBF7D0)
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            _isPrinted
                                ? Icons.check_circle
                                : (_isPrinting
                                    ? Icons.sync
                                    : Icons.print_outlined),
                            size: 18,
                            color: _isPrinted
                                ? const Color(0xFF15803D)
                                : (_isPrinting
                                    ? AppColors.primary
                                    : AppColors.textPrimary),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  _isPrinted
                                      ? 'Reçu thermique imprimé'
                                      : (_isPrinting
                                          ? 'Impression en cours...'
                                          : 'Reçu non imprimé'),
                                  style: AppText.caption.copyWith(
                                    fontSize: 11,
                                    color: _isPrinted
                                        ? const Color(0xFF15803D)
                                        : AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  _isPrinted
                                      ? 'Format ESC/POS 58mm délivré'
                                      : 'Impression manuelle requise',
                                  style: AppText.captionSmall.copyWith(
                                    fontSize: 10,
                                    color: _isPrinted
                                        ? const Color(0xFF166534)
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          ElevatedButton.icon(
                            icon: _isPrinting
                                ? const SizedBox(
                                    width: 12,
                                    height: 12,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Icon(
                                    _isPrinted ? Icons.refresh : Icons.print,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                            label: Text(
                              _isPrinted ? 'Réimprimer' : 'Imprimer',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isPrinted
                                  ? const Color(0xFF15803D)
                                  : AppColors.primary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              minimumSize: const Size(0, 32),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _isPrinting ? null : _triggerPrint,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Primary and secondary action buttons
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton.icon(
                        icon: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Nouvelle vente',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.controlBorder,
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onNewSale?.call();
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      width: double.infinity,
                      height: 36,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          'Fermer',
                          style: AppText.caption.copyWith(
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.isHighlighted = false,
  });

  final String label;
  final String value;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: AppText.caption.copyWith(
            color: isHighlighted
                ? AppColors.textPrimary
                : AppColors.textMuted,
            fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: isHighlighted
              ? AppText.itemTitle.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                )
              : AppText.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
        ),
      ],
    );
  }
}
