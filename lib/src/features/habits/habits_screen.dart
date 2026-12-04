import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../l10n/app_localizations.dart';
import '../../data/database.dart';
import '../../l10n_names.dart';
import '../../providers.dart';
import '../../ui/category_style.dart';
import '../../ui/empty_state.dart';
import '../../ui/orbiday_chip.dart';
import '../../ui/schedule_text.dart';
import '../../ui/theme/theme.dart';

/// Danh sách thói quen: lọc theo danh mục, kéo để sắp xếp (AC-06, AC-32).
class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final habits = ref.watch(habitsProvider).value ?? const <Activity>[];
    final filter = ref.watch(habitFilterProvider);
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final byId = {for (final c in categories) c.id: c};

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
                        l.habits,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.displaySmall,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Symbols.archive_rounded),
                    tooltip: l.archived,
                    onPressed: () => context.push('/habits/archived'),
                  ),
                  IconButton(
                    icon: const Icon(Symbols.category_rounded),
                    tooltip: l.categories,
                    onPressed: () => context.push('/categories'),
                  ),
                ],
              ),
            ),
            // Không cố định chiều cao để chữ cỡ 200% không bị cắt (AC-50).
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(
                OrbidaySpace.x3,
                OrbidaySpace.x3,
                OrbidaySpace.x3,
                OrbidaySpace.x2,
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: OrbidayChip(
                      label: l.allCategories,
                      selected: filter == null,
                      onTap: () =>
                          ref.read(habitFilterProvider.notifier).select(null),
                    ),
                  ),
                  for (final c in categories)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: OrbidayChip(
                        label: categoryLabel(l, c),
                        selected: filter == c.id,
                        avatar: CategoryAvatar(
                          category: c,
                          size: OrbidayAvatarSize.chip,
                        ),
                        onTap: () =>
                            ref.read(habitFilterProvider.notifier).select(c.id),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: habits.isEmpty
                  ? EmptyState(
                      icon: Symbols.cycle_rounded,
                      title: filter == null
                          ? l.emptyHabits
                          : l.emptyHabitsFiltered,
                      actions: [
                        FilledButton.tonalIcon(
                          onPressed: () => context.push('/habits/new'),
                          icon: const Icon(Symbols.add_rounded),
                          label: Text(l.addHabit),
                        ),
                      ],
                    )
                  : ReorderableListView.builder(
                      buildDefaultDragHandles: false,
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: habits.length,
                      onReorderItem: (oldIndex, newIndex) {
                        final ids = habits.map((h) => h.id).toList();
                        ids.insert(newIndex, ids.removeAt(oldIndex));
                        ref.read(activityRepositoryProvider).reorder(ids);
                      },
                      itemBuilder: (context, i) => HabitTile(
                        key: ValueKey(habits[i].id),
                        habit: habits[i],
                        category: byId[habits[i].categoryId],
                        dragIndex: i,
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        // Mỗi tab có nút + riêng; tắt hero để không trùng khi mở màn mới.
        heroTag: null,
        tooltip: l.newHabit,
        onPressed: () => context.push('/habits/new'),
        child: const Icon(Symbols.add_rounded, size: 28),
      ),
    );
  }
}

/// Một dòng thói quen: icon danh mục, tên, mô tả lịch; chạm để mở chi tiết.
class HabitTile extends ConsumerWidget {
  const HabitTile({
    super.key,
    required this.habit,
    this.category,
    this.dragIndex,
    this.trailing,
  });

  final Activity habit;
  final Category? category;

  /// Có thì hiện tay kéo để sắp xếp.
  final int? dragIndex;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final rule = ref.watch(currentRuleProvider(habit.id)).value;
    final weekStart = ref.watch(weekStartProvider).value ?? DateTime.monday;
    final schedule = rule == null
        ? null
        : scheduleSummary(l, locale, rule, weekStart: weekStart);
    return InkWell(
      onTap: () => context.push('/habits/${habit.id}'),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: OrbidaySize.rowMin),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                OrbidaySpace.x5,
                OrbidaySpace.x2,
                OrbidaySpace.x1,
                OrbidaySpace.x2,
              ),
              child: Row(
                children: [
                  CategoryAvatar(category: category),
                  const SizedBox(width: OrbidaySpace.x4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          habit.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge,
                        ),
                        if (schedule != null) ...[
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                Symbols.calendar_month_rounded,
                                size: 17,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  schedule,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null)
                    trailing!
                  else if (dragIndex != null)
                    ReorderableDragStartListener(
                      index: dragIndex!,
                      child: Tooltip(
                        message: l.reorderHint,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Icon(
                            Symbols.drag_indicator_rounded,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const Divider(
            height: 1,
            indent: 76,
            endIndent: OrbidaySpace.x5,
          ),
        ],
      ),
    );
  }
}

/// Thói quen đã lưu trữ, khôi phục được (AC-05).
class ArchivedHabitsScreen extends ConsumerWidget {
  const ArchivedHabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final habits =
        ref.watch(archivedHabitsProvider).value ?? const <Activity>[];
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final byId = {for (final c in categories) c.id: c};
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, OrbidaySpace.x5, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Symbols.arrow_back_rounded),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l.archived,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: habits.isEmpty
                  ? EmptyState(
                      icon: Symbols.archive_rounded,
                      title: l.emptyArchived,
                    )
                  : ListView(
                      padding: const EdgeInsets.only(
                        top: OrbidaySpace.x2,
                        bottom: OrbidaySpace.x5,
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            OrbidaySpace.x5,
                            0,
                            OrbidaySpace.x5,
                            OrbidaySpace.x2,
                          ),
                          child: Text(
                            l.archivedHint,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        for (final h in habits)
                          HabitTile(
                            key: ValueKey(h.id),
                            habit: h,
                            category: byId[h.categoryId],
                            trailing: IconButton(
                              icon: const Icon(Symbols.unarchive_rounded),
                              tooltip: l.unarchive,
                              onPressed: () => ref
                                  .read(activityRepositoryProvider)
                                  .setArchived(h.id, false),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
