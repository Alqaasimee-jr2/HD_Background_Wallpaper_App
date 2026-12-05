import 'package:flutter_test/flutter_test.dart';
import 'package:hd_background_wallpaper/data/services/wallpaper_catalog_service.dart';
import 'package:hd_background_wallpaper/domain/models/wallpaper_item.dart';
import 'package:hd_background_wallpaper/domain/models/wallpaper_settings_models.dart';
import 'package:hd_background_wallpaper/presentation/state/wallpaper_controller.dart';
import 'package:hd_background_wallpaper/presentation/state/wallpaper_settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Cloud Wallpapers & Catalog Expansion Verification', () {
    test('Cloud wallpapers catalog contains exactly 108 high-resolution 4K items', () {
      final service = WallpaperCatalogService();
      final cloudWallpapers = service.getCloudWallpapers();

      expect(cloudWallpapers.length, 108);

      final uniqueIds = <String>{};
      final uniquePaths = <String>{};
      final categoryCounts = <String, int>{};

      for (final item in cloudWallpapers) {
        expect(uniqueIds.add(item.id), isTrue, reason: 'Duplicate cloud wallpaper ID: ${item.id}');
        expect(uniquePaths.add(item.path), isTrue, reason: 'Duplicate cloud wallpaper path: ${item.path}');
        expect(item.source, WallpaperSource.cloud);
        expect(item.path.startsWith('https://images.unsplash.com/photo-'), isTrue);
        expect(item.accentColorHex.startsWith('#'), isTrue);
        expect(item.title.isNotEmpty, isTrue);

        categoryCounts[item.category] = (categoryCounts[item.category] ?? 0) + 1;
      }

      final expectedCategories = <String>[
        'Cyberpunk',
        'Space',
        'Nature',
        'AMOLED',
        'Anime',
        'Minimal',
        'Architecture',
        'Cars',
        'Abstract',
      ];

      for (final cat in expectedCategories) {
        expect(
          categoryCounts[cat],
          12,
          reason: 'Category "$cat" expected 12 wallpapers but found ${categoryCounts[cat]}',
        );
      }
    });

    test('Cloud topics contain all 10 topics with "All" and expanded categories', () {
      final topics = WallpaperCatalogService.cloudTopics;
      expect(topics, containsAll(<String>[
        'All',
        'Cyberpunk',
        'Space',
        'Nature',
        'AMOLED',
        'Anime',
        'Minimal',
        'Architecture',
        'Cars',
        'Abstract',
      ]));
    });

    test('WallpaperController filters cloud stream by topic with precision', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final controller = WallpaperController();
      await controller.initialize();

      expect(controller.cloudWallpapers.length, 108);

      controller.setSelectedCloudTopic('All');
      expect(controller.filteredCloudWallpapers.length, 108);

      controller.setSelectedCloudTopic('Cyberpunk');
      expect(controller.filteredCloudWallpapers.length, 12);
      expect(controller.filteredCloudWallpapers.every((item) => item.category == 'Cyberpunk'), isTrue);

      controller.setSelectedCloudTopic('Cars');
      expect(controller.filteredCloudWallpapers.length, 12);
      expect(controller.filteredCloudWallpapers.every((item) => item.category == 'Cars'), isTrue);

      controller.setSelectedCloudTopic('Abstract');
      expect(controller.filteredCloudWallpapers.length, 12);
      expect(controller.filteredCloudWallpapers.every((item) => item.category == 'Abstract'), isTrue);
    });
  });

  group('Real Wallpaper Settings & Cache Management Verification', () {
    test('Settings controller calculates real memory cache and clears safely', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final settingsController = WallpaperSettingsController();
      await settingsController.initialize();

      expect(settingsController.isInitialized, isTrue);
      expect(settingsController.cacheSizeBytes >= 0, isTrue);
      expect(settingsController.cacheSizeFormatted.endsWith('MB'), isTrue);

      await settingsController.clearCache();
      expect(settingsController.cacheSizeBytes >= 0, isTrue);
    });

    test('Settings controller persists autoSaveToGallery and downloadQuality', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final settingsController = WallpaperSettingsController();
      await settingsController.initialize();

      expect(settingsController.autoSaveToGallery, isFalse);
      await settingsController.setAutoSaveToGallery(true);
      expect(settingsController.autoSaveToGallery, isTrue);

      expect(settingsController.downloadQuality, DownloadQuality.high);
      await settingsController.setDownloadQuality(DownloadQuality.ultra);
      expect(settingsController.downloadQuality, DownloadQuality.ultra);

      // Verify persistence across new instance
      final reloadedController = WallpaperSettingsController();
      await reloadedController.initialize();
      expect(reloadedController.autoSaveToGallery, isTrue);
      expect(reloadedController.downloadQuality, DownloadQuality.ultra);
    });
  });
}
