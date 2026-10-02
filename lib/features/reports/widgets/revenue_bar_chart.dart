import 'package:flutter/material.dart';

import '../../../models/revenue_point.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';

/// Revenue trend bar chart drawn with plain widgets (no third-party package).
class RevenueBarChart extends StatelessWidget {
  const RevenueBarChart({super.key, required this.points});

  final List<RevenuePoint> points;

  /// Tallest a bar may grow, in logical pixels.
  static const double _maxBarHeight = 112;

  /// Minimum visible bar height.
  static const double _minBarHeight = 6;

  /// Height reserved for the chart plot area.
  static const double _chartHeight = 170;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const SizedBox.shrink();
    }

    int peak = 0;
    int total = 0;
    for (final RevenuePoint point in points) {
      total += point.amountXaf;
      if (point.amountXaf > peak) peak = point.amountXaf;
    }
    final int safePeak = peak == 0 ? 1 : peak;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Revenue trend',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.sectionTitle,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                formatXaf(total),
                maxLines: 1,
                style: AppText.bodyStrong.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: _chartHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final RevenuePoint point in points)
                  Expanded(
                    child: _Bar(
                      point: point,
                      height: _barHeight(point.amountXaf, safePeak),
                      isPeak: point.amountXaf == peak,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double _barHeight(int amount, int peak) {
    final double ratio = amount / peak;
    return (_minBarHeight + ratio * (_maxBarHeight - _minBarHeight))
        .clamp(_minBarHeight, _maxBarHeight);
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.point,
    required this.height,
    required this.isPeak,
  });

  final RevenuePoint point;
  final double height;
  final bool isPeak;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Text(
            formatXafShort(point.amountXaf),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.label.copyWith(
              fontSize: 9.5,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: height,
            width: double.infinity,
            decoration: BoxDecoration(
              color: isPeak ? AppColors.accent : AppColors.primary,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            point.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.label.copyWith(
              fontSize: 10.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
