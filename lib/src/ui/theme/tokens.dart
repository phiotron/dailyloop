import 'package:flutter/material.dart';

/// Màu bổ sung ngoài [ColorScheme] — lấy đúng từ `design/hifi/tokens.json`
/// (bản Batch 1, 2026-11-05). Mọi màn hình đọc qua `context.orbiday`.
@immutable
class OrbidayColors extends ThemeExtension<OrbidayColors> {
  const OrbidayColors({
    required this.sunMark,
    required this.done,
    required this.onDone,
    required this.notDone,
    required this.skipped,
    required this.overdue,
    required this.overdueContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.future,
    required this.focusRing,
    required this.alarmSurface,
    required this.onAlarmSurface,
    required this.nightArc,
  });

  /// Chấm mặt trời của logo; chỉ để trang trí, không dùng cho chữ.
  final Color sunMark;

  /// Nền ô "Đã xong" (trùng primary nhưng tách tên để đọc rõ nghĩa).
  final Color done;
  final Color onDone;

  /// Vòng tròn "Chưa xong" và viền ô của việc.
  final Color notDone;

  /// Trạng thái bỏ qua: vòng đứt nét + icon + chữ.
  final Color skipped;

  /// Quá hạn: cam cháy nhẹ, không dùng đỏ lỗi.
  final Color overdue;
  final Color overdueContainer;

  /// Cảnh báo quyền (thông báo tắt, báo thức chưa cấp quyền).
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;

  /// Ngày tương lai chỉ xem.
  final Color future;

  /// Vòng focus bàn phím 2 px.
  final Color focusRing;

  /// Màn chuông báo thức toàn màn hình.
  final Color alarmSurface;
  final Color onAlarmSurface;

  /// Cung đêm của logo (xanh nhạt trên nền sáng, xanh tối trên nền tối).
  final Color nightArc;

  static const light = OrbidayColors(
    sunMark: Color(0xFFE3A02F),
    done: Color(0xFF2C6A5C),
    onDone: Color(0xFFFFFFFF),
    notDone: Color(0xFF7F7668),
    skipped: Color(0xFF6E675C),
    overdue: Color(0xFF94420C),
    overdueContainer: Color(0xFFFBE3D2),
    warning: Color(0xFF94420C),
    warningContainer: Color(0xFFFBE3D2),
    onWarningContainer: Color(0xFF4A1E02),
    future: Color(0xFF8E8678),
    focusRing: Color(0xFF1F5C4F),
    alarmSurface: Color(0xFF173F36),
    onAlarmSurface: Color(0xFFF3EEE4),
    nightArc: Color(0xFFB5D6CB),
  );

  static const dark = OrbidayColors(
    sunMark: Color(0xFFF2BE5C),
    done: Color(0xFF8DD2BF),
    onDone: Color(0xFF00382E),
    notDone: Color(0xFF958B7D),
    skipped: Color(0xFFA69D90),
    overdue: Color(0xFFF5AD7C),
    overdueContainer: Color(0xFF552606),
    warning: Color(0xFFF5AD7C),
    warningContainer: Color(0xFF552606),
    onWarningContainer: Color(0xFFFFDCC7),
    future: Color(0xFF7A7266),
    focusRing: Color(0xFFB7EBDC),
    alarmSurface: Color(0xFF0E2A24),
    onAlarmSurface: Color(0xFFF3EEE4),
    nightArc: Color(0xFF3F6E63),
  );

  static OrbidayColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<OrbidayColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  OrbidayColors copyWith({
    Color? sunMark,
    Color? done,
    Color? onDone,
    Color? notDone,
    Color? skipped,
    Color? overdue,
    Color? overdueContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? future,
    Color? focusRing,
    Color? alarmSurface,
    Color? onAlarmSurface,
    Color? nightArc,
  }) {
    return OrbidayColors(
      sunMark: sunMark ?? this.sunMark,
      done: done ?? this.done,
      onDone: onDone ?? this.onDone,
      notDone: notDone ?? this.notDone,
      skipped: skipped ?? this.skipped,
      overdue: overdue ?? this.overdue,
      overdueContainer: overdueContainer ?? this.overdueContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      future: future ?? this.future,
      focusRing: focusRing ?? this.focusRing,
      alarmSurface: alarmSurface ?? this.alarmSurface,
      onAlarmSurface: onAlarmSurface ?? this.onAlarmSurface,
      nightArc: nightArc ?? this.nightArc,
    );
  }

  @override
  OrbidayColors lerp(ThemeExtension<OrbidayColors>? other, double t) {
    if (other is! OrbidayColors) return this;
    return OrbidayColors(
      sunMark: Color.lerp(sunMark, other.sunMark, t)!,
      done: Color.lerp(done, other.done, t)!,
      onDone: Color.lerp(onDone, other.onDone, t)!,
      notDone: Color.lerp(notDone, other.notDone, t)!,
      skipped: Color.lerp(skipped, other.skipped, t)!,
      overdue: Color.lerp(overdue, other.overdue, t)!,
      overdueContainer: Color.lerp(
        overdueContainer,
        other.overdueContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      future: Color.lerp(future, other.future, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
      alarmSurface: Color.lerp(alarmSurface, other.alarmSurface, t)!,
      onAlarmSurface: Color.lerp(onAlarmSurface, other.onAlarmSurface, t)!,
      nightArc: Color.lerp(nightArc, other.nightArc, t)!,
    );
  }
}

/// Đọc nhanh màu bổ sung: `context.orbiday.skipped`.
extension OrbidayColorsContext on BuildContext {
  OrbidayColors get orbiday => OrbidayColors.of(this);
}

/// Bước khoảng cách 4 dp.
abstract final class OrbidaySpace {
  static const x1 = 4.0;
  static const x2 = 8.0;
  static const x3 = 12.0;
  static const x4 = 16.0;
  static const x5 = 20.0;
  static const x6 = 24.0;
  static const x8 = 32.0;
  static const x10 = 40.0;
  static const x14 = 56.0;
  static const x22 = 88.0;
}

/// Bo góc.
abstract final class OrbidayRadius {
  static const xs = 6.0;
  static const sm = 10.0;
  static const md = 14.0;
  static const lg = 20.0;
  static const xl = 28.0;
  static const full = 999.0;
}

/// Kích thước chuẩn.
abstract final class OrbidaySize {
  static const tapMin = 48.0;
  static const stateCircle = 56.0;
  static const stateVisual = 40.0;
  static const rowMin = 72.0;
  static const buttonH = 52.0;
  static const chipH = 36.0;
  static const fab = 64.0;
  static const navH = 80.0;
  static const dayCellH = 72.0;
  static const pinKey = 72.0;
  static const avatar = 40.0;
}

/// Chuyển động (dùng khi không bật "giảm chuyển động").
abstract final class OrbidayMotion {
  static const tick = Duration(milliseconds: 200);
  static const progress = Duration(milliseconds: 250);
  static const sink = Duration(milliseconds: 250);
  static const day = Duration(milliseconds: 200);
  static const sheetIn = Duration(milliseconds: 250);
  static const snackbar = Duration(milliseconds: 150);
  static const pinShake = Duration(milliseconds: 240);

  static const tickCurve = Cubic(0.05, 0.7, 0.1, 1);
  static const standardCurve = Cubic(0.2, 0, 0, 1);
  static const sheetExitCurve = Cubic(0.3, 0, 0.8, 0.15);
  static const pinShakeCurve = Cubic(0.36, 0.07, 0.19, 0.97);
}
