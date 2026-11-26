import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeSettings {
  final ThemeMode themeMode;
  final bool reducedEffects;

  const ThemeSettings({
    this.themeMode = ThemeMode.system,
    this.reducedEffects = false,
  });

  ThemeSettings copyWith({
    ThemeMode? themeMode,
    bool? reducedEffects,
  }) {
    return ThemeSettings(
      themeMode: themeMode ?? this.themeMode,
      reducedEffects: reducedEffects ?? this.reducedEffects,
    );
  }
}

final themeSettingsProvider = StateNotifierProvider<ThemeSettingsNotifier, ThemeSettings>((ref) {
  return ThemeSettingsNotifier();
});

class ThemeSettingsNotifier extends StateNotifier<ThemeSettings> {
  static const String _modeKey = 'wordly_theme_mode';
  static const String _reducedKey = 'wordly_reduced_effects';

  ThemeSettingsNotifier() : super(const ThemeSettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final modeIndex = prefs.getInt(_modeKey);
      final reduced = prefs.getBool(_reducedKey) ?? false;
      ThemeMode mode = ThemeMode.system;
      if (modeIndex != null && modeIndex >= 0 && modeIndex < ThemeMode.values.length) {
        mode = ThemeMode.values[modeIndex];
      }
      state = ThemeSettings(themeMode: mode, reducedEffects: reduced);
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_modeKey, mode.index);
    } catch (_) {}
  }

  Future<void> setReducedEffects(bool reduced) async {
    state = state.copyWith(reducedEffects: reduced);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_reducedKey, reduced);
    } catch (_) {}
  }
}
