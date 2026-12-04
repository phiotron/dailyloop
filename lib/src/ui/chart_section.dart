import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../l10n/app_localizations.dart';
import 'bar_chart.dart';

/// Biểu đồ cột kèm nhãn đầu, cuối và bảng thay thế đọc được bằng trình đọc
/// màn hình (AC-29). Nhãn và bảng là widget chữ thường nên co theo cỡ chữ
/// hệ thống (AC-50).
class ChartSection extends StatelessWidget {
  const ChartSection({
    super.key,
    required this.bars,
    required this.labels,
    required this.rows,
    required this.valueHeader,
    required this.maxText,
    this.conditionText,
    this.firstLabel,
    this.lastLabel,
  });

  final List<BarData> bars;

  /// Nhãn của từng cột, dùng ở bảng thay thế.
  final List<String> labels;

  /// Giá trị bằng chữ của từng cột, ví dụ "6 ly" hoặc "3 trên 5".
  final List<String> rows;
  final String valueHeader;

  /// Giá trị lớn nhất bằng chữ, hiện ở góc trên trái.
  final String maxText;

  /// Mục tiêu / điều kiện bằng chữ, hiện ở góc trên phải.
  final String? conditionText;
  final String? firstLabel;
  final String? lastLabel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final small = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(maxText, style: small)),
            if (conditionText != null) ...[
              Icon(
                Symbols.flag_rounded,
                size: 17,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  conditionText!,
                  style: small,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        BarChart(
          bars: bars,
          semanticsLabel: l.chartSummary(bars.length, maxText),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(firstLabel ?? labels.first, style: small)),
            Flexible(
              child: Text(
                lastLabel ?? labels.last,
                style: small,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          collapsedShape: const Border(),
          leading: Icon(Symbols.table_chart_rounded, color: scheme.primary),
          title: Text(
            l.chartTable,
            style: theme.textTheme.titleMedium?.copyWith(color: scheme.primary),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.tableDate,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    valueHeader,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            for (final (i, label) in labels.indexed)
              MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(label, style: theme.textTheme.bodyLarge),
                      ),
                      Text(rows[i], style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
