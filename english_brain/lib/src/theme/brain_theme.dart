import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class BrainColors {
  static const cream = Color(0xFFFFF7EA);
  static const sky = Color(0xFFE5F6FF);
  static const lavender = Color(0xFFF4E8FF);
  static const aqua = Color(0xFF38C7E8);
  static const aquaDeep = Color(0xFF087DB3);
  static const green = Color(0xFF20AD78);
  static const violet = Color(0xFF7657E8);
  static const coral = Color(0xFFFF6B4A);
  static const ink = Color(0xFF18223A);
  static const gray = Color(0xFF6F7890);
  static const night = Color(0xFF171C3D);
}

class BrainPalette extends ThemeExtension<BrainPalette> {
  const BrainPalette({
    required this.backgroundTop,
    required this.backgroundMid,
    required this.backgroundBottom,
    required this.panel,
    required this.panelStrong,
    required this.panelBorder,
    required this.tile,
    required this.dock,
    required this.dockIdle,
    required this.primaryText,
    required this.secondaryText,
    required this.button,
    required this.buttonText,
    required this.aqua,
    required this.green,
    required this.violet,
    required this.glow,
    required this.ringBase,
  });

  final Color backgroundTop;
  final Color backgroundMid;
  final Color backgroundBottom;
  final Color panel;
  final Color panelStrong;
  final Color panelBorder;
  final Color tile;
  final Color dock;
  final Color dockIdle;
  final Color primaryText;
  final Color secondaryText;
  final Color button;
  final Color buttonText;
  final Color aqua;
  final Color green;
  final Color violet;
  final Color glow;
  final Color ringBase;

  // Warm liquid-glass light theme.
  static const light = BrainPalette(
    backgroundTop: BrainColors.cream,
    backgroundMid: BrainColors.sky,
    backgroundBottom: BrainColors.lavender,
    panel: Color(0xA8FFFFFF),
    panelStrong: Color(0xF7FFFFFF),
    panelBorder: Color(0xD9FFFFFF),
    tile: Color(0xB3FFFFFF),
    dock: Color(0xC2FFFFFF),
    dockIdle: Color(0x73FFFFFF),
    primaryText: BrainColors.ink,
    secondaryText: BrainColors.gray,
    button: BrainColors.coral,
    buttonText: Colors.white,
    aqua: BrainColors.aquaDeep,
    green: BrainColors.green,
    violet: BrainColors.violet,
    glow: Color(0x38FF6B4A),
    ringBase: Color(0xBDFFFFFF),
  );

  static const dark = BrainPalette(
    backgroundTop: Color(0xFF1F2A65),
    backgroundMid: Color(0xFF006174),
    backgroundBottom: Color(0xFF4B236F),
    panel: Color(0x2EFFFFFF),
    panelStrong: Color(0x42FFFFFF),
    panelBorder: Color(0x52FFFFFF),
    tile: Color(0x33FFFFFF),
    dock: Color(0x45FFFFFF),
    dockIdle: Color(0x26FFFFFF),
    primaryText: Color(0xFFFFFCF4),
    secondaryText: Color(0xFFD1D7EA),
    button: BrainColors.coral,
    buttonText: Colors.white,
    aqua: Color(0xFF65D8FF),
    green: Color(0xFF72E7A9),
    violet: Color(0xFFC2A5FF),
    glow: Color(0x59FF6B4A),
    ringBase: Color(0x33FFFFFF),
  );

  @override
  BrainPalette copyWith({
    Color? backgroundTop,
    Color? backgroundMid,
    Color? backgroundBottom,
    Color? panel,
    Color? panelStrong,
    Color? panelBorder,
    Color? tile,
    Color? dock,
    Color? dockIdle,
    Color? primaryText,
    Color? secondaryText,
    Color? button,
    Color? buttonText,
    Color? aqua,
    Color? green,
    Color? violet,
    Color? glow,
    Color? ringBase,
  }) {
    return BrainPalette(
      backgroundTop: backgroundTop ?? this.backgroundTop,
      backgroundMid: backgroundMid ?? this.backgroundMid,
      backgroundBottom: backgroundBottom ?? this.backgroundBottom,
      panel: panel ?? this.panel,
      panelStrong: panelStrong ?? this.panelStrong,
      panelBorder: panelBorder ?? this.panelBorder,
      tile: tile ?? this.tile,
      dock: dock ?? this.dock,
      dockIdle: dockIdle ?? this.dockIdle,
      primaryText: primaryText ?? this.primaryText,
      secondaryText: secondaryText ?? this.secondaryText,
      button: button ?? this.button,
      buttonText: buttonText ?? this.buttonText,
      aqua: aqua ?? this.aqua,
      green: green ?? this.green,
      violet: violet ?? this.violet,
      glow: glow ?? this.glow,
      ringBase: ringBase ?? this.ringBase,
    );
  }

  @override
  BrainPalette lerp(ThemeExtension<BrainPalette>? other, double t) {
    if (other is! BrainPalette) {
      return this;
    }
    Color blend(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return BrainPalette(
      backgroundTop: blend(backgroundTop, other.backgroundTop),
      backgroundMid: blend(backgroundMid, other.backgroundMid),
      backgroundBottom: blend(backgroundBottom, other.backgroundBottom),
      panel: blend(panel, other.panel),
      panelStrong: blend(panelStrong, other.panelStrong),
      panelBorder: blend(panelBorder, other.panelBorder),
      tile: blend(tile, other.tile),
      dock: blend(dock, other.dock),
      dockIdle: blend(dockIdle, other.dockIdle),
      primaryText: blend(primaryText, other.primaryText),
      secondaryText: blend(secondaryText, other.secondaryText),
      button: blend(button, other.button),
      buttonText: blend(buttonText, other.buttonText),
      aqua: blend(aqua, other.aqua),
      green: blend(green, other.green),
      violet: blend(violet, other.violet),
      glow: blend(glow, other.glow),
      ringBase: blend(ringBase, other.ringBase),
    );
  }
}

BrainPalette brainPalette(BuildContext context) {
  return Theme.of(context).extension<BrainPalette>()!;
}

ThemeData buildBrainTheme(Brightness brightness) {
  final palette = brightness == Brightness.dark
      ? BrainPalette.dark
      : BrainPalette.light;
  final textTheme = TextTheme(
    displaySmall: TextStyle(
      fontSize: 32,
      height: 1.04,
      fontWeight: FontWeight.w800,
      letterSpacing: 0,
      color: palette.primaryText,
    ),
    headlineMedium: TextStyle(
      fontSize: 26,
      height: 1.08,
      fontWeight: FontWeight.w800,
      letterSpacing: 0,
      color: palette.primaryText,
    ),
    titleLarge: TextStyle(
      fontSize: 20,
      height: 1.2,
      fontWeight: FontWeight.w800,
      letterSpacing: 0,
      color: palette.primaryText,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      height: 1.25,
      fontWeight: FontWeight.w700,
      color: palette.primaryText,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      height: 1.45,
      color: palette.primaryText,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 1.4,
      fontWeight: FontWeight.w500,
      color: palette.secondaryText,
    ),
    labelLarge: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: palette.backgroundTop,
    extensions: <ThemeExtension<dynamic>>[palette],
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.aqua,
      brightness: brightness,
      primary: palette.button,
      secondary: palette.violet,
      tertiary: palette.green,
      surface: palette.panelStrong,
    ),
    textTheme: textTheme,
    fontFamily: '.SF UI Text',
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: brightness,
      primaryColor: palette.aqua,
      textTheme: CupertinoTextThemeData(primaryColor: palette.primaryText),
    ),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: TextStyle(color: palette.secondaryText),
      iconColor: palette.secondaryText,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? palette.button
            : palette.secondaryText,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? palette.button.withValues(alpha: 0.35)
            : palette.tile,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.button,
        foregroundColor: palette.buttonText,
        disabledBackgroundColor: palette.tile,
        disabledForegroundColor: palette.secondaryText,
        minimumSize: const Size(56, 54),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.primaryText,
        backgroundColor: palette.tile,
        side: BorderSide(color: palette.panelBorder),
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: palette.primaryText,
        backgroundColor: palette.tile,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: palette.tile,
      selectedColor: palette.aqua.withValues(alpha: 0.2),
      labelStyle: TextStyle(color: palette.primaryText),
      secondaryLabelStyle: TextStyle(
        color: palette.aqua,
        fontWeight: FontWeight.w800,
      ),
      side: BorderSide(color: palette.panelBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
