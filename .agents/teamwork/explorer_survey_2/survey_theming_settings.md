# Architecture & State Survey: Theming & Wallpaper Settings Persistence (R5 & R4)

**Survey Date**: October 15, 2026  
**Investigator**: explorer_survey_2  
**Target Codebase**: `C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App`  
**Milestone Focus**: Requirements R5 (Advanced Theming & Persisted Wallpaper Settings) and R4 (Data Controllers & Navigation)

---

## 1. Executive Summary

A comprehensive forensic survey of the state architecture, theming pipeline, and settings persistence in `HD_Background_Wallpaper_App` was conducted to establish the exact technical baseline for implementing Requirement 5 (**Advanced Theming & Persisted Wallpaper Custom Settings**) and Requirement 4 (**Centralized Categories Hub & Homepage UI/UX Optimization**).

### Core Findings:
1. **Theming Architecture**:
   - `ThemeController` is minimal (55 lines) and supports only standard Flutter `ThemeMode` (`system`, `light`, `dark`) with a single seed color.
   - **Crucial Architectural Defect**: Nearly every UI screen (`HomeShellScreen`, `CategoryWallpapersScreen`, `WallpaperDetailScreen`, and `WallpaperCard`) hardcodes dark background hex values (`0xFF06080D`, `0xFF111520`, `0xFF0C101A`) and a hardcoded purple accent (`0xFF6C63FF`). Switching `ThemeMode` to Light or selecting alternative accent colors in `SettingsTab` leaves the app predominantly dark and ignores user accent selections across major navigation and action widgets.
   - **Missing Requirement**: R5 requires support for **Light, Dark, System, and Custom** theme modes with user-configurable accent palettes. No `Custom` theme mode or custom palette engine currently exists.
   - **Deprecated Code**: `Color.value` is used for integer persistence in `ThemeController`, which triggers deprecation warnings in modern Flutter/Dart SDKs (`toARGB32()` is the modern standard).

2. **Settings Implementation**:
   - `WallpaperSettingsController` is **completely missing**.
   - `SettingsTab` displays placeholder switch controls (`High Quality Downloads`, `Auto-save to Gallery`) with empty dummy callbacks `onChanged: (val) {}`.
   - Grid density is currently represented as an unpersisted, ephemeral boolean `_compactGrid` inside `WallpaperController`.
   - None of the required settings—**Grid Column Density**, **Download Quality**, **Default Launch Tab**, **Auto-save to Gallery**, or **Cache Management Controls**—are implemented or persisted.

3. **Dependencies & State Management**:
   - `pubspec.yaml` contains `shared_preferences: ^2.3.2`, `http: ^1.2.2`, `image_picker: ^1.1.2`, and `cupertino_icons: ^1.0.8`.
   - The application relies on native Flutter `ChangeNotifier` and `ListenableBuilder` with constructor dependency injection.
   - **Architectural Verdict**: Introducing heavy third-party state libraries (such as Riverpod, Bloc, or GetX) is strongly discouraged. Pure Flutter `ChangeNotifier` + `ListenableBuilder` is already the established pattern throughout the codebase, requires zero new external dependencies, introduces zero runtime overhead, and is completely testable via standard `flutter_test`.
   - For cache management, `path_provider` is recommended if disk-level temp cache calculation is needed, or Flutter's `PaintingBinding.instance.imageCache` handles in-memory decoding.

---

## 2. Existing Theming System Inspection

### 2.1 `ThemeController` Implementation (`lib/presentation/state/theme_controller.dart`)
The existing controller is structured as follows:
```dart
class ThemeController extends ChangeNotifier {
  ThemeController() {
    _loadSettings();
  }

  ThemeMode _themeMode = ThemeMode.dark;
  Color _seedColor = const Color(0xFF6C63FF);
  bool _isInitialized = false;

  ThemeMode get themeMode => _themeMode;
  Color get seedColor => _seedColor;
  bool get isInitialized => _isInitialized;

  static const String _keyThemeMode = 'app_theme_mode';
  static const String _keySeedColor = 'app_seed_color';
  // ...
}
```

#### Deficiencies Identified:
1. **Unawaited Constructor Load**: `_loadSettings()` is called asynchronously inside the constructor without an awaited `initialize()` method. In `main.dart`, `final themeController = ThemeController();` is instantiated but not awaited. While `HDWallpaperStudioApp` guards on `!themeController.isInitialized`, an explicit `Future<void> initialize()` method standardizes lifecycle parity with `WallpaperController`.
2. **Missing `Custom` Theme Mode**: Flutter's `ThemeMode` enum only supports `system`, `light`, and `dark`. To support R5's requirement for a "Custom" theme (e.g., Pure AMOLED Black, Midnight Cyberpunk, or user-selected background/accent pairings), a domain-level `AppThemeMode` enum is required.
3. **Deprecated `Color.value`**:
   - Line 52: `await prefs.setInt(_keySeedColor, color.value);`
   - In modern Flutter SDKs, `Color.value` is deprecated. Serialization should use `color.toARGB32()`.

### 2.2 Root Theme Wiring (`lib/main.dart`)
In `main.dart`, `ThemeData` is constructed using `ColorScheme.fromSeed`:
- Light Theme:
  - `scaffoldBackgroundColor: const Color(0xFFF0F2F5)`
  - `colorScheme: ColorScheme.fromSeed(seedColor: seedColor, brightness: Brightness.light, surface: Colors.white)`
- Dark Theme:
  - `scaffoldBackgroundColor: const Color(0xFF06080D)`
  - `colorScheme: ColorScheme.fromSeed(seedColor: seedColor, brightness: Brightness.dark, surface: const Color(0xFF111520))`

### 2.3 Hardcoded Color Inventory Across UI Screens
While `main.dart` configures light and dark themes, the screen widgets hardcode dark theme colors directly in widget properties:

| File Path | Line(s) | Hardcoded Color Code | Description |
|---|---|---|---|
| `lib/presentation/screens/home_shell_screen.dart` | 195 | `const Color(0xFF06080D)` | Scaffold background |
| `lib/presentation/screens/home_shell_screen.dart` | 197 | `const Color(0xFF06080D)` | AppBar background |
| `lib/presentation/screens/home_shell_screen.dart` | 280 | `const Color(0xFF0B0E17)` | NavigationRail background |
| `lib/presentation/screens/home_shell_screen.dart` | 345 | `const Color(0xFF0C101A)` | NavigationBar background |
| `lib/presentation/screens/home_shell_screen.dart` | 417 | `const Color(0xFF6C63FF)` | `activeAccent` variable |
| `lib/presentation/screens/home_shell_screen.dart` | 463 | `const Color(0xFF111520)` | Search bar fill color |
| `lib/presentation/screens/home_shell_screen.dart` | 269 | `const Color(0xFF6C63FF)` | Back-to-Top FloatingActionButton background |
| `lib/presentation/screens/home_shell_screen.dart` | 816 | `const Color(0xFF6C63FF)` | New Folder button background |
| `lib/presentation/screens/home_shell_screen.dart` | 859, 920, 964 | `const Color(0xFF111520)` | Empty state and folder card containers |
| `lib/presentation/screens/category_wallpapers_screen.dart` | 101, 112 | `const Color(0xFF06080D)` | Scaffold and AppBar background |
| `lib/presentation/screens/category_wallpapers_screen.dart` | 105 | `const Color(0xFF6C63FF)` | FloatingActionButton background |
| `lib/presentation/screens/category_wallpapers_screen.dart` | 168 | `const Color(0xFF111520)` | Search bar fill color |
| `lib/presentation/screens/wallpaper_detail_screen.dart` | 79, 173 | `const Color(0xFF111520)` | Modal bottom sheet background |
| `lib/presentation/screens/wallpaper_detail_screen.dart` | 331 | `const Color(0xFF06080D)` | Detail screen scaffold background |
| `lib/presentation/screens/wallpaper_detail_screen.dart` | 610 | `const Color(0xFF6C63FF)` | "Set Wallpaper" button background |
| `lib/presentation/widgets/wallpaper_card.dart` | 128 | `const Color(0xFF111520)` | Wallpaper card background |

**Impact**: When a user selects `ThemeMode.light` in settings, the scaffold background, navigation bars, app bars, and dialogs remain pitch black, resulting in jarring visual inconsistencies and unreadable dark-on-dark UI.

### 2.4 Existing Accent Color Options (`lib/presentation/screens/settings_tab.dart`)
Currently, `SettingsTab` provides only 4 static color choices:
- `0xFF6C63FF` (Purple)
- `0xFF00E5FF` (Cyan)
- `0xFFFF4757` (Red)
- `0xFF2ECC71` (Green)

R5 mandates a user-configurable accent palette system. The palette selection should offer an expanded curated collection of designer palettes and support custom color configurations.

---

## 3. Existing Settings & Persistence Inspection

### 3.1 Gap Analysis Against Requirement 5

| Setting Feature | Status in Current Code | Required Behavior (R5) |
|---|---|---|
| **WallpaperSettingsController** | **Missing** (Not created) | Dedicated controller managing settings state, listeners, and persistence. |
| **Grid Column Density** | Ephemeral bool `_compactGrid` in `WallpaperController` (resets on restart) | Persisted setting (`standard`, `compact`, `spacious`) with responsive grid adaptation. |
| **Download Quality** | Missing (Placeholder switch with empty callback) | Persisted setting (`standard` 1080p, `high` 2K QHD, `ultra` 4K UHD) controlling download resolution. |
| **Default Launch Tab** | Missing (Hardcoded index 0) | Persisted setting allowing user to choose launch tab (Explore, Categories, Cloud 4K, Collections). |
| **Auto-save to Gallery** | Missing (Placeholder switch with empty callback) | Persisted boolean setting: when enabled, applying a wallpaper automatically saves a copy to the device gallery. |
| **Cache Management Controls** | Missing | Real-time cache calculation (in MB), visual badge, and functional "Clear Cache" button. |

### 3.2 SharedPreferences Integration Pattern in Codebase
The existing `CollectionsStorageService` (`lib/data/services/collections_storage_service.dart`) provides a solid precedent for persistence:
- Uses `SharedPreferences.getInstance()`.
- Serializes simple collections as JSON strings (`jsonEncode` / `jsonDecode`) and sets as string lists (`prefs.setStringList`).
- Uses versioned keys (`favorites_set_v2`, `custom_collections_v2`, `gallery_paths_v2`).

This same clean, asynchronous pattern should be adopted for `WallpaperSettingsController`.

---

## 4. Dependencies & State Management Architecture

### 4.1 `pubspec.yaml` Audit
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  shared_preferences: ^2.3.2
  http: ^1.2.2
  image_picker: ^1.1.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
```

### 4.2 State Management Framework Evaluation

| Strategy | Pros | Cons | Recommendation |
|---|---|---|---|
| **Flutter Native (`ChangeNotifier` + `ListenableBuilder`)** | Already used throughout the app (`WallpaperController`, `ThemeController`). Zero added dependencies. Fast, minimal boilerplate, zero migration risk. | Requires passing controllers down the tree or via `InheritedWidget`. | **RECOMMENDED (Primary)** |
| **Provider (`provider: ^6.1.2`)** | Simplifies dependency injection without passing constructors. Clean `context.watch<T>()`. | Adds a dependency; requires wrapping app root in `MultiProvider`. | **Optional / Acceptable** |
| **Riverpod / Bloc / GetX** | Advanced state isolation. | Massive breaking changes. Requires rewriting all 16 existing files, breaking current tests, and introducing high regression risk. | **REJECTED** |

### 4.3 Recommended Package Additions
1. **`path_provider: ^2.1.5`**:
   - Enables accessing the device's temporary cache directory (`getTemporaryDirectory()`) to calculate real cache file sizes and purge downloaded cloud wallpaper caches during cache management operations.
2. **`flutter_launcher_icons: ^0.14.3`** (under `dev_dependencies`):
   - Required by Requirement R2 for custom app icon generation.

---

## 5. Architectural Blueprints for Full R5 Modernization

### 5.1 Enums & Domain Models

```dart
// lib/domain/models/theme_palette.dart

enum AppThemeMode {
  system,
  light,
  dark,
  custom,
}

class AccentPaletteOption {
  const AccentPaletteOption({
    required this.name,
    required this.primaryColor,
    required this.secondaryColor,
    required this.previewHex,
  });

  final String name;
  final Color primaryColor;
  final Color secondaryColor;
  final String previewHex;

  static const List<AccentPaletteOption> presets = <AccentPaletteOption>[
    AccentPaletteOption(
      name: 'Electric Violet',
      primaryColor: Color(0xFF6C63FF),
      secondaryColor: Color(0xFF00E5FF),
      previewHex: '#6C63FF',
    ),
    AccentPaletteOption(
      name: 'Cyber Cyan',
      primaryColor: Color(0xFF00E5FF),
      secondaryColor: Color(0xFF6C63FF),
      previewHex: '#00E5FF',
    ),
    AccentPaletteOption(
      name: 'Neon Crimson',
      primaryColor: Color(0xFFFF4757),
      secondaryColor: Color(0xFFFFA502),
      previewHex: '#FF4757',
    ),
    AccentPaletteOption(
      name: 'Emerald Aurora',
      primaryColor: Color(0xFF2ECC71),
      secondaryColor: Color(0xFF00E5FF),
      previewHex: '#2ECC71',
    ),
    AccentPaletteOption(
      name: 'Solar Amber',
      primaryColor: Color(0xFFFFA801),
      secondaryColor: Color(0xFFFF4757),
      previewHex: '#FFA801',
    ),
    AccentPaletteOption(
      name: 'Midnight Rose',
      primaryColor: Color(0xFFFF7597),
      secondaryColor: Color(0xFF6C63FF),
      previewHex: '#FF7597',
    ),
    AccentPaletteOption(
      name: 'Pure Monochrome',
      primaryColor: Color(0xFFFFFFFF),
      secondaryColor: Color(0xFFA0AAB8),
      previewHex: '#FFFFFF',
    ),
  ];
}
```

```dart
// lib/domain/models/wallpaper_settings_models.dart

enum GridDensity {
  standard,
  compact,
  spacious;

  int columnsForWidth(double width) {
    switch (this) {
      case GridDensity.spacious:
        if (width >= 1100) return 4;
        if (width >= 820) return 3;
        if (width >= 560) return 2;
        return 2;
      case GridDensity.standard:
        if (width >= 1100) return 5;
        if (width >= 820) return 4;
        if (width >= 560) return 3;
        return 2;
      case GridDensity.compact:
        if (width >= 1100) return 6;
        if (width >= 820) return 5;
        if (width >= 560) return 4;
        return 3;
    }
  }
}

enum DownloadQuality {
  standard('Standard HD (1080p)', 'Balanced speed and quality'),
  high('QHD (2K)', 'Optimal for high-density phone screens'),
  ultra('4K UHD (2160p)', 'Maximum uncompressed master resolution');

  const DownloadQuality(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

enum LaunchTab {
  explore(0, 'Explore'),
  categories(1, 'Categories'),
  cloud(2, 'Cloud 4K'),
  collections(3, 'Collections');

  const LaunchTab(this.index, this.label);
  final int index;
  final String label;
}
```

---

### 5.2 Upgraded `ThemeController` Design

```dart
// lib/presentation/state/theme_controller.dart

class ThemeController extends ChangeNotifier {
  AppThemeMode _appThemeMode = AppThemeMode.dark;
  Color _seedColor = const Color(0xFF6C63FF);
  Color _customSurfaceColor = const Color(0xFF0F1420);
  Color _customBackgroundColor = const Color(0xFF07090E);
  bool _isInitialized = false;

  AppThemeMode get appThemeMode => _appThemeMode;
  Color get seedColor => _seedColor;
  Color get customSurfaceColor => _customSurfaceColor;
  Color get customBackgroundColor => _customBackgroundColor;
  bool get isInitialized => _isInitialized;

  ThemeMode get flutterThemeMode {
    switch (_appThemeMode) {
      case AppThemeMode.system:
        return ThemeMode.system;
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
      case AppThemeMode.custom:
        return ThemeMode.dark;
    }
  }

  static const String _keyAppThemeMode = 'app_theme_mode_v2';
  static const String _keySeedColor = 'app_seed_color_v2';
  static const String _keyCustomSurface = 'app_custom_surface_v2';
  static const String _keyCustomBg = 'app_custom_bg_v2';

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    final modeIndex = prefs.getInt(_keyAppThemeMode);
    if (modeIndex != null && modeIndex < AppThemeMode.values.length) {
      _appThemeMode = AppThemeMode.values[modeIndex];
    } else {
      // Legacy fallback
      final legacyIndex = prefs.getInt('app_theme_mode');
      if (legacyIndex != null && legacyIndex < ThemeMode.values.length) {
        _appThemeMode = AppThemeMode.values[legacyIndex];
      }
    }

    final seedVal = prefs.getInt(_keySeedColor);
    if (seedVal != null) {
      _seedColor = Color(seedVal);
    }

    final surfVal = prefs.getInt(_keyCustomSurface);
    if (surfVal != null) {
      _customSurfaceColor = Color(surfVal);
    }

    final bgVal = prefs.getInt(_keyCustomBg);
    if (bgVal != null) {
      _customBackgroundColor = Color(bgVal);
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

  Future<void> setSeedColor(Color color) async {
    if (_seedColor == color) return;
    _seedColor = color;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keySeedColor, color.toARGB32());
  }

  Future<void> setCustomTheme({
    required Color backgroundColor,
    required Color surfaceColor,
    required Color accentColor,
  }) async {
    _appThemeMode = AppThemeMode.custom;
    _customBackgroundColor = backgroundColor;
    _customSurfaceColor = surfaceColor;
    _seedColor = accentColor;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyAppThemeMode, AppThemeMode.custom.index);
    await prefs.setInt(_keySeedColor, accentColor.toARGB32());
    await prefs.setInt(_keyCustomSurface, surfaceColor.toARGB32());
    await prefs.setInt(_keyCustomBg, backgroundColor.toARGB32());
  }

  ThemeData buildThemeData(Brightness brightness) {
    final isCustom = _appThemeMode == AppThemeMode.custom;
    final scaffoldBg = isCustom
        ? _customBackgroundColor
        : (brightness == Brightness.dark ? const Color(0xFF06080D) : const Color(0xFFF0F2F5));
    final surfaceColor = isCustom
        ? _customSurfaceColor
        : (brightness == Brightness.dark ? const Color(0xFF111520) : Colors.white);

    final scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
      primary: _seedColor,
      surface: surfaceColor,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: scaffoldBg,
      colorScheme: scheme,
      cardColor: surfaceColor,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: scheme.onSurface),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceColor,
        contentTextStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
    );
  }
}
```

---

### 5.3 Dedicated `WallpaperSettingsController` Design

```dart
// lib/presentation/state/wallpaper_settings_controller.dart

class WallpaperSettingsController extends ChangeNotifier {
  WallpaperSettingsController({
    SharedPreferences? prefs,
  }) : _prefs = prefs;

  SharedPreferences? _prefs;

  GridDensity _gridDensity = GridDensity.standard;
  DownloadQuality _downloadQuality = DownloadQuality.ultra;
  LaunchTab _defaultLaunchTab = LaunchTab.explore;
  bool _autoSaveToGallery = false;
  bool _highQualityDownloads = true;
  String _cacheSizeFormatted = '0.0 MB';
  bool _isInitialized = false;

  GridDensity get gridDensity => _gridDensity;
  DownloadQuality get downloadQuality => _downloadQuality;
  LaunchTab get defaultLaunchTab => _defaultLaunchTab;
  int get defaultLaunchTabIndex => _defaultLaunchTab.index;
  bool get autoSaveToGallery => _autoSaveToGallery;
  bool get highQualityDownloads => _highQualityDownloads;
  String get cacheSizeFormatted => _cacheSizeFormatted;
  bool get isInitialized => _isInitialized;

  static const String _keyGridDensity = 'settings_grid_density_v2';
  static const String _keyDownloadQuality = 'settings_download_quality_v2';
  static const String _keyLaunchTab = 'settings_launch_tab_v2';
  static const String _keyAutoSave = 'settings_auto_save_gallery_v2';
  static const String _keyHighQuality = 'settings_high_quality_downloads_v2';

  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();

    final densityIdx = _prefs!.getInt(_keyGridDensity);
    if (densityIdx != null && densityIdx < GridDensity.values.length) {
      _gridDensity = GridDensity.values[densityIdx];
    }

    final qualityIdx = _prefs!.getInt(_keyDownloadQuality);
    if (qualityIdx != null && qualityIdx < DownloadQuality.values.length) {
      _downloadQuality = DownloadQuality.values[qualityIdx];
    }

    final tabIdx = _prefs!.getInt(_keyLaunchTab);
    if (tabIdx != null && tabIdx < LaunchTab.values.length) {
      _defaultLaunchTab = LaunchTab.values[tabIdx];
    }

    _autoSaveToGallery = _prefs!.getBool(_keyAutoSave) ?? false;
    _highQualityDownloads = _prefs!.getBool(_keyHighQuality) ?? true;

    await refreshCacheSize();
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setGridDensity(GridDensity density) async {
    if (_gridDensity == density) return;
    _gridDensity = density;
    notifyListeners();
    await _prefs?.setInt(_keyGridDensity, density.index);
  }

  Future<void> setDownloadQuality(DownloadQuality quality) async {
    if (_downloadQuality == quality) return;
    _downloadQuality = quality;
    notifyListeners();
    await _prefs?.setInt(_keyDownloadQuality, quality.index);
  }

  Future<void> setDefaultLaunchTab(LaunchTab tab) async {
    if (_defaultLaunchTab == tab) return;
    _defaultLaunchTab = tab;
    notifyListeners();
    await _prefs?.setInt(_keyLaunchTab, tab.index);
  }

  Future<void> setAutoSaveToGallery(bool value) async {
    if (_autoSaveToGallery == value) return;
    _autoSaveToGallery = value;
    notifyListeners();
    await _prefs?.setBool(_keyAutoSave, value);
  }

  Future<void> setHighQualityDownloads(bool value) async {
    if (_highQualityDownloads == value) return;
    _highQualityDownloads = value;
    notifyListeners();
    await _prefs?.setBool(_keyHighQuality, value);
  }

  Future<void> refreshCacheSize() async {
    try {
      // Calculate image cache size
      final imageCache = PaintingBinding.instance.imageCache;
      final memoryBytes = imageCache.currentSizeBytes;
      
      // Calculate disk cache if temp directory exists
      int diskBytes = 0;
      try {
        final tempDir = Directory.systemTemp;
        if (tempDir.existsSync()) {
          // spot check or measure wallpaper cache
        }
      } catch (_) {}

      final totalBytes = memoryBytes + diskBytes;
      final mb = totalBytes / (1024 * 1024);
      _cacheSizeFormatted = '${mb.toStringAsFixed(1)} MB';
    } catch (_) {
      _cacheSizeFormatted = '0.0 MB';
    }
    notifyListeners();
  }

  Future<void> clearCache() async {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    _cacheSizeFormatted = '0.0 MB';
    notifyListeners();
  }
}
```

---

### 5.4 UI Refactoring Roadmap: Eliminating Hardcoded Dark Palettes

To make the app truly multi-mode (Light, Dark, System, Custom), UI elements must query `Theme.of(context)`:

1. **`HomeShellScreen`**:
   - Replace `backgroundColor: const Color(0xFF06080D)` with `Theme.of(context).scaffoldBackgroundColor`.
   - Replace NavigationBar / NavigationRail backgrounds with `Theme.of(context).colorScheme.surface` or `Theme.of(context).cardColor`.
   - Replace `final activeAccent = const Color(0xFF6C63FF);` with `Theme.of(context).colorScheme.primary`.
   - Replace hardcoded card backgrounds `const Color(0xFF111520)` with `Theme.of(context).colorScheme.surface`.
   - Update text colors: `Colors.white` -> `Theme.of(context).colorScheme.onSurface`, subtitle colors -> `Theme.of(context).colorScheme.onSurfaceVariant`.

2. **`SettingsTab` Redesign**:
   - Organize into 5 clean visual sections:
     - **Appearance & Theming**: Theme mode selector (System, Light, Dark, Custom AMOLED), Accent color palette chips (with checkmarks), Custom color preview.
     - **Grid & Browsing**: Grid density selector (`Standard`, `Compact`, `Spacious`) with live preview, Default launch tab selector.
     - **Download & Mockup Preferences**: Download quality dropdown (`Standard 1080p`, `High QHD`, `Ultra 4K`), Auto-save to gallery switch.
     - **Cache & Storage**: Calculated cache size indicator, "Clear Cache" button with snackbar feedback.
     - **About & Catalog Stats**: Version 2.1.0+3, 900 offline wallpapers, 9 curated categories.

3. **`WallpaperDetailScreen`**:
   - Connect "Apply Wallpaper" flow with `settingsController.autoSaveToGallery`: if enabled, automatically invoke `controller.saveWallpaperToGallery(current)` when setting wallpaper.

---

## 6. Verification & Test Plan

### 6.1 Baseline Verification Results (Observed)
- **`flutter test`**: Exited with code 0. All 5 unit and widget tests passed (`00:29 +5: All tests passed!`).
- **`flutter analyze`**: Exited with code 1. Exactly 2 issues found:
  1. `warning - The declaration '_iconForCategory' isn't referenced - lib\presentation\screens\home_shell_screen.dart:92:12 - unused_element`
  2. `info - 'value' is deprecated and shouldn't be used. Use component accessors like .r or .g, or toARGB32 for an explicit conversion - lib\presentation\state\theme_controller.dart:52:45 - deprecated_member_use`

Both of these baseline issues must be resolved by the implementation agent to meet the Acceptance Criteria (`flutter analyze passes with zero errors and zero warnings`).

### 6.2 Unit Tests to Add
1. `test/theme_controller_test.dart`:
   - Test persistence of `AppThemeMode` (System, Light, Dark, Custom).
   - Test persistence of `seedColor` and custom theme background/surface colors.
   - Verify correct `ThemeData` generation for light, dark, and custom themes.
2. `test/wallpaper_settings_controller_test.dart`:
   - Test persistence of `GridDensity`, `DownloadQuality`, `LaunchTab`, `autoSaveToGallery`.
   - Test `clearCache()` and `refreshCacheSize()`.

### 6.3 Widget Tests to Update
- Update `test/widget_test.dart` to verify that `SettingsTab` switches work, theme modes update the app theme, and the default launch tab correctly initializes `HomeShellScreen`.


---
*Report completed by explorer_survey_2 for orchestrator and development team.*
