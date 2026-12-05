import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hd_background_wallpaper/presentation/state/wallpaper_controller.dart';
import 'e2e_contracts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Tier 2: Boundary & Corner Cases', () {
    // --- 1. Empty, Whitespace & Special Character Queries ---
    test('Boundary: Empty and whitespace-only search queries gracefully return full catalog', () async {
      final controller = WallpaperController();
      await controller.initialize();

      // Empty query
      controller.setSearchQuery('');
      expect(controller.filteredOfflineWallpapers.length, 900);

      // Whitespace only
      controller.setSearchQuery('   ');
      expect(controller.filteredOfflineWallpapers.length, 900);

      // Tab / newline whitespace
      controller.setSearchQuery('\t\n  \r');
      expect(controller.filteredOfflineWallpapers.length, 900);
    });

    test('Boundary: Search queries with special characters and symbols execute safely without crashing', () async {
      final controller = WallpaperController();
      await controller.initialize();

      // Special characters often prone to regex or escaping issues
      controller.setSearchQuery('!@#\$%^&*()_+-=[]{}|;:",.<>?/~`');
      expect(controller.filteredOfflineWallpapers, isEmpty);
      expect(true, isTrue);

      // Single quotes, double quotes, backslashes
      controller.setSearchQuery('\'"\\');
      expect(controller.filteredOfflineWallpapers, isEmpty);

      // Query with mixed case and trailing spaces
      controller.setSearchQuery('   ANIME   ');
      expect(controller.filteredOfflineWallpapers, isNotEmpty);
      expect(
        controller.filteredOfflineWallpapers.every(
          (w) =>
              w.category.toLowerCase().contains('anime') ||
              w.title.toLowerCase().contains('anime') ||
              w.fileName.toLowerCase().contains('anime'),
        ),
        isTrue,
      );
    });

    // --- 2. Invalid & Non-Existent Categories ---
    test('Boundary: Invalid or unrecognized category names handle gracefully', () async {
      final controller = WallpaperController();
      await controller.initialize();

      controller.setSelectedCategory('NON_EXISTENT_CATEGORY_XYZ');
      expect(controller.filteredOfflineWallpapers, isEmpty);

      final count = controller.countForCategory('NON_EXISTENT_CATEGORY_XYZ');
      expect(count, 0);

      // Cover for non-existent category falls back safely
      final cover = controller.coverForCategory('NON_EXISTENT_CATEGORY_XYZ');
      expect(cover, isNotNull); // Falls back to first wallpaper
    });

    // --- 3. Out-of-Bounds Tab Indices & Clamping ---
    test('Boundary: Out-of-bounds tab index falls back to valid default tab', () async {
      final settings = E2ESettingsController();

      // Test negative index in SharedPreferences
      SharedPreferences.setMockInitialValues(<String, Object>{
        E2ESettingsController.keyLaunchTab: -1,
      });
      await settings.initialize();
      expect(settings.defaultLaunchTab, LaunchTab.explore);
      expect(settings.defaultLaunchTabIndex, 0);

      // Test exceedingly large index in SharedPreferences
      SharedPreferences.setMockInitialValues(<String, Object>{
        E2ESettingsController.keyLaunchTab: 9999,
      });
      final settings2 = E2ESettingsController();
      await settings2.initialize();
      expect(settings2.defaultLaunchTab, LaunchTab.explore);
      expect(settings2.defaultLaunchTabIndex, 0);
    });

    test('Boundary: Corrupted enum index in SharedPreferences defaults safely', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        E2ESettingsController.keyGridDensity: -10,
        E2ESettingsController.keyDownloadQuality: 999,
        E2EThemeController.keyThemeMode: 42,
      });

      final settings = E2ESettingsController();
      await settings.initialize();
      expect(settings.gridDensity, GridDensity.standard);
      expect(settings.downloadQuality, DownloadQuality.high);

      final theme = E2EThemeController();
      await theme.initialize();
      expect(theme.appThemeMode, AppThemeMode.dark);
    });

    // --- 4. Scroll Offset Boundary Conditions ---
    testWidgets('Boundary: Scroll offset exactly at 350.0px boundary hides FAB, > 350.0px displays FAB', (WidgetTester tester) async {
      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: E2EBackToTopTestWidget(
            itemCount: 100,
            scrollController: scrollController,
          ),
        ),
      );
      await tester.pump();

      // Exact boundary: 350.0px
      scrollController.jumpTo(kBackToTopThreshold);
      await tester.pump();
      expect(find.byKey(const ValueKey('back_to_top_fab')), findsNothing);

      // Just over boundary: 350.5px
      scrollController.jumpTo(kBackToTopThreshold + 0.5);
      await tester.pump();
      expect(find.byKey(const ValueKey('back_to_top_fab')), findsOneWidget);

      // Reset to 0.0px
      scrollController.jumpTo(0.0);
      await tester.pump();
      expect(find.byKey(const ValueKey('back_to_top_fab')), findsNothing);

      // Negative offset (iOS bounce/overscroll simulation)
      scrollController.jumpTo(-40.0);
      await tester.pump();
      expect(find.byKey(const ValueKey('back_to_top_fab')), findsNothing);

      // Enormous offset
      scrollController.jumpTo(50000.0);
      await tester.pump();
      expect(find.byKey(const ValueKey('back_to_top_fab')), findsOneWidget);
    });

    // --- 5. Rapid State Toggling & Idempotency ---
    test('Boundary: Rapid theme toggles converge deterministically to the final selection', () async {
      final theme = E2EThemeController();
      await theme.initialize();

      // Rapidly switch between 4 theme modes
      final modes = [
        AppThemeMode.light,
        AppThemeMode.dark,
        AppThemeMode.custom,
        AppThemeMode.system,
        AppThemeMode.light,
        AppThemeMode.custom,
      ];

      for (final mode in modes) {
        await theme.setAppThemeMode(mode);
      }

      expect(theme.appThemeMode, AppThemeMode.custom);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(E2EThemeController.keyThemeMode), AppThemeMode.custom.index);
    });

    test('Boundary: Rapid favorites toggling on the same item maintains set integrity', () async {
      final controller = WallpaperController();
      await controller.initialize();

      final itemId = controller.offlineWallpapers.first.id;
      expect(controller.isFavorite(itemId), isFalse);

      // Toggle 10 times (even count -> should be false)
      for (var i = 0; i < 10; i++) {
        await controller.toggleFavorite(itemId);
      }
      expect(controller.isFavorite(itemId), isFalse);
      expect(controller.favoriteWallpapers, isEmpty);

      // Toggle once more (odd count -> should be true)
      await controller.toggleFavorite(itemId);
      expect(controller.isFavorite(itemId), isTrue);
      expect(controller.favoriteWallpapers.length, 1);
    });

    test('Boundary: Duplicate collection names (with differing casing/spacing) are deduplicated', () async {
      final controller = WallpaperController();
      await controller.initialize();

      await controller.createCollection('Cyberpunk');
      expect(controller.collections.any((c) => c.name == 'Cyberpunk'), isTrue);

      // Attempt creating duplicates
      await controller.createCollection('cyberpunk');
      await controller.createCollection('  Cyberpunk  ');
      await controller.createCollection('CYBERPUNK');

      final matching = controller.collections.where(
        (c) => c.name.toLowerCase() == 'cyberpunk',
      );
      expect(matching.length, 1);

      // Creating empty or whitespace-only collection is rejected
      final initialCount = controller.collections.length;
      await controller.createCollection('');
      await controller.createCollection('    ');
      expect(controller.collections.length, initialCount);
    });

    test('Boundary: Adding duplicate wallpapers to collection is idempotent', () async {
      final controller = WallpaperController();
      await controller.initialize();

      final firstId = controller.offlineWallpapers[0].id;
      await controller.createCollection('Favorites 2026');
      await controller.addWallpaperToCollection('Favorites 2026', firstId);
      await controller.addWallpaperToCollection('Favorites 2026', firstId); // Duplicate add

      final collection = controller.collections.firstWhere((c) => c.name == 'Favorites 2026');
      expect(collection.wallpaperIds.where((id) => id == firstId).length, 1);

      // Removing non-existent item is safe
      await controller.removeWallpaperFromCollection('Favorites 2026', 'non_existent_id');
      expect(collection.wallpaperIds.length, 1);

      // Deleting non-existent collection is safe
      await controller.deleteCollection('non_existent_collection');
      expect(controller.collections.any((c) => c.name == 'Favorites 2026'), isTrue);
    });

    // --- 6. Null SharedPreferences Values Initialization ---
    test('Boundary: Null SharedPreferences values fallback to default constants cleanly', () async {
      // Empty mock values (simulating first fresh launch)
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final settings = E2ESettingsController();
      await settings.initialize();
      expect(settings.gridDensity, GridDensity.standard);
      expect(settings.downloadQuality, DownloadQuality.high);
      expect(settings.defaultLaunchTab, LaunchTab.explore);
      expect(settings.autoSaveToGallery, isFalse);
      expect(settings.isInitialized, isTrue);

      final theme = E2EThemeController();
      await theme.initialize();
      expect(theme.appThemeMode, AppThemeMode.dark);
      expect(theme.seedColor, const Color(0xFF6C63FF));
      expect(theme.isInitialized, isTrue);
    });
  });
}
