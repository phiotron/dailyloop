import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/database.dart' hide Priority;
import '../providers.dart';
import 'alarm_body.dart';
import 'reminder_planner.dart';
import 'reminder_service.dart';

/// Màn chuông báo thức toàn màn hình: Xong, Hoãn 10 phút, Tắt (AC-20).
class AlarmScreen extends ConsumerStatefulWidget {
  const AlarmScreen({super.key, required this.response});

  final NotificationResponse response;

  @override
  ConsumerState<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends ConsumerState<AlarmScreen> {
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
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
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
    );
  }
}
