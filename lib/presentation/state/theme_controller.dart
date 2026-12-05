import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/theme_palette.dart';

export '../../domain/models/theme_palette.dart';

class ThemeController extends ChangeNotifier {
  ThemeController() {
    _loadSettings();
  }

  AppThemeMode _appThemeMode = AppThemeMode.dark;
  Color _seedColor = const Color(0xFF6C63FF);
  bool _isInitialized = false;

  AppThemeMode get appThemeMode => _appThemeMode;
  Color get seedColor => _seedColor;
  bool get isInitialized => _isInitialized;

  ThemeMode get flutterThemeMode {
    switch (_appThemeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.custom:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  /// Backward-compatible alias for MaterialApp.themeMode
  ThemeMode get themeMode => flutterThemeMode;

  static const String _keyAppThemeMode = 'app_theme_mode_v2';
  static const String _keySeedColor = 'app_seed_color';
  static const String _keyLegacyThemeMode = 'app_theme_mode';

  Future<void> initialize() async {
    await _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final appModeIndex = prefs.getInt(_keyAppThemeMode);
    if (appModeIndex != null && appModeIndex < AppThemeMode.values.length) {
      _appThemeMode = AppThemeMode.values[appModeIndex];
    } else {
      final legacyMode = prefs.getInt(_keyLegacyThemeMode);
      if (legacyMode != null && legacyMode < ThemeMode.values.length) {
        switch (ThemeMode.values[legacyMode]) {
          case ThemeMode.light:
            _appThemeMode = AppThemeMode.light;
            break;
          case ThemeMode.dark:
            _appThemeMode = AppThemeMode.dark;
            break;
          case ThemeMode.system:
            _appThemeMode = AppThemeMode.system;
            break;
        }
      }
    }

    final colorValue = prefs.getInt(_keySeedColor);
    if (colorValue != null) {
      _seedColor = Color(colorValue);
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setAppThemeMode(AppThemeMode mode) async {
    if (_appThemeMode == mode) return;
    _appThemeMode = mode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyAppThemeMode, mode.index);
  }

  /// Backward-compatible method
  Future<void> setThemeMode(ThemeMode mode) async {
    switch (mode) {
      case ThemeMode.light:
        await setAppThemeMode(AppThemeMode.light);
        break;
      case ThemeMode.dark:
        await setAppThemeMode(AppThemeMode.dark);
        break;
      case ThemeMode.system:
        await setAppThemeMode(AppThemeMode.system);
        break;
    }
  }

  Future<void> setSeedColor(Color color) async {
    if (_seedColor == color) return;
    _seedColor = color;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keySeedColor, color.toARGB32());
  }

  ThemeData buildThemeData(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
      primary: _seedColor,
      surface: isDark ? const Color(0xFF111520) : Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: isDark ? const Color(0xFF06080D) : const Color(0xFFF0F2F5),
      colorScheme: colorScheme,
      cardColor: isDark ? const Color(0xFF111520) : Colors.white,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? const Color(0xFF06080D) : const Color(0xFFF0F2F5),
        foregroundColor: isDark ? Colors.white : const Color(0xFF1A202C),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? const Color(0xFF161B28) : const Color(0xFF2D3748),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isDark ? Colors.white12 : Colors.black12,
          ),
        ),
      ),
    );
  }
}
