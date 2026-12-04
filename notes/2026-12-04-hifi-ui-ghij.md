# [A003-dailyloop] G/H/I/J: áp UI Hi-Fi — báo cáo phiên con

Phiên điều phối #2 · 2026-12-04 · nhánh `dev`.
Phạm vi: Hôm nay/Việc/màn chào/Pomodoro (G), Thói quen/danh mục (H),
Thống kê/Cài đặt/khóa PIN/chuông (I), widget Android (J).
Chỉ sửa trong `apps/A003-dailyloop`; chỉ kiểm trên máy ảo `emulator-5560`.

## Đã làm

1. **Hôm nay (G)** — `today_screen.dart` viết lại: tiêu đề ngày tự vẽ, nút chọn ngày,
   dải 7 ngày kèm chấm trạng thái (`weekSummaryProvider` mới trong `providers.dart`,
   `DaySummary`/`loadWeek` trong `day_repository.dart`), chip danh mục, banner
   "Hôm nay đã xong hết", tách mục đang làm/đã xong, FAB tạo mới.
   `day_item_tile.dart` viết lại: hàng `StateControl`, dòng meta, nhãn quá hạn, pill +1,
   menu hàng, sheet nhập số/checklist/tạo mới.
2. **Màn chào (G)** — 3 trang vẽ tay, nút bỏ qua, chấm trang, nút Tiếp/Bắt đầu cố định.
3. **Việc (G)** — `tasks_screen.dart` viết lại, bộ lọc Hôm nay/Quá hạn đã kiểm.
4. **Pomodoro (G)** — `pomodoro_screen.dart` viết lại: mặt đồng hồ, vòng tiến trình,
   pha, nút điều khiển, chọn thói quen, stepper.
5. **Thói quen (H)** — `habits_screen.dart` (kèm gợi ý danh sách lưu trữ), chi tiết
   (vòng điểm, chuỗi, tỉ lệ, lịch, biểu đồ), trình soạn (chip danh mục, ưu tiên, cách
   theo dõi, điều kiện, mục tiêu, đơn vị, lặp, ngày, nhắc, lưu), danh mục.
6. **Widget chung (H)** — `month_calendar.dart`, `chart_section.dart`, `bar_chart.dart`.
7. **Thống kê (I)** — `stats_screen.dart`: thẻ đếm, biểu đồ, chuỗi dài nhất.
8. **Cài đặt (I)** — `settings_screen.dart`: Giao diện/Ngôn ngữ/Ngày đầu tuần/Bảo mật/Dữ liệu.
9. **Khóa & chuông (I)** — `lock_screen.dart`, `pin_pad.dart` làm lại; thêm
   `reminders/alarm_body.dart`, `alarm_screen.dart` chỉ còn gọi `AlarmBody`.
10. **Widget Android (J)** — layout/drawable/màu widget theo token; thêm
    `values/widget_colors.xml`.

## Sửa lỗi layout trong lúc kiểm

- `habit_editor_screen.dart`: `SegmentedButton` ưu tiên/điều kiện bỏ icon chọn, giảm
  padding để nhãn nằm một dòng; cách theo dõi dùng `LayoutBuilder` + `Wrap`, dưới
  300 dp xếp một cột nên "Checklist"/"Normal" không bị ngắt giữa chữ.
- `orbiday_chip.dart`: thêm `widthFactor: 1` để chip co theo nội dung trong `Wrap`.
- `.arb`: thêm `doneSection`, `newBadge`, `checklistDoneWhen`, `chartMax`,
  `moreActions`, `tasksCount`, `archivedHint` (en/vi) và chạy `flutter gen-l10n`.

## Kiểm

- `flutter analyze` → **No issues found!**
- `flutter build apk --debug` → cài trên `emulator-5560`, kiểm bằng `uiautomator dump`
  + ảnh chụp: Hôm nay, sheet nhập số ("5 glasses"), checklist ("2 of 4 items"),
  sheet tạo mới, màn chào, Việc, Pomodoro, Thói quen + lưu trữ, chi tiết (dữ liệu mẫu),
  trình soạn (chip/ưu tiên/điều kiện/cách theo dõi), danh mục, Thống kê, Cài đặt.
- **Chế độ tối:** kiểm Hôm nay + Cài đặt.
- **PIN:** đặt 1234 (hai bước), khởi động nguội hiện màn khóa, nhập sai báo
  "Wrong PIN", nhập đúng mở app.
- **Chuông:** kiểm bằng đích xem trước tạm (`lib/preview_alarm.dart`, đã xóa) —
  icon chuông, giờ, tên thói quen, Xong/Hoãn 10 phút/Bỏ qua, chân "Mở app".
- **Không chạy `flutter test`** theo yêu cầu (chỉ kiểm trên máy ảo).

## Việc dở / giới hạn

- **Widget Android** build được nhưng chưa chụp được hình: trình chọn widget của
  launcher trên máy ảo không mở qua adb (long-press chọn nhầm widget đang có).
- **Widget iOS (WidgetKit)** không build/kiểm được trên Windows và chưa có frame.
- Các màn **Việc, Pomodoro, Thống kê, Cài đặt, danh mục, PIN, sao lưu, giới thiệu,
  chuông, widget** chưa có frame Batch 1 → chỉ áp token/hệ thống theo phán đoán.
- `design/` (~50 MB) vẫn để ngoài repo, đã thêm vào `.gitignore`; file vẫn nằm máy.
- Dữ liệu trên máy ảo là dữ liệu mẫu thử nghiệm (đã trả PIN về tắt, giao diện về
  System default, bật lại app dev khác).
- Chưa kiểm trên Galaxy A13 (máy dùng chung, phải hỏi trước).
