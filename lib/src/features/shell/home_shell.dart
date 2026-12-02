import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../l10n/app_localizations.dart';

/// Thanh điều hướng dưới (AC-33): Hôm nay, Thói quen, Việc, Thống kê.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        // Nhãn thanh dưới dừng ở 130 % rồi xuống dòng (Batch 1, mục 4).
        minScaleFactor: 1,
        maxScaleFactor: 1.3,
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(
              icon: const Icon(Symbols.light_mode_rounded),
              selectedIcon: const Icon(Symbols.light_mode_rounded, fill: 1),
              label: l.today,
            ),
            NavigationDestination(
              icon: const Icon(Symbols.cycle_rounded),
              selectedIcon: const Icon(Symbols.cycle_rounded),
              label: l.habits,
            ),
            NavigationDestination(
              icon: const Icon(Symbols.checklist_rounded),
              selectedIcon: const Icon(Symbols.checklist_rounded),
              label: l.tasks,
            ),
            NavigationDestination(
              icon: const Icon(Symbols.bar_chart_rounded),
              selectedIcon: const Icon(Symbols.bar_chart_rounded),
              label: l.stats,
            ),
          ],
        ),
      ),
    );
  }
}
