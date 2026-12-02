import 'package:flutter/material.dart';

/// Kiểu chữ số (tabular) — Hanken Grotesk, dùng cho chuỗi ngày, điểm,
/// đồng hồ Pomodoro, số ngày trong dải ngày và lịch.
abstract final class OrbidayText {
  static const _num = 'Hanken Grotesk';

  /// Đồng hồ đếm ngược Pomodoro (64/72).
  static const displayNum = TextStyle(
    fontFamily: _num,
    fontSize: 64,
    height: 72 / 64,
    fontWeight: FontWeight.w600,
    letterSpacing: -1.984,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Số lớn: điểm, chuỗi ngày (34/40).
  static const headlineNum = TextStyle(
    fontFamily: _num,
    fontSize: 34,
    height: 40 / 34,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.544,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Ô thống kê, chip giờ (22/28).
  static const titleNum = TextStyle(
    fontFamily: _num,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Số ngày trong dải ngày, lịch, "+1" (17/20).
  static const labelNum = TextStyle(
    fontFamily: _num,
    fontSize: 17,
    height: 20 / 17,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}

/// Bộ chữ giao diện lấy đúng cỡ/độ đậm/giãn chữ trong `tokens.json`.
/// Màu để trống để widget tự kế thừa từ ngữ cảnh.
TextTheme buildOrbidayTextTheme() {
  const family = 'Be Vietnam Pro';
  return const TextTheme(
    displaySmall: TextStyle(
      fontFamily: family,
      fontSize: 30,
      height: 38 / 30,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.48,
    ),
    headlineSmall: TextStyle(
      fontFamily: family,
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.144,
    ),
    titleLarge: TextStyle(
      fontFamily: family,
      fontSize: 20,
      height: 28 / 20,
      fontWeight: FontWeight.w600,
    ),
    titleMedium: TextStyle(
      fontFamily: family,
      fontSize: 16,
      height: 22 / 16,
      fontWeight: FontWeight.w500,
    ),
    titleSmall: TextStyle(
      fontFamily: family,
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.042,
    ),
    bodyLarge: TextStyle(
      fontFamily: family,
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w400,
    ),
    bodyMedium: TextStyle(
      fontFamily: family,
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w400,
    ),
    bodySmall: TextStyle(
      fontFamily: family,
      fontSize: 13,
      height: 18 / 13,
      fontWeight: FontWeight.w400,
    ),
    labelLarge: TextStyle(
      fontFamily: family,
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.042,
    ),
    labelMedium: TextStyle(
      fontFamily: family,
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.156,
    ),
    labelSmall: TextStyle(
      fontFamily: family,
      fontSize: 11,
      height: 16 / 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.209,
    ),
  );
}
