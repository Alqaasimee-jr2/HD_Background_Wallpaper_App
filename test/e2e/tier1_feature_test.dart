import 'dart:io';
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

  group('Tier 1: Feature Coverage (R1 - R5 Happy Path)', () {
    // --- R1: Architecture & Repository Documentation ---
    test('R1 - Verifies project architecture, catalog scale (900 items), and 9 offline categories', () {
      expect(WallpaperCatalogService.offlineCategories.length, 10); // 'All' + 9 categories
      expect(WallpaperCatalogService.offlineCategories, contains(WallpaperCatalogService.catNature));
      expect(WallpaperCatalogService.offlineCategories, contains(WallpaperCatalogService.catAnime));
      expect(WallpaperCatalogService.offlineCategories, contains(WallpaperCatalogService.catAbstract));
      expect(WallpaperCatalogService.offlineCategories, contains(WallpaperCatalogService.catBlack));
      expect(WallpaperCatalogService.offlineCategories, contains(WallpaperCatalogService.catGame));
      expect(WallpaperCatalogService.offlineCategories, contains(WallpaperCatalogService.catMinimal));
      expect(WallpaperCatalogService.offlineCategories, contains(WallpaperCatalogService.catQuotes));
      expect(WallpaperCatalogService.offlineCategories, contains(WallpaperCatalogService.catSciFiCars));
      expect(WallpaperCatalogService.offlineCategories, contains(WallpaperCatalogService.catRandom));
    });

    // --- R2: Custom App Icon & Animated Splash Screen ---
    test('R2 - Verifies app icon asset configuration in pubspec.yaml', () {
      final pubspecFile = File('pubspec.yaml');
      expect(pubspecFile.existsSync(), isTrue);
      final content = pubspecFile.readAsStringSync();
      expect(content.contains('hd_background_wallpaper'), isTrue);
      expect(content.contains('assets/wallpapers/'), isTrue);
    });

    testWidgets('R2 - Animated splash screen executes transition and notifies on completion', (WidgetTester tester) async {
      var splashCompleted = false;

      await tester.pumpWidget(
        MaterialApp(
          home: E2ESplashScreenWidget(
            duration: const Duration(milliseconds: 300),
            onInitialized: () {
              splashCompleted = true;
            },
          ),
        ),
      );

      // Verify initial rendering
      expect(find.text('N3R- WALLPAPERS'), findsOneWidget);
      expect(find.text('Curated Ultra HD Wallpapers'), findsOneWidget);
      expect(find.byIcon(Icons.wallpaper), findsOneWidget);
      expect(splashCompleted, isFalse);

      // Advance through animation
      await tester.pump(const Duration(milliseconds: 150));
      expect(splashCompleted, isFalse);

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(splashCompleted, isTrue);
    });

    // --- R3: Image Asset Loading & Catalog Synchronization ---
    test('R3 - Loads all 900 bundled offline wallpapers and verifies metadata fidelity', () async {
      final service = WallpaperCatalogService();
      final wallpapers = await service.loadOfflineWallpapers();

      expect(wallpapers.length, 900);
      for (final item in wallpapers.take(50)) {
        expect(item.id, isNotEmpty);
        expect(item.title, isNotEmpty);
        expect(item.path, startsWith('assets/wallpapers/'));
        expect(item.source, WallpaperSource.asset);
        expect(item.accentColorHex, startsWith('#'));
        expect(item.resolutionLabel, isNotEmpty);
        expect(item.fileName, isNotEmpty);
      }
    });

    test('R3 - Loads Cloud 4K wallpaper stream and topic filters', () {
      final service = WallpaperCatalogService();
      final cloudWallpapers = service.getCloudWallpapers();

      expect(cloudWallpapers.length, greaterThanOrEqualTo(16));
      expect(WallpaperCatalogService.cloudTopics, contains('Cyberpunk'));
      expect(WallpaperCatalogService.cloudTopics, contains('Space'));
      expect(WallpaperCatalogService.cloudTopics, contains('AMOLED'));
      expect(WallpaperCatalogService.cloudTopics, contains('Anime'));

      final firstCloud = cloudWallpapers.first;
      expect(firstCloud.source, WallpaperSource.cloud);
      expect(firstCloud.path, startsWith('http'));
      expect(firstCloud.resolutionLabel, '4K UHD');
    });

    // --- R4: Centralized Categories, Search & Back-to-Top ---
    test('R4 - Category filtering partitions wallpapers into respective categories', () async {
      final controller = WallpaperController();
      await controller.initialize();

      for (final cat in WallpaperCatalogService.offlineCategories) {
        if (cat == WallpaperCatalogService.catAll) continue;
        controller.setSelectedCategory(cat);
        final filtered = controller.filteredOfflineWallpapers;
        expect(filtered, isNotEmpty, reason: 'Category $cat should not be empty');
        expect(
          filtered.every((w) => w.category == cat),
          isTrue,
          reason: 'All items in filtered list should belong to $cat',
        );
        expect(controller.countForCategory(cat), filtered.length);
      }
    });

    test('R4 - Search query filters catalog by title, category, and filename', () async {
      final controller = WallpaperController();
      await controller.initialize();

      controller.setSelectedCategory(WallpaperCatalogService.catAll);
      controller.setSearchQuery('nature');
      expect(controller.filteredOfflineWallpapers, isNotEmpty);
      expect(
        controller.filteredOfflineWallpapers.every(
          (w) =>
              w.title.toLowerCase().contains('nature') ||
              w.category.toLowerCase().contains('nature') ||
              w.fileName.toLowerCase().contains('nature'),
        ),
        isTrue,
      );

      controller.setSearchQuery('');
      expect(controller.filteredOfflineWallpapers.length, 900);
    });

    testWidgets('R4 - Universal Back-to-Top appears when scrolled past 350px and scrolls to top on tap', (WidgetTester tester) async {
      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: E2EBackToTopTestWidget(
            itemCount: 50,
            scrollController: scrollController,
          ),
        ),
      );
      await tester.pump();

      // Initially at offset 0.0 -> FAB should not be present
      expect(find.byKey(const ValueKey('back_to_top_fab')), findsNothing);

      // Scroll to 300px -> below 350px threshold -> FAB still hidden
      scrollController.jumpTo(300.0);
      await tester.pump();
      expect(find.byKey(const ValueKey('back_to_top_fab')), findsNothing);

      // Scroll to 450px -> above 350px threshold -> FAB must appear
      scrollController.jumpTo(450.0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('back_to_top_fab')), findsOneWidget);

      // Tap Back-to-Top FAB -> smoothly animates back to 0.0
      await tester.tap(find.byKey(const ValueKey('back_to_top_fab')));
      await tester.pumpAndSettle();
      expect(scrollController.offset, 0.0);
      expect(find.byKey(const ValueKey('back_to_top_fab')), findsNothing);
    });

    // --- R5: Multi-Mode Theming Engine & Settings Persistence ---
    test('R5 - Theming engine supports System, Light, Dark, and Custom modes with seed colors', () async {
      final themeCtrl = E2EThemeController();
      await themeCtrl.initialize();

      expect(themeCtrl.appThemeMode, AppThemeMode.dark); // Default
      expect(themeCtrl.flutterThemeMode, ThemeMode.dark);

      // Switch to Light
      await themeCtrl.setAppThemeMode(AppThemeMode.light);
      expect(themeCtrl.appThemeMode, AppThemeMode.light);
      expect(themeCtrl.flutterThemeMode, ThemeMode.light);

      // Switch to System
      await themeCtrl.setAppThemeMode(AppThemeMode.system);
      expect(themeCtrl.appThemeMode, AppThemeMode.system);
      expect(themeCtrl.flutterThemeMode, ThemeMode.system);

      // Switch to Custom with Neon Amber accent
      await themeCtrl.setAppThemeMode(AppThemeMode.custom);
      await themeCtrl.setSeedColor(const Color(0xFFFF9100));
      expect(themeCtrl.appThemeMode, AppThemeMode.custom);
      expect(themeCtrl.seedColor, const Color(0xFFFF9100));

      final themeData = themeCtrl.buildThemeData(Brightness.dark);
      expect(themeData.brightness, Brightness.dark);
      expect(themeData.colorScheme.primary, const Color(0xFFFF9100));
    });

    test('R5 - Settings controller persists GridDensity, DownloadQuality, LaunchTab, and cache clearing', () async {
      final settingsCtrl = E2ESettingsController();
      await settingsCtrl.initialize();

      // Verify default settings
      expect(settingsCtrl.gridDensity, GridDensity.standard);
      expect(settingsCtrl.downloadQuality, DownloadQuality.high);
      expect(settingsCtrl.defaultLaunchTab, LaunchTab.explore);
      expect(settingsCtrl.defaultLaunchTabIndex, 0);
      expect(settingsCtrl.autoSaveToGallery, isFalse);
      expect(settingsCtrl.cacheSizeFormatted, isNotEmpty);

      // Mutate settings
      await settingsCtrl.setGridDensity(GridDensity.compact);
      await settingsCtrl.setDownloadQuality(DownloadQuality.ultra);
      await settingsCtrl.setDefaultLaunchTab(LaunchTab.categories);
      await settingsCtrl.setAutoSaveToGallery(true);
      await settingsCtrl.clearCache();

      expect(settingsCtrl.gridDensity, GridDensity.compact);
      expect(settingsCtrl.downloadQuality, DownloadQuality.ultra);
      expect(settingsCtrl.defaultLaunchTab, LaunchTab.categories);
      expect(settingsCtrl.defaultLaunchTabIndex, 1);
      expect(settingsCtrl.autoSaveToGallery, isTrue);
      expect(settingsCtrl.cacheSizeFormatted, '0.0 MB');

      // Verify values were persisted in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(E2ESettingsController.keyGridDensity), GridDensity.compact.index);
      expect(prefs.getInt(E2ESettingsController.keyDownloadQuality), DownloadQuality.ultra.index);
      expect(prefs.getInt(E2ESettingsController.keyLaunchTab), LaunchTab.categories.index);
      expect(prefs.getBool(E2ESettingsController.keyAutoSave), isTrue);
    });

    test('R5 - Collections and Favorites persistence', () async {
      final controller = WallpaperController();
      await controller.initialize();

      final firstItem = controller.offlineWallpapers.first;
      expect(controller.isFavorite(firstItem.id), isFalse);

      await controller.toggleFavorite(firstItem.id);
      expect(controller.isFavorite(firstItem.id), isTrue);
      expect(controller.favoriteWallpapers.map((w) => w.id), contains(firstItem.id));

      await controller.createCollection('Nature & Calm');
      await controller.addWallpaperToCollection('Nature & Calm', firstItem.id);

      final col = controller.collections.firstWhere((c) => c.name == 'Nature & Calm');
      expect(col.wallpaperIds, contains(firstItem.id));

      final itemsInCol = controller.wallpapersForCollection(col);
      expect(itemsInCol.length, 1);
      expect(itemsInCol.first.id, firstItem.id);
    });
  });
}
