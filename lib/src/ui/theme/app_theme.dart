import 'package:flutter/material.dart';

import 'tokens.dart';
import 'typography.dart';

const _lightSurface = Color(0xFFFAF7F2);
const _darkSurface = Color(0xFF14120F);

const _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF2C6A5C),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFCBE9DE),
  onPrimaryContainer: Color(0xFF0B3A30),
  secondary: Color(0xFF5E5B4C),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFE6E1CC),
  onSecondaryContainer: Color(0xFF1F1D11),
  tertiary: Color(0xFF855A00),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFFCE7BF),
  onTertiaryContainer: Color(0xFF3D2900),
  error: Color(0xFFB3261E),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFADEDB),
  onErrorContainer: Color(0xFF5C0E08),
  surface: _lightSurface,
  onSurface: Color(0xFF24201A),
  surfaceDim: Color(0xFFE7E0D4),
  surfaceBright: Color(0xFFFAF7F2),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFF4F0E8),
  surfaceContainer: Color(0xFFEEE8DE),
  surfaceContainerHigh: Color(0xFFE8E1D5),
  surfaceContainerHighest: Color(0xFFE0D8CA),
  onSurfaceVariant: Color(0xFF5B5348),
  outline: Color(0xFF7F7668),
  outlineVariant: Color(0xFFD3CABB),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFF36312A),
  onInverseSurface: Color(0xFFF5EFE6),
  inversePrimary: Color(0xFF93D3C1),
  surfaceTint: Color(0xFF2C6A5C),
);

const _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF8DD2BF),
  onPrimary: Color(0xFF00382E),
  primaryContainer: Color(0xFF1D4F44),
  onPrimaryContainer: Color(0xFFC6EEE1),
  secondary: Color(0xFFCBC6B2),
  onSecondary: Color(0xFF33301F),
  secondaryContainer: Color(0xFF4A4636),
  onSecondaryContainer: Color(0xFFE9E3CD),
  tertiary: Color(0xFFF2BE5C),
  onTertiary: Color(0xFF402A00),
  tertiaryContainer: Color(0xFF4B3504),
  onTertiaryContainer: Color(0xFFFCE2B0),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF7D1A12),
  onErrorContainer: Color(0xFFFFDAD5),
  surface: _darkSurface,
  onSurface: Color(0xFFF0EAE0),
  surfaceDim: Color(0xFF14120F),
  surfaceBright: Color(0xFF3A352E),
  surfaceContainerLowest: Color(0xFF0F0D0B),
  surfaceContainerLow: Color(0xFF1B1915),
  surfaceContainer: Color(0xFF211E1A),
  surfaceContainerHigh: Color(0xFF2A2722),
  surfaceContainerHighest: Color(0xFF34302A),
  onSurfaceVariant: Color(0xFFBDB3A5),
  outline: Color(0xFF958B7D),
  outlineVariant: Color(0xFF46413A),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFFECE5DA),
  onInverseSurface: Color(0xFF2A2620),
  inversePrimary: Color(0xFF2C6A5C),
  surfaceTint: Color(0xFF8DD2BF),
);

/// Theme Orbiday cho một chế độ sáng/tối. Mọi token đọc từ `tokens.json`.
ThemeData buildOrbidayTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = dark ? _darkScheme : _lightScheme;
  final colors = dark ? OrbidayColors.dark : OrbidayColors.light;
  final textTheme = buildOrbidayTextTheme();

  final radiusMd = BorderRadius.circular(OrbidayRadius.md);
  final radiusLg = BorderRadius.circular(OrbidayRadius.lg);
  final radiusXl = BorderRadius.circular(OrbidayRadius.xl);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: 'Be Vietnam Pro',
    textTheme: textTheme,
    scaffoldBackgroundColor: scheme.surface,
    canvasColor: scheme.surface,
    dividerColor: scheme.outlineVariant,
    extensions: [colors],
    visualDensity: VisualDensity.standard,
    splashFactory: InkRipple.splashFactory,
    hoverColor: scheme.onSurface.withValues(alpha: 0.04),
    highlightColor: scheme.onSurface.withValues(alpha: 0.06),
    focusColor: colors.focusRing.withValues(alpha: 0.12),
    appBarTheme: AppBarThemeData(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: 64,
      titleTextStyle: textTheme.headlineSmall?.copyWith(
        color: scheme.onSurface,
      ),
      iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 24),
      actionsIconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 24),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: OrbidaySize.navH,
      backgroundColor: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: const StadiumBorder(),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        return IconThemeData(
          size: 24,
          color: states.contains(WidgetState.selected)
              ? scheme.onPrimaryContainer
              : scheme.onSurfaceVariant,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final base = textTheme.labelMedium!;
        return base.copyWith(
          color: states.contains(WidgetState.selected)
              ? scheme.onSurface
              : scheme.onSurfaceVariant,
        );
      }),
    ),
    iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        foregroundColor: WidgetStatePropertyAll(scheme.onSurfaceVariant),
        iconSize: const WidgetStatePropertyAll(24),
        shape: const WidgetStatePropertyAll(CircleBorder()),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
        disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.primary,
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        side: BorderSide(color: scheme.outline),
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
        textStyle: textTheme.labelLarge,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 2,
      focusElevation: 2,
      hoverElevation: 2,
      highlightElevation: 2,
      shape: RoundedRectangleBorder(borderRadius: radiusLg),
      sizeConstraints: const BoxConstraints.tightFor(
        width: OrbidaySize.fab,
        height: OrbidaySize.fab,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.transparent,
      selectedColor: scheme.primaryContainer,
      disabledColor: scheme.onSurface.withValues(alpha: 0.06),
      labelStyle: textTheme.labelMedium?.copyWith(color: scheme.onSurface),
      secondaryLabelStyle: textTheme.labelMedium?.copyWith(
        color: scheme.onPrimaryContainer,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      shape: const StadiumBorder(),
      side: BorderSide(color: scheme.outlineVariant),
      showCheckmark: false,
      checkmarkColor: scheme.onPrimaryContainer,
      elevation: 0,
      pressElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: radiusLg),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: radiusMd,
        borderSide: BorderSide(color: scheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radiusMd,
        borderSide: BorderSide(color: scheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radiusMd,
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radiusMd,
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radiusMd,
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
      hintStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      labelStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      floatingLabelStyle: textTheme.bodyMedium?.copyWith(color: scheme.primary),
      helperStyle: textTheme.bodySmall?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
      prefixIconColor: scheme.onSurfaceVariant,
      suffixIconColor: scheme.onSurfaceVariant,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      modalBackgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      modalElevation: 3,
      showDragHandle: true,
      dragHandleColor: scheme.outline.withValues(alpha: 0.6),
      dragHandleSize: const Size(36, 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(OrbidayRadius.xl),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: radiusXl),
      titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
      contentTextStyle: textTheme.bodyLarge?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onInverseSurface,
      ),
      actionTextColor: scheme.inversePrimary,
      behavior: SnackBarBehavior.floating,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: radiusMd),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: radiusMd),
      textStyle: textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      minVerticalPadding: 8,
      iconColor: scheme.onSurfaceVariant,
      textColor: scheme.onSurface,
      titleTextStyle: textTheme.titleMedium?.copyWith(color: scheme.onSurface),
      subtitleTextStyle: textTheme.bodySmall?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.surfaceContainerHighest,
      circularTrackColor: scheme.surfaceContainerHighest,
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? scheme.primary
            : Colors.transparent;
      }),
      checkColor: WidgetStatePropertyAll(scheme.onPrimary),
      side: BorderSide(color: scheme.onSurfaceVariant, width: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? scheme.primary
            : scheme.onSurfaceVariant;
      }),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? scheme.onPrimary
            : scheme.outline;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? scheme.primary
            : scheme.surfaceContainerHighest;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? Colors.transparent
            : scheme.outline;
      }),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: scheme.primary,
      selectionColor: scheme.primary.withValues(alpha: 0.24),
      selectionHandleColor: scheme.primary,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: BorderRadius.circular(OrbidayRadius.xs),
      ),
      textStyle: textTheme.bodySmall?.copyWith(color: scheme.onInverseSurface),
    ),
  );
}
