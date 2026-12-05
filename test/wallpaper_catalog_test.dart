import 'package:flutter_test/flutter_test.dart';
import 'package:hd_background_wallpaper/data/services/wallpaper_catalog_service.dart';
import 'package:hd_background_wallpaper/domain/models/wallpaper_item.dart';
import 'package:hd_background_wallpaper/presentation/state/wallpaper_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WallpaperCatalogService unit tests', () {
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
  });

  group('WallpaperController state tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test('filters by category, search query, toggles favorites, and manages custom folders', () async {
      final controller = WallpaperController();
      await controller.initialize();

      expect(controller.offlineWallpapers.length, 900);
      expect(controller.filteredOfflineWallpapers.length, 900);

      controller.setSelectedCategory(WallpaperCatalogService.catGame);
      expect(controller.filteredOfflineWallpapers, isNotEmpty);
      expect(
        controller.filteredOfflineWallpapers.every(
          (w) => w.category == WallpaperCatalogService.catGame,
        ),
        isTrue,
      );

      controller.setSelectedCategory(WallpaperCatalogService.catMinimal);
      expect(controller.filteredOfflineWallpapers, isNotEmpty);
      controller.setSelectedCategory(WallpaperCatalogService.catQuotes);
      expect(controller.filteredOfflineWallpapers, isNotEmpty);
      controller.setSelectedCategory(WallpaperCatalogService.catSciFiCars);
      expect(controller.filteredOfflineWallpapers, isNotEmpty);

      controller.setSelectedCategory(WallpaperCatalogService.catAll);
      controller.setSearchQuery('valorant');
      expect(controller.filteredOfflineWallpapers, isNotEmpty);
      expect(
        controller.filteredOfflineWallpapers.every(
          (w) => w.fileName.toLowerCase().contains('valorant'),
        ),
        isTrue,
      );

      controller.setSearchQuery('');
      final firstId = controller.offlineWallpapers.first.id;
      expect(controller.isFavorite(firstId), isFalse);

      await controller.toggleFavorite(firstId);
      expect(controller.isFavorite(firstId), isTrue);
      expect(controller.favoriteWallpapers.length, 1);

      await controller.createCollection('Cyberpunk Favorites');
      await controller.addWallpaperToCollection('Cyberpunk Favorites', firstId);

      final customFolder = controller.collections.firstWhere(
        (c) => c.name == 'Cyberpunk Favorites',
      );
      expect(customFolder.wallpaperIds, contains(firstId));

      await controller.removeWallpaperFromCollection(
        'Cyberpunk Favorites',
        firstId,
      );
      final updatedFolder = controller.collections.firstWhere(
        (c) => c.name == 'Cyberpunk Favorites',
      );
      expect(updatedFolder.wallpaperIds, isNot(contains(firstId)));

      controller.setMockupMode(MockupMode.lockScreen);
      expect(controller.mockupMode, MockupMode.lockScreen);
    });
  });
}
