import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'theme/theme.dart';

/// Chip lọc / chip chọn: cao 36 nhìn, vùng chạm 48. Chip "Tất cả" hiện dấu
/// kiểm khi chọn; chip có avatar danh mục thì không.
class OrbidayChip extends StatelessWidget {
  const OrbidayChip({
    super.key,
    required this.label,
    this.selected = false,
    this.avatar,
    this.icon,
    this.onTap,
    this.semanticLabel,
  });

  final String label;
  final bool selected;

  /// Thường là [CategoryAvatar] cỡ nhỏ (24).
  final Widget? avatar;
  final IconData? icon;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final leading =
        avatar ??
        (icon == null
            ? null
            : Icon(
                icon,
                size: 18,
                color: selected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ));
    final showCheck = selected && leading == null;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: SizedBox(
        height: OrbidaySize.tapMin,
        child: Center(
          // widthFactor 1 để chip co theo nội dung khi nằm trong Wrap.
          widthFactor: 1,
          child: Material(
            color: selected ? scheme.primaryContainer : Colors.transparent,
            shape: StadiumBorder(
              side: selected
                  ? BorderSide.none
                  : BorderSide(color: scheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Container(
                height: OrbidaySize.chipH,
                padding: EdgeInsets.only(
                  left: leading == null ? 14 : 8,
                  right: 14,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showCheck) ...[
                      Icon(
                        Symbols.check_rounded,
                        size: 18,
                        color: scheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 6),
                    ] else if (leading != null) ...[
                      leading,
                      const SizedBox(width: 8),
                    ],
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
