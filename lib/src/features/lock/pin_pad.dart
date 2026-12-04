import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../l10n/app_localizations.dart';
import '../../ui/theme/theme.dart';

/// Nhập mã PIN 4 số bằng bàn phím của app; đủ 4 số thì gọi [onCompleted].
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.onCompleted,
    this.error,
    this.message,
  });

  final String title;
  final String? message;
  final String? error;

  /// Gọi khi đủ 4 số; xong thì ô nhập tự xóa để nhập lại nếu cần.
  final Future<void> Function(String pin) onCompleted;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  static const _keyH = 64.0;

  String _pin = '';
  bool _busy = false;

  Future<void> _press(String key) async {
    if (_busy) return;
    if (key == '⌫') {
      if (_pin.isNotEmpty) {
        setState(() => _pin = _pin.substring(0, _pin.length - 1));
      }
      return;
    }
    if (_pin.length >= 4) return;
    setState(() => _pin += key);
    if (_pin.length == 4) {
      _busy = true;
      await widget.onCompleted(_pin);
      _busy = false;
      if (mounted) setState(() => _pin = '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget key(String k, {String? label, IconData? icon}) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(OrbidaySpace.x1),
        child: k.isEmpty && icon == null
            ? const SizedBox(height: _keyH)
            : TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(_keyH),
                  padding: EdgeInsets.zero,
                  backgroundColor: scheme.surfaceContainerHighest,
                  foregroundColor: scheme.onSurface,
                  shape: const CircleBorder(),
                  textStyle: OrbidayText.titleNum,
                ),
                onPressed: () => _press(k),
                child: icon != null
                    ? Icon(icon, size: 26, semanticLabel: label)
                    : Text(
                        k,
                        semanticsLabel: label ?? l.digit(k),
                        style: OrbidayText.titleNum.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
              ),
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                widget.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            if (widget.message != null)
              Padding(
                padding: const EdgeInsets.only(top: OrbidaySpace.x2),
                child: Text(
                  widget.message!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: OrbidaySpace.x5),
            Semantics(
              liveRegion: true,
              label: l.pinProgress(_pin.length),
              excludeSemantics: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 4; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < _pin.length ? scheme.primary : null,
                        border: Border.all(
                          color: i < _pin.length
                              ? scheme.primary
                              : scheme.outline,
                          width: 2,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: OrbidaySpace.x2),
              child: widget.error == null
                  ? const SizedBox(height: 28)
                  : Text(
                      widget.error!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.error,
                      ),
                    ),
            ),
            const SizedBox(height: OrbidaySpace.x2),
            for (final row in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
            ])
              Row(children: [for (final k in row) key(k)]),
            Row(
              children: [
                key(''),
                key('0'),
                key(
                  '⌫',
                  label: l.keypadBackspace,
                  icon: Symbols.backspace_rounded,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
