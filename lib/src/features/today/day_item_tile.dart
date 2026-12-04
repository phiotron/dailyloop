import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../ui/messenger.dart';
import '../../ui/sheet_header.dart';
import '../../ui/state_control.dart';
import '../../ui/theme/theme.dart';

String _number(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// Mô tả tiến độ, ví dụ "5 trên 8 ly", "2 trên 3 mục"; null với Có/Không.
String? progressText(AppLocalizations l, DayItem item) {
  final a = item.activity;
  if (a.isTaskOrYesNo) {
    // Việc có thể có việc con, chỉ để đánh dấu, không quyết định xong.
    return item.items.isEmpty
        ? null
        : l.itemsDone(item.marked.length, item.items.length);
  }
  switch (a.evaluation) {
    case Evaluation.quantity:
      final unit = a.unit == null || a.unit!.isEmpty ? '' : ' ${a.unit}';
      return '${l.progress(_number(item.value), _number(a.target ?? 0))}$unit';
    case Evaluation.duration:
      return '${l.progress(_number(item.value), _number(a.target ?? 0))} '
          '${l.minutes}';
    case Evaluation.checklist:
      return l.itemsDone(item.marked.length, item.items.length);
    case Evaluation.yesNo:
      return null;
  }
}

extension on Activity {
  bool get isTaskOrYesNo =>
      kind == ActivityKind.task || evaluation == Evaluation.yesNo;
}

/// Một mục ở màn Hôm nay hoặc màn Việc: chạm để ghi kết quả (AC-09).
/// [editable] false (ngày tương lai) thì không ghi được (AC-08).
class DayItemTile extends ConsumerWidget {
  const DayItemTile({
    super.key,
    required this.item,
    this.editable = true,
    this.showDate = false,
    this.category,
  });

  final DayItem item;
  final bool editable;

  /// Hiện ngày của việc (màn Việc).
  final bool showDate;
  final Category? category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final a = item.activity;
    final entries = ref.read(entryRepositoryProvider);
    final cats = ref.watch(categoriesProvider).value ?? const <Category>[];
    final cat =
        category ?? cats.where((c) => c.id == a.categoryId).firstOrNull;
    final yesNo = a.isTaskOrYesNo;

    void record() {
      if (!editable) {
        showMessage(l.futureDay);
        return;
      }
      if (yesNo) {
        entries.toggleDone(a.id, item.date);
      } else if (a.evaluation == Evaluation.checklist) {
        showChecklistSheet(context, item);
      } else {
        showValueSheet(context, item);
      }
    }

    final state = item.achieved
        ? StateKind.done
        : item.skipped
        ? StateKind.skipped
        : !editable
        ? StateKind.future
        : StateKind.open;
    final shape = item.isTask ? StateShape.square : StateShape.circle;
    final progress = _progress(item);
    final openIcon = switch (a.evaluation) {
      Evaluation.duration => Symbols.timer_rounded,
      Evaluation.checklist => Symbols.checklist_rounded,
      _ => null,
    };
    final status = item.achieved
        ? l.achieved
        : item.skipped
        ? l.skipped
        : yesNo
        ? l.notAchieved
        : null;
    final progressLabel = progressText(l, item);
    final time = a.timeOfDay == null
        ? null
        : MaterialLocalizations.of(context).formatTimeOfDay(
            TimeOfDay(hour: a.timeOfDay! ~/ 60, minute: a.timeOfDay! % 60),
          );
    final dateLabel =
        showDate && a.startDate != null && item.overdueDays == 0
        ? _dateLabel(context, a.startDate!)
        : null;
    final showPlus =
        editable &&
        !item.settled &&
        a.kind == ActivityKind.habit &&
        a.evaluation == Evaluation.quantity;

    final semanticStatus = status ?? progressLabel ?? '';
    final semantic = [
      a.name,
      ?dateLabel,
      ?time,
      ?progressLabel,
      semanticStatus,
    ].where((s) => s.isNotEmpty).join(', ');

    return Semantics(
      button: true,
      label: semantic,
      excludeSemantics: true,
      child: InkWell(
        onTap: record,
        child: Column(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: OrbidaySize.rowMin),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OrbidaySpace.x5,
                  OrbidaySpace.x3,
                  OrbidaySpace.x1,
                  OrbidaySpace.x3,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    StateControl(
                      state: state,
                      shape: shape,
                      progress: progress,
                      icon: openIcon,
                      semanticLabel: semantic,
                      onTap: record,
                    ),
                    const SizedBox(width: OrbidaySpace.x3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: item.settled
                                  ? scheme.onSurfaceVariant
                                  : scheme.onSurface,
                              decoration: item.achieved
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (item.overdueDays > 0)
                            _OverdueMeta(
                              days: item.overdueDays,
                              trailing: status,
                            )
                          else
                            _MetaLine(
                              category: cat,
                              date: dateLabel,
                              time: time,
                              progress: progressLabel,
                              status: status,
                              achieved: item.achieved,
                              highPriority:
                                  a.priority == Priority.high &&
                                  a.kind == ActivityKind.task,
                            ),
                        ],
                      ),
                    ),
                    if (showPlus)
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: _PlusOne(
                          tooltip: l.addOne,
                          onTap: () => entries.addValue(a.id, item.date, 1),
                        ),
                      ),
                    IconButton(
                      icon: const Icon(Symbols.more_vert_rounded),
                      tooltip: l.moreActions,
                      onPressed: () => _showRowMenu(
                        context,
                        ref,
                        item,
                        cat,
                        editable: editable,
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
      ),
    );
  }

  static double? _progress(DayItem item) {
    final a = item.activity;
    if (a.evaluation == Evaluation.quantity ||
        a.evaluation == Evaluation.duration) {
      final target = a.target ?? 0;
      if (target <= 0) return null;
      return (item.value / target).clamp(0.0, 1.0);
    }
    if (a.evaluation == Evaluation.checklist && item.items.isNotEmpty) {
      return item.marked.length / item.items.length;
    }
    return null;
  }

  static String _dateLabel(BuildContext context, String key) {
    final d = parseDateKey(key);
    return DateFormat.MMMd(Localizations.localeOf(context).toString())
        .format(DateTime(d.year, d.month, d.day));
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({
    this.category,
    this.date,
    this.time,
    this.progress,
    this.status,
    this.achieved = false,
    this.highPriority = false,
  });

  final Category? category;
  final String? date;
  final String? time;
  final String? progress;
  final String? status;
  final bool achieved;
  final bool highPriority;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.orbiday;
    final parts = <Widget>[];
    void sep() {
      if (parts.isNotEmpty) {
        parts.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '·',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        );
      }
    }

    if (category != null) {
      sep();
      parts.add(
        CategoryAvatar(
          category: category,
          size: 20,
          semanticLabel: categoryLabel(AppLocalizations.of(context), category!),
        ),
      );
    }
    if (date != null) {
      sep();
      parts.add(_text(context, date!));
    }
    if (time != null) {
      sep();
      parts.add(_text(context, time!));
    }
    if (highPriority) {
      sep();
      parts.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Symbols.flag_rounded,
              size: 15,
              color: scheme.onSurfaceVariant,
              fill: 1,
            ),
            const SizedBox(width: 3),
            _text(context, AppLocalizations.of(context).priorityHigh),
          ],
        ),
      );
    }
    if (progress != null) {
      sep();
      parts.add(_text(context, progress!));
    }
    if (status != null) {
      sep();
      parts.add(
        Text(
          status!,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: achieved ? colors.done : scheme.onSurfaceVariant,
            fontWeight: achieved ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      );
    }
    if (parts.isEmpty) return const SizedBox.shrink();
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: parts,
    );
  }

  Widget _text(BuildContext context, String text) => Text(
    text,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
  );
}

class _OverdueMeta extends StatelessWidget {
  const _OverdueMeta({required this.days, this.trailing});

  final int days;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.orbiday;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: colors.overdueContainer,
            borderRadius: BorderRadius.circular(OrbidayRadius.xs),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Symbols.history_rounded,
                size: 15,
                color: colors.overdue,
              ),
              const SizedBox(width: 4),
              Text(
                l.overdueDays(days),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.overdue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _PlusOne extends StatelessWidget {
  const _PlusOne({required this.tooltip, required this.onTap});

  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: scheme.surfaceContainerHigh,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 56,
            height: 44,
            child: Center(
              child: Text(
                '+1',
                style: OrbidayText.labelNum.copyWith(color: scheme.onSurface),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showRowMenu(
  BuildContext context,
  WidgetRef ref,
  DayItem item,
  Category? category, {
  required bool editable,
}) {
  final l = AppLocalizations.of(context);
  final a = item.activity;
  final entries = ref.read(entryRepositoryProvider);
  final locale = Localizations.localeOf(context).toString();
  final date = DateFormat.MMMMEEEEd(locale).format(parseDateKey(item.date));
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                CategoryAvatar(category: category, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.name,
                        style: Theme.of(sheet).textTheme.titleLarge,
                      ),
                      Text(
                        date,
                        style: Theme.of(sheet).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(sheet).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (editable && a.kind == ActivityKind.habit)
            ListTile(
              leading: const Icon(Symbols.skip_next_rounded),
              title: Text(item.skipped ? l.unskip : l.skipToday),
              onTap: () {
                Navigator.pop(sheet);
                entries.setSkipped(a.id, item.date, !item.skipped);
              },
            ),
          if (a.kind == ActivityKind.habit)
            ListTile(
              leading: const Icon(Symbols.bar_chart_rounded),
              title: Text(l.viewProgress),
              onTap: () {
                Navigator.pop(sheet);
                context.push('/habits/${a.id}');
              },
            ),
          ListTile(
            leading: const Icon(Symbols.edit_rounded),
            title: Text(l.edit),
            onTap: () {
              Navigator.pop(sheet);
              context.push(
                a.kind == ActivityKind.task
                    ? '/tasks/${a.id}'
                    : '/habits/${a.id}/edit',
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Nhập giá trị cho kiểu Số lượng hoặc Thời gian (phút) (AC-09).
Future<void> showValueSheet(BuildContext context, DayItem item) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _ValueSheet(item: item),
      ),
    );

class _ValueSheet extends ConsumerStatefulWidget {
  const _ValueSheet({required this.item});

  final DayItem item;

  @override
  ConsumerState<_ValueSheet> createState() => _ValueSheetState();
}

class _ValueSheetState extends ConsumerState<_ValueSheet> {
  late final _value = TextEditingController(
    text: widget.item.value == 0 ? '' : _number(widget.item.value),
  );

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final v = double.tryParse(_value.text.trim().replaceAll(',', '.')) ?? 0;
    await ref
        .read(entryRepositoryProvider)
        .setValue(widget.item.activity.id, widget.item.date, v);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final a = widget.item.activity;
    final cats = ref.watch(categoriesProvider).value ?? const <Category>[];
    final category = cats.where((c) => c.id == a.categoryId).firstOrNull;
    final suffix = a.evaluation == Evaluation.duration ? l.minutes : a.unit;
    final condition = switch (a.condition) {
      TargetCondition.exactly => l.condExactly,
      TargetCondition.atMost => l.condAtMost,
      TargetCondition.atLeast || null => l.condAtLeast,
    };
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(
              title: a.name,
              avatar: CategoryAvatar(category: category, size: 40),
              closeTooltip: l.cancel,
              onClose: () => Navigator.pop(context),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: OrbidaySpace.x5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.recordValue,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _value,
                    autofocus: true,
                    style: OrbidayText.headlineNum,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: InputDecoration(
                      suffixText: suffix,
                      suffixStyle: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    onSubmitted: (_) => _save(),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Symbols.flag_rounded,
                        size: 17,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$condition · ${l.target}: ${_number(a.target ?? 0)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: OrbidaySpace.x4),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(OrbidaySize.buttonH),
                    ),
                    onPressed: _save,
                    child: Text(l.save),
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

/// Đánh dấu từng mục con trong ngày (AC-09).
Future<void> showChecklistSheet(BuildContext context, DayItem item) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _ChecklistSheet(item: item),
    );

class _ChecklistSheet extends ConsumerStatefulWidget {
  const _ChecklistSheet({required this.item});

  final DayItem item;

  @override
  ConsumerState<_ChecklistSheet> createState() => _ChecklistSheetState();
}

class _ChecklistSheetState extends ConsumerState<_ChecklistSheet> {
  late final _marked = {...widget.item.marked};

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final item = widget.item;
    final a = item.activity;
    final cats = ref.watch(categoriesProvider).value ?? const <Category>[];
    final category = cats.where((c) => c.id == a.categoryId).firstOrNull;
    final min = a.checklistMinDone;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(
              title: a.name,
              avatar: CategoryAvatar(category: category, size: 40),
              closeTooltip: l.cancel,
              onClose: () => Navigator.pop(context),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Wrap(
                spacing: 10,
                runSpacing: 4,
                children: [
                  Text(
                    l.itemsDone(_marked.length, item.items.length),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (min != null)
                    Text(
                      l.checklistDoneWhen(min),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            for (final c in item.items)
              InkWell(
                onTap: () {
                  setState(
                    () => _marked.contains(c.id)
                        ? _marked.remove(c.id)
                        : _marked.add(c.id),
                  );
                  ref
                      .read(entryRepositoryProvider)
                      .toggleMark(item.activity.id, item.date, c.id);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrbidaySpace.x5,
                    vertical: 2,
                  ),
                  child: Row(
                    children: [
                      StateControl(
                        state: _marked.contains(c.id)
                            ? StateKind.done
                            : StateKind.open,
                        shape: StateShape.square,
                        visualSize: 32,
                        onTap: () {},
                      ),
                      const SizedBox(width: OrbidaySpace.x3),
                      Expanded(
                        child: Text(
                          c.title,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: _marked.contains(c.id)
                                    ? Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant
                                    : null,
                                decoration: _marked.contains(c.id)
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Nút "+" mở chọn tạo thói quen hay việc (AC-33).
Future<void> showCreateSheet(BuildContext context, {String? date}) {
  final l = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                l.createNew,
                style: Theme.of(sheet).textTheme.headlineSmall,
              ),
            ),
            _CreateTile(
              icon: Symbols.cycle_rounded,
              label: l.newHabit,
              onTap: () {
                Navigator.pop(sheet);
                context.push('/habits/new');
              },
            ),
            const SizedBox(height: 8),
            _CreateTile(
              icon: Symbols.task_alt_rounded,
              label: l.newTask,
              onTap: () {
                Navigator.pop(sheet);
                context.push(
                  date == null ? '/tasks/new' : '/tasks/new?date=$date',
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class _CreateTile extends StatelessWidget {
  const _CreateTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isHabit = icon == Symbols.cycle_rounded;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(OrbidayRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isHabit
                      ? scheme.primaryContainer
                      : scheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(OrbidayRadius.lg),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 28,
                  color: isHabit
                      ? scheme.onPrimaryContainer
                      : scheme.onTertiaryContainer,
                ),
              ),
              const SizedBox(width: OrbidaySpace.x4),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Icon(
                Symbols.chevron_right_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
