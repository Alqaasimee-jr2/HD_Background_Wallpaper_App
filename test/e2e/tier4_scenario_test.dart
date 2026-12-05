import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hd_background_wallpaper/data/services/wallpaper_catalog_service.dart';
import 'package:hd_background_wallpaper/domain/models/wallpaper_item.dart';
import 'package:hd_background_wallpaper/presentation/screens/wallpaper_detail_screen.dart';
import 'package:hd_background_wallpaper/presentation/state/wallpaper_controller.dart';
import 'e2e_contracts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Tier 4: Real-World Application Scenarios', () {
    testWidgets('Scenario 1: Complete App Cold Launch & Onboarding Session', (WidgetTester tester) async {
      final themeCtrl = E2EThemeController();
      final settingsCtrl = E2ESettingsController();
      final wallpaperCtrl = WallpaperController();

      var isAppReady = false;

      // Mount app starting on splash screen
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              if (!isAppReady) {
                return E2ESplashScreenWidget(
                  duration: const Duration(milliseconds: 300),
                  onInitialized: () {
                    isAppReady = true;
                  },
                );
              }
              return Scaffold(
                appBar: AppBar(title: const Text('N3R- WALLPAPERS')),
                body: const Center(child: Text('Home Feed Loaded')),
              );
            },
          ),
        ),
      );

      // Verify branded splash appearance
      expect(find.text('N3R- WALLPAPERS'), findsOneWidget);
      expect(find.text('Curated Ultra HD Wallpapers'), findsOneWidget);

      // Parallel initialization of controllers during splash
      await Future.wait([
        themeCtrl.initialize(),
        settingsCtrl.initialize(),
        wallpaperCtrl.initialize(),
      ]);

      expect(themeCtrl.isInitialized, isTrue);
      expect(settingsCtrl.isInitialized, isTrue);
      expect(wallpaperCtrl.isInitialized, isTrue);
      expect(wallpaperCtrl.offlineWallpapers.length, 900);

      // Complete splash transition
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(isAppReady, isTrue);

      // Verify Curated Spotlight Carousel generation
      final spotlights = wallpaperCtrl.spotlightWallpapers;
      expect(spotlights.length, greaterThanOrEqualTo(6));
      for (final spot in spotlights) {
        expect(spot.title, isNotEmpty);
        expect(spot.accentColorHex, isNotEmpty);
      }
    });

    testWidgets('Scenario 2: Explore Browsing, Deep Scrolling, and Smooth Back-to-Top Navigation', (WidgetTester tester) async {
      final wallpaperCtrl = WallpaperController();
      await wallpaperCtrl.initialize();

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

      // Verify at top of list
      expect(scrollController.offset, 0.0);
      expect(find.byKey(const ValueKey('back_to_top_fab')), findsNothing);

      // Scroll deep into feed past 350px
      scrollController.jumpTo(700.0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('back_to_top_fab')), findsOneWidget);

      // Tap Back-to-Top floating button
      await tester.tap(find.byKey(const ValueKey('back_to_top_fab')));
      await tester.pumpAndSettle();

      expect(scrollController.offset, 0.0);
      expect(find.byKey(const ValueKey('back_to_top_fab')), findsNothing);

      // Browse to Category: Nature
      wallpaperCtrl.setSelectedCategory(WallpaperCatalogService.catNature);
      final natureWallpapers = wallpaperCtrl.filteredOfflineWallpapers;
      expect(natureWallpapers, isNotEmpty);
      expect(
        natureWallpapers.every((w) => w.category == WallpaperCatalogService.catNature),
        isTrue,
      );
    });

    testWidgets('Scenario 3: Wallpaper Inspection, Live Mockup Switching, and Direct Favorite', (WidgetTester tester) async {
      final wallpaperCtrl = WallpaperController();
      await wallpaperCtrl.initialize();

      const sampleItem = WallpaperItem(
        id: 'assets/wallpapers/nature_bg.jpg',
        title: 'Emerald Forest Mist',
        path: 'assets/wallpapers/nature_bg.jpg',
        category: 'Nature',
        source: WallpaperSource.asset,
        accentColorHex: '#2ECC71',
        resolutionLabel: '4K UHD',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: WallpaperDetailScreen(
            item: sampleItem,
            controller: wallpaperCtrl,
          ),
        ),
      );
      await tester.pump();

      // Verify initial detail screen render
      expect(find.text('Clean'), findsOneWidget);
      expect(find.text('Lock Screen'), findsOneWidget);
      expect(find.text('Home Screen'), findsOneWidget);
      expect(find.text('Set Wallpaper'), findsOneWidget);

      // 1. Inspect Lock Screen Mockup
      await tester.tap(find.text('Lock Screen'));
      await tester.pump();
      expect(find.text('Lock screen depth & contrast check active.'), findsOneWidget);

      // 2. Inspect Home Screen Mockup
      await tester.tap(find.text('Home Screen'));
      await tester.pump();
      expect(find.text('Search apps, web & widgets...'), findsOneWidget);

      // 3. Switch back to Clean
      await tester.tap(find.text('Clean'));
      await tester.pump();
      expect(find.text('Search apps, web & widgets...'), findsNothing);

      // 4. Toggle favorite directly on this item
      expect(wallpaperCtrl.isFavorite(sampleItem.id), isFalse);
      await wallpaperCtrl.toggleFavorite(sampleItem.id);
      expect(wallpaperCtrl.isFavorite(sampleItem.id), isTrue);
    });

    test('Scenario 4: Personalization Power Session (AMOLED Custom Theme, Grid Density, Cache Purge)', () async {
      final themeCtrl = E2EThemeController();
      final settingsCtrl = E2ESettingsController();

      await themeCtrl.initialize();
      await settingsCtrl.initialize();

      // 1. Apply AMOLED Crimson Ember Custom Theme
      const amoledEmber = Color(0xFFFF1744);
      await themeCtrl.setAppThemeMode(AppThemeMode.custom);
      await themeCtrl.setSeedColor(amoledEmber);

      expect(themeCtrl.appThemeMode, AppThemeMode.custom);
      expect(themeCtrl.seedColor, amoledEmber);

      final amoledTheme = themeCtrl.buildThemeData(Brightness.dark);
      expect(amoledTheme.colorScheme.primary, amoledEmber);
      expect(amoledTheme.scaffoldBackgroundColor, const Color(0xFF06080D)); // True AMOLED Dark

      // 2. Adjust Grid Density to Compact (3 columns)
      await settingsCtrl.setGridDensity(GridDensity.compact);
      expect(settingsCtrl.gridDensity, GridDensity.compact);

      // 3. Set Default Launch Tab to Collections
      await settingsCtrl.setDefaultLaunchTab(LaunchTab.collections);
      expect(settingsCtrl.defaultLaunchTab, LaunchTab.collections);
      expect(settingsCtrl.defaultLaunchTabIndex, 3);

      // 4. Inspect cache size and execute cache clear
      expect(settingsCtrl.cacheSizeFormatted, isNot('0.0 MB'));
      await settingsCtrl.clearCache();
      expect(settingsCtrl.cacheSizeFormatted, '0.0 MB');

      // 5. Verify persistence in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(E2EThemeController.keyThemeMode), AppThemeMode.custom.index);
      expect(prefs.getInt(E2EThemeController.keySeedColor), amoledEmber.toARGB32());
      expect(prefs.getInt(E2ESettingsController.keyGridDensity), GridDensity.compact.index);
      expect(prefs.getInt(E2ESettingsController.keyLaunchTab), LaunchTab.collections.index);
    });
  });
}
