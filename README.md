# N3R- WALLPAPERS (HD Background Wallpaper App)

<p align="center">
  <img src="assets/icons/app_icon.png" width="128" height="128" alt="N3R- WALLPAPERS Icon" style="border-radius: 28px; box-shadow: 0 8px 24px rgba(108,99,255,0.4);" />
</p>

<p align="center">
  <b>A modern, high-performance Flutter wallpaper studio featuring 900+ offline 4K UHD assets, dynamic cloud feeds, live mockup previews, centralized category hub, and multi-mode custom theming.</b>
</p>

<p align="center">
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter"></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" alt="Dart"></a>
  <a href="#"><img src="https://img.shields.io/badge/Offline%20Catalog-900%2B%20Wallpapers-6C63FF" alt="Offline Catalog"></a>
  <a href="#"><img src="https://img.shields.io/badge/Resolution-4K%20UHD-00E5FF" alt="Resolution"></a>
  <a href="#"><img src="https://img.shields.io/badge/Theme-Light%20%7C%20Dark%20%7C%20Custom-FF9100" alt="Theme"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-success" alt="License"></a>
</p>

---

## 🌟 Key Features

### 🖼️ 900+ Curated Offline Wallpapers (Zero Clutter)
- **100% Curated & Standardized**: All 900 bundled wallpapers are indexed with canonical naming (`<category>__<Title>_<3digits>.<ext>`) eliminating all UUIDs, raw hashes, and symbol clutter (`@`, `~`, `#`).
- **9 Specialized Categories**:
  - 🌲 **Nature**: Alpine wilderness, misty ridges, turquoise lakes, coastal waves, and autumn foliage.
  - ⚡ **Anime**: Iconic shinobi, cursed energy, demon slayers, saiyan auras, and twilight horizons.
  - 🎨 **Abstract Art**: Prismatic mesh, fluid acrylic gradients, oil impasto, and floating spheres.
  - 🌑 **Black & AMOLED**: True deep blacks (`#000000`), minimal line art, and glowing neon silhouettes for battery conservation.
  - 🎮 **Game Wallpapers**: Cyberpunk soldiers, tactical heroes, fantasy battlefields, and retro arcade titles.
  - 🏛️ **Minimal & Aesthetic**: Clean negative space, pastel architecture, serene geometry, and paper-cut textures.
  - 💬 **Quotes & Motivation**: Bold typography, daily affirmations, and inspirational lettering.
  - 🚗 **Sci-Fi, Movies & Cars**: Supercars, futuristic cyber grids, orbital space nebulae, and cosmic galaxies.
  - 🎲 **Random Wallpapers**: Artistic dice, chess masters, surreal illustrations, and unique creative photography.

### 🚀 Branded Custom Icon & Animated Splash Screen
- **Master 1024x1024 Launcher Icon**: Configured across Android (`mipmap-*` with adaptive foreground & dark background) and iOS (`AppIcon.appiconset`).
- **Fluid Camera Aperture Splash**: Mathematical aperture custom painter with glowing neon radial gradients, smooth aperture dilation, scale/fade transitions, and asynchronous controller bootstrap.

### 🗂️ Centralized Categories Hub
- **Dedicated Browsing Hub**: Say goodbye to infinite home screen dumps. The dedicated Categories tab organizes wallpapers into curated worlds with live wallpaper counts, accent badges, and preview cards.
- **Category Filter**: Instant search within categories to find matching aesthetics in real-time.

### 🏠 Curated Explore Experience
- **Story-Mode & AMOLED Spotlight Carousel**: Featured horizontal reel highlighting the best daily and negative space picks.
- **Category Quick-Jump Shortcuts**: Fast-access horizontal chip rail to filter immediately or one-tap jump to the Categories Hub.
- **Adaptive Grid Density**: Easily toggle between Standard (2–3 columns), Compact (3–4 columns), and Spacious layouts.

### 📱 Live Mockup Studio & Color Filters
- **Interactive Device Mockups**: Test wallpapers before applying:
  - **Clean Mode**: Pure unadorned wallpaper inspection.
  - **Lock Screen Mockup**: Real-time digital clock, date, notification pill, camera, and flashlight buttons.
  - **Home Screen Mockup**: Authentic iOS/Android app grid layout and dock overlay.
- **Live Color Filters**: Apply Warm Golden, Cool Cyan, AMOLED Monochrome, Matrix Emerald, High Contrast, or Inverted filters in real-time.

### 🎨 Advanced Multi-Mode Theming Engine
- **4 Distinct Theme Modes**:
  - ☀️ **Light Mode**: Crisp white surfaces and high-contrast typography.
  - 🌙 **Dark Mode**: Sleek dark slate surfaces (`#111520`) with deep background (`#06080D`).
  - 📱 **System Mode**: Follows the host operating system's brightness.
  - 🎨 **Custom Mode**: Personalize the app's signature accent color across 7 designer palettes (Cyber Violet, Neon Amber, Electric Cyan, Emerald Aurora, Crimson Ember, Sunset Rose, Deep Sapphire).

### ⚙️ Persisted Wallpaper Custom Settings
- **Customizable Preferences**:
  - **Grid Density**: Standard vs. Compact vs. Spacious.
  - **Download Quality**: Standard (Balanced) vs. High (Full HD) vs. Ultra (Original 4K).
  - **Default Launch Page**: Choose your preferred starting tab (Explore, Categories Hub, Cloud 4K, or Collections).
  - **Auto-Save to Gallery**: Automatically save applied wallpapers to local device photos.
  - **Cache Management**: Live cache size indicator with one-tap cache purging.

### ⬆️ Universal Smooth Back-to-Top Navigation
- A floating action button smoothly animates into view whenever scrolling past **350px** across all feeds (Explore, Categories, Cloud 4K, Collections, and Category Detail), smoothly returning to the top with a cubic curve.

---

## 🏗️ Architecture & Project Structure

The project follows a clean, modular Flutter architecture separating Data, Domain, and Presentation layers:

```
HD_Background_Wallpaper_App/
├── android/                             # Android native build & mipmap icons
├── assets/
│   ├── icons/                           # 1024x1024 master app icon & adaptive foreground
│   └── wallpapers/                      # 900 standardized 4K UHD wallpaper assets
├── ios/                                 # iOS native build & AppIcon catalog
├── lib/
│   ├── data/
│   │   └── services/
│   │       ├── collections_storage_service.dart # SharedPreferences favorites & folders
│   │       ├── native_wallpaper_bridge.dart     # System wallpaper setter channel
│   │       └── wallpaper_catalog_service.dart   # 900-item offline catalog & O(1) prefix router
│   ├── domain/
│   │   └── models/
│   │       ├── custom_collection.dart           # User collection folder model
│   │       ├── theme_palette.dart               # AppThemeMode & AccentPaletteOption
│   │       ├── wallpaper_item.dart              # Unified offline/cloud wallpaper entity
│   │       └── wallpaper_settings_models.dart   # GridDensity, DownloadQuality, LaunchTab
│   ├── presentation/
│   │   ├── screens/
│   │   │   ├── categories_tab.dart              # Centralized Categories Hub
│   │   │   ├── category_wallpapers_screen.dart  # Filtered category feed with search
│   │   │   ├── home_shell_screen.dart           # Adaptive scaffold, navigation & Explore
│   │   │   ├── settings_tab.dart                # Theme & wallpaper custom settings
│   │   │   ├── splash_screen.dart               # Branded animated splash screen
│   │   │   └── wallpaper_detail_screen.dart     # Fullscreen viewer & live mockups
│   │   ├── state/
│   │   │   ├── theme_controller.dart            # Multi-mode theming controller
│   │   │   ├── wallpaper_controller.dart        # Feed filtering, search & favorites
│   │   │   └── wallpaper_settings_controller.dart # Persisted studio settings
│   │   └── widgets/
│   │       ├── back_to_top_fab.dart             # Universal 350px Back-to-Top button
│   │       ├── color_filter_layer.dart          # Real-time preview color matrices
│   │       ├── live_mockup_overlays.dart        # Lock screen & home screen mockups
│   │       └── wallpaper_card.dart              # Responsive wallpaper thumbnail card
│   └── main.dart                                # Entrypoint & controller wiring
├── test/
│   ├── e2e/                                     # 4-tier requirement verification suite (31 tests)
│   ├── wallpaper_catalog_test.dart              # Catalog integrity & prefix routing tests
│   ├── widget_test.dart                         # Splash, navigation & mockup widget tests
│   └── splash_screen_stress_test.dart           # Multi-device viewport resilience tests
├── pubspec.yaml                                 # Dependencies & asset declarations
└── README.md                                    # Project documentation
```

---

## 🛠️ Getting Started & Installation

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.11.0 or newer)
- [Dart SDK](https://dart.dev/get-dart) (3.x)
- Android Studio / Xcode / VS Code with Flutter extensions

### 1. Clone the Repository
```bash
git clone https://github.com/Alqaasimee-jr2/HD_Background_Wallpaper_App.git
cd HD_Background_Wallpaper_App
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Run the Application
Launch on your connected device or emulator:
```bash
flutter run
```

### 4. Build Release APK (Android)
```bash
flutter build apk --release
```
The output APK will be located at `build/app/outputs/flutter-apk/app-release.apk`.

---

## 🧪 Testing & Verification

The project includes a comprehensive, 4-tier requirement-driven verification suite:

```bash
# Run static code analysis (0 errors, 0 warnings)
flutter analyze

# Run all 66+ unit, widget, and E2E test suites
flutter test
```

### Test Coverage Highlights:
- **Tier 1 (Feature Coverage)**: Validates 900 assets, category routing, animated splash transitions, search filtering, and Back-to-Top trigger.
- **Tier 2 (Boundary & Corner Cases)**: Verifies exact `350.0px` scroll boundary, rapid theme switching convergence, set integrity under concurrent favorites toggles, and null preference fallbacks.
- **Tier 3 (Cross-Feature Combinations)**: Verifies theme switches alongside custom folder creation, offline + cloud co-existence, and simulated cold restarts.
- **Tier 4 (Real-World Scenarios)**: Verifies complete user journeys from splash cold launch to wallpaper inspection, mockup previewing, and settings customization.
- **Viewport Resilience**: Validated across phone, fold, tablet, and desktop viewports without overflow errors.

---

## 🤝 Contributing

Contributions, bug reports, and feature requests are welcome!
1. Fork the Project.
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`).
3. Commit your Changes (`git commit -m 'feat: Add some AmazingFeature'`).
4. Push to the Branch (`git push origin feature/AmazingFeature`).
5. Open a Pull Request.

---

## 📜 License

Distributed under the MIT License. See [LICENSE](LICENSE) for more information.
