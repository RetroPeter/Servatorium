import 'package:material_ui/material_ui.dart';

/// Farben der Oberfläche (Entwurf G „Gerätebild“). Die App ist immer dunkel.
abstract final class Pal {
  static const ground = Color(0xFF0E1113);
  static const card = Color(0xFF161A1D);
  static const line = Color(0xFF2A3137);

  /// Rahmen des Gerätebilds und von Knöpfen
  static const frame = Color(0xFF47515A);
  static const text = Color(0xFFEEF1F3);
  static const muted = Color(0xFFA3ADB6);
  static const ok = Color(0xFF4FD6A0);
  static const okLine = Color(0xFF2F6B55);
  static const warn = Color(0xFFFFC857);
  static const bad = Color(0xFFFF6F61);

  /// Gerätefront: Gehäuse, Blenden oben und unten, Träger, sein Griff und das Schloss darin
  static const shell = Color(0xFF1A1F23);
  static const strip = Color(0xFF12161A);
  static const tray = Color(0xFF20262B);
  static const handle = Color(0xFF272E34);
  static const lock = Color(0xFF59646E);

  /// Senden und Empfangen im Netzwerk
  static const up = Color(0xFFFFA95A);
  static const down = Color(0xFF6FB1FF);
}

/// Schrift für Zahlen und Namen von Containern
const mono = 'IBM Plex Mono';

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    fontFamily: 'IBM Plex Sans',
    scaffoldBackgroundColor: Pal.ground,
    colorScheme: const ColorScheme.dark(
      primary: Pal.text,
      onPrimary: Pal.ground,
      // Ausgewähltes ist hell auf dunkel, wie der markierte Schacht
      secondaryContainer: Pal.text,
      onSecondaryContainer: Pal.ground,
      surface: Pal.card,
      onSurface: Pal.text,
      error: Pal.bad,
      outline: Pal.frame,
    ),
  );
  final field = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Pal.frame),
  );
  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: Pal.ground,
      foregroundColor: Pal.text,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    dividerColor: Pal.line,
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Pal.card,
      border: field,
      enabledBorder: field,
      focusedBorder: field.copyWith(borderSide: const BorderSide(color: Pal.text)),
      hintStyle: const TextStyle(color: Pal.muted),
      labelStyle: const TextStyle(color: Pal.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontFamily: 'IBM Plex Sans', fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        foregroundColor: Pal.text,
        side: const BorderSide(color: Pal.frame),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontFamily: 'IBM Plex Sans', fontSize: 14, fontWeight: FontWeight.w500),
      ),
    ),
  );
}
