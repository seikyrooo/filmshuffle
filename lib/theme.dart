import 'package:material_ui/material_ui.dart';

import 'focus.dart';

abstract final class Palette {
  static const navy = Color(0xFF0F172A);
  static const ink = Color(0xFF0B1020);
  static const panel = Color(0xFF1A2332);
  static const line = Color(0xFF334155);
  static const red = Color(0xFFEF4444);

  /// A shade darker than [red], so white text on it stays readable.
  static const button = Color(0xFFDC2626);
  static const text = Color(0xFFF1F5F9);
  static const muted = Color(0xFF9CA3AF);
  static const star = Color(0xFFFBBF24);
}

bool _marked(Set<WidgetState> states) =>
    states.contains(WidgetState.focused) && focusIsMarked;

WidgetStateProperty<BorderSide?> _side([BorderSide? idle]) =>
    WidgetStateProperty.resolveWith(
      (states) => _marked(states) ? focusSide : idle,
    );

/// Condensed type for headlines and titles.
TextStyle display(double size) => TextStyle(
  fontFamily: 'Barlow Condensed',
  fontWeight: FontWeight.w700,
  fontSize: size,
  height: 1.05,
  color: Palette.text,
);

ThemeData buildTheme() {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
  const label = TextStyle(
    fontFamily: 'Barlow',
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  const padding = EdgeInsets.symmetric(horizontal: 20, vertical: 16);
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(color: color),
  );

  return ThemeData(
    fontFamily: 'Barlow',
    // Desktop browsers get compact controls otherwise.
    visualDensity: VisualDensity.standard,
    scaffoldBackgroundColor: Palette.navy,
    colorScheme: const ColorScheme.dark(
      primary: Palette.red,
      onPrimary: Colors.white,
      surface: Palette.navy,
      onSurface: Palette.text,
      onSurfaceVariant: Palette.muted,
      outline: Palette.line,
      error: Color(0xFFFCA5A5),
    ),
    textTheme: const TextTheme(
      titleMedium: TextStyle(fontSize: 16, letterSpacing: 0),
      bodyLarge: TextStyle(fontSize: 16, height: 1.5, letterSpacing: 0),
      bodyMedium: TextStyle(fontSize: 16, height: 1.5, letterSpacing: 0),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Palette.button,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFF7F1D1D),
        disabledForegroundColor: Colors.white70,
        padding: padding,
        textStyle: label,
        shape: shape,
      ).copyWith(side: _side()),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Palette.text,
        padding: padding,
        textStyle: label,
        shape: shape,
      ).copyWith(side: _side(const BorderSide(color: Palette.line))),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Palette.text,
        textStyle: label,
        shape: shape,
      ).copyWith(side: _side()),
    ),
    iconButtonTheme: IconButtonThemeData(style: ButtonStyle(side: _side())),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      backgroundColor: Palette.navy,
      selectedColor: Palette.text,
      side: WidgetStateBorderSide.resolveWith(
        (states) => switch (_marked(states)) {
          false => const BorderSide(color: Palette.line),
          // The usual ring would not show on the white of a selected chip.
          true when states.contains(WidgetState.selected) => const BorderSide(
            color: Palette.red,
            width: 3,
          ),
          true => focusSide,
          // Outside of the chip, or its size would change with the width of the line.
        }.copyWith(strokeAlign: BorderSide.strokeAlignOutside),
      ),
      shape: shape,
      labelStyle: const TextStyle(
        fontFamily: 'Barlow',
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: Palette.text,
      ),
      secondaryLabelStyle: const TextStyle(
        fontFamily: 'Barlow',
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: Palette.navy,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Palette.ink,
      hintStyle: const TextStyle(color: Palette.muted),
      labelStyle: const TextStyle(color: Palette.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border(Palette.line),
      enabledBorder: border(Palette.line),
      focusedBorder: border(Palette.text),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Palette.panel,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Palette.panel,
      showDragHandle: true,
    ),
    popupMenuTheme: PopupMenuThemeData(color: Palette.panel, shape: shape),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Palette.text,
      behavior: SnackBarBehavior.floating,
      contentTextStyle: TextStyle(
        fontFamily: 'Barlow',
        fontSize: 16,
        color: Palette.navy,
      ),
    ),
  );
}
