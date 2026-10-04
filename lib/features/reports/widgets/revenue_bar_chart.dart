import 'package:flutter/material.dart';

import '../../../models/report_metric.dart';
import '../../../models/revenue_point.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';

/// The revenue/volume bar chart card on the Reports screen.
///
/// The wireframe's chart is a plain series of bars with a value pill on the
/// tallest one; no charting package is used, so the whole thing is drawn with
/// Flutter layout primitives. The header carries the Sales / Quantity toggle so
/// both series stay reachable.
class RevenueBarChart extends StatelessWidget {
  const RevenueBarChart({
    super.key,
    required this.points,
    required this.metric,
    required this.onMetricChanged,
  });

  final List<RevenuePoint> points;

  /// Which series is currently plotted.
  final ReportMetric metric;

  final ValueChanged<ReportMetric> onMetricChanged;

  /// Fixed plot height; the tallest bar fills it and the rest scale against it.
  static const double plotHeight = 150;

  /// Value plotted for [point] under the current [metric].
  static double valueOf(RevenuePoint point, ReportMetric metric) {
    return metric == ReportMetric.revenue
        ? point.revenueXaf.toDouble()
        : point.quantityKg;
  }

  /// Compact label for a bar's value pill, e.g. "310k" or "840kg".
  static String labelFor(double value, ReportMetric metric) {
    if (metric == ReportMetric.volume) {
      return '${formatQuantityValue(value)}kg';
    }
    return formatAxisTick(value.toInt());
  }

  @override
  Widget build(BuildContext context) {
    final double peak = points.isEmpty
        ? 0
        : points
            .map((RevenuePoint p) => valueOf(p, metric))
            .reduce((double a, double b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  metric == ReportMetric.revenue
                      ? 'Revenue trend'
                      : 'Volume trend',
                  style: AppText.itemTitle,
                ),
              ),
              _MetricToggle(
                selected: metric,
                onSelected: onMetricChanged,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: plotHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: points.map((RevenuePoint point) {
                final double value = valueOf(point, metric);
                final double ratio = peak <= 0 ? 0 : value / peak;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxs,
                    ),
                    child: _Bar(
                      heightFraction: ratio,
                      label: labelFor(value, metric),
                      isPeak: value == peak && peak > 0,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.s6),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.s6),
          Row(
            children: points.map((RevenuePoint point) {
              return Expanded(
                child: Text(
                  point.label,
                  textAlign: TextAlign.center,
                  style: AppText.metaMono,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// One bar with its value pill above it.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.heightFraction,
    required this.label,
    required this.isPeak,
  });

  /// Share of the plot height this bar occupies, between 0 and 1.
  final double heightFraction;

  final String label;

  /// The tallest bar is emphasised and always labelled.
  final bool isPeak;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        Text(
          label,
          style: AppText.codeChip.copyWith(
            color: isPeak ? AppColors.primary : AppColors.textMuted,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 1),
        Flexible(
          child: FractionallySizedBox(
            heightFactor: heightFraction.clamp(0.04, 1),
            alignment: Alignment.bottomCenter,
            child: Container(
              decoration: BoxDecoration(
                color: isPeak ? AppColors.primary : AppColors.primaryTintStrong,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The two-button Sales / Quantity switch in the chart header.
class _MetricToggle extends StatelessWidget {
  const _MetricToggle({required this.selected, required this.onSelected});

  final ReportMetric selected;
  final ValueChanged<ReportMetric> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ReportMetric.values.map((ReportMetric metric) {
          final bool isSelected = metric == selected;
          return GestureDetector(
            onTap: () => onSelected(metric),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                metric.label,
                style: AppText.captionSmall.copyWith(
                  color: isSelected ? Colors.white : AppColors.textSubtle,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
