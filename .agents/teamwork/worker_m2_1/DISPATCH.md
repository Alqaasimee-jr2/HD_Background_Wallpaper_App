# Dispatch to worker_m2_1

- **Role**: Milestone 2 Implementation Worker (Custom App Icon & Animated Splash Screen)
- **Identity**: teamwork_preview_worker
- **Working Directory**: C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App\.agents\teamwork\worker_m2_1\
- **Project Root**: C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App
- **Original Request**: C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App\.agents\teamwork\ORIGINAL_REQUEST.md
- **Project Scope**: C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App\PROJECT.md

## Input Plans
- `C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App\.agents\teamwork\explorer_m2_1\launcher_icon_plan.md`
- `C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App\.agents\teamwork\explorer_m2_2\splash_screen_plan.md`
- `C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App\.agents\teamwork\explorer_m2_3\main_entry_test_plan.md`

## Exclusively Owned Files
- `pubspec.yaml`
- `assets/icons/app_icon.png` & `assets/icons/app_icon_foreground.png`
- `tool/generate_app_icons.py`
- `android/app/src/main/res/` & `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- `lib/presentation/screens/splash_screen.dart`
- `lib/main.dart`
- `lib/presentation/screens/home_shell_screen.dart` (line 92 unused helper fix)
- `lib/presentation/state/theme_controller.dart` (line 52 deprecated color.value fix)
- `test/widget_test.dart`
- `test/adversarial_collections_catalog_filter_test.dart` (unused import cleanup)

## Mandatory Integrity Warning
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A teamwork_preview_auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.

## Tasks
1. Generate the 1024x1024 master icon (`assets/icons/app_icon.png`) and adaptive foreground (`assets/icons/app_icon_foreground.png`) using Python Pillow script from `explorer_m2_1/launcher_icon_plan.md`.
2. Add `flutter_launcher_icons: ^0.14.3` to `pubspec.yaml` dev_dependencies, add the configuration block, and add `- assets/icons/` to assets. Run `dart run flutter_launcher_icons`. Verify Android mipmap drawables and iOS AppIcon images are generated.
3. Create `lib/presentation/screens/splash_screen.dart` using the complete code from `explorer_m2_2/splash_screen_plan.md`.
4. Update `lib/main.dart` from `explorer_m2_3/main_entry_test_plan.md` to mount `SplashScreen` and execute fluid route transition into `HomeShellScreen`.
5. Fix analyzer lints: promote `_iconForCategory` in `home_shell_screen.dart:92` to `static IconData iconForCategory(String category)`, replace `color.value` with `color.toARGB32()` in `theme_controller.dart:52`, and clean up test imports.
6. Update `test/widget_test.dart` to support `skipSplashAnimation: true` and add animated splash flow verification tests.
7. Run verification:
   - `flutter analyze` (Must achieve 0 errors, 0 warnings).
   - `flutter test` and `flutter test test/e2e/`.
8. Write `handoff.md` in your working directory and notify orchestrator.

## 2026-10-15T18:00:04Z
[Message] timestamp=2026-10-15T18:00:04Z sender=396978d3-92f4-47be-a0a4-d38a3256934c priority=MESSAGE_PRIORITY_HIGH content=You are worker_m2_1.
Your working directory is C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App\.agents\teamwork\worker_m2_1\
The project root is C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App
The original verbatim user request is at C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App\.agents\teamwork\ORIGINAL_REQUEST.md
The project master scope is at C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App\PROJECT.md
