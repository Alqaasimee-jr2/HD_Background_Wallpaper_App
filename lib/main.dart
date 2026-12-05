import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/state/theme_controller.dart';
import 'presentation/state/wallpaper_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF06080D),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  final controller = WallpaperController();
  final themeController = ThemeController();
  runApp(
    HDWallpaperStudioApp(
      controller: controller,
      themeController: themeController,
    ),
  );
}

class HDWallpaperStudioApp extends StatelessWidget {
  const HDWallpaperStudioApp({
    super.key,
    required this.controller,
    required this.themeController,
    this.settingsController,
    this.skipSplashAnimation = false,
  });

  final WallpaperController controller;
  final ThemeController themeController;
  final dynamic settingsController;
  final bool skipSplashAnimation;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        final lightTheme = themeController.buildThemeData(Brightness.light);
        final darkTheme = themeController.buildThemeData(Brightness.dark);

        final isDark = themeController.appThemeMode == AppThemeMode.dark ||
            themeController.appThemeMode == AppThemeMode.custom ||
            (themeController.appThemeMode == AppThemeMode.system &&
                WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark);

        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
            systemNavigationBarColor: isDark ? const Color(0xFF06080D) : const Color(0xFFF0F2F5),
            systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          ),
        );

        return MaterialApp(
          title: 'N3R- WALLPAPERS',
          debugShowCheckedModeBanner: false,
          themeMode: themeController.themeMode,
          theme: lightTheme,
          darkTheme: darkTheme,
          home: SplashScreen(
            controller: controller,
            themeController: themeController,
            settingsController: settingsController,
            skipAnimation: skipSplashAnimation,
          ),
        );
      },
    );
  }
}
