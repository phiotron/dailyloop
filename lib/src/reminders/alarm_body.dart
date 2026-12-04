import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../l10n/app_localizations.dart';
import '../data/database.dart' hide Priority;
import '../ui/theme/theme.dart';

/// Nội dung chuông báo thức toàn màn hình: giờ, tên mục và ba hành động
/// Xong / Hoãn / Tắt (AC-20). Dùng chung cho màn khóa và màn báo thức.
class AlarmBody extends StatelessWidget {
  const AlarmBody({
    super.key,
    required this.activity,
    required this.onSnooze,
    required this.onDismiss,
    this.onDone,
    this.footer,
  });

  final Activity? activity;
  final VoidCallback? onDone;
  final VoidCallback onSnooze;
  final VoidCallback onDismiss;

  /// Nút phụ dưới cùng, ví dụ "Mở app" trên màn khóa.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.orbiday;
    final on = colors.onAlarmSurface;
    final subdued = on.withValues(alpha: 0.72);
    final time = TimeOfDay.now().format(context);
    final name = activity?.name ?? '';

    return Scaffold(
      backgroundColor: colors.alarmSurface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OrbidaySpace.x6,
            OrbidaySpace.x4,
            OrbidaySpace.x6,
            OrbidaySpace.x6,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on.withValues(alpha: 0.10),
                    border: Border.all(color: on.withValues(alpha: 0.32)),
                  ),
                  child: Icon(Symbols.alarm_rounded, size: 44, color: on),
                ),
              ),
              const SizedBox(height: OrbidaySpace.x5),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  time,
                  maxLines: 1,
                  style: OrbidayText.displayNum.copyWith(color: on),
                ),
              ),
              const SizedBox(height: OrbidaySpace.x2),
              Text(
                l.alarmFor,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: subdued),
              ),
              const SizedBox(height: OrbidaySpace.x1),
              Semantics(
                header: true,
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(color: on),
                ),
              ),
              const Spacer(flex: 2),
              if (onDone != null) ...[
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: on,
                    foregroundColor: colors.alarmSurface,
                    minimumSize: const Size.fromHeight(56),
                  ),
                  icon: const Icon(Symbols.check_rounded),
                  label: Text(l.actionDone),
                  onPressed: onDone,
                ),
                const SizedBox(height: OrbidaySpace.x3),
              ],
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: on,
                  side: BorderSide(color: on.withValues(alpha: 0.60)),
                  minimumSize: const Size.fromHeight(56),
                ),
                icon: const Icon(Symbols.snooze_rounded),
                label: Text(l.actionSnooze),
                onPressed: onSnooze,
              ),
              const SizedBox(height: OrbidaySpace.x3),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: subdued,
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Symbols.alarm_off_rounded),
                label: Text(l.actionDismiss),
                onPressed: onDismiss,
              ),
              if (footer != null) ...[
                const SizedBox(height: OrbidaySpace.x2),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
