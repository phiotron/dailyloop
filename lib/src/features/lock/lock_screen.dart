import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    show NotificationResponse, NotificationResponseType;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../l10n/app_localizations.dart';
import '../../data/database.dart' hide Priority;
import '../../providers.dart';
import '../../reminders/alarm_body.dart';
import '../../reminders/reminder_planner.dart';
import '../../reminders/reminder_service.dart';
import '../../ui/orbiday_mark.dart';
import '../../ui/theme/theme.dart';
import '../backup/data_actions.dart';
import 'app_lock.dart';
import 'pin_pad.dart';

/// Màn khóa phủ lên toàn app khi bật PIN (AC-46, AC-47). Có Navigator riêng
/// vì nằm ngoài Navigator của router.
class LockScreen extends ConsumerWidget {
  const LockScreen({super.key, required this.checking, this.onReset});

  final bool checking;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final background = Theme.of(context).colorScheme.surface;
    if (checking) {
      return ColoredBox(color: background, child: const SizedBox.expand());
    }
    return Navigator(
      onGenerateRoute: (_) =>
          MaterialPageRoute(builder: (_) => _LockBody(onReset: onReset)),
    );
  }
}

class _LockBody extends ConsumerStatefulWidget {
  const _LockBody({this.onReset});

  final VoidCallback? onReset;

  @override
  ConsumerState<_LockBody> createState() => _LockBodyState();
}

class _LockBodyState extends ConsumerState<_LockBody> {
  String? _error;

  /// "Quên mã": giải thích rồi xóa toàn bộ dữ liệu qua hai bước xác nhận (AC-47).
  Future<void> _forgot() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.forgotPin),
        content: Text(l.forgotPinBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.deleteAll),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    if (await deleteEverything(context, ref, onReset: widget.onReset)) {
      ref.read(lockProvider.notifier).unlockAfterReset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final alarm = ref.watch(lockedAlarmProvider);
    if (alarm != null) return _LockedAlarm(response: alarm);
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            padding: const EdgeInsets.all(OrbidaySpace.x6),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: c.maxHeight - OrbidaySpace.x6 * 2,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OrbidayMark(size: 56, semanticLabel: 'Orbiday'),
                  const SizedBox(height: OrbidaySpace.x4),
                  PinPad(
                    title: l.enterPin,
                    error: _error,
                    onCompleted: (pin) async {
                      final ok = await ref
                          .read(lockProvider.notifier)
                          .unlock(pin);
                      if (!ok && mounted) setState(() => _error = l.wrongPin);
                    },
                  ),
                  const SizedBox(height: OrbidaySpace.x2),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.onSurfaceVariant,
                    ),
                    onPressed: _forgot,
                    child: Text(l.forgotPin),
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

/// Chuông báo thức hiện trên màn khóa: Xong, Hoãn, Tắt không cần PIN; muốn mở
/// app thì phải nhập PIN (AC-46).
class _LockedAlarm extends ConsumerStatefulWidget {
  const _LockedAlarm({required this.response});

  final NotificationResponse response;

  @override
  ConsumerState<_LockedAlarm> createState() => _LockedAlarmState();
}

class _LockedAlarmState extends ConsumerState<_LockedAlarm> {
  Activity? _activity;

  @override
  void initState() {
    super.initState();
    final p = parsePayload(widget.response.payload);
    if (p != null) {
      ref.read(activityRepositoryProvider).find(p.activityId).then((a) {
        if (mounted) setState(() => _activity = a);
      });
    }
  }

  Future<void> _act(String actionId) async {
    final r = widget.response;
    await handleNotificationAction(
      NotificationResponse(
        notificationResponseType:
            NotificationResponseType.selectedNotificationAction,
        id: r.id,
        actionId: actionId,
        payload: r.payload,
      ),
      db: ref.read(databaseProvider),
    );
    // Xử lý xong thì về màn nhập PIN, không vào app.
    ref.read(lockedAlarmProvider.notifier).set(null);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final a = _activity;
    final yesNo =
        a == null ||
        a.kind == ActivityKind.task ||
        a.evaluation == Evaluation.yesNo;
    return AlarmBody(
      activity: a,
      onDone: yesNo ? () => _act(actionDone) : null,
      onSnooze: () => _act(actionSnooze),
      onDismiss: () => _act(actionDismiss),
      footer: TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: context.orbiday.onAlarmSurface.withValues(
            alpha: 0.8,
          ),
          minimumSize: const Size.fromHeight(52),
        ),
        onPressed: () => ref.read(lockedAlarmProvider.notifier).set(null),
        icon: const Icon(Symbols.lock_rounded, size: 18),
        label: Text(l.lockedOpenApp),
      ),
    );
  }
}
