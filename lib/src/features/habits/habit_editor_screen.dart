import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../l10n/app_localizations.dart';
import '../../data/activity_repository.dart';
import '../../data/database.dart';
import '../../data/dates.dart';
import '../../data/schedule.dart';
import '../../l10n_names.dart';
import '../../providers.dart';
import '../../ui/category_style.dart';
import '../../ui/messenger.dart';
import '../../ui/orbiday_chip.dart';
import '../../ui/schedule_text.dart';
import '../../ui/theme/theme.dart';
import 'reminder_fields.dart';

/// Tạo hoặc sửa thói quen (AC-01 tới AC-05) hoặc việc cần làm (AC-13,
/// AC-14). [habitId] null là tạo mới loại [kind]; sửa thì lấy loại của mục.
class HabitEditorScreen extends ConsumerStatefulWidget {
  const HabitEditorScreen({
    super.key,
    this.habitId,
    this.kind = ActivityKind.habit,
    this.initialDate,
  });

  final int? habitId;
  final ActivityKind kind;

  /// Ngày `YYYY-MM-DD` điền sẵn khi tạo mới (tạo việc từ một ngày ở màn
  /// Hôm nay); null là hôm nay.
  final String? initialDate;

  @override
  ConsumerState<HabitEditorScreen> createState() => _HabitEditorScreenState();
}

/// Một ô nhập mục con; giữ id mục cũ để không mất dấu đã xong.
class _Item {
  _Item({this.id, String text = ''})
    : controller = TextEditingController(text: text);

  final int? id;
  final TextEditingController controller;
}

class _HabitEditorScreenState extends ConsumerState<HabitEditorScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _target = TextEditingController();
  final _unit = TextEditingController();
  final _interval = TextEditingController(text: '2');
  final _times = TextEditingController(text: '3');
  final _items = <_Item>[];

  bool _loading = true;
  int? _categoryId;
  Priority _priority = Priority.normal;
  Evaluation _evaluation = Evaluation.yesNo;
  TargetCondition _condition = TargetCondition.atLeast;
  int? _checklistMinDone;
  late ActivityKind _kind = widget.kind;
  late ScheduleType _scheduleType = widget.kind == ActivityKind.task
      ? ScheduleType.once
      : ScheduleType.daily;
  int _weekdays = 0;
  Set<int> _monthDays = {};
  SchedulePeriod _period = SchedulePeriod.week;

  /// Thói quen luôn có ngày bắt đầu; việc null là "Chưa xếp lịch".
  String? _startDate;
  String? _endDate;

  /// Giờ của việc, số phút từ 00:00.
  int? _timeOfDay;

  /// Giờ nhắc đang soạn, tối đa 5 (AC-17).
  final _reminders = <({int minute, ReminderKind kind})>[];

  bool get _isTask => _kind == ActivityKind.task;

  /// Ô mô tả mở hay đóng; mở sẵn khi sửa mục đã có mô tả.
  bool _showDescription = false;

  /// Lỗi đang hiện, theo tên trường của [ActivityDraft.validate].
  String? _error;

  /// Gắn vào dòng báo lỗi đang hiện để cuộn tới.
  final _errorKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialDate ?? dateKey(ref.read(clockProvider)());
    _load();
  }

  Future<void> _load() async {
    final id = widget.habitId;
    if (id != null) {
      final repo = ref.read(activityRepositoryProvider);
      final a = await repo.find(id);
      final items = await repo.checklistOf(id);
      final rule = await repo.currentRule(id);
      _reminders.addAll([
        for (final r in await repo.remindersOf(id))
          (minute: r.minuteOfDay, kind: r.kind),
      ]);
      if (a != null) {
        _kind = a.kind;
        _timeOfDay = a.timeOfDay;
        _name.text = a.name;
        _description.text = a.description ?? '';
        _categoryId = a.categoryId;
        _priority = a.priority;
        _evaluation = a.evaluation;
        _condition = a.condition ?? TargetCondition.atLeast;
        _target.text = a.target == null ? '' : _formatNumber(a.target!);
        _unit.text = a.unit ?? '';
        _checklistMinDone = a.checklistMinDone;
        _items.addAll([for (final c in items) _Item(id: c.id, text: c.title)]);
        _startDate = a.kind == ActivityKind.task
            ? a.startDate
            : (a.startDate ?? _startDate);
        _endDate = a.endDate;
      }
      if (rule != null) {
        _scheduleType = rule.type;
        _weekdays = rule.weekdays;
        _monthDays = {...rule.monthDays};
        if (rule.interval != null) _interval.text = '${rule.interval}';
        if (rule.timesPerPeriod != null) _times.text = '${rule.timesPerPeriod}';
        _period = rule.period ?? SchedulePeriod.week;
      }
    }
    // Thói quen kiểu Danh sách con cần ít nhất một ô; việc thì không bắt buộc.
    if (_items.isEmpty && !_isTask) _items.add(_Item());
    if (mounted) setState(() => _loading = false);
  }

  static String _formatNumber(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    for (final c in [_name, _description, _target, _unit, _interval, _times]) {
      c.dispose();
    }
    for (final i in _items) {
      i.controller.dispose();
    }
    super.dispose();
  }

  ScheduleRule get _rule => ScheduleRule(
    type: _scheduleType,
    weekdays: _weekdays,
    monthDays: _monthDays,
    interval: int.tryParse(_interval.text.trim()),
    timesPerPeriod: int.tryParse(_times.text.trim()),
    period: _period,
  );

  ActivityDraft get _draft => ActivityDraft(
    kind: _kind,
    name: _name.text,
    description: _description.text,
    categoryId: _categoryId,
    priority: _priority,
    evaluation: _isTask ? Evaluation.yesNo : _evaluation,
    timeOfDay: _isTask && _startDate != null ? _timeOfDay : null,
    target: double.tryParse(_target.text.trim().replaceAll(',', '.')),
    condition: _condition,
    unit: _unit.text,
    checklistMinDone: _checklistMinDone,
    checklist: [for (final i in _items) (id: i.id, title: i.controller.text)],
    startDate: _startDate,
    endDate: _endDate,
    rule: _rule,
    reminders: [..._reminders],
  );

  Future<void> _save() async {
    final draft = _draft;
    final error = draft.validate();
    if (error != null) {
      setState(() => _error = error);
      // Lỗi có thể nằm khuất dưới màn hình: cuộn tới để người dùng thấy.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _errorKey.currentContext;
        if (target != null && target.mounted) {
          Scrollable.ensureVisible(
            target,
            alignment: 0.3,
            duration: const Duration(milliseconds: 200),
          );
        }
      });
      return;
    }
    final repo = ref.read(activityRepositoryProvider);
    final id = widget.habitId;
    if (id == null) {
      await repo.create(draft);
    } else {
      await repo.update(id, draft, today: ref.read(clockProvider)());
    }
    if (mounted) context.pop();
  }

  Future<void> _archive() async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(activityRepositoryProvider);
    final id = widget.habitId!;
    await repo.setArchived(id, true);
    if (!mounted) return;
    context.pop();
    showUndoSnackBar(
      message: l.archivedMessage,
      undoLabel: l.undo,
      onUndo: () => repo.setArchived(id, false),
    );
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(_isTask ? l.deleteTaskConfirm : l.deleteHabitConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final repo = ref.read(activityRepositoryProvider);
    final snapshot = await repo.delete(widget.habitId!);
    if (!mounted) return;
    context.pop();
    showUndoSnackBar(
      message: l.deleted,
      undoLabel: l.undo,
      onUndo: () => repo.restore(snapshot),
    );
  }

  /// Bỏ con trỏ khỏi ô nhập trước khi mở hộp chọn; không thì đóng hộp xong
  /// con trỏ quay lại ô Tên và bàn phím bật lên (thấy trên máy thật).
  void _unfocus() => FocusManager.instance.primaryFocus?.unfocus();

  Future<void> _pickTime() async {
    _unfocus();
    final t = _timeOfDay ?? 9 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: t ~/ 60, minute: t % 60),
    );
    if (picked != null) {
      setState(() => _timeOfDay = picked.hour * 60 + picked.minute);
    }
  }

  Future<void> _pickDate({required bool end}) async {
    _unfocus();
    final fallback = dateKey(ref.read(clockProvider)());
    final initial = parseDateKey(
      end ? (_endDate ?? _startDate ?? fallback) : (_startDate ?? fallback),
    );
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (end) {
        _endDate = dateKey(picked);
      } else {
        _startDate = dateKey(picked);
      }
    });
  }

  String? _errorText(AppLocalizations l, String field) {
    if (_error != field) return null;
    return switch (field) {
      'name' => _name.text.trim().isEmpty ? l.nameRequired : l.nameTooLong,
      'target' => l.targetRequired,
      'checklist' || 'checklistMin' => l.checklistRequired,
      'weekdays' => l.weekdaysRequired,
      'monthDays' => l.monthDaysRequired,
      'interval' => l.intervalInvalid,
      'timesPerPeriod' => l.timesInvalid,
      'endDate' => l.endDateInvalid,
      'startDate' => l.startDateRequired,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final editing = widget.habitId != null;
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final weekStart = ref.watch(weekStartProvider).value ?? DateTime.monday;
    final dateFormat = DateFormat.yMMMd(locale);
    String showDate(String key) {
      final d = parseDateKey(key);
      return dateFormat.format(DateTime(d.year, d.month, d.day));
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget header(String text, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(
        OrbidaySpace.x5,
        OrbidaySpace.x6,
        OrbidaySpace.x5,
        OrbidaySpace.x2,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text, style: theme.textTheme.titleMedium),
            ),
          ),
          ?trailing,
        ],
      ),
    );

    Widget errorLine(String field) {
      final e = _errorText(l, field);
      if (e == null) return const SizedBox.shrink();
      return Padding(
        key: _errorKey,
        padding: const EdgeInsets.fromLTRB(
          OrbidaySpace.x5,
          OrbidaySpace.x1,
          OrbidaySpace.x5,
          0,
        ),
        child: Text(e, style: TextStyle(color: scheme.error)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: editing
            ? null
            : IconButton(
                icon: const Icon(Symbols.close_rounded),
                tooltip: l.cancel,
                onPressed: () => context.pop(),
              ),
        title: Text(
          _isTask
              ? (editing ? l.editTask : l.newTask)
              : (editing ? l.editHabit : l.newHabit),
        ),
        actions: [
          if (editing)
            PopupMenuButton<String>(
              icon: const Icon(Symbols.more_vert_rounded),
              onSelected: (v) => v == 'archive' ? _archive() : _delete(),
              itemBuilder: (context) => [
                if (!_isTask)
                  PopupMenuItem(
                    value: 'archive',
                    child: Row(
                      children: [
                        const Icon(Symbols.archive_rounded),
                        const SizedBox(width: 12),
                        Text(l.archive),
                      ],
                    ),
                  ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Symbols.delete_rounded, color: scheme.error),
                      const SizedBox(width: 12),
                      Text(l.delete, style: TextStyle(color: scheme.error)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          // Dựng hết một lần (không lười) để cuộn được tới dòng báo lỗi.
          : SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      OrbidaySpace.x5,
                      OrbidaySpace.x4,
                      OrbidaySpace.x5,
                      0,
                    ),
                    child: TextField(
                      controller: _name,
                      maxLength: 60,
                      textCapitalization: TextCapitalization.sentences,
                      style: theme.textTheme.titleLarge,
                      decoration: InputDecoration(
                        labelText: l.name,
                        errorText: _errorText(l, 'name'),
                      ),
                    ),
                  ),
                  if (_showDescription || _description.text.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        OrbidaySpace.x5,
                        OrbidaySpace.x1,
                        OrbidaySpace.x5,
                        0,
                      ),
                      child: TextField(
                        controller: _description,
                        maxLength: 300,
                        maxLines: null,
                        decoration: InputDecoration(labelText: l.description),
                      ),
                    )
                  else
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: OrbidaySpace.x2,
                          top: OrbidaySpace.x2,
                        ),
                        child: TextButton.icon(
                          onPressed: () =>
                              setState(() => _showDescription = true),
                          icon: const Icon(Symbols.add_rounded),
                          label: Text(l.description),
                        ),
                      ),
                    ),
                  header(l.category),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: OrbidaySpace.x5,
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OrbidayChip(
                          label: l.noCategory,
                          selected: _categoryId == null,
                          avatar: const CategoryAvatar(
                            size: OrbidayAvatarSize.chip,
                          ),
                          onTap: () => setState(() => _categoryId = null),
                        ),
                        for (final c in categories)
                          OrbidayChip(
                            label: categoryLabel(l, c),
                            selected: _categoryId == c.id,
                            avatar: CategoryAvatar(
                              category: c,
                              size: OrbidayAvatarSize.chip,
                            ),
                            onTap: () => setState(() => _categoryId = c.id),
                          ),
                      ],
                    ),
                  ),
                  header(l.priority),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: OrbidaySpace.x5,
                    ),
                    child: SegmentedButton<Priority>(
                      showSelectedIcon: false,
                      expandedInsets: EdgeInsets.zero,
                      style: SegmentedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      segments: [
                        ButtonSegment(
                          value: Priority.low,
                          label: Text(l.priorityLow),
                        ),
                        ButtonSegment(
                          value: Priority.normal,
                          label: Text(l.priorityNormal),
                        ),
                        ButtonSegment(
                          value: Priority.high,
                          label: Text(l.priorityHigh),
                        ),
                      ],
                      selected: {_priority},
                      onSelectionChanged: (s) =>
                          setState(() => _priority = s.single),
                    ),
                  ),
                  if (_isTask) ...[
                    header(l.subtasks),
                    _checklistFields(l),
                  ] else ...[
                    header(l.evaluation),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: OrbidaySpace.x5,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // Ở màn hẹp (dưới 300 dp) xếp một cột để nhãn không
                          // bị gãy giữa chữ như "Checklist".
                          final twoCols = constraints.maxWidth >= 300;
                          final width = twoCols
                              ? (constraints.maxWidth - 12) / 2
                              : constraints.maxWidth;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              SizedBox(
                                width: width,
                                child: _TrackOption(
                                  icon: Symbols.check_box_rounded,
                                  label: l.evalYesNo,
                                  selected: _evaluation == Evaluation.yesNo,
                                  onTap: () => setState(() {
                                    _evaluation = Evaluation.yesNo;
                                    _error = null;
                                  }),
                                ),
                              ),
                              SizedBox(
                                width: width,
                                child: _TrackOption(
                                  icon: Symbols.add_rounded,
                                  label: l.evalQuantity,
                                  selected:
                                      _evaluation == Evaluation.quantity,
                                  onTap: () => setState(() {
                                    _evaluation = Evaluation.quantity;
                                    _error = null;
                                  }),
                                ),
                              ),
                              SizedBox(
                                width: width,
                                child: _TrackOption(
                                  icon: Symbols.timer_rounded,
                                  label: l.evalDuration,
                                  selected:
                                      _evaluation == Evaluation.duration,
                                  onTap: () => setState(() {
                                    _evaluation = Evaluation.duration;
                                    _error = null;
                                  }),
                                ),
                              ),
                              SizedBox(
                                width: width,
                                child: _TrackOption(
                                  icon: Symbols.checklist_rounded,
                                  label: l.evalChecklist,
                                  selected:
                                      _evaluation == Evaluation.checklist,
                                  onTap: () => setState(() {
                                    _evaluation = Evaluation.checklist;
                                    _error = null;
                                  }),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    if (_evaluation == Evaluation.quantity ||
                        _evaluation == Evaluation.duration)
                      _targetFields(l),
                    if (_evaluation == Evaluation.checklist)
                      _checklistFields(l),
                  ],
                  header(l.repeat),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: OrbidaySpace.x5,
                    ),
                    child: DropdownButtonFormField<ScheduleType>(
                      initialValue: _scheduleType,
                      isExpanded: true,
                      items: [
                        if (_isTask)
                          DropdownMenuItem(
                            value: ScheduleType.once,
                            child: Text(l.repeatNone),
                          ),
                        DropdownMenuItem(
                          value: ScheduleType.daily,
                          child: Text(l.repeatDaily),
                        ),
                        DropdownMenuItem(
                          value: ScheduleType.weekdays,
                          child: Text(l.repeatWeekdays),
                        ),
                        DropdownMenuItem(
                          value: ScheduleType.monthDays,
                          child: Text(l.repeatMonthDays),
                        ),
                        DropdownMenuItem(
                          value: ScheduleType.everyNDays,
                          child: Text(l.repeatEveryN),
                        ),
                        DropdownMenuItem(
                          value: ScheduleType.timesPerPeriod,
                          child: Text(l.repeatTimesPerPeriod),
                        ),
                      ],
                      onChanged: (v) => setState(() {
                        _scheduleType = v!;
                        _error = null;
                      }),
                    ),
                  ),
                  _scheduleFields(l, locale, weekStart),
                  errorLine('weekdays'),
                  errorLine('monthDays'),
                  errorLine('interval'),
                  errorLine('timesPerPeriod'),
                  const SizedBox(height: 8),
                  ListTile(
                    leading: const Icon(Symbols.event_rounded),
                    title: Text(
                      _isTask && _scheduleType == ScheduleType.once
                          ? l.taskDate
                          : l.startDate,
                    ),
                    subtitle: Text(
                      _startDate == null
                          ? l.unscheduled
                          : showDate(_startDate!),
                    ),
                    // Việc một lần được bỏ ngày để vào "Chưa xếp lịch" (AC-13).
                    trailing:
                        _isTask &&
                            _scheduleType == ScheduleType.once &&
                            _startDate != null
                        ? IconButton(
                            icon: const Icon(Symbols.close_rounded),
                            tooltip: l.clear,
                            onPressed: () => setState(() {
                              _startDate = null;
                              _timeOfDay = null;
                            }),
                          )
                        : null,
                    onTap: () => _pickDate(end: false),
                  ),
                  errorLine('startDate'),
                  if (_isTask && _startDate != null)
                    ListTile(
                      leading: const Icon(Symbols.schedule_rounded),
                      title: Text(l.taskTime),
                      subtitle: Text(
                        _timeOfDay == null
                            ? l.noTime
                            : MaterialLocalizations.of(context).formatTimeOfDay(
                                TimeOfDay(
                                  hour: _timeOfDay! ~/ 60,
                                  minute: _timeOfDay! % 60,
                                ),
                              ),
                      ),
                      trailing: _timeOfDay == null
                          ? null
                          : IconButton(
                              icon: const Icon(Symbols.close_rounded),
                              tooltip: l.clear,
                              onPressed: () =>
                                  setState(() => _timeOfDay = null),
                            ),
                      onTap: _pickTime,
                    ),
                  if (!_isTask || _scheduleType != ScheduleType.once)
                    ListTile(
                      leading: const Icon(Symbols.event_busy_rounded),
                      title: Text(l.endDate),
                      subtitle: Text(
                        _endDate == null ? l.noEndDate : showDate(_endDate!),
                      ),
                      trailing: _endDate == null
                          ? null
                          : IconButton(
                              icon: const Icon(Symbols.close_rounded),
                              tooltip: l.clear,
                              onPressed: () => setState(() => _endDate = null),
                            ),
                      onTap: () => _pickDate(end: true),
                    ),
                  errorLine('endDate'),
                  header(l.reminders),
                  ReminderFields(
                    reminders: _reminders,
                    onChanged: () => setState(() {}),
                    beforePick: _unfocus,
                  ),
                ],
              ),
            ),
      bottomNavigationBar: _loading
          ? null
          : Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(
                  top: BorderSide(color: scheme.outlineVariant),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(OrbidaySize.buttonH),
                    ),
                    onPressed: _save,
                    child: Text(l.save),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _targetFields(AppLocalizations l) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            OrbidaySpace.x5,
            OrbidaySpace.x6,
            OrbidaySpace.x5,
            OrbidaySpace.x2,
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(l.condition, style: theme.textTheme.titleMedium),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: OrbidaySpace.x5),
          child: SegmentedButton<TargetCondition>(
            showSelectedIcon: false,
            expandedInsets: EdgeInsets.zero,
            style: SegmentedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6),
            ),
            segments: [
              ButtonSegment(
                value: TargetCondition.atLeast,
                label: Text(l.condAtLeast),
              ),
              ButtonSegment(
                value: TargetCondition.exactly,
                label: Text(l.condExactly),
              ),
              ButtonSegment(
                value: TargetCondition.atMost,
                label: Text(l.condAtMost),
              ),
            ],
            selected: {_condition},
            onSelectionChanged: (s) =>
                setState(() => _condition = s.single),
          ),
        ),
        const SizedBox(height: OrbidaySpace.x3),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: OrbidaySpace.x5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _target,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: InputDecoration(
                    labelText: l.target,
                    suffixText: _evaluation == Evaluation.duration
                        ? l.minutes
                        : null,
                    errorText: _errorText(l, 'target'),
                  ),
                ),
              ),
              if (_evaluation == Evaluation.quantity) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _unit,
                    maxLength: 20,
                    decoration: InputDecoration(
                      labelText: l.unit,
                      counterText: '',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _checklistFields(AppLocalizations l) {
    final count = _items.length;
    return Column(
      children: [
        for (final (i, item) in _items.indexed)
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: item.controller,
                    maxLength: 60,
                    decoration: InputDecoration(
                      labelText: l.itemTitle(i + 1),
                      counterText: '',
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Symbols.remove_circle_rounded),
                  tooltip: l.removeItem,
                  onPressed: count <= 1 && !_isTask
                      ? null
                      : () => setState(() {
                          _items.removeAt(i).controller.dispose();
                          if ((_checklistMinDone ?? 0) > _items.length) {
                            _checklistMinDone = null;
                          }
                        }),
                ),
              ],
            ),
          ),
        if (count < 20)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextButton.icon(
                icon: const Icon(Symbols.add_rounded),
                label: Text(l.addItem),
                onPressed: () => setState(() => _items.add(_Item())),
              ),
            ),
          ),
        if (!_isTask)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<int?>(
              initialValue: _checklistMinDone,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.checklistMinDone),
              items: [
                DropdownMenuItem(value: null, child: Text(l.checklistAll)),
                for (var n = 1; n < count; n++)
                  DropdownMenuItem(
                    value: n,
                    child: Text(l.checklistAtLeast(n)),
                  ),
              ],
              onChanged: (v) => setState(() => _checklistMinDone = v),
            ),
          ),
        if (_error == 'checklist' || _error == 'checklistMin')
          Padding(
            key: _errorKey,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l.checklistRequired,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
      ],
    );
  }

  Widget _scheduleFields(AppLocalizations l, String locale, int weekStart) {
    switch (_scheduleType) {
      case ScheduleType.weekdays:
        final names = weekdayShortNames(locale);
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final i in weekdayOrder(weekStart))
                FilterChip(
                  label: Text(names[i]),
                  selected: _weekdays & (1 << i) != 0,
                  onSelected: (on) => setState(() => _weekdays ^= 1 << i),
                ),
            ],
          ),
        );
      case ScheduleType.monthDays:
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (var d = 1; d <= 31; d++)
                FilterChip(
                  label: Text('$d'),
                  showCheckmark: false,
                  selected: _monthDays.contains(d),
                  onSelected: (on) => setState(
                    () => on ? _monthDays.add(d) : _monthDays.remove(d),
                  ),
                ),
            ],
          ),
        );
      case ScheduleType.everyNDays:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _interval,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: l.everyNLabel),
          ),
        );
      case ScheduleType.timesPerPeriod:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              TextField(
                controller: _times,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(labelText: l.timesLabel),
              ),
              DropdownButtonFormField<SchedulePeriod>(
                initialValue: _period,
                isExpanded: true,
                items: [
                  DropdownMenuItem(
                    value: SchedulePeriod.week,
                    child: Text(l.perWeek),
                  ),
                  DropdownMenuItem(
                    value: SchedulePeriod.month,
                    child: Text(l.perMonth),
                  ),
                ],
                onChanged: (v) => setState(() => _period = v!),
              ),
            ],
          ),
        );
      case ScheduleType.daily:
      case ScheduleType.once:
        return const SizedBox.shrink();
    }
  }
}

/// Ô chọn kiểu theo dõi: icon + nhãn, viền và nền khi chọn.
class _TrackOption extends StatelessWidget {
  const _TrackOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OrbidayRadius.md),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 24,
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurface,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(
                      Symbols.check_rounded,
                      size: 20,
                      color: scheme.onPrimaryContainer,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
