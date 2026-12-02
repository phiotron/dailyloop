import 'package:flutter/material.dart';

import 'theme/theme.dart';

/// Màn trống: icon lớn, tiêu đề, lời giải thích và các nút gợi ý.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.icon,
    this.body,
    this.actions = const [],
  });

  final String title;
  final IconData? icon;
  final String? body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(OrbidaySpace.x8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 56, color: scheme.primary),
              const SizedBox(height: OrbidaySpace.x4),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: scheme.onSurface),
            ),
            if (body != null) ...[
              const SizedBox(height: OrbidaySpace.x2),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: OrbidaySpace.x5),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: OrbidaySpace.x3,
                runSpacing: OrbidaySpace.x2,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
