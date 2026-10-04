import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

/// The two export actions on the Reports screen.
///
/// "Export PDF" is the primary action, "Export Excel" the secondary one. The
/// app has no file-generation backend yet, so each button reports what it would
/// do through the toast channel rather than pretending to write a file.
class ExportButtons extends StatelessWidget {
  const ExportButtons({
    super.key,
    required this.onExportPdf,
    required this.onExportExcel,
  });

  final VoidCallback onExportPdf;

  final VoidCallback onExportExcel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _ExportButton(
            label: 'Export PDF report',
            icon: Icons.picture_as_pdf_outlined,
            background: AppColors.primary,
            foreground: Colors.white,
            iconColor: AppColors.accentBright,
            borderColor: AppColors.primaryDark,
            onTap: onExportPdf,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _ExportButton(
            label: 'Export Excel (.xlsx)',
            icon: Icons.table_chart_outlined,
            background: AppColors.surface,
            foreground: AppColors.textStrong,
            iconColor: AppColors.success,
            borderColor: AppColors.border,
            onTap: onExportExcel,
          ),
        ),
      ],
    );
  }
}

/// One export button.
class _ExportButton extends StatelessWidget {
  const _ExportButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.iconColor,
    required this.borderColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final Color iconColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.controlBorder,
        child: Ink(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.s10,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppRadius.controlBorder,
            border: Border.all(color: borderColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: AppText.button.copyWith(color: foreground),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
