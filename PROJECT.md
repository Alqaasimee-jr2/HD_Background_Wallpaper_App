# Project: Flutter HD Background Wallpaper Studio Modernization

## Architecture
- **Framework & Language**: Flutter 3.x / Dart 3.x (Null safety)
- **State Management & DI**: Native Flutter `ChangeNotifier` + `ListenableBuilder` with constructor-based dependency injection.
- **Layers**:
  - **Data Layer** (`lib/data/`):
    - `WallpaperCatalogService`: Asset catalog loading from manifest with 900-item fallback, category classification, dynamic metadata generation.
    - `CloudWallpaperService`: Remote Unsplash/Cloud 4K wallpaper integration with cached HTTP responses.
    - `CollectionsStorageService`: SharedPreferences persistence for user favorites, custom folders, and gallery downloads.
  - **Domain Layer** (`lib/domain/models/`):
    - `WallpaperItem`: Unified model for offline and cloud wallpapers.
    - `ThemePalette`: `AppThemeMode` (System, Light, Dark, Custom), `AccentPaletteOption`, designer color presets.
    - `WallpaperSettingsModels`: `GridDensity`, `DownloadQuality`, `LaunchTab`.
  - **Presentation Layer** (`lib/presentation/`):
    - State: `WallpaperController`, `ThemeController`, `WallpaperSettingsController`.
    - Screens: `SplashScreen`, `HomeShellScreen`, `CategoriesTab`, `CloudWallpapersTab`, `CollectionsTab`, `SettingsTab`, `CategoryWallpapersScreen`, `WallpaperDetailScreen`.
    - Widgets: `WallpaperCard`, `BackToTopButton`, `LivePreviewCollage`, `CategoryBadgeCard`.

---

## Feature Inventory
Every requirement from ORIGINAL_REQUEST.md is enumerated with its assigned milestone.

| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| F1 | Modern Repository Documentation | Comprehensive `README.md` with features, architecture diagram, 900+ catalog, Cloud 4K, build guide | M5 | R1 |
| F2 | Architecture Showcase & Diagrams | Clear architectural diagrams detailing data, domain, and presentation layers | M5 | R1 |
| F3 | Custom High-Resolution App Icon | 1024x1024 branded app icon configured across Android mipmap drawables & iOS AppIcon sets via `flutter_launcher_icons` | M2 | R2 |
| F4 | Branded Animated Splash Screen | Fluid Flutter animated splash screen with geometric glow aperture, scale/fade transitions, and parallel async controller init | M2 | R2 |
| F5 | 900 Wallpaper Naming Sanitization | Rename all 266 legacy files in `assets/wallpapers/` to `<category>__<Title>_<3digits>.<ext>` removing UUIDs, hashes, and symbols (`@`, `~`, `#`, `'`, spaces) | M1 | R3 |
| F6 | Catalog Service & Manifest Sync | Synchronize `WallpaperCatalogService.fallbackAssetFileNames` (900 items), `CollectionsStorageService`, and test fixtures with sanitized names | M1 | R3 |
| F7 | Explore Screen Spotlight & Daily Highlights | Curated spotlights carousel, daily highlights grid, and quick category shortcuts replacing raw 900-item dump | M4 | R4 |
| F8 | Centralized Categories Hub | Rich directory with total count badges, live multi-wallpaper preview collages, themed icons, and quick-jump navigation | M4 | R4 |
| F9 | Universal Smooth Back-to-Top Button | Floating action button appearing at `> 350px` scroll offset across Explore, Categories, Cloud, Collections, and Category Detail feeds | M4 | R4 |
| F10 | Multi-Mode Theming Engine | Upgraded `ThemeController` supporting Light, Dark, System, and Custom theme modes with user-configurable accent palettes | M3 | R5 |
| F11 | UI Theme Token Dynamic Binding | Replace hardcoded dark hex colors across all screens with `Theme.of(context)` dynamic design tokens | M3 | R5 |
| F12 | Persisted Wallpaper Settings Controller | Dedicated `WallpaperSettingsController` with `SharedPreferences` for grid density, download quality, default launch tab, auto-save | M3 | R5 |
| F13 | Functional Settings UI | Replace placeholder switches in `SettingsTab` with interactive, persisted controls and functional cache management (clear/measure) | M3 | R5 |
| F14 | Comprehensive E2E Test Suite | 4-tier requirement-driven opaque-box test suite (Tiers 1-4) covering all features independently | E2E | Acceptance Criteria |
| F15 | Adversarial Coverage Hardening | Tier 5 white-box challenger testing to expose untested paths and edge cases | Final | Project Pattern |

---

## Milestones

| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| E2E | E2E Testing Track | Independent 4-tier requirement-driven opaque-box test suite (`TEST_READY.md`) | None (Parallel Track) | DONE |
| M1 | Asset Sanitization & Catalog Sync | Rename 266 legacy wallpapers, sanitize filenames, sync fallback list, seeded paths, tests (R3) | None | DONE |
| M2 | Custom App Icon & Animated Splash Screen | Configure `flutter_launcher_icons`, generate Android/iOS icons, create `SplashScreen` (R2) | None (can run parallel or sequential) | IN_PROGRESS |
| M3 | Advanced Theming & Persisted Settings | Upgrade `ThemeController` (Light/Dark/System/Custom), create `WallpaperSettingsController`, eliminate hardcoded colors (R5) | M1 | PLANNED |
| M4 | Categories Hub & Explore UX with Back-to-Top | Reorganize Explore tab, build rich Categories hub with preview collages, universal 350px Back-to-Top (R4) | M1, M3 | PLANNED |
| M5 | Documentation & Architecture Showcase | Comprehensive `README.md`, architecture diagrams, zero-warning `flutter analyze` compliance (R1) | M1, M2, M3, M4 | PLANNED |
| Final | 100% E2E Test Pass & Adversarial Hardening | Pass 100% of E2E tests + Tier 5 adversarial stress testing | E2E, M1..M5 | PLANNED |

---

## Interface Contracts

### 1. `WallpaperCatalogService` ↔ Presentation Layer
- **Method**: `Future<List<WallpaperItem>> loadWallpapers()`
- **Method**: `static String categorizeFileName(String fileName)` -> Returns one of 9 categories: `abstract`, `anime`, `black`, `game`, `minimal`, `nature`, `quotes`, `scifi`, `random`.
- **Property**: `static const List<String> fallbackAssetFileNames` -> Exactly 900 sanitized strings matching disk files.
- **Contract**: Every filename MUST match `^[a-z]+__[A-Za-z0-9_]+_\d{3}\.[a-z0-9]+$` with zero special characters (`@`, `~`, `#`, `'`, spaces).

### 2. `ThemeController` ↔ Root App & UI Screens
- **Enum**: `AppThemeMode { system, light, dark, custom }`
- **Class**: `AccentPaletteOption { name, primaryColor, secondaryColor, previewHex }`
- **Properties**: `AppThemeMode get appThemeMode`, `Color get seedColor`, `ThemeMode get flutterThemeMode`
- **Methods**: `Future<void> setAppThemeMode(AppThemeMode mode)`, `Future<void> setSeedColor(Color color)`, `Future<void> setCustomTheme({...})`, `ThemeData buildThemeData(Brightness brightness)`
- **Contract**: No UI screen may hardcode background or accent colors; all colors MUST query `Theme.of(context)`.

### 3. `WallpaperSettingsController` ↔ Settings UI & Navigation
- **Enums**: `GridDensity { standard, compact, spacious }`, `DownloadQuality { standard, high, ultra }`, `LaunchTab { explore, categories, cloud, collections }`
- **Properties**: `GridDensity get gridDensity`, `DownloadQuality get downloadQuality`, `LaunchTab get defaultLaunchTab`, `int get defaultLaunchTabIndex`, `bool get autoSaveToGallery`, `String get cacheSizeFormatted`
- **Methods**: `Future<void> setGridDensity(GridDensity d)`, `Future<void> setDownloadQuality(DownloadQuality q)`, `Future<void> setDefaultLaunchTab(LaunchTab t)`, `Future<void> setAutoSaveToGallery(bool v)`, `Future<void> clearCache()`, `Future<void> refreshCacheSize()`
- **Contract**: All settings MUST persist immediately to `SharedPreferences` and restore synchronously upon controller initialization.

### 4. Back-to-Top Universal Behavior
- **Constant**: `kBackToTopThreshold = 350.0`
- **Scroll Behavior**: `controller.animateTo(0, duration: Duration(milliseconds: 380), curve: Curves.easeOutCubic)`
- **Trigger**: Visible when `scrollOffset > 350.0` across all tabs and detail screens.

---

## Code Layout

```
lib/
├── data/
│   ├── models/
│   │   └── wallpaper_item.dart              # Unified wallpaper item model
│   └── services/
│       ├── wallpaper_catalog_service.dart   # Offline 900 catalog & fallback manifest
│       ├── cloud_wallpaper_service.dart     # Cloud 4K Unsplash remote feed
│       └── collections_storage_service.dart # SharedPreferences favorites & folders
├── domain/
│   └── models/
│       ├── theme_palette.dart               # AppThemeMode & AccentPaletteOption
│       └── wallpaper_settings_models.dart   # GridDensity, DownloadQuality, LaunchTab
├── presentation/
│   ├── screens/
│   │   ├── splash_screen.dart               # Branded animated splash screen (R2)
│   │   ├── home_shell_screen.dart           # Main shell with navigation & Explore spotlight
│   │   ├── categories_tab.dart              # Centralized rich category directory (R4)
│   │   ├── cloud_wallpapers_tab.dart        # Cloud 4K feed tab
│   │   ├── collections_tab.dart             # Favorites & user folders tab
│   │   ├── settings_tab.dart                # 5-section functional settings tab (R5)
│   │   ├── category_wallpapers_screen.dart  # Filtered category feed
│   │   └── wallpaper_detail_screen.dart     # Fullscreen viewer & mockup preview
│   ├── state/
│   │   ├── wallpaper_controller.dart        # Feed filtering & folder management
│   │   ├── theme_controller.dart            # Multi-mode theming & palette engine (R5)
│   │   └── wallpaper_settings_controller.dart # Persisted settings & cache management (R5)
│   └── widgets/
│       ├── wallpaper_card.dart              # Thumbnail card with dynamic theme
│       ├── back_to_top_fab.dart             # Universal 350px smooth Back-to-Top FAB
│       └── category_preview_card.dart       # Multi-preview category collage card
└── main.dart                                # App entry point, controller wiring & splash route

assets/
├── wallpapers/                              # Exactly 900 cleanly sanitized wallpapers
└── icons/                                   # High-resolution launcher icon master & adaptive assets

test/
├── wallpaper_catalog_test.dart              # Catalog service unit tests
├── theme_controller_test.dart               # ThemeController unit tests
├── wallpaper_settings_controller_test.dart  # SettingsController unit tests
├── widget_test.dart                         # HomeShell & Detail widget tests
└── e2e/                                     # E2E test suites (Tiers 1-4)
```
