import 'package:flutter/material.dart';

import '../models/app_toast.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// The transient feedback banner shown under the header.
///
/// Green for confirmations, red for warnings, with a leading icon and a close
/// button — the same composition as the wireframe's toast overlay.
class ToastBanner extends StatelessWidget {
  const ToastBanner({super.key, required this.message, required this.onClose});

  final ToastMessage message;

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final bool isSuccess = message.kind == ToastKind.success;
    final Color background =
        isSuccess ? AppColors.primary : AppColors.alert;
    final Color border =
        isSuccess ? AppColors.primaryLight : AppColors.alertDeep;

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadius.cardBorder,
          border: Border.all(color: border),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            Icon(
              isSuccess ? Icons.check_circle : Icons.warning_amber_rounded,
              size: 16,
              color: isSuccess ? AppColors.accentBright : Colors.white,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message.text,
                style: AppText.bodyStrong.copyWith(color: Colors.white),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            InkWell(
              onTap: onClose,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: const Padding(
                padding: EdgeInsets.all(AppSpacing.xs),
                child: Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
