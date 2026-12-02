import 'package:flutter/material.dart';

import 'theme/theme.dart';

/// Tiêu đề nhóm trong danh sách: chữ nhỏ + đường kẻ tới mép phải.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.label, {super.key, this.padding});

  final String label;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding:
          padding ??
          const EdgeInsets.fromLTRB(OrbidaySpace.x5, 14, OrbidaySpace.x5, 6),
      child: Row(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(width: OrbidaySpace.x2),
          Expanded(child: Divider(color: scheme.outlineVariant, height: 1)),
        ],
      ),
    );
  }
}
