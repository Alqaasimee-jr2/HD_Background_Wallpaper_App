# Downstream Asset Synchronization & Test Assertion Plan

**Author**: `explorer_m1_3`  
**Mission**: Milestone 1 - Downstream Synchronization & Test Assertion Modernization (R3 Support)  
**Project**: Flutter HD Background Wallpaper Studio  
**Date**: 2026-10-15  

---

## 1. Executive Summary & Problem Scope

Requirement **R3** mandates the complete sanitization of all 266 legacy wallpaper files in `assets/wallpapers/` into deterministic `<category>__<Title>_<3digits>.<ext>` filenames, eliminating all UUIDs, MD5 hashes, spaces, and clutter characters (`@`, `~`, `#`, `'`).

While `explorer_m1_1` defines the filesystem renaming mechanics and `explorer_m1_2` updates `WallpaperCatalogService.fallbackAssetFileNames` and categorization logic, **`explorer_m1_3` has conducted an exhaustive audit of all downstream code references, seeded persistent data, and test fixtures**.

### Key Investigation Findings
1. **`lib/data/services/collections_storage_service.dart` (Lines 28–39)**:
   - Contains 4 hardcoded seeded asset paths (`black bg wallpaper.jpg`, `black halo.jpg`, `nature_bg.jpg`, `anime boy.jpg`).
   - If un-synchronized, fresh installs and unit/widget tests initialize default collections ("AMOLED Setup" and "Lock Screen Picks") with missing asset IDs, resulting in 0 visible wallpapers or broken thumbnails.
2. **`test/wallpaper_catalog_test.dart`**:
   - **Offline Catalog Assertions (Lines 65–77)**: Explicitly tests `offline.any((w) => w.fileName == 'game22.jpg')`, `'waterfall anime.jpg'`, and `'ds2.jpeg'`. Once `fallbackAssetFileNames` is sanitized, these tests will **fail immediately** unless updated.
   - **Categorization Assertions (Lines 12–51)**: Tests 7 legacy filenames (`game22.jpg`, `waterfall anime.jpg`, `ds2.jpeg`, `nature_bg.jpg`, `abstract splash.jpg`, `black halo.jpg`, `Feels bg.jpg`).
   - **Search Query Assertion (Lines 109–116)**: Tests search query `'valorant'`. We verified that all 9 Valorant-related wallpapers retain `Valorant` in their sanitized names, ensuring this test remains 100% stable.
3. **`test/widget_test.dart` (Lines 64–71)**:
   - Defines `sampleItem` with hardcoded `id: 'assets/wallpapers/nature_bg.jpg'` and `path: 'assets/wallpapers/nature_bg.jpg'`. Must be synchronized to the clean sanitized asset.
4. **All Other Repositories / Files**:
   - `lib/presentation/state/wallpaper_controller.dart` lines 114–123 (`spotlightWallpapers`): Verified to reference only already-standardized prefixes (`black__Lone_Wolf_Falling_Star`, `scifi__Astronaut_Streetlamp_In_Space`, etc.), requiring **zero edits**.
   - `lib/presentation/screens/categories_tab.dart`, `category_wallpapers_screen.dart`, and `home_shell_screen.dart`: All query dynamic controller properties and contain **zero hardcoded legacy asset strings**.
   - `pubspec.yaml`: Uses wildcard directory registration `- assets/wallpapers/`, requiring **zero edits**.

---

## 2. Downstream Synchronization Inventory

| Target File | Line(s) | Legacy Value | Sanitized Replacement Value | Verified Category |
|---|---|---|---|---|
| `lib/data/services/collections_storage_service.dart` | 29 | `'assets/wallpapers/black bg wallpaper.jpg'` | `'assets/wallpapers/black__Pitch_Black_Textured_Canvas_100.jpg'` | Black Wallpapers |
| `lib/data/services/collections_storage_service.dart` | 30 | `'assets/wallpapers/black halo.jpg'` | `'assets/wallpapers/black__Black_Luminescent_Halo_101.jpg'` | Black Wallpapers |
| `lib/data/services/collections_storage_service.dart` | 37 | `'assets/wallpapers/nature_bg.jpg'` | `'assets/wallpapers/nature__Scenic_Wild_Landscape_087.jpg'` | Nature |
| `lib/data/services/collections_storage_service.dart` | 38 | `'assets/wallpapers/anime boy.jpg'` | `'assets/wallpapers/anime__Anime_Boy_Sunset_Horizon_137.jpg'` | Anime |
| `test/wallpaper_catalog_test.dart` | 13 | `'game22.jpg'` | `'game__Gaming_Battle_Arena_085.jpg'` | Game Wallpapers |
| `test/wallpaper_catalog_test.dart` | 17 | `'waterfall anime.jpg'` | `'anime__Anime_Cascading_Waterfall_Falls_200.jpg'` | Anime |
| `test/wallpaper_catalog_test.dart` | 21 | `'ds2.jpeg'` | `'anime__Demon_Slayer_Flame_Breathing_166.jpeg'` | Anime |
| `test/wallpaper_catalog_test.dart` | 25 | `'nature_bg.jpg'` | `'nature__Scenic_Wild_Landscape_087.jpg'` | Nature |
| `test/wallpaper_catalog_test.dart` | 29 | `'abstract splash.jpg'` | `'abstract__Abstract_Fluid_Splashes_075.jpg'` | Abstract Art |
| `test/wallpaper_catalog_test.dart` | 33 | `'black halo.jpg'` | `'black__Black_Luminescent_Halo_101.jpg'` | Black Wallpapers |
| `test/wallpaper_catalog_test.dart` | 49 | `'Feels bg.jpg'` | `'random__Muted_Atmospheric_Sky_058.jpg'` | Random Wallpapers |
| `test/wallpaper_catalog_test.dart` | 66 | `w.fileName == 'game22.jpg'` | `w.fileName == 'game__Gaming_Battle_Arena_085.jpg'` | Game Wallpapers |
| `test/wallpaper_catalog_test.dart` | 70 | `w.fileName == 'waterfall anime.jpg'` | `w.fileName == 'anime__Anime_Cascading_Waterfall_Falls_200.jpg'` | Anime |
| `test/wallpaper_catalog_test.dart` | 74 | `w.fileName == 'ds2.jpeg'` | `w.fileName == 'anime__Demon_Slayer_Flame_Breathing_166.jpeg'` | Anime |
| `test/widget_test.dart` | 65 | `id: 'assets/wallpapers/nature_bg.jpg'` | `id: 'assets/wallpapers/nature__Scenic_Wild_Landscape_087.jpg'` | Nature |
| `test/widget_test.dart` | 66 | `title: 'Nature bg'` | `title: 'Scenic Wild Landscape'` | Nature |
| `test/widget_test.dart` | 67 | `path: 'assets/wallpapers/nature_bg.jpg'` | `path: 'assets/wallpapers/nature__Scenic_Wild_Landscape_087.jpg'` | Nature |

---

## 3. Deep-Dive Analysis of Synchronization Points

### 3.1 CollectionsStorageService Seeded Paths & SharedPreferences Versioning
In `lib/data/services/collections_storage_service.dart`, when a user first launches the app, `loadCollections()` checks whether `_keyCollections` is stored in `SharedPreferences`. If empty or null, it populates two seeded collections:
- **"AMOLED Setup"**: Currently seeds `'assets/wallpapers/black bg wallpaper.jpg'` and `'assets/wallpapers/black halo.jpg'`.
- **"Lock Screen Picks"**: Currently seeds `'assets/wallpapers/nature_bg.jpg'` and `'assets/wallpapers/anime boy.jpg'`.

**Risk**: If disk files are renamed but these paths are not updated:
1. `WallpaperController.wallpapersForCollection(collection)` performs an ID lookup against `_allWallpapersMap`.
2. Because `_allWallpapersMap` is keyed by the runtime asset path (`assets/wallpapers/<new_name>`), none of the 4 seeded items will match.
3. The Collections tab will display empty cards or placeholder thumbnails for both default collections.

**Persistence Versioning Upgrade**:
To guarantee that existing local device installations or emulator profiles do not retain obsolete `v2` keys pointing to missing assets, we recommend bumping the storage keys:
```dart
static const String _keyFavorites = 'favorites_set_v3';
static const String _keyCollections = 'custom_collections_v3';
```
This guarantees an automatic, clean migration for existing app instances while perfectly supporting new installs.

---

### 3.2 `test/wallpaper_catalog_test.dart` Assertions & Search Query

#### A. Categorization Unit Test (Lines 11–56)
The test `categorizeFileName classifies all 9 offline categories accurately` asserts category classification against specific filenames.
When `WallpaperCatalogService.categorizeFileName` is upgraded to use fast O(1) prefix parsing (`lower.startsWith('game__')`, `lower.startsWith('anime__')`, etc.), legacy un-prefixed names like `game22.jpg` would fall through to `catRandom` if legacy fallback rules are removed.
Updating these assertions to the new canonical filenames directly verifies that the prefix parsing accurately classifies all 9 categories. In addition, we add an assertion verifying `formatDisplayName` on the new names (e.g. `game__Gaming_Battle_Arena_085.jpg` -> `Gaming Battle Arena`).

#### B. Offline Assets Existence Assertions (Lines 65–77)
In test environments, `WallpaperCatalogService.loadOfflineWallpapers()` cannot load the Flutter AssetManifest binary from `rootBundle`, so it unconditionally falls back to `fallbackAssetFileNames`.
The assertions:
```dart
expect(offline.any((w) => w.fileName == 'game22.jpg'), isTrue);
expect(offline.any((w) => w.fileName == 'waterfall anime.jpg'), isTrue);
expect(offline.any((w) => w.fileName == 'ds2.jpeg'), isTrue);
```
will evaluate to `false` the moment `fallbackAssetFileNames` is updated to sanitized filenames.
Updating these to `game__Gaming_Battle_Arena_085.jpg`, `anime__Anime_Cascading_Waterfall_Falls_200.jpg`, and `anime__Demon_Slayer_Flame_Breathing_166.jpeg` ensures the test passes and validates the new catalog.

#### C. Search Query 'valorant' Stability Verification (Lines 109–116)
The test executes:
```dart
controller.setSelectedCategory(WallpaperCatalogService.catAll);
controller.setSearchQuery('valorant');
expect(controller.filteredOfflineWallpapers, isNotEmpty);
expect(
  controller.filteredOfflineWallpapers.every(
    (w) => w.fileName.toLowerCase().contains('valorant'),
  ),
  isTrue,
);
```
We inspected all 9 Valorant wallpapers in the 266-image inventory:
1. `omen valorant 2020 artwork iPhone 11 Wallpapers.jpeg` -> `game__Valorant_Omen_Shadow_Walker_106.jpeg`
2. `valo.jfif` -> `game__Valorant_Jett_Cloud_Strike_112.jfif`
3. `valo2.jfif` -> `game__Valorant_Sage_Healing_Orb_113.jfif`
4. `valo3.jfif` -> `game__Valorant_Reyna_Empress_Leer_114.jfif`
5. `valo4.jfif` -> `game__Valorant_Sova_Hunter_Bow_115.jfif`
6. `valo5.jfif` -> `game__Valorant_Killjoy_Tech_Turret_116.jfif`
7. `VALORANT Phone Wallpaper.png` -> `game__Valorant_Defy_The_Limits_117.png`
8. `Valorant Player Cards.png` -> `game__Valorant_Tactical_Player_Cards_118.png`
9. `🍎Valorant Wallpaper Time, Jr Pencil.jpeg` -> `game__Valorant_Phoenix_Ignite_Time_120.jpeg`

**Result**: In the legacy catalog, only 4 files had "valorant" in their name (the `valo*.jfif` files only had "valo"). In the sanitized catalog, **all 9 files** include "Valorant" in their title and filename. The search returns 9 items, all matching `valorant`, and the assertion passes with zero modification.

---

### 3.3 `test/widget_test.dart` Sample Item Mock
In `test/widget_test.dart`:
```dart
const sampleItem = WallpaperItem(
  id: 'assets/wallpapers/nature_bg.jpg',
  title: 'Nature bg',
  path: 'assets/wallpapers/nature_bg.jpg',
  category: 'Nature',
  source: WallpaperSource.asset,
  accentColorHex: '#2ECC71',
);
```
Updating `id` and `path` to `'assets/wallpapers/nature__Scenic_Wild_Landscape_087.jpg'` and `title` to `'Scenic Wild Landscape'` ensures full consistency across unit and widget tests.

---

## 4. Exact Drop-in Code Replacements for Worker

The Worker can apply these changes directly via `replace_file_content`.

### 4.1 Update `lib/data/services/collections_storage_service.dart`

**File**: `lib/data/services/collections_storage_service.dart`  
**StartLine**: 6  
**EndLine**: 44  

**TargetContent**:
```dart
  static const String _keyFavorites = 'favorites_set_v2';
  static const String _keyCollections = 'custom_collections_v2';
  static const String _keyGalleryPaths = 'gallery_paths_v2';

  Future<Set<String>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyFavorites) ?? <String>[];
    return list.toSet();
  }

  Future<void> saveFavorites(Set<String> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyFavorites, favorites.toList());
  }

  Future<List<CustomCollection>> loadCollections() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyCollections);
    if (raw == null || raw.isEmpty) {
      final seeded = <CustomCollection>[
        CustomCollection(
          name: 'AMOLED Setup',
          wallpaperIds: <String>[
            'assets/wallpapers/black bg wallpaper.jpg',
            'assets/wallpapers/black halo.jpg',
          ],
          createdAt: DateTime(2026, 10, 12),
        ),
        CustomCollection(
          name: 'Lock Screen Picks',
          wallpaperIds: <String>[
            'assets/wallpapers/nature_bg.jpg',
            'assets/wallpapers/anime boy.jpg',
          ],
          createdAt: DateTime(2026, 10, 12),
        ),
      ];
      await saveCollections(seeded);
      return seeded;
    }
```

**ReplacementContent**:
```dart
  static const String _keyFavorites = 'favorites_set_v3';
  static const String _keyCollections = 'custom_collections_v3';
  static const String _keyGalleryPaths = 'gallery_paths_v2';

  Future<Set<String>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyFavorites) ?? <String>[];
    return list.toSet();
  }

  Future<void> saveFavorites(Set<String> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyFavorites, favorites.toList());
  }

  Future<List<CustomCollection>> loadCollections() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyCollections);
    if (raw == null || raw.isEmpty) {
      final seeded = <CustomCollection>[
        CustomCollection(
          name: 'AMOLED Setup',
          wallpaperIds: <String>[
            'assets/wallpapers/black__Pitch_Black_Textured_Canvas_100.jpg',
            'assets/wallpapers/black__Black_Luminescent_Halo_101.jpg',
          ],
          createdAt: DateTime(2026, 10, 12),
        ),
        CustomCollection(
          name: 'Lock Screen Picks',
          wallpaperIds: <String>[
            'assets/wallpapers/nature__Scenic_Wild_Landscape_087.jpg',
            'assets/wallpapers/anime__Anime_Boy_Sunset_Horizon_137.jpg',
          ],
          createdAt: DateTime(2026, 10, 12),
        ),
      ];
      await saveCollections(seeded);
      return seeded;
    }
```

---

### 4.2 Update `test/wallpaper_catalog_test.dart`

**File**: `test/wallpaper_catalog_test.dart`  
**StartLine**: 11  
**EndLine**: 77  

**TargetContent**:
```dart
    test('categorizeFileName classifies all 9 offline categories accurately', () {
      expect(
        WallpaperCatalogService.categorizeFileName('game22.jpg'),
        WallpaperCatalogService.catGame,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('waterfall anime.jpg'),
        WallpaperCatalogService.catAnime,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('ds2.jpeg'),
        WallpaperCatalogService.catAnime,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('nature_bg.jpg'),
        WallpaperCatalogService.catNature,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('abstract splash.jpg'),
        WallpaperCatalogService.catAbstract,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('black halo.jpg'),
        WallpaperCatalogService.catBlack,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('minimal__Brutalist_Archway_Violet_Eclipse_001.jpg'),
        WallpaperCatalogService.catMinimal,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('quotes__Focus_On_Yourself_001.jpg'),
        WallpaperCatalogService.catQuotes,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('scifi__Porsche_911_Midnight_001.jpg'),
        WallpaperCatalogService.catSciFiCars,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('Feels bg.jpg'),
        WallpaperCatalogService.catRandom,
      );
      expect(
        WallpaperCatalogService.formatDisplayName('anime__Sukuna_Crimson_Shrine_001.jpg'),
        'Sukuna Crimson Shrine',
      );
    });

    test('loads all 900 bundled offline assets and 17 cloud 4K wallpapers', () async {
      final service = WallpaperCatalogService();
      final offline = await service.loadOfflineWallpapers();
      final cloud = service.getCloudWallpapers();

      expect(offline.length, 900);
      expect(cloud.length, greaterThanOrEqualTo(16));
      expect(
        offline.any((w) => w.fileName == 'game22.jpg'),
        isTrue,
      );
      expect(
        offline.any((w) => w.fileName == 'waterfall anime.jpg'),
        isTrue,
      );
      expect(
        offline.any((w) => w.fileName == 'ds2.jpeg'),
        isTrue,
      );
    });
```

**ReplacementContent**:
```dart
    test('categorizeFileName classifies all 9 offline categories accurately', () {
      expect(
        WallpaperCatalogService.categorizeFileName('game__Gaming_Battle_Arena_085.jpg'),
        WallpaperCatalogService.catGame,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('anime__Anime_Cascading_Waterfall_Falls_200.jpg'),
        WallpaperCatalogService.catAnime,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('anime__Demon_Slayer_Flame_Breathing_166.jpeg'),
        WallpaperCatalogService.catAnime,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('nature__Scenic_Wild_Landscape_087.jpg'),
        WallpaperCatalogService.catNature,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('abstract__Abstract_Fluid_Splashes_075.jpg'),
        WallpaperCatalogService.catAbstract,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('black__Black_Luminescent_Halo_101.jpg'),
        WallpaperCatalogService.catBlack,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('minimal__Brutalist_Archway_Violet_Eclipse_001.jpg'),
        WallpaperCatalogService.catMinimal,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('quotes__Focus_On_Yourself_001.jpg'),
        WallpaperCatalogService.catQuotes,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('scifi__Porsche_911_Midnight_001.jpg'),
        WallpaperCatalogService.catSciFiCars,
      );
      expect(
        WallpaperCatalogService.categorizeFileName('random__Muted_Atmospheric_Sky_058.jpg'),
        WallpaperCatalogService.catRandom,
      );
      expect(
        WallpaperCatalogService.formatDisplayName('anime__Sukuna_Crimson_Shrine_001.jpg'),
        'Sukuna Crimson Shrine',
      );
      expect(
        WallpaperCatalogService.formatDisplayName('game__Gaming_Battle_Arena_085.jpg'),
        'Gaming Battle Arena',
      );
    });

    test('loads all 900 bundled offline assets and 17 cloud 4K wallpapers', () async {
      final service = WallpaperCatalogService();
      final offline = await service.loadOfflineWallpapers();
      final cloud = service.getCloudWallpapers();

      expect(offline.length, 900);
      expect(cloud.length, greaterThanOrEqualTo(16));
      expect(
        offline.any((w) => w.fileName == 'game__Gaming_Battle_Arena_085.jpg'),
        isTrue,
      );
      expect(
        offline.any((w) => w.fileName == 'anime__Anime_Cascading_Waterfall_Falls_200.jpg'),
        isTrue,
      );
      expect(
        offline.any((w) => w.fileName == 'anime__Demon_Slayer_Flame_Breathing_166.jpeg'),
        isTrue,
      );
    });
```

---

### 4.3 Update `test/widget_test.dart`

**File**: `test/widget_test.dart`  
**StartLine**: 64  
**EndLine**: 72  

**TargetContent**:
```dart
      const sampleItem = WallpaperItem(
        id: 'assets/wallpapers/nature_bg.jpg',
        title: 'Nature bg',
        path: 'assets/wallpapers/nature_bg.jpg',
        category: 'Nature',
        source: WallpaperSource.asset,
        accentColorHex: '#2ECC71',
      );
```

**ReplacementContent**:
```dart
      const sampleItem = WallpaperItem(
        id: 'assets/wallpapers/nature__Scenic_Wild_Landscape_087.jpg',
        title: 'Scenic Wild Landscape',
        path: 'assets/wallpapers/nature__Scenic_Wild_Landscape_087.jpg',
        category: 'Nature',
        source: WallpaperSource.asset,
        accentColorHex: '#2ECC71',
      );
```

---

## 5. Execution Sequence for Worker Implementation

To ensure zero downtime or test breakage during Milestone 1:

1. **Step 1**: Implementer executes disk rename script (`rename_assets.ps1` or Dart script prepared by `explorer_m1_1`) on `assets/wallpapers/`.
2. **Step 2**: Implementer replaces lines 392–1293 of `lib/data/services/wallpaper_catalog_service.dart` with the sorted, synchronized 900 sanitized filenames (prepared by `explorer_m1_2`).
3. **Step 3**: Implementer applies code replacement **4.1** to `lib/data/services/collections_storage_service.dart`.
4. **Step 4**: Implementer applies code replacement **4.2** to `test/wallpaper_catalog_test.dart` and **4.3** to `test/widget_test.dart`.
5. **Step 5**: Execute `flutter test` and `flutter analyze` to verify 100% passing tests and 0 analysis errors/warnings.

---

## 6. Verification Method

1. **Static Analysis**:
   ```bash
   flutter analyze
   ```
   *Expected Result*: Zero errors, zero warnings.
2. **Unit & Widget Tests Execution**:
   ```bash
   flutter test
   ```
   *Expected Result*: All tests pass (including category classification, 900-item offline asset count, valorant search query, and widget mockup tests).
3. **Seeded Collection Reference Audit**:
   Verify that all IDs in `CollectionsStorageService.loadCollections()` point to files that physically exist in `assets/wallpapers/`.
