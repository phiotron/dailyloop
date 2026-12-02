import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'theme/theme.dart';

/// Đầu sheet: avatar danh mục (nếu có) + tiêu đề + nút đóng.
/// Tay nắm do `BottomSheetThemeData.showDragHandle` vẽ.
class SheetHeader extends StatelessWidget {
  const SheetHeader({
    super.key,
    required this.title,
    this.avatar,
    this.closeTooltip,
    this.onClose,
  });

  final String title;
  final Widget? avatar;
  final String? closeTooltip;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OrbidaySpace.x4,
        0,
        OrbidaySpace.x1,
        OrbidaySpace.x2,
      ),
      child: Row(
        children: [
          if (avatar != null) ...[
            avatar!,
            const SizedBox(width: OrbidaySpace.x3),
          ],
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: scheme.onSurface),
              ),
            ),
          ),
          if (onClose != null)
            IconButton(
              icon: const Icon(Symbols.close_rounded),
              tooltip: closeTooltip,
              onPressed: onClose,
            ),
        ],
      ),
    );
  }
}
