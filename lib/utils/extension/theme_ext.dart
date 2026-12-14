import 'package:PiliPlus/utils/bili_colors.dart';
import 'package:flex_seed_scheme/flex_seed_scheme.dart';
import 'package:material_ui/material_ui.dart'
    show ThemeData, Color, ColorScheme, Brightness, Colors;

extension ThemeDataExt on ThemeData {
  bool get isLight => brightness.isLight;

  bool get isDark => brightness.isDark;
}

extension ColorSchemeExt on ColorScheme {
  Color get vipColor =>
      brightness.isLight ? BiliColors.pinkLight : BiliColors.pinkDark;

  Color get blue =>
      brightness.isLight ? BiliColors.blueLight : BiliColors.blueDark;

  Color get btnColor =>
      brightness.isLight ? BiliColors.pinkLight : const Color(0xFF8F0030);

  Color get freeColor =>
      brightness.isLight ? const Color(0xFFFF7F24) : const Color(0xFFD66011);

  bool get isLight => brightness.isLight;

  bool get isDark => brightness.isDark;
}

extension ColorExtension on Color {
  Color darken([double amount = .5]) {
    assert(amount >= 0 && amount <= 1, 'Amount must be between 0 and 1');
    return Color.lerp(this, Colors.black, amount)!;
  }

  ColorScheme asColorSchemeSeed([
    FlexSchemeVariant variant = .material,
    Brightness brightness = .light,
  ]) {
    final base = SeedColorScheme.fromSeeds(
      primaryKey: this,
      variant: variant,
      brightness: brightness,
      useExpressiveOnContainerColors: false,
    );
    final isLight = brightness == Brightness.light;
    final argb = toARGB32();
    final isBiliPink =
        argb == 0xFFFB7299 || argb == 0xFFFF6699 || argb == 0xFFFF7299;
    final primaryColor = isBiliPink
        ? (isLight ? BiliColors.pinkLight : BiliColors.pinkDark)
        : base.primary;

    if (isLight) {
      return base.copyWith(
        primary: primaryColor,
        onPrimary: Colors.white,
        primaryContainer: isBiliPink
            ? BiliColors.pinkSoftLight
            : base.primaryContainer,
        onPrimaryContainer: isBiliPink
            ? BiliColors.pinkLight
            : base.onPrimaryContainer,
        secondary: primaryColor,
        onSecondary: Colors.white,
        secondaryContainer: isBiliPink
            ? BiliColors.pinkSoftLight
            : BiliColors.bgPageLight,
        onSecondaryContainer: isBiliPink ? BiliColors.pinkLight : primaryColor,
        surface: BiliColors.bgCardLight,
        surfaceDim: BiliColors.bgPageLight,
        surfaceBright: BiliColors.bgCardLight,
        surfaceContainerLowest: BiliColors.bgCardLight,
        surfaceContainerLow: BiliColors.bgCardLight,
        surfaceContainer: BiliColors.bgSubtleLight,
        surfaceContainerHigh: BiliColors.bgPageLight,
        surfaceContainerHighest: BiliColors.bgPageLight,
        onSurface: BiliColors.text1Light,
        onSurfaceVariant: BiliColors.text2Light,
        outline: BiliColors.text3Light,
        outlineVariant: BiliColors.lineLight,
        onInverseSurface: BiliColors.bgPageLight,
        surfaceTint: Colors.transparent,
      );
    }
    return base.copyWith(
      primary: primaryColor,
      onPrimary: Colors.white,
      primaryContainer: isBiliPink
          ? BiliColors.pinkSoftDark
          : base.primaryContainer,
      onPrimaryContainer: isBiliPink
          ? BiliColors.pinkSoftTextDark
          : base.onPrimaryContainer,
      secondary: primaryColor,
      onSecondary: Colors.white,
      secondaryContainer: isBiliPink
          ? BiliColors.pinkSoftDark
          : BiliColors.bgSubtleDark,
      onSecondaryContainer: isBiliPink
          ? BiliColors.pinkSoftTextDark
          : primaryColor,
      surface: BiliColors.bgSurfaceDark,
      surfaceDim: BiliColors.bgPageDark,
      surfaceBright: BiliColors.bgCardDark,
      surfaceContainerLowest: BiliColors.bgPageDark,
      surfaceContainerLow: BiliColors.bgCardDark,
      surfaceContainer: BiliColors.bgCardDark,
      surfaceContainerHigh: BiliColors.bgSubtleDark,
      surfaceContainerHighest: BiliColors.bgSubtleDark,
      onSurface: BiliColors.text1Dark,
      onSurfaceVariant: BiliColors.text2Dark,
      outline: BiliColors.text3Dark,
      outlineVariant: BiliColors.lineDark,
      onInverseSurface: BiliColors.bgSubtleDark,
      surfaceTint: Colors.transparent,
    );
  }
}

extension BrightnessExt on Brightness {
  Brightness get reverse => isLight ? Brightness.dark : Brightness.light;

  bool get isLight => this == Brightness.light;

  bool get isDark => this == Brightness.dark;
}
