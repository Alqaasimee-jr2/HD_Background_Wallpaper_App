# Original User Request

## 2026-10-15T16:10:04Z

# Teamwork Project Prompt

A complete modernization of the Flutter HD Background Wallpaper Studio application including documentation rewrite, custom app icon & animated splash screen, image asset sanitization and renaming, centralized category hub, comprehensive multi-mode theming (Light/Dark/System/Custom), functional wallpaper custom settings, and smooth Back-to-Top navigation.

Working directory: C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App
Integrity mode: development

## Requirements

### R1. Repository Documentation & Architecture Showcase
Create a modern, comprehensive `README.md` and documentation covering project features, architecture diagram, 900+ offline catalog and Cloud 4K feeds, setup/installation, APK build instructions, and the theme/settings system.

### R2. Custom App Icon & Branded Animated Splash Screen
Integrate a custom high-resolution app icon across Android and iOS launchers using `flutter_launcher_icons`. Implement a branded Flutter animated splash screen with fluid loading transitions into the main app.

### R3. Image Asset Naming Sanitization & Catalog Synchronization
Audit all 900 images in `assets/wallpapers/`. Identify and rename vague filenames (raw UUIDs, MD5 hashes, short cryptic names like `abs1.jpg`, `bbbb.jpg`, and symbol clutter with `@`, `~`, `#`). Synchronize `WallpaperCatalogService` and fallback asset lists so all 900 wallpapers remain cleanly indexed with human-readable titles.

### R4. Centralized Categories Hub & Homepage UI/UX Optimization
Reorganize the Explore screen into curated spotlights, daily highlights, and quick category shortcuts rather than dumping 900 wallpapers on the homepage. Elevate the Categories tab into a rich centralized directory with count badges and live previews. Implement smooth Back-to-Top buttons across all scrollable feeds.

### R5. Advanced Theming & Persisted Wallpaper Custom Settings
Upgrade `ThemeController` to support Light, Dark, System, and Custom theme modes with user-configurable accent palettes. Implement a dedicated `WallpaperSettingsController` backed by `SharedPreferences` to replace placeholder switches with functional controls (grid column density, download quality, default launch tab, and cache management).

## Acceptance Criteria

### Quality & Functionality Verification
- [ ] `flutter analyze` passes with zero errors and zero warnings.
- [ ] `flutter test` executes and passes all test suites.
- [ ] All 900 wallpaper image assets load without missing files or broken manifest entries.
- [ ] Zero image files retain raw UUIDs, hashes, or symbol clutter (`@`, `~`, `#`).
- [ ] App launches with the branded animated splash screen before transitioning to the home shell.
- [ ] Launcher icons are properly generated for Android and iOS.
- [ ] Categories tab functions as a centralized browsing hub with accurate counts and instant navigation.
- [ ] Theme changes (Light, Dark, System, Custom) apply immediately and persist across app reloads.
- [ ] Wallpaper custom settings (grid density, launch tab, quality, auto-save) persist across restarts.
- [ ] Floating Back-to-Top button appears past 350px scroll and smoothly resets scroll offset to top.
- [ ] `README.md` is complete, professional, and well-structured.
