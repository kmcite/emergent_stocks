import 'dart:async';

import 'package:emergent_stocks/utils/core.dart';
import 'package:emergent_stocks/utils/provider.dart';
import 'package:flutter/material.dart';
import 'package:shared_database/shared_database.dart';

final settingsProvider = provider((_) => SettingsManager());

class SettingsManager {
  SettingsManager() {
    unawaited(_loadTheme());
  }

  static const themeModeKey = 'EMERGENT_STOCK_THEME_MODE';
  static const themeManualKey = 'EMERGENT_STOCK_THEME_MANUAL_LAST';

  final themeMode = signal(ThemeMode.system);

  Future<void> _loadTheme() async {
    final state = await SharedDatabase.getPreference(themeModeKey);
    themeMode.state = _themeFromPref(state);
  }

  static ThemeMode _themeFromPref(String? value) => switch (value) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        'false' => ThemeMode.light,
        'true' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  static String _prefFromTheme(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.state = mode;
    if (mode != ThemeMode.system) {
      await SharedDatabase.setPreference(themeManualKey, _prefFromTheme(mode));
    }
    await SharedDatabase.setPreference(themeModeKey, _prefFromTheme(mode));
  }

  bool get followsSystem => themeMode() == ThemeMode.system;

  Future<void> setFollowSystem(bool follow) async {
    if (follow) {
      await setThemeMode(ThemeMode.system);
      return;
    }
    final manual =
        _themeFromPref(await SharedDatabase.getPreference(themeManualKey));
    await setThemeMode(
      manual == ThemeMode.dark ? ThemeMode.dark : ThemeMode.light,
    );
  }

  Future<void> setManualTheme(ThemeMode mode) async {
    if (mode == ThemeMode.system || followsSystem) return;
    await setThemeMode(mode);
  }
}