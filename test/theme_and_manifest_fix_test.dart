import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hd_background_wallpaper/main.dart';
import 'package:hd_background_wallpaper/presentation/screens/home_shell_screen.dart';
import 'package:hd_background_wallpaper/presentation/screens/settings_tab.dart';
import 'package:hd_background_wallpaper/presentation/state/theme_controller.dart';
import 'package:hd_background_wallpaper/presentation/state/wallpaper_controller.dart';
import 'package:hd_background_wallpaper/presentation/state/wallpaper_settings_controller.dart';
import 'package:hd_background_wallpaper/domain/models/theme_palette.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Issue 1: Android Manifest assetsPaths Configuration', () {
    test('AndroidManifest.xml contains assetsPaths in android:configChanges to prevent wallpaper restart', () {
      final manifestFile = File('android/app/src/main/AndroidManifest.xml');
      expect(manifestFile.existsSync(), isTrue, reason: 'AndroidManifest.xml must exist');

      final content = manifestFile.readAsStringSync();
      expect(content.contains('assetsPaths'), isTrue,
          reason: 'assetsPaths must be declared in android:configChanges to prevent activity recreation on wallpaper change');
    });
  });

  group('Issue 2 & 4: ThemeController & Dynamic Theming (Light, Dark, Accent Colors)', () {
    test('ThemeController supports switching between Light, Dark, System and persists correctly', () async {
      final themeCtrl = ThemeController();
      await themeCtrl.initialize();

      // Default is dark
      expect(themeCtrl.appThemeMode, AppThemeMode.dark);
      expect(themeCtrl.flutterThemeMode, ThemeMode.dark);

      // Switch to Light Mode
      await themeCtrl.setAppThemeMode(AppThemeMode.light);
      expect(themeCtrl.appThemeMode, AppThemeMode.light);
      expect(themeCtrl.flutterThemeMode, ThemeMode.light);

      // Switch to System Mode
      await themeCtrl.setAppThemeMode(AppThemeMode.system);
      expect(themeCtrl.appThemeMode, AppThemeMode.system);
      expect(themeCtrl.flutterThemeMode, ThemeMode.system);

      // Check SharedPreferences persistence
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('app_theme_mode_v2'), AppThemeMode.system.index);
    });

    test('ThemeController builds valid light and dark ThemeData with seed color and custom background', () async {
      final themeCtrl = ThemeController();
      await themeCtrl.initialize();

      const testAccent = Color(0xFF00E5FF); // Electric Cyan
      await themeCtrl.setSeedColor(testAccent);

      // Verify Light Theme
      final lightTheme = themeCtrl.buildThemeData(Brightness.light);
      expect(lightTheme.brightness, Brightness.light);
      expect(lightTheme.colorScheme.primary, testAccent);
      expect(lightTheme.scaffoldBackgroundColor, const Color(0xFFF0F2F5));
      expect(lightTheme.appBarTheme.backgroundColor, const Color(0xFFF0F2F5));

      // Verify Dark Theme
      final darkTheme = themeCtrl.buildThemeData(Brightness.dark);
      expect(darkTheme.brightness, Brightness.dark);
      expect(darkTheme.colorScheme.primary, testAccent);
      expect(darkTheme.scaffoldBackgroundColor, const Color(0xFF06080D));
      expect(darkTheme.appBarTheme.backgroundColor, const Color(0xFF06080D));
    });

    test('Tapping an accent color updates seedColor without forcing dark mode when in light mode', () async {
      final themeCtrl = ThemeController();
      await themeCtrl.initialize();

      // Put in Light mode
      await themeCtrl.setAppThemeMode(AppThemeMode.light);
      expect(themeCtrl.flutterThemeMode, ThemeMode.light);

      // Change accent color to Neon Amber
      const neonAmber = Color(0xFFFF9100);
      await themeCtrl.setSeedColor(neonAmber);

      expect(themeCtrl.seedColor, neonAmber);
      // Mode remains light!
      expect(themeCtrl.appThemeMode, AppThemeMode.light);
      expect(themeCtrl.flutterThemeMode, ThemeMode.light);
    });
  });

  group('Issue 3: SettingsTab Theme Appearance UI', () {
    testWidgets('SettingsTab renders prominent Mode Cards (Light, Dark, System) and Accent Palette', (
      WidgetTester tester,
    ) async {
      final themeCtrl = ThemeController();
      final settingsCtrl = WallpaperSettingsController();
      await themeCtrl.initialize();
      await settingsCtrl.initialize();

      await tester.pumpWidget(
        MaterialApp(
          theme: themeCtrl.buildThemeData(Brightness.dark),
          home: Scaffold(
            body: SettingsTab(
              themeController: themeCtrl,
              settingsController: settingsCtrl,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify prominent Theme Mode Cards
      expect(find.text('Theme Mode'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Bright & Crisp'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('AMOLED Black'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Follows OS'), findsOneWidget);

      // Verify Accent Palette Cards
      expect(find.text('Accent Color Palette'), findsOneWidget);
      expect(find.text('Cyber Violet'), findsOneWidget);
      expect(find.text('Neon Amber'), findsOneWidget);
      expect(find.text('Electric Cyan'), findsOneWidget);
      expect(find.text('Emerald Aurora'), findsOneWidget);
      expect(find.text('Crimson Ember'), findsOneWidget);

      // Tap Light Mode card
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(themeCtrl.appThemeMode, AppThemeMode.light);

      // Tap an Accent Color (Neon Amber)
      await tester.tap(find.text('Neon Amber'));
      await tester.pumpAndSettle();
      expect(themeCtrl.seedColor, const Color(0xFFFF9100));
      // Remains in Light mode!
      expect(themeCtrl.appThemeMode, AppThemeMode.light);
    });
  });

  group('Issue 4: HomeShellScreen Theme Adaptation & Light Mode', () {
    testWidgets('HomeShellScreen renders with Light Mode scaffold background when light theme active', (
      WidgetTester tester,
    ) async {
      final wallpaperCtrl = WallpaperController();
      final themeCtrl = ThemeController();
      final settingsCtrl = WallpaperSettingsController();

      await wallpaperCtrl.initialize();
      await themeCtrl.initialize();
      await settingsCtrl.initialize();

      // Set to Light Mode with Electric Cyan accent
      await themeCtrl.setAppThemeMode(AppThemeMode.light);
      await themeCtrl.setSeedColor(const Color(0xFF00E5FF));

      await tester.pumpWidget(
        HDWallpaperStudioApp(
          controller: wallpaperCtrl,
          themeController: themeCtrl,
          settingsController: settingsCtrl,
          skipSplashAnimation: true,
        ),
      );
      await tester.pumpAndSettle();

      // Verify Scaffold uses light theme background Color(0xFFF0F2F5)
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, const Color(0xFFF0F2F5));

      // Verify AppBar uses light theme background Color(0xFFF0F2F5)
      final appBar = tester.widget<AppBar>(find.byType(AppBar).first);
      expect(appBar.backgroundColor, const Color(0xFFF0F2F5));

      // Switch to Settings tab and tap Dark
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      // Now Scaffold should be true AMOLED dark Color(0xFF06080D)
      final updatedScaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(updatedScaffold.backgroundColor, const Color(0xFF06080D));
    });
  });
}
