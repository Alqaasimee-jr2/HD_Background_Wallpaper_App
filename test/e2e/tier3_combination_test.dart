import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hd_background_wallpaper/data/services/wallpaper_catalog_service.dart';
import 'package:hd_background_wallpaper/domain/models/wallpaper_item.dart';
import 'package:hd_background_wallpaper/presentation/state/wallpaper_controller.dart';
import 'e2e_contracts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Tier 3: Cross-Feature Combinations', () {
    test('Combination 1: Theme mode switch + settings update + category navigation interact cleanly', () async {
      final themeCtrl = E2EThemeController();
      final settingsCtrl = E2ESettingsController();
      final wallpaperCtrl = WallpaperController();

      await themeCtrl.initialize();
      await settingsCtrl.initialize();
      await wallpaperCtrl.initialize();

      // 1. Change theme to custom with Electric Cyan
      const cyanAccent = Color(0xFF00E5FF);
      await themeCtrl.setAppThemeMode(AppThemeMode.custom);
      await themeCtrl.setSeedColor(cyanAccent);

      // 2. Modify settings
      await settingsCtrl.setGridDensity(GridDensity.compact);
      await settingsCtrl.setDefaultLaunchTab(LaunchTab.categories);
      await settingsCtrl.setDownloadQuality(DownloadQuality.ultra);
      await settingsCtrl.setAutoSaveToGallery(true);

      // 3. Navigate category to Anime
      wallpaperCtrl.setSelectedCategory(WallpaperCatalogService.catAnime);

      // Verify Theme state preserved
      expect(themeCtrl.appThemeMode, AppThemeMode.custom);
      expect(themeCtrl.seedColor, cyanAccent);
      final darkTheme = themeCtrl.buildThemeData(Brightness.dark);
      expect(darkTheme.colorScheme.primary, cyanAccent);

      // Verify Settings state preserved
      expect(settingsCtrl.gridDensity, GridDensity.compact);
      expect(settingsCtrl.defaultLaunchTab, LaunchTab.categories);
      expect(settingsCtrl.downloadQuality, DownloadQuality.ultra);
      expect(settingsCtrl.autoSaveToGallery, isTrue);

      // Verify Wallpaper Controller state preserved
      expect(wallpaperCtrl.selectedCategory, WallpaperCatalogService.catAnime);
      expect(wallpaperCtrl.filteredOfflineWallpapers, isNotEmpty);
      expect(
        wallpaperCtrl.filteredOfflineWallpapers.every(
          (w) => w.category == WallpaperCatalogService.catAnime,
        ),
        isTrue,
      );
    });

    test('Combination 2: Search filtering + favorites toggle + custom folder creation', () async {
      final wallpaperCtrl = WallpaperController();
      await wallpaperCtrl.initialize();

      // 1. Search for keyword 'cyber' or 'neon'
      wallpaperCtrl.setSearchQuery('neon');
      final searchResults = wallpaperCtrl.filteredOfflineWallpapers;
      expect(searchResults, isNotEmpty);

      // 2. Favorite the first 2 matching wallpapers
      final firstItem = searchResults[0];
      final secondItem = searchResults.length > 1 ? searchResults[1] : searchResults[0];

      await wallpaperCtrl.toggleFavorite(firstItem.id);
      if (firstItem.id != secondItem.id) {
        await wallpaperCtrl.toggleFavorite(secondItem.id);
      }

      expect(wallpaperCtrl.isFavorite(firstItem.id), isTrue);

      // 3. Create a custom collection and add the favorited items
      const collectionName = 'Neon Cyber Highlights';
      await wallpaperCtrl.createCollection(collectionName);
      await wallpaperCtrl.addWallpaperToCollection(collectionName, firstItem.id);
      if (firstItem.id != secondItem.id) {
        await wallpaperCtrl.addWallpaperToCollection(collectionName, secondItem.id);
      }

      // 4. Clear search query
      wallpaperCtrl.setSearchQuery('');
      expect(wallpaperCtrl.filteredOfflineWallpapers.length, 900);

      // Verify favorites and collections remain intact after query reset
      expect(wallpaperCtrl.isFavorite(firstItem.id), isTrue);
      expect(wallpaperCtrl.favoriteWallpapers.map((w) => w.id), contains(firstItem.id));

      final createdCollection = wallpaperCtrl.collections.firstWhere(
        (c) => c.name == collectionName,
      );
      expect(createdCollection.wallpaperIds, contains(firstItem.id));

      final itemsInCollection = wallpaperCtrl.wallpapersForCollection(createdCollection);
      expect(itemsInCollection.map((w) => w.id), contains(firstItem.id));
    });

    test('Combination 3: Offline catalog and Cloud 4K stream coexist in user favorites and collections', () async {
      final wallpaperCtrl = WallpaperController();
      await wallpaperCtrl.initialize();

      final offlineItem = wallpaperCtrl.offlineWallpapers.first;
      final cloudItem = wallpaperCtrl.cloudWallpapers.first;

      expect(offlineItem.source, WallpaperSource.asset);
      expect(cloudItem.source, WallpaperSource.cloud);

      // Favorite both
      await wallpaperCtrl.toggleFavorite(offlineItem.id);
      await wallpaperCtrl.toggleFavorite(cloudItem.id);

      expect(wallpaperCtrl.isFavorite(offlineItem.id), isTrue);
      expect(wallpaperCtrl.isFavorite(cloudItem.id), isTrue);

      final favorites = wallpaperCtrl.favoriteWallpapers;
      expect(favorites.map((w) => w.id), contains(offlineItem.id));
      expect(favorites.map((w) => w.id), contains(cloudItem.id));

      // Create hybrid collection containing both
      const hybridName = 'Hybrid Favorites';
      await wallpaperCtrl.createCollection(hybridName);
      await wallpaperCtrl.addWallpaperToCollection(hybridName, offlineItem.id);
      await wallpaperCtrl.addWallpaperToCollection(hybridName, cloudItem.id);

      final col = wallpaperCtrl.collections.firstWhere((c) => c.name == hybridName);
      final colWallpapers = wallpaperCtrl.wallpapersForCollection(col);

      expect(colWallpapers.any((w) => w.source == WallpaperSource.asset), isTrue);
      expect(colWallpapers.any((w) => w.source == WallpaperSource.cloud), isTrue);
    });

    test('Combination 4: Cross-session persistence across simulated application cold restart', () async {
      // Session 1: configure settings, theme, favorites, and collections
      {
        final themeCtrl1 = E2EThemeController();
        final settingsCtrl1 = E2ESettingsController();
        final wallpaperCtrl1 = WallpaperController();

        await themeCtrl1.initialize();
        await settingsCtrl1.initialize();
        await wallpaperCtrl1.initialize();

        await themeCtrl1.setAppThemeMode(AppThemeMode.light);
        await themeCtrl1.setSeedColor(const Color(0xFF00E676)); // Emerald Aurora

        await settingsCtrl1.setGridDensity(GridDensity.spacious);
        await settingsCtrl1.setDownloadQuality(DownloadQuality.standard);
        await settingsCtrl1.setDefaultLaunchTab(LaunchTab.cloud);
        await settingsCtrl1.setAutoSaveToGallery(true);

        final testItem = wallpaperCtrl1.offlineWallpapers[5];
        await wallpaperCtrl1.toggleFavorite(testItem.id);
        await wallpaperCtrl1.createCollection('Persisted Folder');
        await wallpaperCtrl1.addWallpaperToCollection('Persisted Folder', testItem.id);
      }

      // Session 2: Fresh instance startup (simulating restart)
      {
        final themeCtrl2 = E2EThemeController();
        final settingsCtrl2 = E2ESettingsController();
        final wallpaperCtrl2 = WallpaperController();

        await themeCtrl2.initialize();
        await settingsCtrl2.initialize();
        await wallpaperCtrl2.initialize();

        // Verify Theme restoration
        expect(themeCtrl2.appThemeMode, AppThemeMode.light);
        expect(themeCtrl2.seedColor, const Color(0xFF00E676));
        expect(themeCtrl2.flutterThemeMode, ThemeMode.light);

        // Verify Settings restoration
        expect(settingsCtrl2.gridDensity, GridDensity.spacious);
        expect(settingsCtrl2.downloadQuality, DownloadQuality.standard);
        expect(settingsCtrl2.defaultLaunchTab, LaunchTab.cloud);
        expect(settingsCtrl2.defaultLaunchTabIndex, 2);
        expect(settingsCtrl2.autoSaveToGallery, isTrue);

        // Verify Wallpaper Controller restoration
        final testItem = wallpaperCtrl2.offlineWallpapers[5];
        expect(wallpaperCtrl2.isFavorite(testItem.id), isTrue);
        expect(wallpaperCtrl2.favoriteWallpapers.map((w) => w.id), contains(testItem.id));

        final folder = wallpaperCtrl2.collections.firstWhere((c) => c.name == 'Persisted Folder');
        expect(folder.wallpaperIds, contains(testItem.id));
      }
    });

    test('Combination 5: Custom collection deletion preserves global favorites', () async {
      final wallpaperCtrl = WallpaperController();
      await wallpaperCtrl.initialize();

      final itemA = wallpaperCtrl.offlineWallpapers[0];
      final itemB = wallpaperCtrl.offlineWallpapers[1];

      await wallpaperCtrl.toggleFavorite(itemA.id);
      await wallpaperCtrl.toggleFavorite(itemB.id);

      const tempFolder = 'Temporary Work Folder';
      await wallpaperCtrl.createCollection(tempFolder);
      await wallpaperCtrl.addWallpaperToCollection(tempFolder, itemA.id);
      await wallpaperCtrl.addWallpaperToCollection(tempFolder, itemB.id);

      expect(wallpaperCtrl.collections.any((c) => c.name == tempFolder), isTrue);

      // Delete the collection
      await wallpaperCtrl.deleteCollection(tempFolder);
      expect(wallpaperCtrl.collections.any((c) => c.name == tempFolder), isFalse);

      // Verify favorites are completely untouched
      expect(wallpaperCtrl.isFavorite(itemA.id), isTrue);
      expect(wallpaperCtrl.isFavorite(itemB.id), isTrue);
      expect(wallpaperCtrl.favoriteWallpapers.length, 2);
    });
  });
}
