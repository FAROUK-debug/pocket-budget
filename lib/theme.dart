import 'package:material_ui/material_ui.dart';

/// The blue of the doors in Sidi Bou Said.
const doorBlue = Color(0xFF14508C);

/// The same blue, darker, for the header in dark mode.
const nightBlue = Color(0xFF0F3A66);

ThemeData buildTheme(Brightness brightness) => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: doorBlue,
    brightness: brightness,
  ),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
  ),
);
