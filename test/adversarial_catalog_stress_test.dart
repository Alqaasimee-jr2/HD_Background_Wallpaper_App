import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hd_background_wallpaper/data/services/wallpaper_catalog_service.dart';
import 'package:hd_background_wallpaper/domain/models/wallpaper_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Adversarial Catalog & Asset Stress Tests', () {
    const validCategories = <String>{
      WallpaperCatalogService.catNature,
      WallpaperCatalogService.catAnime,
      WallpaperCatalogService.catAbstract,
      WallpaperCatalogService.catBlack,
      WallpaperCatalogService.catGame,
      WallpaperCatalogService.catMinimal,
      WallpaperCatalogService.catQuotes,
      WallpaperCatalogService.catSciFiCars,
      WallpaperCatalogService.catRandom,
    };

    final fallbackList = WallpaperCatalogService.fallbackAssetFileNames;

    test('Stress Test 1: fallbackAssetFileNames length, uniqueness, and strict regex compliance', () {
      expect(fallbackList.length, 900, reason: 'Must have exactly 900 fallback entries');

      final uniqueSet = fallbackList.toSet();
      expect(uniqueSet.length, 900, reason: 'All 900 fallback entries must be unique with zero duplicates');

      final pattern = RegExp(r'^[a-z]+__[A-Za-z0-9_]+_\d{3}\.[a-z0-9]+$');
      final forbiddenPattern = RegExp(r"[@~#' ,()]");

      for (final fileName in fallbackList) {
        expect(
          forbiddenPattern.hasMatch(fileName),
          isFalse,
          reason: 'Filename "$fileName" contains forbidden special characters',
        );
        expect(
          pattern.hasMatch(fileName),
          isTrue,
          reason: 'Filename "$fileName" does not match required convention pattern',
        );
      }
    });

    test('Stress Test 2: Exhaustive WallpaperItem instantiation and categorizeFileName verification for all 900 files', () {
      final categoryCounts = <String, int>{};
      for (final cat in validCategories) {
        categoryCounts[cat] = 0;
      }

      for (int i = 0; i < fallbackList.length; i++) {
        final fileName = fallbackList[i];
        final assetPath = 'assets/wallpapers/$fileName';

        // 1. categorizeFileName
        final category = WallpaperCatalogService.categorizeFileName(fileName);
        expect(category.isNotEmpty, isTrue, reason: 'Empty category for $fileName');
        expect(
          validCategories.contains(category),
          isTrue,
          reason: 'Category "$category" not in validCategories for $fileName',
        );

        // Verify prefix mapping logic
        final prefix = fileName.split('__').first.toLowerCase();
        switch (prefix) {
          case 'abstract':
            expect(category, WallpaperCatalogService.catAbstract);
            break;
          case 'anime':
            expect(category, WallpaperCatalogService.catAnime);
            break;
          case 'black':
            expect(category, WallpaperCatalogService.catBlack);
            break;
          case 'game':
            expect(category, WallpaperCatalogService.catGame);
            break;
          case 'minimal':
            expect(category, WallpaperCatalogService.catMinimal);
            break;
          case 'nature':
            expect(category, WallpaperCatalogService.catNature);
            break;
          case 'quotes':
            expect(category, WallpaperCatalogService.catQuotes);
            break;
          case 'scifi':
            expect(category, WallpaperCatalogService.catSciFiCars);
            break;
          case 'random':
            expect(category, WallpaperCatalogService.catRandom);
            break;
          default:
            fail('Unknown prefix "$prefix" in file $fileName');
        }

        categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;

        // 2. buildFromAssetPath & WallpaperItem instantiation
        final item = WallpaperCatalogService.buildFromAssetPath(assetPath);

        expect(item.id, assetPath);
        expect(item.path, assetPath);
        expect(item.fileName, fileName);
        expect(item.category, category);
        expect(item.source, WallpaperSource.asset);
        expect(item.resolutionLabel, '4K UHD');
        expect(item.accentColorHex.startsWith('#'), isTrue);
        expect(item.accentColorHex.length, 7);

        // Verify title formatting
        expect(item.title.isNotEmpty, isTrue);
        expect(item.title.contains('__'), isFalse);
        expect(item.title.contains('.jpg'), isFalse);
        expect(item.title.contains('.png'), isFalse);
        expect(item.title.contains('.jpeg'), isFalse);
        expect(item.title.contains('.jfif'), isFalse);
        expect(item.title.contains('.webp'), isFalse);
      }

      // Ensure every single category has a healthy representation
      for (final entry in categoryCounts.entries) {
        expect(entry.value, greaterThan(30), reason: 'Category ${entry.key} has unexpectedly few items (${entry.value})');
      }
    });

    test('Stress Test 3: Adversarial inputs into categorizeFileName and formatDisplayName', () {
      // Empty string falls back safely to catRandom
      expect(WallpaperCatalogService.categorizeFileName(''), WallpaperCatalogService.catRandom);

      // Unknown prefix with game keyword falls back to catGame
      expect(WallpaperCatalogService.categorizeFileName('xyz__valorant_001.jpg'), WallpaperCatalogService.catGame);

      // Unknown prefix without keywords falls back safely to catRandom
      expect(WallpaperCatalogService.categorizeFileName('xyz__unmatched_tokens_001.jpg'), WallpaperCatalogService.catRandom);

      // Legacy files without prefixes match keyword heuristics
      expect(WallpaperCatalogService.categorizeFileName('unknown_naruto.jpg'), WallpaperCatalogService.catAnime);
      expect(WallpaperCatalogService.categorizeFileName('game_arena.jpg'), WallpaperCatalogService.catGame);
      expect(WallpaperCatalogService.categorizeFileName('unknown_file_without_clues.jpg'), WallpaperCatalogService.catRandom);

      // formatDisplayName edge cases
      expect(WallpaperCatalogService.formatDisplayName(''), 'HD Wallpaper');
      expect(WallpaperCatalogService.formatDisplayName('scifi__Cyber_City_042.jpg'), 'Cyber City');
      expect(WallpaperCatalogService.formatDisplayName('anime__Demon_Slayer_166.jpeg'), 'Demon Slayer');
      expect(WallpaperCatalogService.formatDisplayName('raw_title_name.png'), 'Raw Title Name');
    });

    test('Stress Test 4: Physical disk file scan and strict 1:1 parity with fallbackAssetFileNames', () {
      final diskDir = Directory('assets/wallpapers');
      expect(diskDir.existsSync(), isTrue, reason: 'assets/wallpapers must exist');

      final diskFiles = diskDir
          .listSync()
          .whereType<File>()
          .map((f) => f.uri.pathSegments.last.replaceAll('/', ''))
          .where((name) => name.isNotEmpty)
          .toList();

      expect(diskFiles.length, 900, reason: 'Disk directory must contain exactly 900 files');

      final diskFileSet = diskFiles.toSet();
      expect(diskFileSet.length, 900, reason: 'Disk directory must not have duplicate names');

      final fallbackSet = fallbackList.toSet();

      final missingOnDisk = fallbackSet.difference(diskFileSet);
      expect(missingOnDisk, isEmpty, reason: 'Items in fallback list missing from disk: $missingOnDisk');

      final missingInFallback = diskFileSet.difference(fallbackSet);
      expect(missingInFallback, isEmpty, reason: 'Items on disk missing from fallback list: $missingInFallback');

      // Check all files on disk are non-empty (> 0 bytes)
      for (final entity in diskDir.listSync().whereType<File>()) {
        final length = entity.lengthSync();
        expect(length, greaterThan(0), reason: 'Zero-byte file detected: ${entity.path}');
      }
    });
  });
}
