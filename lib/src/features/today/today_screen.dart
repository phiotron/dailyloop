import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../l10n/app_localizations.dart';
import '../../data/database.dart';
import '../../data/dates.dart';
import '../../data/day_repository.dart';
import '../../l10n_names.dart';
import '../../providers.dart';
import '../../ui/category_style.dart';
import '../../ui/empty_state.dart';
import '../../ui/orbiday_chip.dart';
import '../../ui/section_header.dart';
import '../../ui/theme/theme.dart';
import 'day_item_tile.dart';

/// Màn Hôm nay: dải ngày, bộ lọc danh mục, các mục đến hạn và ghi kết quả
/// (F-02, AC-07, AC-08).
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  int? _filter;

  Future<void> _pickDate(DateTime day) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(day.year, day.month, day.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      ref.read(selectedDayProvider.notifier).select(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final today = ref.watch(todayProvider);
    final day = ref.watch(selectedDayProvider);
    final isToday = day == today;
    final editable = !day.isAfter(today);
    final allItems = ref.watch(dayItemsProvider).value ?? const <DayItem>[];
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final byId = {for (final c in categories) c.id: c};
    final items = _filter == null
        ? allItems
        : allItems.where((i) => i.activity.categoryId == _filter).toList();
    final active = [for (final i in items) if (!i.settled) i];
    final done = [for (final i in items) if (i.settled) i];
    final weekStart = ref.watch(weekStartProvider).value ?? DateTime.monday;
    final start = day.subtract(
      Duration(days: (day.weekday - weekStart + 7) % 7),
    );
    final summaries =
        ref.watch(weekSummaryProvider(start)).value ?? const <DaySummary>[];
    final byDate = {for (final s in summaries) s.date: s};

    final title = isToday
        ? l.today
        : DateFormat.MMMMEEEEd(locale).format(DateTime(day.year, day.month, day.day));
    final subtitle = DateFormat.yMMMMEEEEd(locale).format(
      DateTime(day.year, day.month, day.day),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TodayHeader(
              title: title,
              subtitle: subtitle,
              onPickDate: () => _pickDate(day),
            ),
            if (!isToday)
              Padding(
                padding: const EdgeInsets.only(left: OrbidaySpace.x4),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () =>
                        ref.read(selectedDayProvider.notifier).select(today),
                    icon: const Icon(Symbols.today_rounded, size: 18),
                    label: Text(l.backToToday),
                  ),
                ),
              ),
            DayStrip(
              selected: day,
              today: today,
              start: start,
              summaries: byDate,
              onSelect: (d) => ref.read(selectedDayProvider.notifier).select(d),
            ),
            _CategoryFilter(
              categories: categories,
              selected: _filter,
              onSelect: (id) => setState(() => _filter = id),
            ),
            Expanded(
              child: items.isEmpty
                  ? EmptyState(
                      icon: Symbols.event_available_rounded,
                      title: l.emptyToday,
                      actions: [
                        FilledButton.tonalIcon(
                          onPressed: () => context.push('/habits/new'),
                          icon: const Icon(Symbols.cycle_rounded),
                          label: Text(l.addHabit),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () =>
                              context.push('/tasks/new?date=${dateKey(day)}'),
                          icon: const Icon(Symbols.checklist_rounded),
                          label: Text(l.addTask),
                        ),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 96),
                      children: [
                        if (active.isEmpty && done.isNotEmpty)
                          const _AllDoneBanner(),
                        for (final (i, item) in active.indexed) ...[
                          DayItemTile(
                            key: ValueKey(
                              '${item.activity.id}|${item.date}',
                            ),
                            item: item,
                            editable: editable,
                            category: byId[item.activity.categoryId],
                          ),
                          if (i != active.length - 1) const _RowDivider(),
                        ],
                        if (done.isNotEmpty) ...[
                          SectionHeader(l.doneSection(done.length)),
                          for (final (i, item) in done.indexed) ...[
                            DayItemTile(
                              key: ValueKey(
                                '${item.activity.id}|${item.date}',
                              ),
                              item: item,
                              editable: editable,
                              category: byId[item.activity.categoryId],
                            ),
                            if (i != done.length - 1) const _RowDivider(),
                          ],
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        // Mỗi tab có nút + riêng; tắt hero để không trùng khi mở màn mới.
        heroTag: null,
        tooltip: l.createNew,
        onPressed: () => showCreateSheet(context, date: dateKey(day)),
        child: const Icon(Symbols.add_rounded, size: 28),
      ),
    );
  }
}

class _TodayHeader extends StatelessWidget {
  const _TodayHeader({
    required this.title,
    required this.subtitle,
    required this.onPickDate,
  });

  final String title;
  final String subtitle;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OrbidaySpace.x5,
        OrbidaySpace.x3,
        OrbidaySpace.x1,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(OrbidayRadius.md),
              onTap: onPickDate,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Semantics(
                            header: true,
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.displaySmall
                                  ?.copyWith(color: scheme.onSurface),
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Symbols.expand_more_rounded,
                          size: 26,
                          color: scheme.onSurface,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Symbols.timer_rounded),
            tooltip: l.pomodoro,
            onPressed: () => context.push('/pomodoro'),
          ),
          IconButton(
            icon: const Icon(Symbols.settings_rounded),
            tooltip: l.settings,
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
    );
  }
}

/// Dải 7 ngày của tuần đang xem (AC-08).
class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.selected,
    required this.today,
    required this.start,
    required this.summaries,
    required this.onSelect,
  });

  final DateTime selected;
  final DateTime today;
  final DateTime start;
  final Map<String, DaySummary> summaries;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final scheme = Theme.of(context).colorScheme;
    final full = DateFormat.yMMMMEEEEd(locale);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OrbidaySpace.x3,
        vertical: OrbidaySpace.x2,
      ),
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Builder(
                builder: (context) {
                  final d = start.add(Duration(days: i));
                  final isSelected = dateKey(d) == dateKey(selected);
                  final isToday = dateKey(d) == dateKey(today);
                  final summary = summaries[dateKey(d)];
                  final color = isSelected
                      ? scheme.onPrimary
                      : scheme.onSurface;
                  return Semantics(
                    selected: isSelected,
                    button: true,
                    label: full.format(d),
                    excludeSemantics: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(OrbidayRadius.xl),
                      onTap: () => onSelect(d),
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: OrbidaySize.dayCellH,
                        ),
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? scheme.primary : null,
                          borderRadius: BorderRadius.circular(
                            OrbidayRadius.xl,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat.E(locale).format(d),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: isSelected
                                        ? scheme.onPrimary.withValues(
                                            alpha: 0.86,
                                          )
                                        : scheme.onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${d.day}',
                              style: OrbidayText.labelNum.copyWith(
                                color: color,
                                fontWeight: isToday || isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            _DayMark(
                              summary: summary,
                              color: isSelected
                                  ? scheme.onPrimary
                                  : scheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _DayMark extends StatelessWidget {
  const _DayMark({required this.summary, required this.color});

  final DaySummary? summary;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    if (s == null || !s.hasItems) return const SizedBox(height: 10);
    if (s.allDone) {
      return Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
    }
    if (s.someDone) {
      return Container(
        width: 11,
        height: 11,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2.5),
        ),
      );
    }
    return SizedBox(
      height: 10,
      child: Icon(Symbols.remove_rounded, size: 10, color: color),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  final List<Category> categories;
  final int? selected;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (categories.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: OrbidaySpace.x3),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: OrbidayChip(
              label: l.allCategories,
              selected: selected == null,
              onTap: () => onSelect(null),
            ),
          ),
          for (final c in categories)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: OrbidayChip(
                label: categoryLabel(l, c),
                selected: selected == c.id,
                avatar: CategoryAvatar(
                  category: c,
                  size: OrbidayAvatarSize.chip,
                ),
                onTap: () => onSelect(c.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final colors = context.orbiday;
    return Container(
      margin: const EdgeInsets.fromLTRB(
        OrbidaySpace.x5,
        OrbidaySpace.x2,
        OrbidaySpace.x5,
        OrbidaySpace.x1,
      ),
      padding: const EdgeInsets.fromLTRB(
        OrbidaySpace.x4,
        OrbidaySpace.x3,
        OrbidaySpace.x4,
        OrbidaySpace.x3,
      ),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(OrbidayRadius.lg),
      ),
      child: Row(
        children: [
          _DoneRing(color: scheme.primary, dot: colors.sunMark),
          const SizedBox(width: OrbidaySpace.x3),
          Expanded(
            child: Text(
              l.allDoneForToday,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: scheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(OrbidayRadius.xs),
            ),
            child: Text(
              l.newBadge,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DoneRing extends StatelessWidget {
  const _DoneRing({required this.color, required this.dot});

  final Color color;
  final Color dot;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: CustomPaint(
      painter: _DoneRingPainter(color: color, dot: dot),
    ),
  );
}

class _DoneRingPainter extends CustomPainter {
  const _DoneRingPainter({required this.color, required this.dot});

  final Color color;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect.deflate(5), -1.2, 4.9, false, ring);
    canvas.drawCircle(
      Offset(size.width * 0.84, size.height * 0.18),
      size.width * 0.15,
      Paint()..color = dot,
    );
  }

  @override
  bool shouldRepaint(_DoneRingPainter old) =>
      old.color != color || old.dot != dot;
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) => const Divider(
    height: 1,
    indent: 76,
    endIndent: OrbidaySpace.x5,
  );
}
