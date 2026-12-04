import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../l10n/app_localizations.dart';
import '../../data/day_repository.dart';
import '../../providers.dart';
import '../../ui/empty_state.dart';
import '../../ui/orbiday_chip.dart';
import '../../ui/theme/theme.dart';
import '../today/day_item_tile.dart';

/// Màn Việc: mọi việc cần làm theo bộ lọc (AC-16).
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final filter = ref.watch(taskFilterProvider);
    final items = ref.watch(taskItemsProvider).value ?? const <DayItem>[];
    final labels = {
      TaskFilter.today: l.filterToday,
      TaskFilter.upcoming: l.filterUpcoming,
      TaskFilter.overdue: l.filterOverdue,
      TaskFilter.unscheduled: l.filterUnscheduled,
      TaskFilter.done: l.filterDone,
    };
    final done = items.where((i) => i.settled).length;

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
                OrbidaySpace.x5,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(l.tasks, style: theme.textTheme.displaySmall),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    items.isEmpty
                        ? l.tasksCount(0)
                        : '${l.tasksCount(items.length)} · ${l.doneOfTotal(done, items.length)}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(
                OrbidaySpace.x3,
                OrbidaySpace.x3,
                OrbidaySpace.x3,
                OrbidaySpace.x1,
              ),
              child: Row(
                children: [
                  for (final f in TaskFilter.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: OrbidayChip(
                        label: labels[f]!,
                        selected: f == filter,
                        onTap: () =>
                            ref.read(taskFilterProvider.notifier).select(f),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? EmptyState(
                      icon: Symbols.task_alt_rounded,
                      title: l.emptyTasks,
                      actions: [
                        FilledButton.tonalIcon(
                          onPressed: () => context.push('/tasks/new'),
                          icon: const Icon(Symbols.add_rounded),
                          label: Text(l.addTask),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(
                        bottom: 96,
                        top: OrbidaySpace.x1,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, i) => DayItemTile(
                        key: ValueKey(
                          '${items[i].activity.id}|${items[i].date}',
                        ),
                        item: items[i],
                        showDate: true,
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        // Mỗi tab có nút + riêng; tắt hero để không trùng khi mở màn mới.
        heroTag: null,
        tooltip: l.createNew,
        onPressed: () => showCreateSheet(context),
        child: const Icon(Symbols.add_rounded, size: 28),
      ),
    );
  }
}
