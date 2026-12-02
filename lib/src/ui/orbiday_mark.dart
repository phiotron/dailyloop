import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme/theme.dart';

/// Dấu Orbiday: một vòng ngày — cung ban ngày đậm từ 9 giờ đến chỗ mặt trời,
/// phần còn lại là ban đêm nhạt, chấm mặt trời vàng. Cùng hình với vòng tiến độ
/// trên mỗi dòng ở màn Hôm nay.
class OrbidayMark extends StatelessWidget {
  const OrbidayMark({
    super.key,
    this.size = 32,
    this.small,
    this.mono = false,
    this.color,
    this.semanticLabel,
  });

  final double size;

  /// Bản "small" cho 29–48 px: cung đêm mảnh, cung ngày dày.
  final bool? small;

  /// Một màu (dùng cho icon thông báo hoặc in ấn).
  final bool mono;

  /// Màu khi [mono] bật; mặc định lấy màu chữ hiện tại.
  final Color? color;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.orbiday;
    final useSmall = small ?? size < 40;
    final painter = _MarkPainter(
      day: mono
          ? (color ?? theme.colorScheme.onSurface)
          : theme.colorScheme.primary,
      night: mono ? (color ?? theme.colorScheme.onSurface) : colors.nightArc,
      sun: mono ? (color ?? theme.colorScheme.onSurface) : colors.sunMark,
      small: useSmall,
    );
    final mark = CustomPaint(
      size: Size.square(size),
      painter: painter,
      isComplex: false,
    );
    if (semanticLabel == null) return ExcludeSemantics(child: mark);
    return Semantics(image: true, label: semanticLabel, child: mark);
  }
}

/// Logo kèm chữ "Orbiday" (Be Vietnam Pro SemiBold, giãn chữ −1 %).
class OrbidayWordmark extends StatelessWidget {
  const OrbidayWordmark({
    super.key,
    this.markSize = 32,
    this.fontSize = 22,
    this.color,
  });

  final double markSize;
  final double fontSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = color ?? theme.colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OrbidayMark(size: markSize, semanticLabel: 'Orbiday'),
        SizedBox(width: markSize * 0.25),
        Text(
          'Orbiday',
          style: TextStyle(
            fontFamily: 'Be Vietnam Pro',
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            letterSpacing: -fontSize * 0.01,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({
    required this.day,
    required this.night,
    required this.sun,
    required this.small,
  });

  final Color day;
  final Color night;
  final Color sun;
  final bool small;

  static const _sunAngle = -32.0 * math.pi / 180;
  static const _gap = 0.5426; // asin(16.5 / 32) — khoảng trống quanh mặt trời.
  static const _nightStroke = 12.0;
  static const _smallNightStroke = 5.0;
  static const _sunRadius = 12.0;
  static const _smallSunRadius = 12.5;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 96;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 32 * scale;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final nightStroke = (small ? _smallNightStroke : _nightStroke) * scale;
    final dayStroke = _nightStroke * scale;

    final nightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = nightStroke
      ..strokeCap = StrokeCap.round
      ..color = night;

    final dayPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = dayStroke
      ..strokeCap = StrokeCap.round
      ..color = day;

    // Ban đêm: từ ngay sau mặt trời, đi vòng dài qua đáy tới 9 giờ.
    final nightStart = _sunAngle + _gap;
    final nightSweep = math.pi - nightStart;
    canvas.drawArc(rect, nightStart, nightSweep, false, nightPaint);

    // Ban ngày: từ 9 giờ qua đỉnh tới ngay trước mặt trời.
    final daySweep = math.pi - _sunAngle - _gap;
    canvas.drawArc(rect, math.pi, daySweep, false, dayPaint);

    final sunCenter = Offset(
      center.dx + 27.14 * scale,
      center.dy - 16.96 * scale,
    );
    canvas.drawCircle(
      sunCenter,
      (small ? _smallSunRadius : _sunRadius) * scale,
      Paint()..color = sun,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.day != day ||
      old.night != night ||
      old.sun != sun ||
      old.small != small;
}
