import 'package:flutter/material.dart';

/// Cartly "Fresh Market" design tokens.
///
/// Cream canvas, deep emerald brand, juicy peach for deals and badges.
/// Shapes: cards 22 · photo tiles 18 · category tiles 20 · buttons and
/// inputs are pills.
class AppColors {
  static const emerald = Color(
    0xFF0E5E4A,
  ); // brand: buttons, titles, active tab
  static const emeraldLight = Color(0xFF3DB58C); // brand on dark backgrounds
  static const peach = Color(0xFFFF9F6E); // deals, badges, highlights
  static const onPeach = Color(0xFF3A1B0B);
  static const cream = Color(0xFFFFF8EE);
  static const star = Color(0xFFF5A524);
  static const sale = Color(0xFFE0603A);
  static const success = Color(0xFF2F9E6E);
}

class Radii {
  static const card = 22.0;
  static const tile = 18.0;
  static const pill = 999.0;
}

/// Colors that change between light and dark mode.
/// Read them with `context.palette.canvas`, `context.palette.text`, …
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.canvas,
    required this.surface,
    required this.plinth,
    required this.field,
    required this.title,
    required this.text,
    required this.muted,
    required this.line,
    required this.brand,
    required this.onBrand,
  });

  final Color canvas; // screen background
  final Color surface; // cards, sheets, tab bar
  final Color plinth; // soft tile behind product photos
  final Color field; // search field fill
  final Color title; // big headings
  final Color text;
  final Color muted; // secondary text
  final Color line; // hairlines and borders
  final Color brand; // primary buttons, active states
  final Color onBrand; // text on brand

  static const light = Palette(
    canvas: AppColors.cream,
    surface: Color(0xFFFFFFFF),
    plinth: Color(0xFFF6EEE2),
    field: Color(0xFFF2E9DA),
    title: Color(0xFF0B3D31),
    text: Color(0xFF1C2925),
    muted: Color(0xFF7A7367),
    line: Color(0xFFEDE3D3),
    brand: AppColors.emerald,
    onBrand: AppColors.cream,
  );

  static const dark = Palette(
    canvas: Color(0xFF0C1613),
    surface: Color(0xFF14211C),
    plinth: Color(0xFF1C2C26),
    field: Color(0xFF1A2924),
    title: Color(0xFFF4EEE3),
    text: Color(0xFFEDE7DC),
    muted: Color(0xFF97A39D),
    line: Color(0xFF23352E),
    brand: AppColors.emeraldLight,
    onBrand: Color(0xFF062019),
  );

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      plinth: mix(plinth, other.plinth),
      field: mix(field, other.field),
      title: mix(title, other.title),
      text: mix(text, other.text),
      muted: mix(muted, other.muted),
      line: mix(line, other.line),
      brand: mix(brand, other.brand),
      onBrand: mix(onBrand, other.onBrand),
    );
  }
}

extension PaletteContext on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// A category's pastel tint, softened on dark backgrounds.
  Color tint(Color pastel) => isDark
      ? Color.alphaBlend(pastel.withValues(alpha: 0.14), palette.surface)
      : pastel;
}

/// Bricolage Grotesque: Cartly's display face for titles and prices.
/// It is a variable font, so the weight is set with a font variation.
TextStyle display(
  double size, {
  FontWeight weight = FontWeight.w800,
  Color? color,
  double? height,
  double letterSpacing = -0.5,
}) {
  return TextStyle(
    fontFamily: 'Bricolage',
    fontSize: size,
    fontWeight: weight,
    fontVariations: [
      FontVariation('wght', weight.value.toDouble()),
      FontVariation('opsz', size.clamp(12, 96).toDouble()),
    ],
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final p = isDark ? Palette.dark : Palette.light;

  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.emerald,
        brightness: brightness,
      ).copyWith(
        primary: p.brand,
        onPrimary: p.onBrand,
        secondary: AppColors.peach,
        onSecondary: AppColors.onPeach,
        surface: p.surface,
        onSurface: p.text,
        error: AppColors.sale,
      );

  const pill = StadiumBorder();
  const buttonText = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide.none,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.canvas,
    extensions: [p],
    splashFactory: NoSplash.splashFactory,
    textTheme: _textTheme(p),
    appBarTheme: AppBarTheme(
      backgroundColor: p.canvas,
      foregroundColor: p.title,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: display(19, color: p.title, letterSpacing: -0.3),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.brand,
        foregroundColor: p.onBrand,
        disabledBackgroundColor: p.plinth,
        disabledForegroundColor: p.muted,
        minimumSize: const Size(48, 56),
        shape: pill,
        textStyle: buttonText,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.title,
        minimumSize: const Size(48, 56),
        side: BorderSide(color: p.line, width: 1.5),
        shape: pill,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.brand,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.field,
      hintStyle: TextStyle(color: p.muted),
      labelStyle: TextStyle(color: p.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: p.brand, width: 1.5),
      ),
      errorBorder: fieldBorder.copyWith(
        borderSide: const BorderSide(color: AppColors.sale),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.surface,
      selectedColor: p.brand,
      labelStyle: TextStyle(color: p.text, fontWeight: FontWeight.w600),
      side: BorderSide(color: p.line),
      shape: pill,
      showCheckmark: false,
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? p.brand : p.plinth,
      ),
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? p.brand : p.muted,
      ),
    ),
    dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
    listTileTheme: ListTileThemeData(iconColor: p.text, textColor: p.text),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? p.plinth : p.title,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      actionTextColor: AppColors.peach,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.card)),
      ),
    ),
    dialogTheme: DialogThemeData(backgroundColor: p.surface),
    popupMenuTheme: PopupMenuThemeData(color: p.surface),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.brand),
  );
}

TextTheme _textTheme(Palette p) {
  return TextTheme(
    // Big screen titles: "Fresh finds for you.", "Cart", "Explore".
    displaySmall: display(34, color: p.title, height: 1.05, letterSpacing: -1),
    // Product title on the detail screen.
    headlineSmall: display(
      28,
      color: p.title,
      height: 1.1,
      letterSpacing: -0.6,
    ),
    // Section headers: "Categories", "Top rated".
    titleLarge: display(23, color: p.title, letterSpacing: -0.5),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: p.text,
    ),
    titleSmall: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: p.text,
    ),
    bodyLarge: TextStyle(fontSize: 16, height: 1.45, color: p.text),
    bodyMedium: TextStyle(fontSize: 15, height: 1.4, color: p.text),
    bodySmall: TextStyle(fontSize: 13, height: 1.35, color: p.muted),
    labelLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: p.text,
    ),
  );
}
