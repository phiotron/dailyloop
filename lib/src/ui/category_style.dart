import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../l10n/app_localizations.dart';
import '../data/database.dart';

/// Bộ icon chọn được cho danh mục. Khóa là chữ lưu trong cơ sở dữ liệu.
/// Tất cả là Material Symbols Rounded (bản Batch 1, `icons/ICONS.md`).
const categoryIcons = <String, IconData>{
  'favorite': Symbols.favorite_rounded,
  'fitness_center': Symbols.fitness_center_rounded,
  'directions_run': Symbols.directions_run_rounded,
  'self_improvement': Symbols.self_improvement_rounded,
  'spa': Symbols.spa_rounded,
  'local_drink': Symbols.local_drink_rounded,
  'restaurant': Symbols.restaurant_rounded,
  'bedtime': Symbols.bedtime_rounded,
  'medication': Symbols.medication_rounded,
  'school': Symbols.school_rounded,
  'menu_book': Symbols.menu_book_rounded,
  'language': Symbols.language_rounded,
  'work': Symbols.work_rounded,
  'computer': Symbols.computer_rounded,
  'savings': Symbols.savings_rounded,
  'home': Symbols.home_rounded,
  'cleaning_services': Symbols.cleaning_services_rounded,
  'family_restroom': Symbols.family_restroom_rounded,
  'pets': Symbols.pets_rounded,
  'music_note': Symbols.music_note_rounded,
  'brush': Symbols.brush_rounded,
  'nature': Symbols.nature_rounded,
  'more_horiz': Symbols.more_horiz_rounded,
};

IconData iconFor(String key) => categoryIcons[key] ?? Symbols.category_rounded;

/// Nhãn đọc màn hình cho 23 icon danh mục (chữ mới Batch 1).
String categoryIconLabel(AppLocalizations l, String key) => switch (key) {
  'favorite' => l.catIconHeart,
  'fitness_center' => l.catIconDumbbell,
  'directions_run' => l.catIconRunning,
  'self_improvement' => l.catIconMeditation,
  'spa' => l.catIconSpa,
  'local_drink' => l.catIconWater,
  'restaurant' => l.catIconFood,
  'bedtime' => l.catIconSleep,
  'medication' => l.catIconMedicine,
  'school' => l.catIconStudy,
  'menu_book' => l.catIconBook,
  'language' => l.catIconLanguage,
  'work' => l.catIconWork,
  'computer' => l.catIconComputer,
  'savings' => l.catIconSavings,
  'home' => l.catIconHome,
  'cleaning_services' => l.catIconCleaning,
  'family_restroom' => l.catIconFamily,
  'pets' => l.catIconPets,
  'music_note' => l.catIconMusic,
  'brush' => l.catIconArt,
  'nature' => l.catIconNature,
  'more_horiz' => l.catIconOther,
  _ => l.category,
};

/// Bảng màu danh mục (Batch 1). Năm ô đổi đậm hơn để icon trắng đạt 4.5:1;
/// màu lưu trong dữ liệu người dùng nên giữ nguyên 16 ô.
const categoryColors = <int>[
  0xFFC62828, 0xFFAD1457, 0xFF6A1B9A, 0xFF4527A0, //
  0xFF283593, 0xFF1565C0, 0xFF02679E, 0xFF006E78, //
  0xFF00695C, 0xFF2E7D32, 0xFF4A7A26, 0xFFB84A0A, //
  0xFFA83A12, 0xFF5D4037, 0xFF455A64, 0xFF5F5A55, //
];

/// Ô màu danh mục có icon trắng, bo góc 12 (40 dp) như mockup.
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    super.key,
    this.category,
    this.size = OrbidayAvatarSize.regular,
    this.semanticLabel,
  });

  final Category? category;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = category;
    final scheme = Theme.of(context).colorScheme;
    final background = c == null
        ? scheme.surfaceContainerHighest
        : Color(c.color);
    final foreground = c == null ? scheme.onSurfaceVariant : Colors.white;

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      alignment: Alignment.center,
      child: Icon(
        c == null ? Symbols.label_off_rounded : iconFor(c.icon),
        color: foreground,
        size: size * 0.55,
        fill: 1,
      ),
    );

    if (semanticLabel == null) return ExcludeSemantics(child: avatar);
    return Semantics(image: true, label: semanticLabel, child: avatar);
  }
}

/// Cỡ avatar dùng trong app.
abstract final class OrbidayAvatarSize {
  static const chip = 24.0;
  static const regular = 40.0;
  static const list = 48.0;
}
