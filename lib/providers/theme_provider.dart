import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final themeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(() {
  return ThemeNotifier();
});

class ThemeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';
  SharedPreferences? _prefs;

  @override
  ThemeMode build() {
    _loadPrefs();
    return ThemeMode.system; // Initial fallback
  }

  Future<void> _loadPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    final savedMode = _prefs?.getString(_key);
    if (savedMode != null) {
      if (savedMode == 'dark') state = ThemeMode.dark;
      if (savedMode == 'light') state = ThemeMode.light;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs?.setString(_key, mode == ThemeMode.dark ? 'dark' : (mode == ThemeMode.light ? 'light' : 'system'));
  }
}
