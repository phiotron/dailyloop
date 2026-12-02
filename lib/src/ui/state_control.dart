import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'theme/theme.dart';

/// Trạng thái của một mục trong ngày.
enum StateKind { open, done, skipped, future }

/// Thói quen dùng hình tròn, việc cần làm dùng hình vuông bo góc.
enum StateShape { circle, square }

/// Nút ghi kết quả ở màn Hôm nay: vòng tiến độ + dấu xong, chạm 56 dp.
///
/// Trạng thái luôn có cả hình và màu (AC-50); nhãn đọc màn hình do nơi gọi
/// truyền vào, luôn kết thúc bằng trạng thái.
class StateControl extends StatelessWidget {
  const StateControl({
    super.key,
    required this.state,
    this.shape = StateShape.circle,
    this.progress,
    this.icon,
    this.semanticLabel,
    this.onTap,
    this.visualSize = OrbidaySize.stateVisual,
  });

  final StateKind state;
  final StateShape shape;

  /// 0..1 cho kiểu Số lượng / Thời gian / Danh sách con; null = không có vòng.
  final double? progress;

  /// Icon bên trong (đồng hồ, danh sách con). Không dùng khi đã xong.
  final IconData? icon;

  final String? semanticLabel;
  final VoidCallback? onTap;
  final double visualSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.orbiday;
    final visual = _visual(context, scheme, colors);

    final child = SizedBox(
      width: OrbidaySize.stateCircle,
      height: OrbidaySize.stateCircle,
      child: Center(child: visual),
    );

    final semantic = Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: child,
    );

    if (onTap == null) return semantic;
    return InkResponse(
      onTap: onTap,
      radius: OrbidaySize.stateCircle / 2,
      containedInkWell: false,
      child: semantic,
    );
  }

  Widget _visual(
    BuildContext context,
    ColorScheme scheme,
    OrbidayColors colors,
  ) {
    final isDone = state == StateKind.done;
    final isSkipped = state == StateKind.skipped;
    final isFuture = state == StateKind.future;

    final fill = isDone ? colors.done : null;
    final ringColor = switch (state) {
      StateKind.done => colors.done,
      StateKind.skipped => colors.skipped,
      StateKind.future => colors.future,
      StateKind.open => colors.notDone,
    };

    final iconWidget = isDone
        ? Icon(
            Symbols.check_rounded,
            size: visualSize * 0.55,
            color: colors.onDone,
          )
        : isSkipped
        ? Icon(
            Symbols.step_over_rounded,
            size: visualSize * 0.5,
            color: colors.skipped,
          )
        : isFuture
        ? Icon(
            Symbols.lock_clock_rounded,
            size: visualSize * 0.5,
            color: colors.future,
          )
        : icon == null
        ? null
        : Icon(icon, size: visualSize * 0.5, color: scheme.onSurface);

    final showProgress = state == StateKind.open && progress != null;
    final painter = _StatePainter(
      shape: shape,
      ringColor: ringColor,
      trackColor: scheme.outlineVariant,
      fill: fill,
      dashed: isSkipped,
      progress: showProgress ? progress : null,
    );

    final visual = CustomPaint(
      size: Size.square(visualSize),
      painter: painter,
      child: SizedBox.square(
        dimension: visualSize,
        child: Center(child: iconWidget),
      ),
    );

    if (!showProgress) return visual;
    final animate = !MediaQuery.disableAnimationsOf(context);
    if (!animate) return visual;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress!),
      duration: OrbidayMotion.progress,
      curve: OrbidayMotion.standardCurve,
      builder: (context, value, _) => CustomPaint(
        size: Size.square(visualSize),
        painter: _StatePainter(
          shape: shape,
          ringColor: ringColor,
          trackColor: scheme.outlineVariant,
          fill: fill,
          dashed: false,
          progress: value,
        ),
        child: SizedBox.square(
          dimension: visualSize,
          child: Center(child: iconWidget),
        ),
      ),
    );
  }
}

class _StatePainter extends CustomPainter {
  const _StatePainter({
    required this.shape,
    required this.ringColor,
    required this.trackColor,
    required this.fill,
    required this.dashed,
    required this.progress,
  });

  final StateShape shape;
  final Color ringColor;
  final Color trackColor;
  final Color? fill;
  final bool dashed;
  final double? progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inset = 2.0;
    final content = rect.deflate(inset);
    final radius = shape == StateShape.circle
        ? size.shortestSide / 2 - inset
        : OrbidayRadius.sm;
    final rrect = RRect.fromRectAndRadius(
      content,
      Radius.circular(shape == StateShape.circle ? radius : radius),
    );

    if (fill != null) {
      canvas.drawRRect(rrect, Paint()..color = fill!);
      return;
    }

    if (progress != null) {
      final stroke = 3.0;
      final arcRect = content.deflate(stroke / 2);
      final arcRrect = RRect.fromRectAndRadius(
        arcRect,
        Radius.circular(
          shape == StateShape.circle ? arcRect.width / 2 : radius,
        ),
      );
      canvas.drawRRect(
        arcRrect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = trackColor,
      );
      final value = progress!.clamp(0.0, 1.0);
      if (value > 0) {
        canvas.drawArc(
          arcRect,
          -math.pi / 2,
          value * 2 * math.pi,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke
            ..strokeCap = StrokeCap.round
            ..color = ringColor,
        );
      }
      return;
    }

    final stroke = 2.0;
    if (dashed) {
      _drawDashed(canvas, rrect, stroke, ringColor);
    } else {
      canvas.drawRRect(
        rrect.deflate(stroke / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = ringColor,
      );
    }
  }

  void _drawDashed(Canvas canvas, RRect rrect, double stroke, Color color) {
    final path = Path()..addRRect(rrect.deflate(stroke / 2));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    for (final metric in path.computeMetrics()) {
      const dash = 4.0;
      const gap = 3.0;
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_StatePainter old) =>
      old.shape != shape ||
      old.ringColor != ringColor ||
      old.trackColor != trackColor ||
      old.fill != fill ||
      old.dashed != dashed ||
      old.progress != progress;
}
