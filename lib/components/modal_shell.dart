import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// The frame shared by the app's three dialogs.
///
/// Mirrors the wireframe's modal markup: a dimmed backdrop, a centred white
/// `rounded-3xl` panel with a bordered title row and a close button.
class ModalShell extends StatelessWidget {
  const ModalShell({
    super.key,
    required this.title,
    required this.onClose,
    required this.child,
    this.icon,
    this.iconColor = AppColors.primary,
  });

  /// Dialog title, rendered uppercase.
  final String title;

  /// Called by the close button and by tapping the backdrop.
  final VoidCallback onClose;

  /// Dialog body.
  final Widget child;

  /// Optional leading icon in the title row.
  final IconData? icon;

  /// Colour of that icon.
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.scrim,
      child: GestureDetector(
        onTap: onClose,
        child: Center(
          child: GestureDetector(
            // Absorb taps inside the panel so they do not dismiss the dialog.
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.modalBorder,
                    border: Border.all(color: AppColors.border),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppColors.textPrimary.withValues(alpha: 0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            if (icon != null) ...<Widget>[
                              Icon(icon, size: 20, color: iconColor),
                              const SizedBox(width: AppSpacing.sm),
                            ],
                            Expanded(
                              child: Text(
                                title.toUpperCase(),
                                style: AppText.titleMedium,
                                maxLines: 2,
                              ),
                            ),
                            InkWell(
                              onTap: onClose,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              child: const Padding(
                                padding: EdgeInsets.all(AppSpacing.xs),
                                child: Icon(
                                  Icons.close,
                                  size: 18,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          child: Divider(height: 1),
                        ),
                        child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
