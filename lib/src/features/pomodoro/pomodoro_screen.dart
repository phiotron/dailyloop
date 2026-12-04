import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../l10n/app_localizations.dart';
import '../../data/database.dart' hide Priority;
import '../../pomodoro/pomodoro_state.dart';
import '../../providers.dart';
import '../../ui/messenger.dart';
import '../../ui/section_header.dart';
import '../../ui/theme/theme.dart';

/// Đồng hồ Pomodoro (F-09). Thời gian còn lại luôn tính từ mốc bắt đầu đã
/// lưu; bộ hẹn giờ chỉ để vẽ lại màn hình mỗi giây (AC-36).
class PomodoroScreen extends ConsumerStatefulWidget {
  const PomodoroScreen({super.key, this.habitId});

  final int? habitId;

  @override
  ConsumerState<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends ConsumerState<PomodoroScreen> {
  Timer? _ticker;
  int? _habit;
  bool _settling = false;

  @override
  void initState() {
    super.initState();
    _habit = widget.habitId;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    WidgetsBinding.instance.addPostFrameCallback((_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _tick() async {
    if (!mounted) return;
    final now = ref.read(clockProvider)();
    final run = ref.read(pomodoroRunProvider).value;
    if (run != null &&
        run.phase == PomodoroPhase.focus &&
        !run.credited &&
        run.isFinished(now) &&
        !_settling) {
      _settling = true;
      final l = AppLocalizations.of(context);
      try {
        final m = await ref
            .read(pomodoroRepositoryProvider)
            .settleIfFinished(now);
        if (m > 0) showMessage(l.pomodoroCredited(m));
      } finally {
        _settling = false;
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _scheduleEnd(PomodoroRun run) async {
    final l = AppLocalizations.of(context);
    await ref
        .read(reminderGatewayProvider)
        .scheduleTimerEnd(
          run.endsAt,
          title: l.pomodoroDoneTitle,
          body: l.pomodoroDoneBody,
        );
  }

  Future<void> _start() async {
    final gateway = ref.read(reminderGatewayProvider);
    final perms = await gateway.permissions();
    if (!perms.notifications) await gateway.requestNotifications();
    final run = await ref
        .read(pomodoroRepositoryProvider)
        .start(ref.read(clockProvider)(), habitId: _habit);
    if (mounted) await _scheduleEnd(run);
  }

  Future<void> _stop() async {
    final l = AppLocalizations.of(context);
    final m = await ref
        .read(pomodoroRepositoryProvider)
        .stop(ref.read(clockProvider)());
    await ref.read(reminderGatewayProvider).cancelTimerEnd();
    if (m > 0) showMessage(l.pomodoroCredited(m));
  }

  Future<void> _next() async {
    final run = await ref
        .read(pomodoroRepositoryProvider)
        .startNext(ref.read(clockProvider)());
    if (run != null && mounted) await _scheduleEnd(run);
  }

  Future<void> _edit(PomodoroConfig c) =>
      ref.read(pomodoroRepositoryProvider).setConfig(c);

  String _phaseName(AppLocalizations l, PomodoroPhase p) => switch (p) {
    PomodoroPhase.focus => l.phaseFocus,
    PomodoroPhase.shortBreak => l.phaseShortBreak,
    PomodoroPhase.longBreak => l.phaseLongBreak,
  };

  static String format(Duration d) {
    final s = (d.inMilliseconds / 1000).ceil();
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final r = (s % 60).toString().padLeft(2, '0');
    return '$m:$r';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final run = ref.watch(pomodoroRunProvider).value;
    final config =
        ref.watch(pomodoroConfigProvider).value ?? PomodoroConfig.defaults;
    final now = ref.read(clockProvider)();
    final finished = run != null && run.isFinished(now);
    final habits = (ref.watch(habitsProvider).value ?? const <Activity>[])
        .where((a) => a.evaluation == Evaluation.duration)
        .toList();
    final linked = run?.habitId ?? _habit;
    final timeText = run == null
        ? format(Duration(minutes: config.focusMinutes))
        : finished
        ? l.pomodoroFinished
        : format(run.remaining(now));
    final phase = run?.phase ?? PomodoroPhase.focus;
    final progress = run == null
        ? 0.0
        : (run.elapsed(now).inMilliseconds /
                  Duration(seconds: run.durationSeconds).inMilliseconds)
              .clamp(0.0, 1.0);
    final linkedName = habits
        .where((a) => a.id == linked)
        .map((a) => a.name)
        .firstOrNull;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 8, 0),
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
                        l.pomodoro,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                  ),
                  Icon(
                    Symbols.timer_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  OrbidaySpace.x5,
                  OrbidaySpace.x2,
                  OrbidaySpace.x5,
                  OrbidaySpace.x8,
                ),
                children: [
                  const SizedBox(height: 8),
                  Center(
                    child: _TimerDial(
                      progress: progress,
                      timeText: timeText,
                      phase: _phaseName(l, phase),
                      caption: run == null
                          ? null
                          : l.pomodoroSession(
                              run.phase == PomodoroPhase.focus
                                  ? run.sessionsDone + 1
                                  : run.sessionsDone,
                            ),
                      finished: finished,
                    ),
                  ),
                  const SizedBox(height: OrbidaySpace.x6),
                  if (run == null)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(OrbidaySize.buttonH),
                      ),
                      onPressed: _start,
                      icon: const Icon(Symbols.play_arrow_rounded),
                      label: Text(l.pomodoroStart),
                    )
                  else ...[
                    if (finished)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            OrbidaySize.buttonH,
                          ),
                        ),
                        onPressed: _next,
                        icon: const Icon(Symbols.skip_next_rounded),
                        label: Text(l.pomodoroNextPhase),
                      )
                    else if (run.phase != PomodoroPhase.focus)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            OrbidaySize.buttonH,
                          ),
                        ),
                        onPressed: _next,
                        icon: const Icon(Symbols.skip_next_rounded),
                        label: Text(l.pomodoroSkipBreak),
                      ),
                    if (finished || run.phase != PomodoroPhase.focus)
                      const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(
                          OrbidaySize.buttonH,
                        ),
                      ),
                      onPressed: _stop,
                      icon: const Icon(Symbols.stop_rounded),
                      label: Text(l.pomodoroStop),
                    ),
                  ],
                  if (run == null && habits.isNotEmpty) ...[
                    const SizedBox(height: OrbidaySpace.x6),
                    Text(
                      l.pomodoroHabit,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: OrbidaySpace.x4,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(OrbidayRadius.lg),
                      ),
                      child: DropdownButtonFormField<int?>(
                        initialValue: habits.any((a) => a.id == linked)
                            ? linked
                            : null,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                        ),
                        hint: Text(l.pomodoroNoHabit),
                        items: [
                          DropdownMenuItem<int?>(
                            value: null,
                            child: Text(l.pomodoroNoHabit),
                          ),
                          for (final a in habits)
                            DropdownMenuItem<int?>(
                              value: a.id,
                              child: Text(a.name),
                            ),
                        ],
                        onChanged: (v) => setState(() => _habit = v),
                      ),
                    ),
                  ],
                  const SizedBox(height: OrbidaySpace.x6),
                  SectionHeader(
                    l.pomodoroSettings,
                    padding: const EdgeInsets.only(bottom: 8),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(OrbidayRadius.lg),
                    ),
                    child: Column(
                      children: [
                        _Stepper(
                          label: l.pomodoroFocus,
                          value: config.focusMinutes,
                          min: PomodoroConfig.focusRange.min,
                          max: PomodoroConfig.focusRange.max,
                          onChanged: (v) =>
                              _edit(config.copyWith(focusMinutes: v)),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        _Stepper(
                          label: l.pomodoroShortBreak,
                          value: config.shortBreakMinutes,
                          min: PomodoroConfig.shortRange.min,
                          max: PomodoroConfig.shortRange.max,
                          onChanged: (v) =>
                              _edit(config.copyWith(shortBreakMinutes: v)),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        _Stepper(
                          label: l.pomodoroLongBreak,
                          value: config.longBreakMinutes,
                          min: PomodoroConfig.longRange.min,
                          max: PomodoroConfig.longRange.max,
                          onChanged: (v) =>
                              _edit(config.copyWith(longBreakMinutes: v)),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        _Stepper(
                          label: l.pomodoroSessions,
                          value: config.sessionsBeforeLongBreak,
                          min: PomodoroConfig.sessionsRange.min,
                          max: PomodoroConfig.sessionsRange.max,
                          onChanged: (v) => _edit(
                            config.copyWith(sessionsBeforeLongBreak: v),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (linkedName != null) ...[
                    const SizedBox(height: OrbidaySpace.x3),
                    Center(
                      child: Text(
                        linkedName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerDial extends StatelessWidget {
  const _TimerDial({
    required this.progress,
    required this.timeText,
    required this.phase,
    required this.finished,
    this.caption,
  });

  final double progress;
  final String timeText;
  final String phase;
  final String? caption;
  final bool finished;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.orbiday;
    return Semantics(
      label: [phase, timeText, ?caption].join(', '),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 264,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size.square(264),
              painter: _DialPainter(
                progress: progress,
                track: scheme.surfaceContainerHighest,
                arc: finished ? colors.sunMark : scheme.primary,
                dot: colors.sunMark,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  phase,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      timeText,
                      key: const Key('pomodoroTime'),
                      maxLines: 1,
                      style: OrbidayText.displayNum.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
                if (caption != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    caption!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.progress,
    required this.track,
    required this.arc,
    required this.dot,
  });

  final double progress;
  final Color track;
  final Color arc;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 12;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    if (progress > 0) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..color = arc;
      canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, paint);
    }
    if (progress <= 0) {
      canvas.drawCircle(
        Offset(center.dx, center.dy - radius),
        9,
        Paint()..color = dot,
      );
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.progress != progress ||
      old.track != track ||
      old.arc != arc ||
      old.dot != dot;
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(OrbidaySpace.x4, 8, OrbidaySpace.x2, 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
          IconButton(
            icon: const Icon(Symbols.remove_rounded),
            tooltip: '− $label',
            onPressed: value > min ? () => onChanged(value - 1) : null,
          ),
          Container(
            width: 48,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(OrbidayRadius.full),
            ),
            child: Text(
              '$value',
              style: OrbidayText.titleNum.copyWith(color: scheme.onSurface),
            ),
          ),
          IconButton(
            icon: const Icon(Symbols.add_rounded),
            tooltip: '+ $label',
            onPressed: value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}
