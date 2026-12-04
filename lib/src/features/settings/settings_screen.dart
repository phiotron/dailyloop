import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/section_header.dart';
import '../../ui/theme/theme.dart';
import '../backup/data_actions.dart';
import '../lock/app_lock.dart';
import '../lock/pin_dialogs.dart';

/// Cài đặt: giao diện, ngôn ngữ, ngày đầu tuần (AC-48), khóa PIN (F-12) và
/// dữ liệu: sao lưu, khôi phục, CSV, xóa hết (F-11, AC-52).
/// Mỗi lựa chọn một dòng riêng để cỡ chữ 200% không bị cắt (AC-50).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final repo = ref.watch(settingsRepositoryProvider);
    final themeMode = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    final localeCode = ref.watch(localeCodeProvider).value ?? '';
    final weekStart = ref.watch(weekStartProvider).value ?? DateTime.monday;
    final pinOn = ref.watch(pinEnabledProvider).value ?? false;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: OrbidaySpace.x8),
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
                        l.settings,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SectionHeader(l.theme),
            _Group(
              children: [
                RadioGroup<ThemeMode>(
                  groupValue: themeMode,
                  onChanged: (v) => repo.setThemeMode(v!),
                  child: Column(
                    children: [
                      RadioListTile(
                        value: ThemeMode.system,
                        title: Text(l.themeSystem),
                      ),
                      RadioListTile(
                        value: ThemeMode.light,
                        title: Text(l.themeLight),
                      ),
                      RadioListTile(
                        value: ThemeMode.dark,
                        title: Text(l.themeDark),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SectionHeader(l.language),
            _Group(
              children: [
                RadioGroup<String>(
                  groupValue: localeCode,
                  onChanged: (v) => repo.setLocaleCode(v!.isEmpty ? null : v),
                  child: Column(
                    children: [
                      RadioListTile(
                        value: '',
                        title: Text(l.languageSystem),
                      ),
                      const RadioListTile(
                        value: 'vi',
                        title: Text('Tiếng Việt'),
                      ),
                      const RadioListTile(
                        value: 'en',
                        title: Text('English'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SectionHeader(l.weekStart),
            _Group(
              children: [
                RadioGroup<int>(
                  groupValue: weekStart,
                  onChanged: (v) => repo.setWeekStart(v!),
                  child: Column(
                    children: [
                      RadioListTile(
                        value: DateTime.monday,
                        title: Text(l.monday),
                      ),
                      RadioListTile(
                        value: DateTime.sunday,
                        title: Text(l.sunday),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SectionHeader(l.securitySection),
            _Group(
              children: [
                ListTile(
                  leading: const Icon(Symbols.lock_rounded),
                  title: Text(l.pinLock),
                  subtitle: Text(pinOn ? l.pinLockHintOn : l.pinLockHintOff),
                  trailing: Switch(
                    value: pinOn,
                    onChanged: (on) =>
                        on ? setupPin(context, ref) : disablePin(context, ref),
                  ),
                  onTap: () =>
                      pinOn ? disablePin(context, ref) : setupPin(context, ref),
                ),
                if (pinOn)
                  ListTile(
                    leading: const Icon(Symbols.pin_rounded),
                    title: Text(l.pinChange),
                    trailing: const Icon(Symbols.chevron_right_rounded),
                    onTap: () => changePin(context, ref),
                  ),
              ],
            ),
            SectionHeader(l.dataSection),
            _Group(
              children: [
                Builder(
                  builder: (context) => ListTile(
                    leading: const Icon(Symbols.upload_rounded),
                    title: Text(l.backupExport),
                    subtitle: Text(l.backupExportHint),
                    trailing: const Icon(Symbols.chevron_right_rounded),
                    onTap: () => exportBackupFile(context, ref),
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.download_rounded),
                  title: Text(l.backupRestore),
                  subtitle: Text(l.backupRestoreHint),
                  trailing: const Icon(Symbols.chevron_right_rounded),
                  onTap: () => restoreFromFile(context, ref),
                ),
                Builder(
                  builder: (context) => ListTile(
                    leading: const Icon(Symbols.table_chart_rounded),
                    title: Text(l.csvExport),
                    subtitle: Text(l.csvExportHint),
                    trailing: const Icon(Symbols.chevron_right_rounded),
                    onTap: () => exportCsvFile(context, ref),
                  ),
                ),
                ListTile(
                  leading: Icon(
                    Symbols.delete_forever_rounded,
                    color: scheme.error,
                  ),
                  title: Text(
                    l.deleteAll,
                    style: TextStyle(color: scheme.error),
                  ),
                  subtitle: Text(l.deleteAllHint),
                  onTap: () => deleteEverything(
                    context,
                    ref,
                    onReset: () => context.go('/'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Nhóm dòng cài đặt trên một thẻ bo góc, có đường kẻ giữa các dòng.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rows = <Widget>[];
    for (final (i, child) in children.indexed) {
      if (i > 0) {
        rows.add(
          Divider(height: 1, indent: 56, color: scheme.outlineVariant),
        );
      }
      rows.add(child);
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: OrbidaySpace.x4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(OrbidayRadius.lg),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: rows),
    );
  }
}
