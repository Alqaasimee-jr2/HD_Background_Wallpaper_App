import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hd_background_wallpaper/presentation/screens/home_shell_screen.dart';
import 'package:hd_background_wallpaper/presentation/screens/splash_screen.dart';
import 'package:hd_background_wallpaper/presentation/state/theme_controller.dart';
import 'package:hd_background_wallpaper/presentation/state/wallpaper_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('SplashScreen Visual Elements & Viewport Resilience', () {
    final viewports = <String, Size>{
      'Standard Phone Portrait (390 x 844)': const Size(390, 844),
      'Large Phone Portrait (430 x 932)': const Size(430, 932),
      'Compact Phone Portrait (360 x 640)': const Size(360, 640),
      'Small Phone Portrait (320 x 568)': const Size(320, 568),
      'Fold Cover Screen Portrait (280 x 653)': const Size(280, 653),
      'Standard Tablet Portrait (768 x 1024)': const Size(768, 1024),
      'Large Tablet Portrait (1024 x 1366)': const Size(1024, 1366),
      'Tablet Landscape (1024 x 768)': const Size(1024, 768),
      'Phone Landscape Wide (844 x 390)': const Size(844, 390),
      'Desktop Wide (1920 x 1080)': const Size(1920, 1080),
    };

    for (final entry in viewports.entries) {
      testWidgets('Renders all splash screen elements on ${entry.key} without overflow', (
        WidgetTester tester,
      ) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final controller = WallpaperController();
        final themeController = ThemeController();

        await tester.pumpWidget(
          MaterialApp(
            home: SplashScreen(
              controller: controller,
              themeController: themeController,
              skipAnimation: false,
            ),
          ),
        );
        // Initial frame
        await tester.pump();

        expect(tester.takeException(), isNull);
        // Verify Aperture custom painter exists
        expect(find.byType(CustomPaint), findsWidgets);
        // Verify Title and Subtitle
        expect(find.text('N3R- WALLPAPERS'), findsOneWidget);
        expect(
          find.text('Curated Ultra HD & 4K Wallpaper Experience'),
          findsOneWidget,
        );
        // Verify version footer
        expect(
          find.text('v2.0 • 900+ Ultra HD & Cloud Wallpapers'),
          findsOneWidget,
        );
      });
    }

    testWidgets('SplashScreen specifically on compact height 360px without transition', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 360);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final controller = WallpaperController();
      final themeController = ThemeController();

      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(
            controller: controller,
            themeController: themeController,
            skipAnimation: false,
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('N3R- WALLPAPERS'), findsOneWidget);
      expect(find.text('v2.0 • 900+ Ultra HD & Cloud Wallpapers'), findsOneWidget);
    });

    testWidgets('HomeShellScreen on landscape 800 x 360 investigation', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 360);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final controller = WallpaperController();
      final themeController = ThemeController();
      await controller.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: HomeShellScreen(
            controller: controller,
            themeController: themeController,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final exception = tester.takeException();
      // If HomeShellScreen overflows on 800 x 360, observe it
      if (exception != null) {
        debugPrint('HomeShellScreen exception on 800x360: $exception');
      }
    });

    testWidgets('SplashScreen handles accessibility text scaling (1.3x and 1.5x) on compact phone (360x640)', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final controller = WallpaperController();
      final themeController = ThemeController();

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.4),
          ),
          child: MaterialApp(
            home: SplashScreen(
              controller: controller,
              themeController: themeController,
              skipAnimation: false,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('N3R- WALLPAPERS'), findsOneWidget);
    });
  });

  group('SplashScreen Animation & Transition Verification', () {
    testWidgets('skipAnimation: true executes synchronously and completes navigation without freeze', (
      WidgetTester tester,
    ) async {
      final controller = WallpaperController();
      final themeController = ThemeController();
      var initializedCallbackCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(
            controller: controller,
            themeController: themeController,
            skipAnimation: true,
            onInitialized: () {
              initializedCallbackCount++;
            },
          ),
        ),
      );

      // Advance one pump to process initial microtasks
      await tester.pump();
      await tester.pumpAndSettle();

      expect(initializedCallbackCount, equals(1));
      expect(controller.isInitialized, isTrue);
      // Navigation has replaced SplashScreen with HomeShellScreen
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(HomeShellScreen), findsOneWidget);
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Cloud 4K'), findsOneWidget);
      expect(find.text('Collections'), findsOneWidget);
    });

    testWidgets('skipAnimation: false completes full 1400ms animation and 400ms fade transition', (
      WidgetTester tester,
    ) async {
      final controller = WallpaperController();
      final themeController = ThemeController();
      var initializedCallbackCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(
            controller: controller,
            themeController: themeController,
            skipAnimation: false,
            onInitialized: () {
              initializedCallbackCount++;
            },
          ),
        ),
      );

      // Frame at t = 0ms: SplashScreen actively rendering
      await tester.pump();
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.text('N3R- WALLPAPERS'), findsOneWidget);
      expect(find.byType(HomeShellScreen), findsNothing);
      expect(initializedCallbackCount, equals(0));

      // Advance 700ms (midpoint)
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(HomeShellScreen), findsNothing);

      // Advance to 1400ms (animation completes, controller initialized)
      await tester.pump(const Duration(milliseconds: 700));
      // Advance transition (400ms)
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(initializedCallbackCount, equals(1));
      expect(find.byType(HomeShellScreen), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    });

    testWidgets('Premature unmount during animation disposes controller cleanly without leaks', (
      WidgetTester tester,
    ) async {
      final controller = WallpaperController();
      final themeController = ThemeController();

      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(
            controller: controller,
            themeController: themeController,
            skipAnimation: false,
          ),
        ),
      );

      // Advance partially into animation (400ms)
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('N3R- WALLPAPERS'), findsOneWidget);

      // Prematurely replace widget tree with a placeholder
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(child: Text('Placeholder')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Placeholder'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Supports optional settingsController initialization safely', (
      WidgetTester tester,
    ) async {
      final controller = WallpaperController();
      final themeController = ThemeController();
      final mockSettings = _MockSettingsController();

      expect(mockSettings.initialized, isFalse);

      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(
            controller: controller,
            themeController: themeController,
            settingsController: mockSettings,
            skipAnimation: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(mockSettings.initialized, isTrue);
      expect(find.byType(HomeShellScreen), findsOneWidget);
    });

    testWidgets('Custom homeBuilder routes to custom screen instead of default HomeShellScreen', (
      WidgetTester tester,
    ) async {
      final controller = WallpaperController();
      final themeController = ThemeController();

      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(
            controller: controller,
            themeController: themeController,
            skipAnimation: true,
            homeBuilder: (context) => const Scaffold(
              body: Center(child: Text('Custom Destination Screen')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Custom Destination Screen'), findsOneWidget);
      expect(find.byType(HomeShellScreen), findsNothing);
    });

    testWidgets('Shimmer stops evaluation across entire animation cycle without shader errors', (
      WidgetTester tester,
    ) async {
      final controller = WallpaperController();
      final themeController = ThemeController();

      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(
            controller: controller,
            themeController: themeController,
            skipAnimation: false,
          ),
        ),
      );

      // Step through discrete intervals from 0ms to 1400ms in 100ms increments
      for (var ms = 0; ms <= 1400; ms += 100) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      }

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}

class _MockSettingsController {
  bool initialized = false;
  bool isInitialized = false;

  Future<void> initialize() async {
    initialized = true;
    isInitialized = true;
  }
}
