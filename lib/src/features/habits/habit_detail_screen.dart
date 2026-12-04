import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../l10n/app_localizations.dart';
import '../../data/database.dart';
import '../../data/dates.dart';
import '../../data/habit_stats.dart';
import '../../providers.dart';
import '../../ui/bar_chart.dart';
import '../../ui/chart_section.dart';
import '../../ui/month_calendar.dart';
import '../../ui/theme/theme.dart';
import '../today/day_item_tile.dart';

String _number(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

/// Tiến độ một thói quen: chuỗi, điểm, tỉ lệ, lịch tháng và biểu đồ
/// (F-05, F-06). Từ đây mở màn sửa.
class HabitDetailScreen extends ConsumerStatefulWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final int habitId;

  @override
  ConsumerState<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends ConsumerState<HabitDetailScreen> {
  DateTime? _month;
  bool _byWeek = false;
  bool _wasLoaded = false;

  /// Thói quen đã lưu trữ ngay lúc mở màn này chưa; null là chưa đọc xong.
  bool? _openedArchived;

  Future<void> _record(HabitHistory h, DateTime date) async {
    final a = h.habit;
    final key = dateKey(date);
    if (a.evaluation == Evaluation.yesNo) {
      await ref.read(entryRepositoryProvider).toggleDone(a.id, key);
      return;
    }
    final item = await ref.read(dayRepositoryProvider).itemFor(a, key);
    if (!mounted) return;
    if (a.evaluation == Evaluation.checklist) {
      await showChecklistSheet(context, item);
    } else {
      await showValueSheet(context, item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final history = ref.watch(habitHistoryProvider(widget.habitId));
    final weekStart = ref.watch(weekStartProvider).value ?? DateTime.monday;
    final today = ref.watch(todayProvider);

    final h = history.value;
    if (history.hasValue) {
      // Thói quen vừa bị xóa hoặc lưu trữ từ màn sửa: quay lại danh sách. Mở
      // màn này từ danh sách "Đã lưu trữ" (đã lưu trữ ngay từ đầu) thì ở lại.
      final nowArchived = h?.habit.archived ?? false;
      if (h != null) {
        _wasLoaded = true;
        _openedArchived ??= nowArchived;
      }
      final gone = h == null && _wasLoaded;
      final justArchived = h != null && nowArchived && _openedArchived == false;
      if (gone || justArchived) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && context.canPop()) context.pop();
        });
      }
    }
    if (h == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final a = h.habit;
    final stats = computeStats(h, today: today, weekStart: weekStart);
    final month = _month ?? DateTime.utc(today.year, today.month, 1);
    final startKey = a.startDate;
    final first = startKey == null
        ? null
        : DateTime.utc(
            parseDateKey(startKey).year,
            parseDateKey(startKey).month,
            1,
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(a.name),
        actions: [
          if (a.evaluation == Evaluation.duration)
            IconButton(
              icon: const Icon(Symbols.timer_rounded),
              tooltip: l.pomodoroStartTimer,
              onPressed: () => context.push('/pomodoro?habit=${a.id}'),
            ),
          IconButton(
            icon: const Icon(Symbols.edit_rounded),
            tooltip: l.edit,
            onPressed: () => context.push('/habits/${a.id}/edit'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _ScoreCard(stats: stats),
          const SizedBox(height: 12),
          _RatesCard(stats: stats),
          const SizedBox(height: 12),
          _Card(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: MonthCalendar(
              title: l.calendar,
              month: month,
              today: today,
              weekStart: weekStart,
              firstMonth: first,
              statusOf: (d) => dayStatus(h, d, today),
              onMonthChanged: (m) => setState(() => _month = m),
              onDayTap: (d) => _record(h, d),
            ),
          ),
          if (a.evaluation == Evaluation.quantity ||
              a.evaluation == Evaluation.duration) ...[
            const SizedBox(height: 12),
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(a.name, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    expandedInsets: EdgeInsets.zero,
                    segments: [
                      ButtonSegment(
                        value: false,
                        label: Text(l.chartByDay),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text(l.chartByWeek),
                      ),
                    ],
                    selected: {_byWeek},
                    onSelectionChanged: (s) =>
                        setState(() => _byWeek = s.single),
                  ),
                  const SizedBox(height: 16),
                  _ValueChart(
                    h: h,
                    today: today,
                    weekStart: weekStart,
                    byWeek: _byWeek,
                  ),
                ],
              ),
            ),
          ],
        ],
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

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.stats});

  final HabitStats stats;

  String _unit(AppLocalizations l, int n) => switch (stats.streakUnit) {
    StreakUnit.days => l.streakDays(n),
    StreakUnit.weeks => l.streakWeeks(n),
    StreakUnit.months => l.streakMonths(n),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final helper = stats.rateAll == null ? l.scoreNewHabit : l.scoreHelper;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ScoreRing(score: stats.score),
              const SizedBox(width: OrbidaySpace.x5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StreakLine(
                      icon: Symbols.local_fire_department_rounded,
                      label: l.streakCurrent,
                      value: _unit(l, stats.currentStreak),
                    ),
                    const SizedBox(height: 14),
                    _StreakLine(
                      icon: Symbols.emoji_events_rounded,
                      label: l.streakLongest,
                      value: _unit(l, stats.longestStreak),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: OrbidaySpace.x4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Symbols.info_rounded,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '$helper '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.tertiaryContainer,
                            borderRadius: BorderRadius.circular(OrbidayRadius.xs),
                          ),
                          child: Text(
                            l.newBadge,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onTertiaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = AppLocalizations.of(context);
    return Semantics(
      label: '${l.habitScore}: $score/100',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 116,
        child: CustomPaint(
          painter: _ScorePainter(
            progress: (score / 100).clamp(0.0, 1.0),
            track: scheme.tertiaryContainer,
            arc: scheme.tertiary,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$score',
                  style: OrbidayText.headlineNum.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                Text(
                  '${l.habitScore} · /100',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScorePainter extends CustomPainter {
  const _ScorePainter({
    required this.progress,
    required this.track,
    required this.arc,
  });

  final double progress;
  final Color track;
  final Color arc;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(7);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    if (progress > 0) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13
        ..strokeCap = StrokeCap.round
        ..color = arc;
      canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, paint);
    }
  }

  @override
  bool shouldRepaint(_ScorePainter old) =>
      old.progress != progress || old.track != track || old.arc != arc;
}

class _StreakLine extends StatelessWidget {
  const _StreakLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: OrbidayText.titleNum.copyWith(color: scheme.onSurface),
          ),
        ],
      ),
    );
  }
}

class _RatesCard extends StatelessWidget {
  const _RatesCard({required this.stats});

  final HabitStats stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    String pct(double? r) => r == null ? l.noRate : '${(r * 100).round()}%';
    Widget cell(String label, double? r) => Expanded(
      child: MergeSemantics(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: OrbidaySpace.x3,
          ),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(OrbidayRadius.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                pct(r),
                style: OrbidayText.headlineNum.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.successRate, style: theme.textTheme.titleLarge),
          const SizedBox(height: OrbidaySpace.x3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              cell(l.rate7, stats.rate7),
              cell(l.rate30, stats.rate30),
              cell(l.rateAll, stats.rateAll),
            ],
          ),
        ],
      ),
    );
  }
}

/// Biểu đồ cột giá trị theo ngày (30 ngày) hoặc theo tuần (8 tuần), có vạch
/// mục tiêu (AC-27).
class _ValueChart extends StatelessWidget {
  const _ValueChart({
    required this.h,
    required this.today,
    required this.weekStart,
    required this.byWeek,
  });

  final HabitHistory h;
  final DateTime today;
  final int weekStart;
  final bool byWeek;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final a = h.habit;
    final suffix = a.evaluation == Evaluation.duration
        ? ' ${l.minutes}'
        : (a.unit == null || a.unit!.isEmpty ? '' : ' ${a.unit}');
    final dayFmt = DateFormat.MMMd(locale);
    final condition = switch (a.condition) {
      TargetCondition.exactly => l.condExactly,
      TargetCondition.atMost => l.condAtMost,
      TargetCondition.atLeast || null => l.condAtLeast,
    };

    final List<BarData> bars;
    final List<String> labels;
    final List<String> rows;
    if (byWeek) {
      final w = valuesByWeek(h, today, weekStart: weekStart);
      bars = [for (final e in w) BarData(value: e.value, target: e.target)];
      labels = [
        for (final e in w)
          l.weekOf(
            dayFmt.format(DateTime(e.start.year, e.start.month, e.start.day)),
          ),
      ];
      rows = [
        for (final e in w)
          '${_number(e.value)}$suffix / ${_number(e.target)}$suffix',
      ];
    } else {
      final v = valuesByDay(h, today);
      final target = a.target ?? 0;
      bars = [for (final e in v) BarData(value: e.value, target: target)];
      labels = [
        for (final e in v)
          dayFmt.format(DateTime(e.date.year, e.date.month, e.date.day)),
      ];
      rows = [for (final e in v) '${_number(e.value)}$suffix'];
    }
    return ChartSection(
      bars: bars,
      labels: labels,
      rows: rows,
      valueHeader: byWeek ? '${l.tableValue} / ${l.target}' : l.tableValue,
      maxText: l.chartMax('${_number(barChartMax(bars))}$suffix'),
      conditionText: '$condition ${_number(a.target ?? 0)}$suffix',
    );
  }
}
