import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../l10n/app_localizations.dart';
import '../../data/dates.dart';
import '../../data/habit_stats.dart';
import '../../data/stats_repository.dart';
import '../../providers.dart';
import '../../ui/bar_chart.dart';
import '../../ui/chart_section.dart';
import '../../ui/empty_state.dart';
import '../../ui/theme/theme.dart';

/// Màn Thống kê chung: số mục xong trên tổng của 7 và 30 ngày gần nhất, và 3
/// thói quen có chuỗi dài nhất (AC-28, AC-29).
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ranking = ref.watch(rankingProvider).value ?? const <HabitRank>[];
    final c7 = ref.watch(dailyCountsProvider(7)).value;
    final c30 = ref.watch(dailyCountsProvider(30)).value;
    final empty =
        c30 != null && c30.values.every((c) => c.total == 0) && ranking.isEmpty;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrbidaySpace.x5,
                OrbidaySpace.x3,
                OrbidaySpace.x1,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l.stats,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.displaySmall,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Symbols.settings_rounded),
                    tooltip: l.settings,
                    onPressed: () => context.push('/settings'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: empty
                  ? EmptyState(
                      icon: Symbols.bar_chart_rounded,
                      title: l.statsEmpty,
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(
                        OrbidaySpace.x4,
                        OrbidaySpace.x2,
                        OrbidaySpace.x4,
                        OrbidaySpace.x8,
                      ),
                      children: [
                        if (c7 != null)
                          _CountsCard(title: l.statsLast7, counts: c7),
                        const SizedBox(height: OrbidaySpace.x3),
                        if (c30 != null)
                          _CountsCard(title: l.statsLast30, counts: c30),
                        const SizedBox(height: OrbidaySpace.x3),
                        _TopStreaks(ranking: ranking),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding ?? const EdgeInsets.all(OrbidaySpace.x4),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(OrbidayRadius.lg),
    ),
    child: child,
  );
}

class _CountsCard extends ConsumerWidget {
  const _CountsCard({required this.title, required this.counts});

  final String title;
  final Map<String, DayCount> counts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final keys = counts.keys.toList()..sort();
    final fmt = DateFormat.MMMd(locale);
    String label(String k) {
      final d = parseDateKey(k);
      return fmt.format(DateTime(d.year, d.month, d.day));
    }

    final bars = [
      for (final k in keys)
        BarData(
          value: counts[k]!.done.toDouble(),
          ghost: counts[k]!.total.toDouble(),
        ),
    ];
    final done = counts.values.fold<int>(0, (s, c) => s + c.done);
    final total = counts.values.fold<int>(0, (s, c) => s + c.total);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleLarge),
          ),
          const SizedBox(height: 4),
          Text(
            l.doneOfTotal(done, total),
            style: OrbidayText.titleNum.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: OrbidaySpace.x3),
          ChartSection(
            bars: bars,
            labels: [for (final k in keys) label(k)],
            rows: [
              for (final k in keys)
                l.doneOfTotal(counts[k]!.done, counts[k]!.total),
            ],
            valueHeader: '${l.tableDone} / ${l.tableTotal}',
            maxText: '${barChartMax(bars).round()}',
          ),
        ],
      ),
    );
  }
}

class _TopStreaks extends StatelessWidget {
  const _TopStreaks({required this.ranking});

  final List<HabitRank> ranking;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final top = ranking
        .where((r) => r.stats.longestStreak > 0)
        .take(3)
        .toList();
    String unit(HabitRank r) => switch (r.stats.streakUnit) {
      StreakUnit.days => l.streakDays(r.stats.longestStreak),
      StreakUnit.weeks => l.streakWeeks(r.stats.longestStreak),
      StreakUnit.months => l.streakMonths(r.stats.longestStreak),
    };
    return _Card(
      padding: const EdgeInsets.fromLTRB(
        OrbidaySpace.x4,
        OrbidaySpace.x4,
        OrbidaySpace.x2,
        OrbidaySpace.x2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Semantics(
              header: true,
              child: Text(
                l.statsTopStreaks,
                style: theme.textTheme.titleLarge,
              ),
            ),
          ),
          const SizedBox(height: OrbidaySpace.x2),
          if (top.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                l.statsNoStreak,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          for (final (i, r) in top.indexed)
            MergeSemantics(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 64,
                leading: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == 0
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: OrbidayText.titleNum.copyWith(
                      color: i == 0
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                title: Text(
                  r.habit.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                trailing: Text(
                  unit(r),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => context.push('/habits/${r.habit.id}'),
              ),
            ),
        ],
      ),
    );
  }
}
