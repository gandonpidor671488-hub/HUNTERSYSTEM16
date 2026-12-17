import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SysColors {
  static const Color bg = Color(0xFF04070D);
  static const Color blue = Color(0xFF3FA9F5);
  static const Color blueDim = Color(0xFF2A6FA3);
  static const Color cyan = Color(0xFF7FD6FF);
  static const Color text = Color(0xFFE3F4FF);
  static const Color textDim = Color(0xFF8FB4D1);
  static const Color red = Color(0xFFFF3B47);
}

TextStyle sysText({
  double size = 15,
  Color color = SysColors.text,
  bool bold = false,
  double glow = 8,
  double spacing = 0.6,
  double? height,
}) {
  return TextStyle(
    fontFamily: 'Play',
    fontSize: size,
    color: color,
    fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
    letterSpacing: spacing,
    height: height,
    shadows: glow > 0
        ? <Shadow>[Shadow(color: color.withOpacity(0.7), blurRadius: glow)]
        : const <Shadow>[],
  );
}

double clamp01(double v) => v < 0 ? 0.0 : (v > 1 ? 1.0 : v);

void playSfx(bool on, {bool strong = false}) {
  if (!on) return;
  SystemSound.play(SystemSoundType.click);
  if (strong) {
    HapticFeedback.mediumImpact();
  } else {
    HapticFeedback.selectionClick();
  }
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: c, width: w),
      );
  return base.copyWith(
    scaffoldBackgroundColor: SysColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: SysColors.blue,
      secondary: SysColors.cyan,
      surface: Color(0xFF07121F),
      error: SysColors.red,
      onSurface: SysColors.text,
    ),
    textTheme: base.textTheme.apply(
      fontFamily: 'Play',
      bodyColor: SysColors.text,
      displayColor: SysColors.text,
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      labelStyle: sysText(size: 14, color: SysColors.textDim, glow: 0),
      floatingLabelStyle: sysText(size: 14, color: SysColors.blue, glow: 0),
      enabledBorder: border(SysColors.blue.withOpacity(0.5), 1),
      focusedBorder: border(SysColors.blue, 1.5),
      border: border(SysColors.blue.withOpacity(0.5), 1),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: SysColors.blue,
      selectionHandleColor: SysColors.blue,
    ),
  );
}
