# [A003-dailyloop] F: design system Hi-Fi — báo cáo phiên con

Phiên con của phiên điều phối #2 · 2026-12-02 · commit `f6d562a` trên `dev`.
Phạm vi: token → `ThemeData` sáng/tối, widget chung `lib/src/ui/`, icon/splash/logo,
toàn bộ chữ mới vào `.arb`. Chỉ sửa trong `apps/A003-dailyloop`.

## Đã làm

1. **Token + theme** (`lib/src/ui/theme/`): `tokens.dart` (`OrbidayColors` ThemeExtension,
   spacing/radius/size/motion), `typography.dart` (Be Vietnam Pro cho UI, Hanken Grotesk
   cho số tabular; `OrbidayText`), `app_theme.dart` (`buildOrbidayTheme(Brightness)`),
   `theme.dart` barrel. `app.dart` dùng theme mới cho cả sáng/tối.
2. **Font** (`assets/fonts/` + `pubspec.yaml`): Be Vietnam Pro 400/500/600/700,
   Hanken Grotesk 500/600/700, kèm 2 file OFL. Thêm `material_symbols_icons ^4.2960.0`
   để dùng Material Symbols Rounded.
3. **Logo + icon + splash**:
   - Logo trong app vẽ bằng `CustomPainter` (`orbiday_mark.dart`) — không thêm `flutter_svg`.
   - PNG brand trong `design/hifi/brand/` bị lỗi export (chỉ còn viền xám 1px, phần lớn
     trong suốt) → rasterize lại từ SVG hợp lệ bằng Chrome headless + PIL.
   - Android: mipmap mọi density, adaptive icon `mipmap-anydpi-v26/ic_launcher.xml`
     (foreground/monochrome), splash ngày/đêm (`launch_background.xml` + drawable-night),
     `values-v31`/`values-night-v31` cho splash Android 12, `ic_notification.xml` mới,
     `values/colors.xml` + `values-night/colors.xml`.
   - iOS: đủ AppIcon, `LaunchImage` + biến thể dark, `LaunchBackground.colorset`,
     `LaunchScreen.storyboard` dùng named color + ảnh 96pt.
4. **Widget chung** (`lib/src/ui/`): `OrbidayMark`/`OrbidayWordmark`, `StateControl`
   (`StateKind`, `StateShape`), `OrbidayChip`, `SectionHeader`, `SheetHeader`,
   `WarningRow`, `EmptyState`.
5. **Danh mục** (`category_style.dart`): 16 màu mới, icon Material Symbols, avatar
   bo góc, nhãn a11y cho 23 icon (`categoryIconLabel`).
6. **Điều hướng dưới** (`home_shell.dart`): icon Symbols, nhãn cap 130% khi cỡ chữ lớn.
7. **Chữ mới** (`.arb` en/vi + `flutter gen-l10n`): allDoneForToday, welcomePageOf,
   condition, scoreHelper, scoreNewHabit, chartEmpty, iphoneAlarmNote, moveUp/moveDown,
   23 nhãn `catIcon*`.

## Kiểm

- `flutter analyze` → **No issues found!**
- `flutter test` → **218 đạt**.
- `flutter build apk --release` → `app-release.apk` **65.2 MB** (không dùng
  `--target-platform`).
- Kiểm hình bằng golden tạm (đã xóa): nạp font thật, chụp Hôm nay sáng/tối 360×800;
  font tiếng Việt, màu nền/primary/nav đúng token. Layout Hôm nay vẫn là bản cũ —
  G sẽ thay.
- Có chỉnh test do layout mới cao hơn: `lock_flow_test` thêm `pumpAndSettle` sau
  `scrollUntilVisible`; `habits_flow_test` cuộn form trước khi mở dropdown lịch và
  `ensureVisible` mục "Danh sách con" ở cỡ chữ 200%.

## Việc dở / quyết định

- **`design/` (50 MB) vẫn untracked.** Chưa commit vì nặng (chủ yếu là export
  android/ios + file HTML 5 MB + zip). Cần người dùng/phiên chính quyết: commit cả
  `design/hifi/`, chỉ commit phần nguồn (tokens/README/brand/fonts/icons), hay để ngoài repo.
- Các màn hình chưa áp layout Hi-Fi: Hôm nay/Việc/màn chào/Pomodoro (G), Thói quen/
  danh mục (H), Thống kê/Cài đặt/sao lưu/PIN/giới thiệu/chuông (I), widget (J).
  `Tasks` và `Pomodoro` chưa có frame Batch 1 (entry-points ghi Batch 2) — G chỉ áp
  được token/hệ thống cho 2 màn này cho tới khi có Batch 2.
- Test `app_test.dart` còn kỳ vọng header "Hôm nay"/"Today" kiểu AppBar cũ; G đổi
  header sẽ phải cập nhật test.
- Chưa thử trên Galaxy A13 (máy dùng chung, phải hỏi trước).
