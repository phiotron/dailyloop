import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'theme/theme.dart';

/// Hàng cảnh báo (thông báo tắt, thiếu quyền báo thức): icon + chữ + nút.
class WarningRow extends StatelessWidget {
  const WarningRow({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.orbiday;
    return Container(
      margin: const EdgeInsets.only(top: OrbidaySpace.x2),
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 6),
      decoration: BoxDecoration(
        color: colors.warningContainer,
        borderRadius: BorderRadius.circular(OrbidayRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              Symbols.warning_rounded,
              size: 20,
              color: colors.warning,
              fill: 1,
            ),
          ),
          const SizedBox(width: OrbidaySpace.x3),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onWarningContainer),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: colors.onWarningContainer,
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}
