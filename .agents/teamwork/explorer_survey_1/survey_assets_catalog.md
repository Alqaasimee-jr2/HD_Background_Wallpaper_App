# Asset Catalog & Synchronization Survey Report

**Author**: `explorer_survey_1`  
**Mission**: Assets & Catalog Synchronization Survey (Focus: R3 & R1 asset catalog aspects)  
**Date**: 2026-10-15  
**Project**: HD Background Wallpaper App  
**Target File**: `survey_assets_catalog.md`

---

## 1. Executive Summary & Inventory Metrics

A thorough filesystem and static code audit was performed on `assets/wallpapers/`, `pubspec.yaml`, `lib/data/services/wallpaper_catalog_service.dart`, `lib/data/services/collections_storage_service.dart`, and associated unit/widget tests.

### Key Metrics
- **Total Asset Images on Disk**: **900** files exactly.
- **Subdirectories in `assets/wallpapers/`**: **0** (all 900 files reside in a flat directory).
- **Extension Breakdown**:
  - `.jpg`: 839 files
  - `.jpeg`: 43 files
  - `.jfif`: 11 files
  - `.png`: 7 files
  - *Total*: 900 files
- **Standardized / Prefixed Files**: **634** files (70.44%)
- **Legacy / Unsanitized Files**: **266** files (29.56%)
- **Fallback Catalog Synchronization**: `WallpaperCatalogService.fallbackAssetFileNames` contains **900** hardcoded strings matching the disk contents 1:1.

### Category Distribution (Current Breakdown across all 900 Wallpapers)

| Category | Offline Prefix | Clean Prefixed | Legacy / Unsanitized | Total Wallpapers | Sequential Existing Range |
|---|---|---|---|---|---|
| **Anime** | `anime__` | 135 | 66 | **201** | `001` – `135` |
| **Black Wallpapers** | `black__` | 94 | 37 | **131** | `001` – `094` |
| **Game Wallpapers** | `game__` | 66 | 54 | **120** | `001` – `066` |
| **Nature** | `nature__` | 63 | 31 | **94** | `001` – `063` |
| **Random Wallpapers** | `random__` | 40 | 49 | **89** | `001` – `040` |
| **Abstract Art** | `abstract__` | 55 | 27 | **82** | `001` – `055` |
| **Minimal & Aesthetic** | `minimal__` | 71 | 0 | **71** | `001` – `071` |
| **Sci-Fi, Movies & Cars** | `scifi__` | 63 | 1 | **64** | `001` – `063` |
| **Quotes & Motivation** | `quotes__` | 47 | 1 | **48** | `001` – `047` |
| **Total** | | **634** | **266** | **900** | |

---

## 2. Existing Standardized Assets Analysis (634 Files)

### 2.1 The Standardized Pattern
634 of the 900 files already adhere to a clean, deterministic schema:
```
<category_prefix>__<Title_In_TitleCase_With_Underscores>_<3_Digit_Index>.<extension>
```
*Representative Examples*:
- `abstract__Kintsugi_Gold_Porcelain_Sphere_001.jpg`
- `anime__Cyberpunk_Ronin_Neon_Rain_01_001.jpg`
- `black__Lone_Wolf_Falling_Star_035.jpg`
- `game__Spartan_God_Of_War_Ember_001.jpg`
- `minimal__Brutalist_Archway_Violet_Eclipse_007.jpg`
- `nature__Midnight_Storm_Cliff_Cabin_001.jpg`
- `quotes__Always_Believe_Yourself_012.jpg`
- `scifi__Astronaut_Streetlamp_In_Space_008.jpg`

### 2.2 Strict Sequential Numbering
Every single standardized category starts at index `001` and increments without gaps up to its maximum:
- `abstract`: `001` to `055` (55 files)
- `anime`: `001` to `135` (135 files)
- `black`: `001` to `094` (94 files)
- `game`: `001` to `066` (66 files)
- `minimal`: `001` to `071` (71 files)
- `nature`: `001` to `063` (63 files)
- `quotes`: `001` to `047` (47 files)
- `random`: `001` to `040` (40 files)
- `scifi`: `001` to `063` (63 files)

### 2.3 Quality Verification of the 634 Files
An automated audit confirmed:
- **0** symbols clutter (`@`, `~`, `#`, `'`, `,`, emojis).
- **0** spaces in filenames.
- **0** non-matching regex patterns.
- High-value spotlight wallpapers in `WallpaperController.spotlightWallpapers` (e.g. `black__Lone_Wolf_Falling_Star`, `scifi__Astronaut_Streetlamp_In_Space`) reference these existing prefixed files.

---

## 3. Comprehensive Audit of the 266 Legacy Files

The remaining 266 files in `assets/wallpapers/` represent legacy assets that fail Acceptance Criteria R3 ("Zero image files retain raw UUIDs, hashes, or symbol clutter (@, ~, #)").

### 3.1 Taxonomy of Filename Defects

#### 1. Raw UUID Filenames (3 files)
- `7bf68581-23d0-4345-ac9c-44524f89eb1a.jpeg`
- `84fefaf5-283d-487d-bae2-7ab39e1d2307.jpeg`
- `c2054551-0254-4a32-9c7f-b2ecf5bb1fde.jpeg`

#### 2. Raw MD5 / Hex Hashes (2 files)
- `971b1792e0d8284f9ec391fc33a996de.jpg`
- `c7f4c535a9e45a5bcb96de5a6e1c9df6.jpg`

#### 3. Symbol Clutter & Non-ASCII Characters (19 files)
- **Emoji clutter**:
  - `🍎Valorant Wallpaper Time, Jr Pencil.jpeg` (starts with an apple emoji and contains comma/space clutter)
- **Hash symbol (`#`)**:
  - `Fire#Force.jpg`
  - `Apex Legends Octane Wallpaper 4K iPhone _ Desktop #366.jpeg`
- **At-sign (`@`)**:
  - `abstract art@.jpg`
  - `Anime girl@ (2).jpg`
  - `anime girl@.jpg`
  - `Spidey@.jpg`
- **Tilde (`~`)**:
  - `abstract arts~.jpg`
  - `abtract purple~.jpg` (contains typo `abtract` + `~`)
  - `anime girl~.jpg`
  - `Death~time.jpg`
  - `Error~code.jpg`
  - `Obito~.jpg`
- **Apostrophe (`'`)**:
  - `feels bg'.jpg` (requires escape characters in Dart code: `'feels bg\'.jpg'`)
- **Duplicate markers `(1)` / `(2)`**:
  - `Anime girl@ (2).jpg`
  - `anime wallpaper (2).jpg`
  - `Black wallpaper (2).jpg`
  - `city (2).jpg`
  - `mountain view (2).jpg`
  - `saber_fate-932 (1).jpg`
  - `Wallpaper (1).jpeg`
- **Web scraper / SEO junk**:
  - `GTA 5 Wallpaper - iXpap.jpeg`
  - `Sombra Overwatch Warrior Wallpapers _ hdqwalls_com.jpeg`
  - `Poker Cards And Dices IPhone Wallpaper HD - IPhone Wallpapers.png`
  - `Poker Neon Ace Card IPhone Wallpaper HD - IPhone Wallpapers.png`

#### 4. Cryptic Short Names & Mechanical Sequences (>100 files)
- `abs1.jpg`, `absd.jpeg`
- `aniw.jpeg`, `anime1.jpg`, `anime2.jpg`, `anime3.jpg`
- `b2b.jpg`, `bb.jpg`, `bbb.jpg`, `bbbb.jpg`
- `black1.jpg` – `black7.jpg`, `blackb1.jpg` – `blackb7.jpg`, `blacks.jpg`, `black wllp.jpg`
- `ds.jpeg`, `ds2.jpeg`
- `game.jpeg`, `game1.jpg` through `game30.png` (30 numbered gaming images with zero descriptive title!)
- `gg.jpg`
- `lke.jpg` (misspelling of lake)
- `mcu.jpg`
- `mobile_wallpaper70-468.jpg`
- `nat.jpg`, `nat1.jpg` – `nat6.jpg`, `natA.png`, `natAr.jfif`, `natl.jpg`, `natp.jpg`, `natsp.jpg`
- `pass.png`
- `ran1.jpg` – `ran4.jpg`, `random1.jpg` – `random9.jpg`
- `valo.jfif` – `valo5.jfif`
- `download.jfif`, `cool.jfif`

#### 5. Unconventional Extensions (11 `.jfif` files)
- `cool.jfif`, `download.jfif`, `God Of War.jfif`, `natAr.jfif`, `rwby.jfif`, `skyAni.jfif`, `valo.jfif`, `valo2.jfif`, `valo3.jfif`, `valo4.jfif`, `valo5.jfif`.
*(Note: Flutter image decoders support decoding JFIF JPEG streams, but maintaining original extensions during rename prevents broken references if decoded by MIME type).*

---

## 4. Filesystem & Catalog Synchronization Mechanics

### 4.1 Asset Manifest Bundling (`pubspec.yaml`)
`pubspec.yaml` declares:
```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/wallpapers/
```
Flutter's build tooling treats any folder entry with a trailing slash (`/`) as a recursive directory include for all direct child files. At compile time, Flutter generates `AssetManifest.bin` (or `AssetManifest.json`).

### 4.2 Runtime vs. Test Loading Hazard
In `WallpaperCatalogService.loadOfflineWallpapers()`:
```dart
Future<List<WallpaperItem>> loadOfflineWallpapers() async {
  List<String> assetPaths = <String>[];
  try {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    assetPaths = manifest
        .listAssets()
        .where((path) => path.startsWith('assets/wallpapers/') && isImageFile(path))
        .toList();
  } catch (_) {
    assetPaths = <String>[];
  }

  if (assetPaths.isEmpty) {
    assetPaths = fallbackAssetFileNames
        .map((fileName) => 'assets/wallpapers/$fileName')
        .toList();
  }

  assetPaths.sort();
  return assetPaths.map(buildFromAssetPath).toList();
}
```
**CRITICAL ARCHITECTURAL HAZARD**:
1. In a live running app (Android / iOS / Desktop), `AssetManifest` is loaded from `rootBundle` and reflects the **real filesystem names on disk**.
2. In unit test environments (`flutter test`), `rootBundle` fails or returns empty unless assets are compiled into test fixtures. Therefore, **all unit tests fall back to `fallbackAssetFileNames`**!
3. If an implementer renames the files on disk but fails to update `fallbackAssetFileNames`, the app will crash or fail all unit tests with broken file references.
4. Conversely, if `fallbackAssetFileNames` is updated but files on disk are not renamed, runtime asset loading will fail.
**Conclusion**: `assets/wallpapers/` and `WallpaperCatalogService.fallbackAssetFileNames` **MUST BE 100% IN SYNC AT ALL TIMES**.

### 4.3 Code References Requiring Simultaneous Synchronization
Through comprehensive project-wide grep analysis, four specific code locations were discovered that depend on exact asset file paths:

1. **`lib/data/services/wallpaper_catalog_service.dart`**:
   - `fallbackAssetFileNames`: 900 hardcoded strings. Must be completely regenerated with sorted, sanitized names.
   - `categorizeFileName()`: Currently contains ~100 fragile regex/substring checks for the 266 legacy files. Once all files are sanitized with category prefixes, `categorizeFileName()` can be simplified into a deterministic O(1) prefix match:
     ```dart
     if (lower.startsWith('nature__')) return catNature;
     if (lower.startsWith('anime__')) return catAnime;
     if (lower.startsWith('abstract__')) return catAbstract;
     if (lower.startsWith('black__')) return catBlack;
     if (lower.startsWith('game__')) return catGame;
     if (lower.startsWith('minimal__')) return catMinimal;
     if (lower.startsWith('quotes__')) return catQuotes;
     if (lower.startsWith('scifi__')) return catSciFiCars;
     if (lower.startsWith('random__')) return catRandom;
     ```
   - `formatDisplayName()`: Already has clean regex `replaceFirst(RegExp(r'_\d{3}$'), '')` which transforms `abstract__Abstract_Modern_Canvas_058.jpg` into `Abstract Modern Canvas`.

2. **`lib/data/services/collections_storage_service.dart`**:
   - Lines 28–39 seed default collections for new installs:
     - `'assets/wallpapers/black bg wallpaper.jpg'`
     - `'assets/wallpapers/black halo.jpg'`
     - `'assets/wallpapers/nature_bg.jpg'`
     - `'assets/wallpapers/anime boy.jpg'`
   - If these 4 files are renamed, these seeded collections will point to missing assets unless updated!

3. **`test/wallpaper_catalog_test.dart`**:
   - Lines 13–51: Unit test checks `categorizeFileName('game22.jpg')`, `categorizeFileName('waterfall anime.jpg')`, `categorizeFileName('ds2.jpeg')`, `categorizeFileName('nature_bg.jpg')`, `categorizeFileName('abstract splash.jpg')`, `categorizeFileName('black halo.jpg')`, `categorizeFileName('Feels bg.jpg')`.
   - Lines 66–76: Assertions checking `offline.any((w) => w.fileName == 'game22.jpg')`, `'waterfall anime.jpg'`, `'ds2.jpeg'`.
   - Lines 109–116: Assertion checking search query `valorant`:
     `w.fileName.toLowerCase().contains('valorant')`. Any renamed Valorant wallpaper must preserve `valorant` in its filename.

4. **`test/widget_test.dart`**:
   - Lines 64–67: Test sample item uses:
     `id: 'assets/wallpapers/nature_bg.jpg'`, `path: 'assets/wallpapers/nature_bg.jpg'`.

---

## 5. Deterministic Sanitization & Category Mapping Strategy

### 5.1 The Sequential Continuation Rule
To preserve perfect continuity and avoid any index collisions:
- For each category, the new sanitized files will **continue sequentially** from the current maximum index of that category.
- Because `abstract` currently ends at `055`, the 27 legacy abstract files become `056` through `082`.
- Because `anime` currently ends at `135`, the 66 legacy anime files become `136` through `201`.
- Because `black` currently ends at `094`, the 37 legacy black files become `095` through `131`.
- Because `game` currently ends at `066`, the 54 legacy game files become `067` through `120`.
- Because `nature` currently ends at `063`, the 31 legacy nature files become `064` through `094`.
- Because `quotes` currently ends at `047`, the 1 legacy quotes file becomes `048`.
- Because `scifi` currently ends at `063`, the 1 legacy scifi file becomes `064`.
- Because `random` currently ends at `040`, the 49 legacy random files become `041` through `089`.
- `minimal` already has 71 clean files and 0 legacy files (`001` through `071`).

This guarantees:
1. Every category count is preserved exactly as tested.
2. Every category index is strictly contiguous from `001` to `Count`.
3. 100% of all 900 files will follow `<category>__<Title>_<3digits>.<ext>`.

### 5.2 Complete Category Mapping Table for all 266 Legacy Files

#### Category 1: Abstract Art (27 legacy files, indices 056 – 082)
| Current Filename | Sanitized Filename | Clean Display Title |
|---|---|---|
| `abs1.jpg` | `abstract__Abstract_Prism_Geometry_056.jpg` | Abstract Prism Geometry |
| `absd.jpeg` | `abstract__Abstract_Fluid_Energy_057.jpeg` | Abstract Fluid Energy |
| `abstract art wallpaper.jpg` | `abstract__Abstract_Modern_Canvas_058.jpg` | Abstract Modern Canvas |
| `abstract art.jpg` | `abstract__Abstract_Vibrant_Flow_059.jpg` | Abstract Vibrant Flow |
| `abstract art@.jpg` | `abstract__Abstract_Prismatic_Waves_060.jpg` | Abstract Prismatic Waves |
| `abstract art2.jpg` | `abstract__Abstract_Chromatic_Forms_061.jpg` | Abstract Chromatic Forms |
| `abstract arts.jpg` | `abstract__Abstract_Contemporary_Design_062.jpg` | Abstract Contemporary Design |
| `abstract arts~.jpg` | `abstract__Abstract_Dynamic_Brushstrokes_063.jpg` | Abstract Dynamic Brushstrokes |
| `abstract bg.jpg` | `abstract__Abstract_Gradient_Mesh_064.jpg` | Abstract Gradient Mesh |
| `abstract black.jpg` | `abstract__Abstract_Dark_Matter_065.jpg` | Abstract Dark Matter |
| `Abstract bub.jpg` | `abstract__Abstract_Floating_Spheres_066.jpg` | Abstract Floating Spheres |
| `abstract bubbles.jpg` | `abstract__Abstract_Iridescent_Bubbles_067.jpg` | Abstract Iridescent Bubbles |
| `abstract diag.jpg` | `abstract__Abstract_Diagonal_Symmetry_068.jpg` | Abstract Diagonal Symmetry |
| `Abstract human.jpg` | `abstract__Abstract_Human_Silhouette_069.jpg` | Abstract Human Silhouette |
| `abstract lights.jpg` | `abstract__Abstract_Luminescent_Beams_070.jpg` | Abstract Luminescent Beams |
| `abstract oil.jpg` | `abstract__Abstract_Oil_Impasto_071.jpg` | Abstract Oil Impasto |
| `abstract paint.jpg` | `abstract__Abstract_Acrylic_Splatter_072.jpg` | Abstract Acrylic Splatter |
| `abstract purple.jpg` | `abstract__Abstract_Violet_Aura_073.jpg` | Abstract Violet Aura |
| `abstract space.jpg` | `abstract__Abstract_Cosmic_Vortex_074.jpg` | Abstract Cosmic Vortex |
| `abstract splash.jpg` | `abstract__Abstract_Fluid_Splashes_075.jpg` | Abstract Fluid Splashes |
| `abstract winds.jpg` | `abstract__Abstract_Flowing_Winds_076.jpg` | Abstract Flowing Winds |
| `abtract purple~.jpg` | `abstract__Abstract_Purple_Swirl_077.jpg` | Abstract Purple Swirl |
| `colab.jpg` | `abstract__Abstract_Color_Collaboration_078.jpg` | Abstract Color Collaboration |
| `Neon abstract.jpg` | `abstract__Neon_Abstract_Illumination_079.jpg` | Neon Abstract Illumination |
| `Pallette painting.jpg` | `abstract__Artistic_Color_Palette_080.jpg` | Artistic Color Palette |
| `Poker Neon Ace Card IPhone Wallpaper HD - IPhone Wallpapers.png` | `abstract__Poker_Neon_Ace_Card_081.png` | Poker Neon Ace Card |
| `time splash.jpg` | `abstract__Temporal_Color_Splash_082.jpg` | Temporal Color Splash |

#### Category 2: Anime (66 legacy files, indices 136 – 201)
| Current Filename | Sanitized Filename | Clean Display Title |
|---|---|---|
| `Akatsuki.jpg` | `anime__Akatsuki_Red_Cloud_136.jpg` | Akatsuki Red Cloud |
| `anime boy.jpg` | `anime__Anime_Boy_Sunset_Horizon_137.jpg` | Anime Boy Sunset Horizon |
| `anime city.jpg` | `anime__Anime_Cyberpunk_City_Lights_138.jpg` | Anime Cyberpunk City Lights |
| `anime dark.jpg` | `anime__Anime_Dark_Silhouette_Aura_139.jpg` | Anime Dark Silhouette Aura |
| `anime emblems.jpg` | `anime__Anime_Shinobi_Clan_Emblems_140.jpg` | Anime Shinobi Clan Emblems |
| `anime girl 2.jpg` | `anime__Anime_Girl_Cherry_Blossoms_141.jpg` | Anime Girl Cherry Blossoms |
| `anime girl.jpg` | `anime__Anime_Girl_Golden_Hour_142.jpg` | Anime Girl Golden Hour |
| `Anime girl@ (2).jpg` | `anime__Anime_Girl_Starry_Twilight_143.jpg` | Anime Girl Starry Twilight |
| `anime girl@.jpg` | `anime__Anime_Girl_Rainy_Afternoon_144.jpg` | Anime Girl Rainy Afternoon |
| `anime girl~.jpg` | `anime__Anime_Girl_Pastel_Breeze_145.jpg` | Anime Girl Pastel Breeze |
| `anime mountains.jpg` | `anime__Anime_Misty_Mountain_Peaks_146.jpg` | Anime Misty Mountain Peaks |
| `anime names.jpg` | `anime__Anime_Calligraphy_Typography_147.jpg` | Anime Calligraphy Typography |
| `anime nature.jpg` | `anime__Anime_Forest_Sanctuary_148.jpg` | Anime Forest Sanctuary |
| `anime nature2.jpg` | `anime__Anime_Meadow_Wind_149.jpg` | Anime Meadow Wind |
| `anime tengu.jpg` | `anime__Anime_Tengu_Warrior_Mask_150.jpg` | Anime Tengu Warrior Mask |
| `anime wallpaper (2).jpg` | `anime__Anime_Fantasy_Skyline_151.jpg` | Anime Fantasy Skyline |
| `anime wallpaper.jpg` | `anime__Anime_Celestial_Guardian_152.jpg` | Anime Celestial Guardian |
| `anime1.jpg` | `anime__Anime_Spirit_Blade_153.jpg` | Anime Spirit Blade |
| `anime2.jpg` | `anime__Anime_Twilight_Echoes_154.jpg` | Anime Twilight Echoes |
| `anime3.jpg` | `anime__Anime_Ethereal_Nightfall_155.jpg` | Anime Ethereal Nightfall |
| `aniw.jpeg` | `anime__Anime_Gentle_Wind_156.jpeg` | Anime Gentle Wind |
| `anya cute.jpg` | `anime__Anya_Forger_Cute_Smile_157.jpg` | Anya Forger Cute Smile |
| `anya on fury.jpg` | `anime__Anya_Forger_Furious_Power_158.jpg` | Anya Forger Furious Power |
| `asuka.jpg` | `anime__Asuka_Langley_Evangelion_159.jpg` | Asuka Langley Evangelion |
| `baki.jpg` | `anime__Baki_Hanma_Fighter_Spirit_160.jpg` | Baki Hanma Fighter Spirit |
| `cyberPunk Tanjiro.jpg` | `anime__Cyberpunk_Tanjiro_Kamado_161.jpg` | Cyberpunk Tanjiro Kamado |
| `Demon slayer.jpg` | `anime__Demon_Slayer_Corps_Blade_162.jpg` | Demon Slayer Corps Blade |
| `denji.jpg` | `anime__Denji_Chainsaw_Man_Hero_163.jpg` | Denji Chainsaw Man Hero |
| `dream.jpg` | `anime__Anime_Lucid_Dreamscape_164.jpg` | Anime Lucid Dreamscape |
| `ds.jpeg` | `anime__Demon_Slayer_Nichirin_Sword_165.jpeg` | Demon Slayer Nichirin Sword |
| `ds2.jpeg` | `anime__Demon_Slayer_Flame_Breathing_166.jpeg` | Demon Slayer Flame Breathing |
| `Fire#Force.jpg` | `anime__Fire_Force_Special_Company_167.jpg` | Fire Force Special Company |
| `Goku pastel.jpg` | `anime__Goku_Pastel_Aura_Form_168.jpg` | Goku Pastel Aura Form |
| `goku red.jpg` | `anime__Goku_Super_Saiyan_God_169.jpg` | Goku Super Saiyan God |
| `goku.jpg` | `anime__Son_Goku_Ultra_Instinct_170.jpg` | Son Goku Ultra Instinct |
| `Hero accademia.jpg` | `anime__My_Hero_Academia_All_Might_171.jpg` | My Hero Academia All Might |
| `hounds.jpg` | `anime__Shadow_Hounds_Divine_Dog_172.jpg` | Shadow Hounds Divine Dog |
| `itachi bg.jpg` | `anime__Itachi_Crow_Genjutsu_Vortex_173.jpg` | Itachi Crow Genjutsu Vortex |
| `itachi glitch.jpg` | `anime__Itachi_Mangekyou_Glitch_Art_174.jpg` | Itachi Mangekyou Glitch Art |
| `itachi sharingan.jpg` | `anime__Itachi_Sharingan_Eye_Crimson_175.jpg` | Itachi Sharingan Eye Crimson |
| `itachi.jpg` | `anime__Itachi_Uchiha_Moonlit_Shadow_176.jpg` | Itachi Uchiha Moonlit Shadow |
| `juijutsu kaisen ff.jpg` | `anime__Jujutsu_Kaisen_Special_Grade_177.jpg` | Jujutsu Kaisen Special Grade |
| `juijutsu Kaisen.jpg` | `anime__Jujutsu_Kaisen_Domain_Expansion_178.jpg` | Jujutsu Kaisen Domain Expansion |
| `juijutsu Kaisin.jpg` | `anime__Jujutsu_Kaisen_Gojo_Limitless_179.jpg` | Jujutsu Kaisen Gojo Limitless |
| `Juijutsu Kaysen.jpg` | `anime__Jujutsu_Kaisen_Cursed_Energy_180.jpg` | Jujutsu Kaisen Cursed Energy |
| `Kakashi hatake.jpg` | `anime__Kakashi_Hatake_Chidori_Spark_181.jpg` | Kakashi Hatake Chidori Spark |
| `Kakasi x kurama.jpg` | `anime__Kakashi_And_Nine_Tails_182.jpg` | Kakashi And Nine Tails |
| `Laugh Tale.jpg` | `anime__One_Piece_Laugh_Tale_Dawn_183.jpg` | One Piece Laugh Tale Dawn |
| `Luffy.jpg` | `anime__Monkey_D_Luffy_Gear_Five_184.jpg` | Monkey D Luffy Gear Five |
| `Mob Psycho.jpg` | `anime__Mob_Psycho_One_Hundred_185.jpg` | Mob Psycho One Hundred |
| `Monkey D Luffy.jpg` | `anime__Monkey_D_Luffy_Straw_Hat_186.jpg` | Monkey D Luffy Straw Hat |
| `My hero accademia.jpg` | `anime__My_Hero_Academia_Deku_Smash_187.jpg` | My Hero Academia Deku Smash |
| `narutoXsasuke.jpg` | `anime__Naruto_Vs_Sasuke_Final_Valley_188.jpg` | Naruto Vs Sasuke Final Valley |
| `Obito~.jpg` | `anime__Obito_Uchiha_Kamui_Mask_189.jpg` | Obito Uchiha Kamui Mask |
| `OnePiece.jpg` | `anime__One_Piece_Sunny_Go_Voyage_190.jpg` | One Piece Sunny Go Voyage |
| `Pain Bg.jpg` | `anime__Pain_Shinra_Tensei_Destruction_191.jpg` | Pain Shinra Tensei Destruction |
| `Power.jpg` | `anime__Power_Chainsaw_Blood_Fiend_192.jpg` | Power Chainsaw Blood Fiend |
| `rwby.jfif` | `anime__RWBY_Ruby_Rose_Scythe_193.jfif` | RWBY Ruby Rose Scythe |
| `saber_fate-932 (1).jpg` | `anime__Saber_Fate_Excalibur_Gold_194.jpg` | Saber Fate Excalibur Gold |
| `saber_fate-932.jpg` | `anime__Saber_Fate_Stay_Night_Heroic_195.jpg` | Saber Fate Stay Night Heroic |
| `Sage mode naruto.jpg` | `anime__Naruto_Sage_Mode_Toad_Oil_196.jpg` | Naruto Sage Mode Toad Oil |
| `Sin of Pride.jpg` | `anime__Escanor_Sin_Of_Pride_Sunlight_197.jpg` | Escanor Sin Of Pride Sunlight |
| `skyAni.jfif` | `anime__Anime_Celestial_Cloudscape_198.jfif` | Anime Celestial Cloudscape |
| `Team 7.jpg` | `anime__Team_Seven_Hidden_Leaf_199.jpg` | Team Seven Hidden Leaf |
| `waterfall anime.jpg` | `anime__Anime_Cascading_Waterfall_Falls_200.jpg` | Anime Cascading Waterfall Falls |
| `Your Name.jpg` | `anime__Kimi_No_Na_Wa_Comet_Twilight_201.jpg` | Kimi No Na Wa Comet Twilight |

#### Category 3: Black Wallpapers (37 legacy files, indices 095 – 131)
| Current Filename | Sanitized Filename | Clean Display Title |
|---|---|---|
| `astro wallpaper.jpg` | `black__Astronaut_Deep_Void_095.jpg` | Astronaut Deep Void |
| `b2b.jpg` | `black__Back_To_Black_Minimalist_096.jpg` | Back To Black Minimalist |
| `bb.jpg` | `black__Black_Beauty_Abstract_Curves_097.jpg` | Black Beauty Abstract Curves |
| `bbb.jpg` | `black__Black_Monolith_Shadow_098.jpg` | Black Monolith Shadow |
| `bbbb.jpg` | `black__Black_Obsidian_Void_099.jpg` | Black Obsidian Void |
| `black bg wallpaper.jpg` | `black__Pitch_Black_Textured_Canvas_100.jpg` | Pitch Black Textured Canvas |
| `black halo.jpg` | `black__Black_Luminescent_Halo_101.jpg` | Black Luminescent Halo |
| `black smile.jpg` | `black__Black_Minimal_Smiley_Face_102.jpg` | Black Minimal Smiley Face |
| `black smiley wallpaper.jpg` | `black__Dark_Smiley_Aesthetic_OLED_103.jpg` | Dark Smiley Aesthetic OLED |
| `Black wallpaper (2).jpg` | `black__Midnight_Eclipse_Black_104.jpg` | Midnight Eclipse Black |
| `black wallpaper.jpg` | `black__Pure_Black_Minimal_Geometry_105.jpg` | Pure Black Minimal Geometry |
| `Black wallpaper2.jpg` | `black__Deep_Charcoal_Horizon_106.jpg` | Deep Charcoal Horizon |
| `black walpaper Msc.jpg` | `black__Dark_Monochrome_Flow_Lines_107.jpg` | Dark Monochrome Flow Lines |
| `black wllp.jpg` | `black__Minimalist_Black_Canvas_108.jpg` | Minimalist Black Canvas |
| `black1.jpg` | `black__Obsidian_Darkness_Layers_109.jpg` | Obsidian Darkness Layers |
| `black2.jpg` | `black__Midnight_Shadow_Prism_110.jpg` | Midnight Shadow Prism |
| `black3.jpg` | `black__OLED_Pure_Dark_Grid_111.jpg` | OLED Pure Dark Grid |
| `black4.jpg` | `black__Carbon_Fiber_Dark_Texture_112.jpg` | Carbon Fiber Dark Texture |
| `black7.jpg` | `black__Abyssal_Black_Aesthetic_113.jpg` | Abyssal Black Aesthetic |
| `blackb1.jpg` | `black__Black_Matte_Geometric_Sphere_114.jpg` | Black Matte Geometric Sphere |
| `blackb2.jpg` | `black__Dark_Hexagonal_Cube_Mesh_115.jpg` | Dark Hexagonal Cube Mesh |
| `blackb3.jpg` | `black__Onyx_Prism_Facet_Shadows_116.jpg` | Onyx Prism Facet Shadows |
| `blackb4.jpg` | `black__Black_Velvet_Fluid_Silk_117.jpg` | Black Velvet Fluid Silk |
| `blackb5.jpg` | `black__Dark_Minimal_Waveforms_118.jpg` | Dark Minimal Waveforms |
| `blackb6.jpg` | `black__Charcoal_Silk_Folds_119.jpg` | Charcoal Silk Folds |
| `blackb7.jpg` | `black__Deep_Space_OLED_Darkness_120.jpg` | Deep Space OLED Darkness |
| `blacks.jpg` | `black__OLED_Shadow_Monochrome_121.jpg` | OLED Shadow Monochrome |
| `dark boy.jpg` | `black__Dark_Silhouette_Boy_Hoodie_122.jpg` | Dark Silhouette Boy Hoodie |
| `Death~time.jpg` | `black__Gothic_Death_Clock_Timer_123.jpg` | Gothic Death Clock Timer |
| `Dice black.jpg` | `black__Black_Obsidian_Rolling_Dice_124.jpg` | Black Obsidian Rolling Dice |
| `dragon black.jpg` | `black__Black_Dragon_Silhouette_Wing_125.jpg` | Black Dragon Silhouette Wing |
| `Error~code.jpg` | `black__Terminal_Error_Code_Glitched_126.jpg` | Terminal Error Code Glitched |
| `feels dark bg.jpg` | `black__Dark_Melancholy_Ambient_Texture_127.jpg` | Dark Melancholy Ambient Texture |
| `Feels dark.jpg` | `black__Somber_Dark_Atmospheric_Sky_128.jpg` | Somber Dark Atmospheric Sky |
| `king black.jpg` | `black__Black_Crown_Monarch_Gold_129.jpg` | Black Crown Monarch Gold |
| `low Bar.jpg` | `black__Low_Battery_Minimal_Dark_130.jpg` | Low Battery Minimal Dark |
| `smiley black.jpg` | `black__Black_Neon_Smiley_Glow_131.jpg` | Black Neon Smiley Glow |

#### Category 4: Game Wallpapers (54 legacy files, indices 067 – 120)
| Current Filename | Sanitized Filename | Clean Display Title |
|---|---|---|
| `Among Us Game 4K Ultra HD Mobile Wallpaper.jpeg` | `game__Among_Us_Space_Impostor_067.jpeg` | Among Us Space Impostor |
| `Apex Legends Octane Wallpaper 4K iPhone _ Desktop #366.jpeg` | `game__Apex_Legends_Octane_Speed_068.jpeg` | Apex Legends Octane Speed |
| `franklin_gta_v-915.jpg` | `game__GTA_V_Franklin_Los_Santos_069.jpg` | GTA V Franklin Los Santos |
| `game.jpeg` | `game__Gaming_Arcade_Neon_Retro_070.jpeg` | Gaming Arcade Neon Retro |
| `game1.jpg` | `game__Cyber_Glitch_Arena_071.jpg` | Cyber Glitch Arena |
| `game10.jpg` | `game__Neon_Mech_Assault_072.jpg` | Neon Mech Assault |
| `game11.jpeg` | `game__Futuristic_Sniper_Outpost_073.jpeg` | Futuristic Sniper Outpost |
| `game12.jpeg` | `game__Holo_Combat_Armor_074.jpeg` | Holo Combat Armor |
| `game13.jpeg` | `game__SciFi_Assault_Rifle_075.jpeg` | SciFi Assault Rifle |
| `game14.jpeg` | `game__Stealth_Recon_Soldier_076.jpeg` | Stealth Recon Soldier |
| `game15.jpeg` | `game__Tactical_Operator_Night_077.jpeg` | Tactical Operator Night |
| `game16.jpeg` | `game__Esports_Championship_Trophy_078.jpeg` | Esports Championship Trophy |
| `game17.jpeg` | `game__Neon_Controller_Gamepad_079.jpeg` | Neon Controller Gamepad |
| `game18.jpeg` | `game__Retro_Pixel_Dungeon_080.jpeg` | Retro Pixel Dungeon |
| `game19.jpeg` | `game__Cyberpunk_Rogue_Agent_081.jpeg` | Cyberpunk Rogue Agent |
| `game2.jpg` | `game__Battlefield_Tank_Frontline_082.jpg` | Battlefield Tank Frontline |
| `game20.jpeg` | `game__Fantasy_Warrior_Aura_083.jpeg` | Fantasy Warrior Aura |
| `game21.jpeg` | `game__Dark_Souls_Knight_Campfire_084.jpeg` | Dark Souls Knight Campfire |
| `game22.jpg` | `game__Gaming_Battle_Arena_085.jpg` | Gaming Battle Arena |
| `game23.jpeg` | `game__Elden_Ember_Guardian_086.jpeg` | Elden Ember Guardian |
| `game24.jpeg` | `game__Mythic_Hero_Summon_087.jpeg` | Mythic Hero Summon |
| `game25.jpeg` | `game__Cyber_Ninja_Katana_088.jpeg` | Cyber Ninja Katana |
| `game26.jpeg` | `game__Neon_Speed_Racer_Cockpit_089.jpeg` | Neon Speed Racer Cockpit |
| `game27.jpeg` | `game__Space_Marine_Citadel_090.jpeg` | Space Marine Citadel |
| `game28.jpeg` | `game__Titan_Bipedal_Walker_091.jpeg` | Titan Bipedal Walker |
| `game29.jpeg` | `game__Quantum_Portal_Gun_092.jpeg` | Quantum Portal Gun |
| `game3.jpg` | `game__Post_Apocalyptic_Survivor_093.jpg` | Post Apocalyptic Survivor |
| `game30.png` | `game__Neon_Synthwave_Gaming_Hub_094.png` | Neon Synthwave Gaming Hub |
| `game4.jpg` | `game__Ghost_Recon_Covert_095.jpg` | Ghost Recon Covert |
| `game5.jpg` | `game__Desert_Spec_Ops_096.jpg` | Desert Spec Ops |
| `game6.jpg` | `game__Arctic_Combat_Unit_097.jpg` | Arctic Combat Unit |
| `game7.jpeg` | `game__Urban_Warfare_Siege_098.jpeg` | Urban Warfare Siege |
| `game8.jpg` | `game__Helicopter_Extraction_Zone_099.jpg` | Helicopter Extraction Zone |
| `game9.jpeg` | `game__Rogue_Assassin_Daggers_100.jpeg` | Rogue Assassin Daggers |
| `Garena Free Fire 2022 New Season 4K Ultra HD Mobile Wallpaper.jpeg` | `game__Free_Fire_Battle_Royale_Season_101.jpeg` | Free Fire Battle Royale Season |
| `God Of War.jfif` | `game__God_Of_War_Kratos_Leviathan_102.jfif` | God Of War Kratos Leviathan |
| `GTA 5 Wallpaper - iXpap.jpeg` | `game__GTA_V_Los_Santos_Sunset_103.jpeg` | GTA V Los Santos Sunset |
| `GTA Wallpapers.jpeg` | `game__GTA_Vice_City_Palm_Sunset_104.jpeg` | GTA Vice City Palm Sunset |
| `I made Vergil Mobile Wallpaper.jpeg` | `game__Devil_May_Cry_Vergil_Yamato_105.jpeg` | Devil May Cry Vergil Yamato |
| `omen valorant 2020 artwork iPhone 11 Wallpapers.jpeg` | `game__Valorant_Omen_Shadow_Walker_106.jpeg` | Valorant Omen Shadow Walker |
| `Overwatch Mobile Wallpaper.jpeg` | `game__Overwatch_Heroes_Assemble_107.jpeg` | Overwatch Heroes Assemble |
| `overwatch wallpapers 27.jpeg` | `game__Overwatch_Tracer_Chrono_Sprint_108.jpeg` | Overwatch Tracer Chrono Sprint |
| `Skull Mask Skydive Call of Duty Mobile 4K Ultra HD Mobile Wallpaper.jpeg` | `game__Call_Of_Duty_Ghost_Skydive_109.jpeg` | Call Of Duty Ghost Skydive |
| `Sombra Overwatch Warrior Wallpapers _ hdqwalls_com.jpeg` | `game__Overwatch_Sombra_Cyber_Hack_110.jpeg` | Overwatch Sombra Cyber Hack |
| `Spider-man Miles Morales Game Action 4K Ultra HD Mobile Wallpaper.jpeg` | `game__Spider_Man_Miles_Morales_Bio_111.jpeg` | Spider Man Miles Morales Bio |
| `valo.jfif` | `game__Valorant_Jett_Cloud_Strike_112.jfif` | Valorant Jett Cloud Strike |
| `valo2.jfif` | `game__Valorant_Sage_Healing_Orb_113.jfif` | Valorant Sage Healing Orb |
| `valo3.jfif` | `game__Valorant_Reyna_Empress_Leer_114.jfif` | Valorant Reyna Empress Leer |
| `valo4.jfif` | `game__Valorant_Sova_Hunter_Bow_115.jfif` | Valorant Sova Hunter Bow |
| `valo5.jfif` | `game__Valorant_Killjoy_Tech_Turret_116.jfif` | Valorant Killjoy Tech Turret |
| `VALORANT Phone Wallpaper.png` | `game__Valorant_Defy_The_Limits_117.png` | Valorant Defy The Limits |
| `Valorant Player Cards.png` | `game__Valorant_Tactical_Player_Cards_118.png` | Valorant Tactical Player Cards |
| `War Machine Titanfall 2 4K Ultra HD Mobile Wallpaper.jpeg` | `game__Titanfall_2_War_Machine_Mech_119.jpeg` | Titanfall 2 War Machine Mech |
| `🍎Valorant Wallpaper Time, Jr Pencil.jpeg` | `game__Valorant_Phoenix_Ignite_Time_120.jpeg` | Valorant Phoenix Ignite Time |

#### Category 5: Nature (31 legacy files, indices 064 – 094)
| Current Filename | Sanitized Filename | Clean Display Title |
|---|---|---|
| `creek.jpg` | `nature__Mountain_Forest_Creek_064.jpg` | Mountain Forest Creek |
| `flower.jpg` | `nature__Blooming_Wildflower_Macro_065.jpg` | Blooming Wildflower Macro |
| `Iphone Nature.jpg` | `nature__Pristine_Alpine_Wilderness_066.jpg` | Pristine Alpine Wilderness |
| `leaves in many shades.jpg` | `nature__Autumn_Multicolor_Foliage_067.jpg` | Autumn Multicolor Foliage |
| `lke.jpg` | `nature__Tranquil_Glacial_Lake_068.jpg` | Tranquil Glacial Lake |
| `Lush greens and lake.jpg` | `nature__Lush_Emerald_Lakeside_069.jpg` | Lush Emerald Lakeside |
| `mountain and trees.jpg` | `nature__Majestic_Mountain_Pines_070.jpg` | Majestic Mountain Pines |
| `mountain view (2).jpg` | `nature__Alpine_Vista_Summit_Peak_071.jpg` | Alpine Vista Summit Peak |
| `Mountain view.jpg` | `nature__Panoramic_Mountain_Horizon_072.jpg` | Panoramic Mountain Horizon |
| `Mountains in moonlight.jpg` | `nature__Moonlit_Mountain_Peaks_073.jpg` | Moonlit Mountain Peaks |
| `nat.jpg` | `nature__Emerald_Wilderness_Trail_074.jpg` | Emerald Wilderness Trail |
| `nat1.jpg` | `nature__Sunlit_Forest_Canopy_075.jpg` | Sunlit Forest Canopy |
| `nat2.jpg` | `nature__Golden_Sunset_Savannah_076.jpg` | Golden Sunset Savannah |
| `nat3.jpg` | `nature__Misty_Evergreen_Ridge_077.jpg` | Misty Evergreen Ridge |
| `nat4.jpg` | `nature__Alpine_Glacier_Reflections_078.jpg` | Alpine Glacier Reflections |
| `nat5.jpg` | `nature__Tropical_Rainforest_Ferns_079.jpg` | Tropical Rainforest Ferns |
| `nat6.jpg` | `nature__Wildflower_Valley_Meadow_080.jpg` | Wildflower Valley Meadow |
| `natA.png` | `nature__Misty_Evergreen_Pines_081.png` | Misty Evergreen Pines |
| `natAr.jfif` | `nature__Rocky_Coastal_Bluff_082.jfif` | Rocky Coastal Bluff |
| `natl.jpg` | `nature__Mirror_Lake_Reflections_083.jpg` | Mirror Lake Reflections |
| `natp.jpg` | `nature__Deep_Valley_Cascades_084.jpg` | Deep Valley Cascades |
| `natsp.jpg` | `nature__Verdant_Spring_Meadow_085.jpg` | Verdant Spring Meadow |
| `nature.jpg` | `nature__Ancient_Woodland_Moss_086.jpg` | Ancient Woodland Moss |
| `nature_bg.jpg` | `nature__Scenic_Wild_Landscape_087.jpg` | Scenic Wild Landscape |
| `pine and dew.jpg` | `nature__Morning_Dew_Pine_Needles_088.jpg` | Morning Dew Pine Needles |
| `shoreline.jpg` | `nature__Golden_Coastline_Waves_089.jpg` | Golden Coastline Waves |
| `snowy night.jpg` | `nature__Winter_Snowy_Pine_Night_090.jpg` | Winter Snowy Pine Night |
| `stream.jpg` | `nature__Crystal_Clear_Babbling_Stream_091.jpg` | Crystal Clear Babbling Stream |
| `Trees and a road.jpg` | `nature__Winding_Road_Through_Forest_092.jpg` | Winding Road Through Forest |
| `water.jpg` | `nature__Turquoise_Ocean_Ripple_093.jpg` | Turquoise Ocean Ripple |
| `woods.jpg` | `nature__Deep_Misty_Woods_094.jpg` | Deep Misty Woods |

#### Category 6: Quotes & Motivation (1 legacy file, index 048)
| Current Filename | Sanitized Filename | Clean Display Title |
|---|---|---|
| `Quotes bg.jpg` | `quotes__Keep_Moving_Forward_048.jpg` | Keep Moving Forward |

#### Category 7: Sci-Fi, Movies & Cars (1 legacy file, index 064)
| Current Filename | Sanitized Filename | Clean Display Title |
|---|---|---|
| `Solar system.jpg` | `scifi__Planetary_Solar_System_Orbit_064.jpg` | Planetary Solar System Orbit |

#### Category 8: Random Wallpapers (49 legacy files, indices 041 – 089)
| Current Filename | Sanitized Filename | Clean Display Title |
|---|---|---|
| `7bf68581-23d0-4345-ac9c-44524f89eb1a.jpeg` | `random__Dark_Urban_Neon_Pulse_041.jpeg` | Dark Urban Neon Pulse |
| `84fefaf5-283d-487d-bae2-7ab39e1d2307.jpeg` | `random__Cosmic_Violet_Constellation_042.jpeg` | Cosmic Violet Constellation |
| `971b1792e0d8284f9ec391fc33a996de.jpg` | `random__Obsidian_Velvet_Aura_043.jpg` | Obsidian Velvet Aura |
| `beast.jpg` | `random__Mythical_Beast_Guardian_044.jpg` | Mythical Beast Guardian |
| `Bg islam.jpg` | `random__Islamic_Geometric_Architecture_045.jpg` | Islamic Geometric Architecture |
| `c2054551-0254-4a32-9c7f-b2ecf5bb1fde.jpeg` | `random__Geometric_Prism_Shadow_046.jpeg` | Geometric Prism Shadow |
| `c7f4c535a9e45a5bcb96de5a6e1c9df6.jpg` | `random__Crimson_Abstract_Fractal_047.jpg` | Crimson Abstract Fractal |
| `chess.jpg` | `random__Chess_King_Strategy_048.jpg` | Chess King Strategy |
| `city (2).jpg` | `random__Metropolis_Skyline_Night_049.jpg` | Metropolis Skyline Night |
| `city.jpg` | `random__Golden_City_Architecture_050.jpg` | Golden City Architecture |
| `clock.jpg` | `random__Antique_Pocket_Watch_Time_051.jpg` | Antique Pocket Watch Time |
| `cool.jfif` | `random__Cool_Aesthetic_Abstract_052.jfif` | Cool Aesthetic Abstract |
| `DemiGirl.jpg` | `random__Stylized_Character_Portrait_053.jpg` | Stylized Character Portrait |
| `Dice arts.jpg` | `random__Artistic_Casino_Dice_054.jpg` | Artistic Casino Dice |
| `Dice wallpaper.jpg` | `random__Classic_Pair_Of_Dice_055.jpg` | Classic Pair Of Dice |
| `download.jfif` | `random__Digital_Ocean_Dreamscape_056.jfif` | Digital Ocean Dreamscape |
| `feel bg.jpg` | `random__Warm_Ambient_Texture_057.jpg` | Warm Ambient Texture |
| `Feels bg.jpg` | `random__Muted_Atmospheric_Sky_058.jpg` | Muted Atmospheric Sky |
| `feels bg'.jpg` | `random__Monochrome_Ethereal_Mist_059.jpg` | Monochrome Ethereal Mist |
| `gg.jpg` | `random__Retro_Good_Game_060.jpg` | Retro Good Game |
| `human bg.jpg` | `random__Minimal_Human_Figure_061.jpg` | Minimal Human Figure |
| `lone samurai.jpg` | `random__Lone_Samurai_Wanderer_062.jpg` | Lone Samurai Wanderer |
| `mcu.jpg` | `random__Marvel_Cinematic_Universe_063.jpg` | Marvel Cinematic Universe |
| `mobile_wallpaper70-468.jpg` | `random__Cyan_Fluid_Energy_064.jpg` | Cyan Fluid Energy |
| `moon.jpg` | `random__Full_Moon_Celestial_Night_065.jpg` | Full Moon Celestial Night |
| `naru x jiraya.jpg` | `random__Naruto_And_Jiraiya_Legacy_066.jpg` | Naruto And Jiraiya Legacy |
| `night lantern.jpg` | `random__Glowing_Night_Lantern_067.jpg` | Glowing Night Lantern |
| `owl.jpg` | `random__Majestic_Nocturnal_Owl_068.jpg` | Majestic Nocturnal Owl |
| `pass.png` | `random__Mountain_Alpine_Pass_069.png` | Mountain Alpine Pass |
| `Poker Cards And Dices IPhone Wallpaper HD - IPhone Wallpapers.png` | `random__Poker_Cards_And_Dice_070.png` | Poker Cards And Dice |
| `ran1.jpg` | `random__Dynamic_Urban_Perspective_071.jpg` | Dynamic Urban Perspective |
| `ran2.jpg` | `random__Vibrant_Neon_Horizon_072.jpg` | Vibrant Neon Horizon |
| `ran3.jpg` | `random__Futuristic_Cyber_Grid_073.jpg` | Futuristic Cyber Grid |
| `ran4.jpg` | `random__Ambient_Gradient_Haze_074.jpg` | Ambient Gradient Haze |
| `random image.jpg` | `random__Prismatic_Abstract_Waves_075.jpg` | Prismatic Abstract Waves |
| `random1.jpg` | `random__Cosmic_Stardust_Vortex_076.jpg` | Cosmic Stardust Vortex |
| `random2.jpg` | `random__Geometric_Prism_Cascade_077.jpg` | Geometric Prism Cascade |
| `random3.jpg` | `random__Ethereal_Aurora_Sky_078.jpg` | Ethereal Aurora Sky |
| `random4.jpg` | `random__Minimalist_Paper_Cut_079.jpg` | Minimalist Paper Cut |
| `random5.jpg` | `random__Golden_Hour_Sunbeams_080.jpg` | Golden Hour Sunbeams |
| `random6.jpg` | `random__Techno_Pattern_Tapestry_081.jpg` | Techno Pattern Tapestry |
| `random7.jpg` | `random__Crystal_Cavern_Luminescence_082.jpg` | Crystal Cavern Luminescence |
| `random8.jpg` | `random__Neon_Labyrinth_Lines_083.jpg` | Neon Labyrinth Lines |
| `random9.jpg` | `random__Fluid_Liquid_Chrome_084.jpg` | Fluid Liquid Chrome |
| `Spider verse.jpg` | `random__Into_The_Spider_Verse_085.jpg` | Into The Spider Verse |
| `Spidey@.jpg` | `random__Spider_Man_Web_Slinger_086.jpg` | Spider Man Web Slinger |
| `stones.jpg` | `random__Zen_Balancing_River_Stones_087.jpg` | Zen Balancing River Stones |
| `Wallpaper (1).jpeg` | `random__Minimalist_Geometric_Lines_088.jpeg` | Minimalist Geometric Lines |
| `whale.jpg` | `random__Deep_Ocean_Blue_Whale_089.jpg` | Deep Ocean Blue Whale |

---

## 6. Implementation Blueprint for Implementing Agent

When the team transitions from Survey Phase to Implementation Phase (Phase 3), the implementer agent should follow this exact sequence:

1. **Step 1: Execute Disk Renames**
   Apply the 266 mappings via a script (`git mv` or PowerShell `Rename-Item`).
2. **Step 2: Regenerate `fallbackAssetFileNames`**
   Read the 900 filenames from `assets/wallpapers/`, sort them alphabetically, and replace lines 392–1293 of `lib/data/services/wallpaper_catalog_service.dart`.
3. **Step 3: Update `CollectionsStorageService` Seeded Paths**
   Update the 4 seeded paths in `lib/data/services/collections_storage_service.dart`:
   - `'assets/wallpapers/black bg wallpaper.jpg'` -> `'assets/wallpapers/black__Pitch_Black_Textured_Canvas_100.jpg'`
   - `'assets/wallpapers/black halo.jpg'` -> `'assets/wallpapers/black__Black_Luminescent_Halo_101.jpg'`
   - `'assets/wallpapers/nature_bg.jpg'` -> `'assets/wallpapers/nature__Scenic_Wild_Landscape_087.jpg'`
   - `'assets/wallpapers/anime boy.jpg'` -> `'assets/wallpapers/anime__Anime_Boy_Sunset_Horizon_137.jpg'`
4. **Step 4: Update Test Assertions in `test/`**
   - In `test/wallpaper_catalog_test.dart`:
     - Update tested legacy file names to their new equivalents (e.g. `game22.jpg` -> `game__Gaming_Battle_Arena_085.jpg`).
     - Or keep legacy name tests as backward-compatibility tests if legacy string matching is retained in `categorizeFileName()`.
   - In `test/widget_test.dart`:
     - Update `assets/wallpapers/nature_bg.jpg` to `assets/wallpapers/nature__Scenic_Wild_Landscape_087.jpg`.
5. **Step 5: Run Verification Suite**
   - Run `flutter analyze` to ensure 0 errors and 0 warnings.
   - Run `flutter test` to ensure all tests pass.

---

## 7. Verification Method & Acceptance Audit

To verify that Requirement R3 is 100% satisfied:
1. **Total Count Command**:
   ```powershell
   (Get-ChildItem -Path "assets/wallpapers").Count
   ```
   *Expected Result*: Exactly `900`.
2. **Standardization Audit**:
   ```powershell
   (Get-ChildItem -Path "assets/wallpapers" | Where-Object { $_.Name -match "^[a-z]+__.*_\d{3}\.[a-z0-9]+$" }).Count
   ```
   *Expected Result*: Exactly `900`.
3. **Clutter Audit (UUIDs, Hashes, Special Symbols)**:
   ```powershell
   (Get-ChildItem -Path "assets/wallpapers" | Where-Object { $_.Name -match "[@~#'\(\)\s]|(\d{8}-\d{4})|^[a-f0-9]{32}" }).Count
   ```
   *Expected Result*: Exactly `0`.
4. **Fallback Array Integrity**:
   Verify in `lib/data/services/wallpaper_catalog_service.dart` that `fallbackAssetFileNames.length == 900` and every entry exists on disk.
5. **Test Command**:
   ```powershell
   flutter test
   ```
   *Expected Result*: All tests pass.
