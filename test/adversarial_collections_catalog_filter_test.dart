import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hd_background_wallpaper/data/services/collections_storage_service.dart';
import 'package:hd_background_wallpaper/data/services/wallpaper_catalog_service.dart';
import 'package:hd_background_wallpaper/domain/models/custom_collection.dart';
import 'package:hd_background_wallpaper/presentation/state/wallpaper_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Adversarial Stress Test: CollectionsStorageService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test('Verification 1: Seeded collection paths exist on disk and decode cleanly', () async {
      final storage = CollectionsStorageService();
      final collections = await storage.loadCollections();

      expect(collections.length, 2, reason: 'Must seed exactly 2 default collections on clean launch');

      final amoledCol = collections.firstWhere((c) => c.name == 'AMOLED Setup');
      final lockCol = collections.firstWhere((c) => c.name == 'Lock Screen Picks');

      expect(amoledCol.wallpaperIds, <String>[
        'assets/wallpapers/black__Pitch_Black_Textured_Canvas_100.jpg',
        'assets/wallpapers/black__Black_Luminescent_Halo_101.jpg',
      ]);
      expect(lockCol.wallpaperIds, <String>[
        'assets/wallpapers/nature__Scenic_Wild_Landscape_087.jpg',
        'assets/wallpapers/anime__Anime_Boy_Sunset_Horizon_137.jpg',
      ]);

      final allSeededPaths = <String>[
        ...amoledCol.wallpaperIds,
        ...lockCol.wallpaperIds,
      ];

      for (final assetPath in allSeededPaths) {
        final file = File(assetPath);
        expect(
          file.existsSync(),
          isTrue,
          reason: 'Seeded wallpaper asset path "$assetPath" does not exist on disk!',
        );

        final length = file.lengthSync();
        expect(
          length,
          greaterThan(1000),
          reason: 'Seeded asset "$assetPath" is unexpectedly small ($length bytes)',
        );

        // Verify valid image header magic bytes (JPEG starts with FF D8 FF)
        final bytes = file.readAsBytesSync();
        expect(
          bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF,
          isTrue,
          reason: 'Asset "$assetPath" is not a valid JPEG format (magic bytes mismatch)',
        );

        // Decode image bytes through Flutter's image codec
        final ui.Codec codec = await ui.instantiateImageCodec(bytes);
        final ui.FrameInfo frameInfo = await codec.getNextFrame();
        final ui.Image image = frameInfo.image;

        expect(image.width, greaterThan(0), reason: 'Decoded image width must be > 0');
        expect(image.height, greaterThan(0), reason: 'Decoded image height must be > 0');
        image.dispose();
      }
    });

    test('Verification 1b: CollectionsStorageService persistence, edge cases, and corruption resilience', () async {
      final storage = CollectionsStorageService();

      // Corrupted JSON returns empty list cleanly
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('custom_collections_v3', '{invalid_json_corrupted:');
      final corrupted = await storage.loadCollections();
      expect(corrupted, isEmpty, reason: 'Corrupted JSON must return empty list without throwing');

      // Save and reload collections
      final custom = <CustomCollection>[
        CustomCollection(
          name: 'Cyberpunk Neon',
          wallpaperIds: <String>[
            'assets/wallpapers/scifi__Cyber_City_042.jpg',
            'assets/wallpapers/game__Cyberpunk_Edge_001.jpg',
          ],
          createdAt: DateTime(2026, 10, 15),
        ),
      ];
      await storage.saveCollections(custom);
      final reloaded = await storage.loadCollections();
      expect(reloaded.length, 1);
      expect(reloaded.first.name, 'Cyberpunk Neon');
      expect(reloaded.first.wallpaperIds.length, 2);

      // Favorites persistence
      expect(await storage.loadFavorites(), isEmpty);
      await storage.saveFavorites(<String>{'fav_1', 'fav_2'});
      final favs = await storage.loadFavorites();
      expect(favs, <String>{'fav_1', 'fav_2'});

      // Gallery paths persistence
      expect(await storage.loadGalleryPaths(), isEmpty);
      await storage.saveGalleryPaths(<String>['/path/one.jpg', '/path/two.jpg']);
      final gallery = await storage.loadGalleryPaths();
      expect(gallery, <String>['/path/one.jpg', '/path/two.jpg']);
    });
  });

  group('Adversarial Stress Test: WallpaperCatalogService Category Filtering', () {
    late WallpaperController controller;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      controller = WallpaperController();
      await controller.initialize();
    });

    test('Verification 2: All 9 categories partition the 900 wallpapers with strict prefix parity', () {
      expect(controller.offlineWallpapers.length, 900);

      const categoryToPrefix = <String, String>{
        WallpaperCatalogService.catAbstract: 'abstract__',
        WallpaperCatalogService.catAnime: 'anime__',
        WallpaperCatalogService.catBlack: 'black__',
        WallpaperCatalogService.catGame: 'game__',
        WallpaperCatalogService.catMinimal: 'minimal__',
        WallpaperCatalogService.catNature: 'nature__',
        WallpaperCatalogService.catQuotes: 'quotes__',
        WallpaperCatalogService.catSciFiCars: 'scifi__',
        WallpaperCatalogService.catRandom: 'random__',
      };

      expect(categoryToPrefix.length, 9, reason: 'Must have exactly 9 offline categories');

      int totalPartitionedCount = 0;
      final seenAssetPaths = <String>{};

      for (final entry in categoryToPrefix.entries) {
        final categoryName = entry.key;
        final expectedPrefix = entry.value;

        controller.setSelectedCategory(categoryName);
        controller.setSearchQuery('');

        final filtered = controller.filteredOfflineWallpapers;
        expect(
          filtered,
          isNotEmpty,
          reason: 'Category "$categoryName" returned no wallpapers!',
        );

        // Cached count helper check
        expect(
          controller.countForCategory(categoryName),
          filtered.length,
          reason: 'countForCategory mismatch for "$categoryName"',
        );

        // Every returned wallpaper MUST have category equal to queried category
        // and fileName starting with expected prefix
        for (final item in filtered) {
          expect(
            item.category,
            categoryName,
            reason: 'Item "${item.fileName}" has category "${item.category}", expected "$categoryName"',
          );
          expect(
            item.fileName.startsWith(expectedPrefix),
            isTrue,
            reason: 'Item "${item.fileName}" in category "$categoryName" does not start with "$expectedPrefix"',
          );

          // Verify no double-counting across categories (disjoint partition)
          expect(
            seenAssetPaths.contains(item.id),
            isFalse,
            reason: 'Wallpaper "${item.id}" belongs to multiple categories!',
          );
          seenAssetPaths.add(item.id);
        }

        totalPartitionedCount += filtered.length;
      }

      // Exact sum must equal 900
      expect(
        totalPartitionedCount,
        900,
        reason: 'Sum of all 9 category counts ($totalPartitionedCount) must equal total catalog size (900)',
      );
      expect(
        seenAssetPaths.length,
        900,
        reason: 'Disjoint category partition must account for all 900 unique items',
      );

      // CatAll must return all 900
      controller.setSelectedCategory(WallpaperCatalogService.catAll);
      expect(controller.filteredOfflineWallpapers.length, 900);
      expect(controller.countForCategory(WallpaperCatalogService.catAll), 900);
    });
  });

  group('Adversarial Stress Test: Search Query Filtering', () {
    late WallpaperController controller;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      controller = WallpaperController();
      await controller.initialize();
      controller.setSelectedCategory(WallpaperCatalogService.catAll);
    });

    test('Verification 3a: Partial token search (valorant, sunset, neon, amoled)', () {
      final tokens = <String>['valorant', 'sunset', 'neon', 'amoled'];

      for (final token in tokens) {
        controller.setSearchQuery(token);
        final results = controller.filteredOfflineWallpapers;

        expect(
          results,
          isNotEmpty,
          reason: 'Search for token "$token" should yield results in the 900 catalog',
        );

        // Every result MUST contain the token in title, fileName, or category
        for (final item in results) {
          final matchInTitle = item.title.toLowerCase().contains(token);
          final matchInFileName = item.fileName.toLowerCase().contains(token);
          final matchInCategory = item.category.toLowerCase().contains(token);

          expect(
            matchInTitle || matchInFileName || matchInCategory,
            isTrue,
            reason: 'Result "${item.fileName}" does not contain query token "$token"!',
          );
        }
      }
    });

    test('Verification 3b: Search by category name and title keywords', () {
      // Search by category keywords
      final categoryKeywords = <String>[
        'game',
        'anime',
        'nature',
        'black',
        'minimal',
        'quotes',
        'abstract',
        'scifi',
        'random',
      ];

      for (final kw in categoryKeywords) {
        controller.setSearchQuery(kw);
        final results = controller.filteredOfflineWallpapers;
        expect(results, isNotEmpty, reason: 'Keyword "$kw" should return matching items');
        for (final item in results) {
          final matches = item.title.toLowerCase().contains(kw) ||
              item.fileName.toLowerCase().contains(kw) ||
              item.category.toLowerCase().contains(kw);
          expect(matches, isTrue);
        }
      }

      // Search by specific title keywords
      final titleKeywords = <String>[
        'horizon',
        'warrior',
        'mountain',
        'canvas',
        'astronaut',
        'porsche',
      ];

      for (final kw in titleKeywords) {
        controller.setSearchQuery(kw);
        final results = controller.filteredOfflineWallpapers;
        expect(results, isNotEmpty, reason: 'Title keyword "$kw" should yield results');
        for (final item in results) {
          final matches = item.title.toLowerCase().contains(kw) ||
              item.fileName.toLowerCase().contains(kw) ||
              item.category.toLowerCase().contains(kw);
          expect(matches, isTrue);
        }
      }
    });

    test('Verification 3c: Adversarial edge cases in search query', () {
      // 1. Surrounding whitespace is trimmed
      controller.setSearchQuery('   valorant   ');
      final trimmedResults = controller.filteredOfflineWallpapers;
      controller.setSearchQuery('valorant');
      final rawResults = controller.filteredOfflineWallpapers;
      expect(trimmedResults.length, rawResults.length);
      expect(
        trimmedResults.map((e) => e.id).toList(),
        rawResults.map((e) => e.id).toList(),
      );

      // 2. Case insensitivity
      controller.setSearchQuery('VALORANT');
      final upperResults = controller.filteredOfflineWallpapers;
      controller.setSearchQuery('VaLoRaNt');
      final mixedResults = controller.filteredOfflineWallpapers;
      expect(upperResults.length, rawResults.length);
      expect(mixedResults.length, rawResults.length);

      // 3. Completely non-matching query returns 0 results cleanly without crash
      controller.setSearchQuery('__xyz_completely_nonexistent_token_999__');
      expect(controller.filteredOfflineWallpapers, isEmpty);

      // 4. Reset query restores all 900
      controller.setSearchQuery('');
      expect(controller.filteredOfflineWallpapers.length, 900);

      // 5. Combined Category + Search query
      controller.setSelectedCategory(WallpaperCatalogService.catGame);
      controller.setSearchQuery('valorant');
      final gameValoResults = controller.filteredOfflineWallpapers;
      expect(gameValoResults, isNotEmpty);
      for (final item in gameValoResults) {
        expect(item.category, WallpaperCatalogService.catGame);
        expect(item.fileName.toLowerCase().contains('valorant'), isTrue);
      }

      // 6. Conflicting Category + Search query yields 0 results cleanly
      // e.g. Category = Nature, but query = valorant
      controller.setSelectedCategory(WallpaperCatalogService.catNature);
      controller.setSearchQuery('valorant');
      expect(controller.filteredOfflineWallpapers, isEmpty);

      // 7. Search filtering preserves order while shuffled
      controller.setSelectedCategory(WallpaperCatalogService.catAll);
      controller.setSearchQuery('');
      controller.shuffleWallpapers();
      expect(controller.isShuffled, isTrue);
      controller.setSearchQuery('sunset');
      final shuffledSunset = controller.filteredOfflineWallpapers;
      expect(shuffledSunset, isNotEmpty);
      for (final item in shuffledSunset) {
        final matches = item.title.toLowerCase().contains('sunset') ||
            item.fileName.toLowerCase().contains('sunset') ||
            item.category.toLowerCase().contains('sunset');
        expect(matches, isTrue);
      }
      controller.resetOrder();
      expect(controller.isShuffled, isFalse);
    });
  });
}
