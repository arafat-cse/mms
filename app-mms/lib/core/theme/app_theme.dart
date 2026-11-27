import 'package:flutter/material.dart';

/// Website colours: primary #003366, secondary #006699; green ok, amber warning, red problem.
class AppColors {
  AppColors._();

  static const primary = Color(0xFF003366);
  static const secondary = Color(0xFF006699);
  static const green = Color(0xFF16A34A);
  static const amber = Color(0xFFD97706);
  static const red = Color(0xFFDC2626);
  static const gray = Color(0xFF64748B);
  static const slot = Color(0xFFFACC15);
}

enum Tone { green, red, amber, gray, blue }

Tone toneFrom(String? value) => switch (value) {
      'green' => Tone.green,
      'red' => Tone.red,
      'amber' => Tone.amber,
      'blue' => Tone.blue,
      _ => Tone.gray,
    };

extension ToneColors on Tone {
  Color get color => switch (this) {
        Tone.green => AppColors.green,
        Tone.red => AppColors.red,
        Tone.amber => AppColors.amber,
        Tone.blue => AppColors.secondary,
        Tone.gray => AppColors.gray,
      };

  Color background(Brightness brightness) =>
      color.withValues(alpha: brightness == Brightness.dark ? 0.25 : 0.12);
}

class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      secondary: AppColors.secondary,
      brightness: brightness,
    ).copyWith(primary: brightness == Brightness.light ? AppColors.primary : null);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: brightness == Brightness.light ? AppColors.primary : null,
        foregroundColor: brightness == Brightness.light ? Colors.white : null,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
      cardTheme: const CardThemeData(margin: EdgeInsets.zero, clipBehavior: Clip.antiAlias),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(64, 44)),
      ),
    );
  }
}
