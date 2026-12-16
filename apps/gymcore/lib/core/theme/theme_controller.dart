import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import 'app_theme.dart';

class ThemeController extends ChangeNotifier {
  static const _modeKey = 'gymcore_theme_mode';
  static const _presetKey = 'gymcore_theme_preset';

  final AppDatabase database;

  ThemeController({required this.database});

  GymCoreThemeMode _mode = GymCoreThemeMode.dark;
  GymCoreThemePreset _preset = GymCoreThemePresets.gymMonster;

  GymCoreThemeMode get mode => _mode;
  GymCoreThemePreset get preset => _preset;

  ThemeMode get materialThemeMode {
    switch (_mode) {
      case GymCoreThemeMode.system:
        return ThemeMode.system;
      case GymCoreThemeMode.light:
        return ThemeMode.light;
      case GymCoreThemeMode.dark:
        return ThemeMode.dark;
    }
  }

  Future<void> load() async {
    final profile = await database.getGymProfile();

    if (profile != null) {
      _mode = GymCoreThemeMode.values.firstWhere(
        (value) => value.name == profile.themeMode,
        orElse: () => GymCoreThemeMode.dark,
      );
      _preset = GymCoreThemePresets.byId(profile.themePreset);
      notifyListeners();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final modeName = prefs.getString(_modeKey);
    final presetId = prefs.getString(_presetKey);

    _mode = GymCoreThemeMode.values.firstWhere(
      (value) => value.name == modeName,
      orElse: () => GymCoreThemeMode.dark,
    );
    _preset = GymCoreThemePresets.byId(
      presetId ?? GymCoreThemePresets.gymMonster.id,
    );
    notifyListeners();
  }

  Future<void> setMode(GymCoreThemeMode mode) async {
    _mode = mode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeKey, mode.name);

    await database.updateAppearance(
      themeMode: mode.name,
      themePreset: _preset.id,
    );
  }

  Future<void> setPreset(GymCoreThemePreset preset) async {
    _preset = preset;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_presetKey, preset.id);

    await database.updateAppearance(
      themeMode: _mode.name,
      themePreset: preset.id,
    );
  }
}
