import 'package:flutter/material.dart';

enum GymCoreThemeMode {
  system,
  light,
  dark,
}

class GymCoreThemePreset {
  final String id;
  final String name;
  final String description;
  final Color seedColor;

  const GymCoreThemePreset({
    required this.id,
    required this.name,
    required this.description,
    required this.seedColor,
  });
}

abstract final class GymCoreThemePresets {
  static const gymMonster = GymCoreThemePreset(
    id: 'gym_monster',
    name: 'Gym Monster',
    description: 'Negro + verde, identidad del gimnasio.',
    seedColor: Color(0xFF39D353),
  );

  static const emerald = GymCoreThemePreset(
    id: 'emerald',
    name: 'Esmeralda',
    description: 'Verde profundo con apariencia premium.',
    seedColor: Color(0xFF00A86B),
  );

  static const lime = GymCoreThemePreset(
    id: 'lime',
    name: 'Lima Energy',
    description: 'Verde brillante y deportivo.',
    seedColor: Color(0xFF76FF03),
  );

  static const red = GymCoreThemePreset(
    id: 'red',
    name: 'Power Red',
    description: 'Rojo intenso para gimnasios agresivos.',
    seedColor: Color(0xFFE63946),
  );

  static const blue = GymCoreThemePreset(
    id: 'blue',
    name: 'Steel Blue',
    description: 'Azul frío con estilo tecnológico.',
    seedColor: Color(0xFF3D8BFF),
  );

  static const purple = GymCoreThemePreset(
    id: 'purple',
    name: 'Neon Purple',
    description: 'Morado moderno con carácter.',
    seedColor: Color(0xFFA855F7),
  );

  static const orange = GymCoreThemePreset(
    id: 'orange',
    name: 'Burn Orange',
    description: 'Naranja energético y deportivo.',
    seedColor: Color(0xFFFF7A00),
  );

  static const List<GymCoreThemePreset> all = [
    gymMonster,
    emerald,
    lime,
    red,
    blue,
    purple,
    orange,
  ];

  static GymCoreThemePreset byId(String id) {
    return all.firstWhere(
      (preset) => preset.id == id,
      orElse: () => gymMonster,
    );
  }
}

class AppTheme {
  static ThemeData build({
    required Brightness brightness,
    required Color seedColor,
  }) {
    final dark = brightness == Brightness.dark;

    // IMPORTANT:
    // Surfaces are intentionally neutral. The selected preset is used
    // only as the accent color, so a green theme does not make every
    // card permanently green.
    final background = dark
        ? const Color(0xFF09090B)
        : const Color(0xFFF5F5F6);

    final surface = dark
        ? const Color(0xFF141416)
        : const Color(0xFFFFFFFF);

    final surfaceSoft = dark
        ? const Color(0xFF1C1C20)
        : const Color(0xFFF0F0F2);

    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
      surface: surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: surface,
      dividerColor: dark ? Colors.white12 : Colors.black12,
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: seedColor.withAlpha(dark ? 52 : 34),
      ),
      navigationDrawerTheme: NavigationDrawerThemeData(
        backgroundColor: surface,
        indicatorColor: seedColor.withAlpha(dark ? 52 : 34),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: dark ? Colors.white10 : Colors.black12,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceSoft,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: dark ? Colors.white10 : Colors.black12,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: scheme.primary,
            width: 1.4,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: scheme.onSurface,
      ),
    );
  }

  static Color surface(BuildContext context) {
    return Theme.of(context).colorScheme.surface;
  }

  static Color surfaceSoft(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1C1C20)
        : const Color(0xFFF0F0F2);
  }

  static Color border(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white10
        : Colors.black12;
  }

  static Color mutedText(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white60
        : Colors.black54;
  }

  static Color faintText(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white38
        : Colors.black38;
  }
}
