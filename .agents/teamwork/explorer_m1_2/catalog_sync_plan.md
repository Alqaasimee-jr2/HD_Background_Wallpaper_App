# Wallpaper Catalog Service Synchronization & Modernization Plan

**Author**: `explorer_m1_2`  
**Milestone**: Milestone 1 (Asset Sanitization & Catalog Sync — R3)  
**Target File**: `lib/data/services/wallpaper_catalog_service.dart`  
**Date**: 2026-10-15  

---

## 1. Executive Summary & Inventory Validation

This synchronization plan provides the exact, production-ready code modifications for `lib/data/services/wallpaper_catalog_service.dart`. 
Following the audit of all 900 wallpaper assets in `assets/wallpapers/` and the survey mapping in `survey_assets_catalog.md`, this plan achieves three core objectives:
1. **100% Synchronized Fallback Catalog**: Prepares the exact, sorted list of **900** sanitized asset filenames for `fallbackAssetFileNames` (replacing the legacy list of 900 items at lines 392–1293).
2. **Deterministic O(1) Prefix Categorization**: Re-engineers `categorizeFileName()` to parse category prefixes via an ultra-fast O(1) delimiter check while preserving legacy keyword heuristics as fallback safety.
3. **Robust Display Title Humanization**: Upgrades title formatting with `formatDisplayName`, `humanizeTitle`, and `_humanizeTitle` to cleanly parse `<category>__<Title>_<3digits>.<ext>` into human-readable titles (e.g. `"Dark Urban Neon Pulse"` or `"Dark Urban Neon Pulse 041"`).

### Verified Category Breakdown across all 900 Assets
| Category | Category Constant | Offline Prefix | Count | Index Range |
|---|---|---|---|---|
| **Abstract Art** | `catAbstract` | `abstract__` | 82 | `001` – `082` |
| **Anime** | `catAnime` | `anime__` | 201 | `001` – `201` |
| **Black Wallpapers** | `catBlack` | `black__` | 131 | `001` – `131` |
| **Game Wallpapers** | `catGame` | `game__` | 120 | `001` – `120` |
| **Minimal & Aesthetic** | `catMinimal` | `minimal__` | 71 | `001` – `071` |
| **Nature** | `catNature` | `nature__` | 94 | `001` – `094` |
| **Quotes & Motivation** | `catQuotes` | `quotes__` | 48 | `001` – `048` |
| **Random Wallpapers** | `catRandom` | `random__` | 89 | `001` – `089` |
| **Sci-Fi, Movies & Cars** | `catSciFiCars` | `scifi__` | 64 | `001` – `064` |
| **Total** | | | **900** | |

- **Duplicate Filenames**: Exactly 0.
- **Index Collisions**: Exactly 0 (all categories are strictly contiguous from 001 to Max Count).
- **Special Character Clutter**: Exactly 0 (`@`, `~`, `#`, `'`, spaces, and emojis are completely eliminated).
- **Regex Compliance**: 100% match `^[a-z]+__[A-Za-z0-9_]+_\d{3}\.[a-z0-9]+$`.

---

## 2. Architecture & Design Specifications

### 2.1 Ultra-Clean O(1) `categorizeFileName` Design
Currently, `categorizeFileName()` in lines 87–204 executes multiple `startsWith()` calls followed by dozens of `contains()` substring scans across 9 categories. 
Since all 900 sanitized filenames follow `<category>__<Title>_<3digits>.<ext>`, the category is uniquely determined by the substring preceding the first `__` delimiter.

#### The O(1) Algorithm:
1. Scan for `__` using `fileName.indexOf('__')`.
2. If `sepIndex > 0`, extract the prefix substring: `fileName.substring(0, sepIndex).toLowerCase()`.
3. Dispatch via a constant-time `switch (prefix)` on the 9 known categories:
   - `'abstract'` -> `catAbstract`
   - `'anime'` -> `catAnime`
   - `'black'` -> `catBlack`
   - `'game'` -> `catGame`
   - `'minimal'` -> `catMinimal`
   - `'nature'` -> `catNature`
   - `'quotes'` -> `catQuotes`
   - `'scifi'` -> `catSciFiCars`
   - `'random'` -> `catRandom`
4. **Fallback Safety**: If no `__` delimiter exists or the prefix is unrecognized, execution falls through to the existing keyword heuristic matching (checking `game`, `valorant`, `nature`, `mountain`, `black`, `quote`, etc.) and ultimately defaults to `catRandom`.
5. **Performance & Safety**:
   - For all 900 bundled wallpapers: **Pure O(1)** runtime complexity.
   - For un-sanitized legacy fixtures, custom user imports, or third-party files: **100% backward compatible** without throwing exceptions or misclassifying legacy test fixtures.

### 2.2 Title Humanization (`formatDisplayName` / `_humanizeTitle`) Design
Currently, `formatDisplayName` (lines 206–226) strips the 3-digit index and replaces special symbols. To satisfy the requirement for clean human-readable titles (e.g., `"Dark Urban Neon Pulse"` or `"Dark Urban Neon Pulse 041"`), the new implementation provides:
1. Support for both title formats via an optional `bool includeIndex = false` parameter:
   - When `includeIndex == false` (default): returns clean display title (e.g., `'Dark Urban Neon Pulse'`). This maintains visual elegance in wallpaper grid cards and preserves compatibility with existing tests (`expect(formatDisplayName('anime__Sukuna_Crimson_Shrine_001.jpg'), 'Sukuna Crimson Shrine')`).
   - When `includeIndex == true`: appends the 3-digit sequence (e.g., `'Dark Urban Neon Pulse 041'`).
2. Dual naming compatibility:
   - `formatDisplayName(String fileName, {bool includeIndex = false})`
   - `humanizeTitle(String fileName, {bool includeIndex = false})`
   - `_humanizeTitle(String fileName, {bool includeIndex = false})`
3. Robust regex handling for delimiters:
   - Strips file extension (`.jpg`, `.jpeg`, `.jfif`, `.png`, `.webp`).
   - Strips `<category>__` prefix.
   - Extracts `_(\d{3})$` index suffix cleanly before symbol stripping.
   - Normalizes underscores, tildes, at-signs, hashes, and extra spaces to single spaces.
   - Title-cases each word with proper null/empty safety.
   - Provides safe fallback `'HD Wallpaper'` if the resulting string is empty.

---

## 3. Worker Code Replacement Instructions

The Worker agent should apply the following modifications to:
`lib/data/services/wallpaper_catalog_service.dart`

### Replacement Chunk 1: `categorizeFileName` and `formatDisplayName` / `humanizeTitle`
**Target Range**: Lines 87 to 226 in `lib/data/services/wallpaper_catalog_service.dart`

```dart
  static String categorizeFileName(String fileName) {
    // 1. Ultra-clean O(1) prefix parsing for all 900 standardized assets
    final sepIndex = fileName.indexOf('__');
    if (sepIndex > 0) {
      final prefix = fileName.substring(0, sepIndex).toLowerCase();
      switch (prefix) {
        case 'abstract':
          return catAbstract;
        case 'anime':
          return catAnime;
        case 'black':
          return catBlack;
        case 'game':
          return catGame;
        case 'minimal':
          return catMinimal;
        case 'nature':
          return catNature;
        case 'quotes':
          return catQuotes;
        case 'scifi':
          return catSciFiCars;
        case 'random':
          return catRandom;
      }
    }

    // 2. Fallback safety: heuristic keyword matching for legacy / external filenames
    final lower = fileName.toLowerCase();

    if (lower.startsWith('game') ||
        lower.contains('valorant') ||
        lower.contains('valo') ||
        lower.contains('gta') ||
        lower.contains('overwatch') ||
        lower.contains('apex') ||
        lower.contains('among us') ||
        lower.contains('free fire') ||
        lower.contains('god of war') ||
        lower.contains('call of duty') ||
        lower.contains('titanfall') ||
        lower.contains('spider-man') ||
        lower.contains('vergil')) {
      return catGame;
    }
    if (lower.contains('anime') ||
        lower.startsWith('ani') ||
        lower.contains('naruto') ||
        lower.contains('luffy') ||
        lower.contains('onepiece') ||
        lower.contains('goku') ||
        lower.contains('itachi') ||
        lower.contains('kakas') ||
        lower.contains('obito') ||
        lower.contains('pain bg') ||
        lower.contains('akatsuki') ||
        lower.contains('team 7') ||
        lower.contains('anya') ||
        lower.contains('asuka') ||
        lower.contains('baki') ||
        lower.contains('demon slayer') ||
        lower.startsWith('ds') ||
        lower.contains('fire#force') ||
        lower.contains('hero accademia') ||
        lower.contains('juijutsu') ||
        lower.contains('mob psycho') ||
        lower.contains('power') ||
        lower.contains('sin of pride') ||
        lower.contains('your name') ||
        lower.contains('laugh tale') ||
        lower.contains('hounds') ||
        lower.contains('dream') ||
        lower.contains('denji') ||
        lower.contains('tanjiro') ||
        lower.contains('saber_fate') ||
        lower.contains('rwby') ||
        lower.contains('skyani')) {
      return catAnime;
    }
    if (lower.startsWith('nat') ||
        lower.contains('nature') ||
        lower.contains('mountain') ||
        lower.contains('tree') ||
        lower.contains('lush') ||
        lower.contains('creek') ||
        lower.contains('flower') ||
        lower.contains('lke') ||
        lower.contains('pine') ||
        lower.contains('leaves') ||
        lower.contains('snowy') ||
        lower.contains('woods') ||
        lower.contains('water.jpg') ||
        lower.contains('shoreline') ||
        lower.contains('stream')) {
      return catNature;
    }
    if (lower.startsWith('abs') ||
        lower.contains('abstract') ||
        lower.contains('abtract') ||
        lower.contains('neon') ||
        lower.contains('pallette') ||
        lower.contains('colab') ||
        lower.contains('splash')) {
      return catAbstract;
    }
    if (lower.contains('black') ||
        lower.contains('dark') ||
        lower.startsWith('b2b') ||
        lower.startsWith('bb') ||
        lower.contains('error~code') ||
        lower.contains('low bar') ||
        lower.contains('astro') ||
        lower.contains('death~time')) {
      return catBlack;
    }
    if (lower.contains('quote') ||
        lower.contains('motivat') ||
        lower.contains('focus') ||
        lower.contains('believe')) {
      return catQuotes;
    }
    if (lower.contains('minimal') ||
        lower.contains('tapet') ||
        lower.contains('pastel')) {
      return catMinimal;
    }
    if (lower.contains('porsche') ||
        lower.contains('cyberpunk') ||
        lower.contains('blade runner') ||
        lower.contains('solar system')) {
      return catSciFiCars;
    }
    return catRandom;
  }

  /// Formats an asset filename into a clean, human-readable display title.
  /// Converts `<category>__<Title>_<3digits>.<ext>` into `"Title"`.
  /// If [includeIndex] is true, appends the 3-digit index (e.g. `"Title 041"`).
  static String formatDisplayName(String fileName, {bool includeIndex = false}) =>
      humanizeTitle(fileName, includeIndex: includeIndex);

  /// Private alias for [humanizeTitle] ensuring full internal contract compliance.
  static String _humanizeTitle(String fileName, {bool includeIndex = false}) =>
      humanizeTitle(fileName, includeIndex: includeIndex);

  /// Humanizes a filename or title string into clean Title Case words.
  static String humanizeTitle(String fileName, {bool includeIndex = false}) {
    final dotIndex = fileName.lastIndexOf('.');
    var base = dotIndex > 0 ? fileName.substring(0, dotIndex) : fileName;
    final prefixIndex = base.indexOf('__');
    String indexSuffix = '';
    if (prefixIndex >= 0) {
      base = base.substring(prefixIndex + 2);
      final indexMatch = RegExp(r'_(\d{3})$').firstMatch(base);
      if (indexMatch != null) {
        indexSuffix = indexMatch.group(1)!;
        base = base.substring(0, indexMatch.start);
      }
    }
    base = base
        .replaceAll('_', ' ')
        .replaceAll('~', ' ')
        .replaceAll('@', ' ')
        .replaceAll('#', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (base.isEmpty) return 'HD Wallpaper';
    final title = base.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');

    if (includeIndex && indexSuffix.isNotEmpty) {
      return '$title $indexSuffix';
    }
    return title;
  }
```

---

### Replacement Chunk 2: `fallbackAssetFileNames` (Complete 900-Item Synchronized Array)
**Target Range**: Lines 392 to 1293 in `lib/data/services/wallpaper_catalog_service.dart`

The entire `fallbackAssetFileNames` array is replaced by the complete, sorted 900-item list below:

```dart
  static const List<String> fallbackAssetFileNames = <String>[
    'abstract__Abstract_Acrylic_Splatter_072.jpg',
    'abstract__Abstract_Chromatic_Forms_061.jpg',
    'abstract__Abstract_Color_Collaboration_078.jpg',
    'abstract__Abstract_Contemporary_Design_062.jpg',
    'abstract__Abstract_Cosmic_Vortex_074.jpg',
    'abstract__Abstract_Dark_Matter_065.jpg',
    'abstract__Abstract_Diagonal_Symmetry_068.jpg',
    'abstract__Abstract_Dynamic_Brushstrokes_063.jpg',
    'abstract__Abstract_Floating_Spheres_066.jpg',
    'abstract__Abstract_Flowing_Winds_076.jpg',
    'abstract__Abstract_Fluid_Energy_057.jpeg',
    'abstract__Abstract_Fluid_Splashes_075.jpg',
    'abstract__Abstract_Gradient_Mesh_064.jpg',
    'abstract__Abstract_Human_Silhouette_069.jpg',
    'abstract__Abstract_Iridescent_Bubbles_067.jpg',
    'abstract__Abstract_Luminescent_Beams_070.jpg',
    'abstract__Abstract_Modern_Canvas_058.jpg',
    'abstract__Abstract_Mountain_Landscape_028.jpg',
    'abstract__Abstract_Oil_Impasto_071.jpg',
    'abstract__Abstract_Prism_Geometry_056.jpg',
    'abstract__Abstract_Prismatic_Waves_060.jpg',
    'abstract__Abstract_Purple_Swirl_077.jpg',
    'abstract__Abstract_Vibrant_Flow_059.jpg',
    'abstract__Abstract_Violet_Aura_073.jpg',
    'abstract__Amber_And_Cyan_Glass_Lotus_002.jpg',
    'abstract__Artistic_Color_Palette_080.jpg',
    'abstract__Atlas_Holding_World_039.jpg',
    'abstract__Balanced_Stone_Stack_037.jpg',
    'abstract__Blue_Chair_Painting_042.jpg',
    'abstract__Blue_White_Pebbles_018.jpg',
    'abstract__Colorful_Abstract_Doodles_032.jpg',
    'abstract__Colorful_Feathered_Bird_011.jpg',
    'abstract__Colorful_Paint_Splatter_040.jpg',
    'abstract__Colorful_Textured_Blocks_034.jpg',
    'abstract__Cosmic_Neural_Synapse_Filaments_007.jpg',
    'abstract__Cosmic_Starburst_Galaxy_022.jpg',
    'abstract__Crimson_Pink_Flourish_046.jpg',
    'abstract__Dark_Crimson_Swirl_041.jpg',
    'abstract__Dark_Green_Flourish_048.jpg',
    'abstract__Fading_Square_Overlays_045.jpg',
    'abstract__Fiery_Lion_Profile_015.jpg',
    'abstract__Fiery_Stone_Blocks_043.jpg',
    'abstract__Floral_Spiral_Path_024.jpg',
    'abstract__Geometric_Sunset_Peaks_026.jpg',
    'abstract__Geometric_Tiger_Art_020.jpg',
    'abstract__Glowing_Beach_Pebbles_038.jpg',
    'abstract__Glowing_Teal_Squares_023.jpg',
    'abstract__Golden_Chess_King_012.jpg',
    'abstract__Golden_City_Blocks_052.jpg',
    'abstract__Golden_Green_Flourish_050.jpg',
    'abstract__Golden_Meteor_Shower_030.jpg',
    'abstract__Golden_Pendulum_Prism_Shards_004.jpg',
    'abstract__Happy_Dark_Faces_055.jpg',
    'abstract__Japanese_Mountain_Grid_017.jpg',
    'abstract__Kintsugi_Gold_Porcelain_Sphere_001.jpg',
    'abstract__Kitsune_Mask_Flames_054.jpg',
    'abstract__Moon_Goddess_Raven_036.jpg',
    'abstract__Neon_Abstract_Illumination_079.jpg',
    'abstract__Neon_Blocks_Pattern_013.jpg',
    'abstract__Neon_Ferrofluid_Crown_Splash_003.jpg',
    'abstract__Obsidian_Fault_Line_Magma_005.jpg',
    'abstract__Orange_Brown_Flourish_047.jpg',
    'abstract__Overgrown_Piano_Glow_033.jpg',
    'abstract__Overlapping_Teal_Circles_025.jpg',
    'abstract__Pastel_Wavy_Layers_027.jpg',
    'abstract__Peachy_Watercolor_Bubbles_051.jpg',
    'abstract__Poker_Neon_Ace_Card_081.png',
    'abstract__Red_Rose_Vase_035.jpg',
    'abstract__Reflective_Black_Orbs_029.jpg',
    'abstract__Suspended_Ocean_Jellyfish_Cube_006.jpg',
    'abstract__Swirling_Storm_Glass_Sphere_010.jpg',
    'abstract__Teal_Gold_Pebbles_019.jpg',
    'abstract__Teal_Orange_Flourish_049.jpg',
    'abstract__Temporal_Color_Splash_082.jpg',
    'abstract__Uncut_Black_Diamond_Amethyst_009.jpg',
    'abstract__Vibrant_Bokeh_Lights_044.jpg',
    'abstract__Vibrant_Cityscape_Park_021.jpg',
    'abstract__Vibrant_Floral_Pattern_053.jpg',
    'abstract__Vibrant_Fluid_Art_014.jpg',
    'abstract__Vibrant_Paint_Splash_031.jpg',
    'abstract__Vibrant_Sunset_Seascape_016.jpg',
    'abstract__Violet_Smoke_Ceramic_Mask_008.jpg',
    'anime__Ace_Of_Spades_135.jpg',
    'anime__Akatsuki_Red_Cloud_136.jpg',
    'anime__Albedo_Dark_Smile_125.jpg',
    'anime__Allen_Walker_Power_080.jpg',
    'anime__Anime_Boy_Sunset_Horizon_137.jpg',
    'anime__Anime_Calligraphy_Typography_147.jpg',
    'anime__Anime_Cascading_Waterfall_Falls_200.jpg',
    'anime__Anime_Celestial_Cloudscape_198.jfif',
    'anime__Anime_Celestial_Guardian_152.jpg',
    'anime__Anime_Character_Silhouette_131.jpg',
    'anime__Anime_Cyberpunk_City_Lights_138.jpg',
    'anime__Anime_Dark_Silhouette_Aura_139.jpg',
    'anime__Anime_Ethereal_Nightfall_155.jpg',
    'anime__Anime_Fantasy_Skyline_151.jpg',
    'anime__Anime_Forest_Sanctuary_148.jpg',
    'anime__Anime_Gentle_Wind_156.jpeg',
    'anime__Anime_Girl_Cherry_Blossoms_141.jpg',
    'anime__Anime_Girl_Golden_Hour_142.jpg',
    'anime__Anime_Girl_Pastel_Breeze_145.jpg',
    'anime__Anime_Girl_Rainy_Afternoon_144.jpg',
    'anime__Anime_Girl_Starry_Twilight_143.jpg',
    'anime__Anime_Lucid_Dreamscape_164.jpg',
    'anime__Anime_Meadow_Wind_149.jpg',
    'anime__Anime_Misty_Mountain_Peaks_146.jpg',
    'anime__Anime_Mountain_Valley_066.jpg',
    'anime__Anime_Shinobi_Clan_Emblems_140.jpg',
    'anime__Anime_Spirit_Blade_153.jpg',
    'anime__Anime_Tengu_Warrior_Mask_150.jpg',
    'anime__Anime_Title_Collage_095.jpg',
    'anime__Anime_Twilight_Echoes_154.jpg',
    'anime__Anya_Forger_Cute_Smile_157.jpg',
    'anime__Anya_Forger_Furious_Power_158.jpg',
    'anime__Armored_Red_Knightess_081.jpg',
    'anime__Astral_Spirit_Kitsune_04_004.jpg',
    'anime__Astral_Spirit_Kitsune_24_024.jpg',
    'anime__Astral_Spirit_Kitsune_44_044.jpg',
    'anime__Asuka_Langley_Evangelion_159.jpg',
    'anime__Baki_Hanma_Fighter_Spirit_160.jpg',
    'anime__Beast_City_Lights_098.jpg',
    'anime__Blood_Moon_Vampire_Lord_16_016.jpg',
    'anime__Blood_Moon_Vampire_Lord_36_036.jpg',
    'anime__Blue_Flame_Exorcist_11_011.jpg',
    'anime__Blue_Flame_Exorcist_31_031.jpg',
    'anime__Blue_Haired_Oni_075.jpg',
    'anime__Blue_Sky_Ocean_110.jpg',
    'anime__Butterfly_Heart_Girl_104.jpg',
    'anime__Celestial_Valkyrie_Halo_09_009.jpg',
    'anime__Celestial_Valkyrie_Halo_29_029.jpg',
    'anime__Celestial_Valkyrie_Halo_49_049.jpg',
    'anime__Chainsaw_Man_Denji_077.jpg',
    'anime__Chibi_Goku_Super_Saiyan_051.jpg',
    'anime__Chibi_Naruto_Squat_087.jpg',
    'anime__Chibi_Naruto_Street_127.jpg',
    'anime__Chibi_Nezuko_Sitting_052.jpg',
    'anime__City_Lights_Gazer_089.jpg',
    'anime__City_Rooftop_Night_123.jpg',
    'anime__Cliffside_Anime_City_101.jpg',
    'anime__Crimson_Sharingan_Eclipse_02_002.jpg',
    'anime__Crimson_Sharingan_Eclipse_22_022.jpg',
    'anime__Crimson_Sharingan_Eclipse_42_042.jpg',
    'anime__Cute_Girl_Kitten_094.jpg',
    'anime__Cyber_Shogun_Overlook_20_020.jpg',
    'anime__Cyber_Shogun_Overlook_40_040.jpg',
    'anime__Cyberpunk_Ronin_Neon_Rain_01_001.jpg',
    'anime__Cyberpunk_Ronin_Neon_Rain_21_021.jpg',
    'anime__Cyberpunk_Ronin_Neon_Rain_41_041.jpg',
    'anime__Cyberpunk_Rooftop_Angel_086.jpg',
    'anime__Cyberpunk_Tanjiro_Kamado_161.jpg',
    'anime__Dark_Hollow_Mask_Duel_13_013.jpg',
    'anime__Dark_Hollow_Mask_Duel_33_033.jpg',
    'anime__Dark_Power_Unleashed_082.jpg',
    'anime__Demon_Slayer_Corps_Blade_162.jpg',
    'anime__Demon_Slayer_Flame_Breathing_166.jpeg',
    'anime__Demon_Slayer_Nichirin_Sword_165.jpeg',
    'anime__Demoness_Bar_Night_097.jpg',
    'anime__Denji_Chainsaw_Man_Hero_163.jpg',
    'anime__Devil_Fruit_Sketch_134.jpg',
    'anime__Dragon_Katana_Blade_084.jpg',
    'anime__Emerald_Wind_Ninja_19_019.jpg',
    'anime__Emerald_Wind_Ninja_39_039.jpg',
    'anime__Escanor_Sin_Of_Pride_Sunlight_197.jpg',
    'anime__Evangelion_Unit_Despair_074.jpg',
    'anime__Falling_Through_Fire_099.jpg',
    'anime__Fiery_Anime_Warrior_126.jpg',
    'anime__Fire_Force_Special_Company_167.jpg',
    'anime__Frieren_Journey_Reflection_073.jpg',
    'anime__Gear_Five_Luffy_122.jpg',
    'anime__Geto_Suguru_Cursed_079.jpg',
    'anime__Ghost_In_The_Cyber_Shell_010.jpg',
    'anime__Ghost_In_The_Cyber_Shell_030.jpg',
    'anime__Ghost_In_The_Cyber_Shell_050.jpg',
    'anime__Gohan_Flying_Nimbus_112.jpg',
    'anime__Gojo_Neon_Aura_085.jpg',
    'anime__Gojo_Satoru_Smile_083.jpg',
    'anime__Goku_Black_Grin_121.jpg',
    'anime__Goku_Pastel_Aura_Form_168.jpg',
    'anime__Goku_Super_Saiyan_God_169.jpg',
    'anime__Golden_Aura_Sage_Mode_12_012.jpg',
    'anime__Golden_Aura_Sage_Mode_32_032.jpg',
    'anime__Golden_Oni_Mask_106.jpg',
    'anime__Guts_Starry_Night_055.jpg',
    'anime__Guts_Starry_Night_072.jpg',
    'anime__Haikyuu_Hinata_Spike_132.jpg',
    'anime__Hanekawa_Rainy_City_120.jpg',
    'anime__Haruka_Sakura_Smile_119.jpg',
    'anime__Ichigo_Moon_Sword_078.jpg',
    'anime__Impressionist_Anime_Girl_124.jpg',
    'anime__Inosuke_Wild_Roar_118.jpg',
    'anime__Isagi_Intense_Gaze_117.jpg',
    'anime__Itachi_Crow_Genjutsu_Vortex_173.jpg',
    'anime__Itachi_Mangekyou_Glitch_Art_174.jpg',
    'anime__Itachi_Sharingan_Crows_116.jpg',
    'anime__Itachi_Sharingan_Eye_Crimson_175.jpg',
    'anime__Itachi_Uchiha_Moonlit_Shadow_176.jpg',
    'anime__Itadori_City_Reflection_129.jpg',
    'anime__Jin_Mori_Dragon_115.jpg',
    'anime__Jujutsu_Kaisen_Cursed_Energy_180.jpg',
    'anime__Jujutsu_Kaisen_Domain_Expansion_178.jpg',
    'anime__Jujutsu_Kaisen_Gojo_Limitless_179.jpg',
    'anime__Jujutsu_Kaisen_Special_Grade_177.jpg',
    'anime__Kakashi_And_Nine_Tails_182.jpg',
    'anime__Kakashi_Hatake_Chidori_Spark_181.jpg',
    'anime__Kakashi_Mountain_View_114.jpg',
    'anime__Killua_Lightning_Mountain_070.jpg',
    'anime__Kimi_No_Na_Wa_Comet_Twilight_201.jpg',
    'anime__Lucy_Cyberpunk_Edgerunners_053.jpg',
    'anime__Luffy_Gear_Five_069.jpg',
    'anime__Luffy_Gear_Four_091.jpg',
    'anime__Luffy_Nami_Falling_093.jpg',
    'anime__Luffy_Sky_Lanterns_111.jpg',
    'anime__Maki_Zenin_Stance_068.jpg',
    'anime__Makima_Chains_Black_128.jpg',
    'anime__Mob_Psycho_One_Hundred_185.jpg',
    'anime__Monkey_D_Luffy_Gear_Five_184.jpg',
    'anime__Monkey_D_Luffy_Straw_Hat_186.jpg',
    'anime__Moonlit_Katana_Shrine_03_003.jpg',
    'anime__Moonlit_Katana_Shrine_23_023.jpg',
    'anime__Moonlit_Katana_Shrine_43_043.jpg',
    'anime__My_Hero_Academia_All_Might_171.jpg',
    'anime__My_Hero_Academia_Deku_Smash_187.jpg',
    'anime__Naruto_Falling_Sky_092.jpg',
    'anime__Naruto_Kakashi_Silhouette_113.jpg',
    'anime__Naruto_Sage_Mode_Toad_Oil_196.jpg',
    'anime__Naruto_Sasuke_Bond_067.jpg',
    'anime__Naruto_Vs_Sasuke_Final_Valley_188.jpg',
    'anime__Neon_Tokyo_Mecha_Pilot_06_006.jpg',
    'anime__Neon_Tokyo_Mecha_Pilot_26_026.jpg',
    'anime__Neon_Tokyo_Mecha_Pilot_46_046.jpg',
    'anime__Obito_Uchiha_Kamui_Mask_189.jpg',
    'anime__Obsidian_Dragon_Slayer_08_008.jpg',
    'anime__Obsidian_Dragon_Slayer_28_028.jpg',
    'anime__Obsidian_Dragon_Slayer_48_048.jpg',
    'anime__One_Piece_Laugh_Tale_Dawn_183.jpg',
    'anime__One_Piece_Sunny_Go_Voyage_190.jpg',
    'anime__Oni_Girl_Sakura_103.jpg',
    'anime__Orange_Sky_Ocean_109.jpg',
    'anime__Pain_Shinra_Tensei_Destruction_191.jpg',
    'anime__Pink_Cherry_Blossom_056.jpg',
    'anime__Pirate_Girl_Stance_133.jpg',
    'anime__Power_Chainsaw_Blood_Fiend_192.jpg',
    'anime__Purple_Sky_Ocean_108.jpg',
    'anime__RWBY_Ruby_Rose_Scythe_193.jfif',
    'anime__Rainy_Day_Anime_130.jpg',
    'anime__Red_Oni_Girl_107.jpg',
    'anime__Saber_Fate_Excalibur_Gold_194.jpg',
    'anime__Saber_Fate_Stay_Night_Heroic_195.jpg',
    'anime__Satoru_Gojo_Intense_061.jpg',
    'anime__Shadow_Hounds_Divine_Dog_172.jpg',
    'anime__Shadow_Monarch_Awakening_05_005.jpg',
    'anime__Shadow_Monarch_Awakening_25_025.jpg',
    'anime__Shadow_Monarch_Awakening_45_045.jpg',
    'anime__Shadow_Monster_Battle_100.jpg',
    'anime__Silver_Eyed_Phantom_15_015.jpg',
    'anime__Silver_Eyed_Phantom_35_035.jpg',
    'anime__Son_Goku_Ultra_Instinct_170.jpg',
    'anime__Stargazing_Anime_Couple_096.jpg',
    'anime__Starlight_Alchemist_Circle_14_014.jpg',
    'anime__Starlight_Alchemist_Circle_34_034.jpg',
    'anime__Sukuna_Crimson_Gaze_090.jpg',
    'anime__Sukuna_Dark_Throne_105.jpg',
    'anime__Sukuna_Fiery_Power_071.jpg',
    'anime__Sukuna_King_Cursed_054.jpg',
    'anime__Sukuna_Sunset_Sky_059.jpg',
    'anime__Sunset_Ocean_Clouds_064.jpg',
    'anime__Tanjiro_Water_Dragon_076.jpg',
    'anime__Team_Seven_Hidden_Leaf_199.jpg',
    'anime__Thorfinn_Forest_River_060.jpg',
    'anime__Thunder_Breathing_Flash_17_017.jpg',
    'anime__Thunder_Breathing_Flash_37_037.jpg',
    'anime__Trafalgar_Law_Reflection_102.jpg',
    'anime__Twilight_Sakura_Swordsman_07_007.jpg',
    'anime__Twilight_Sakura_Swordsman_27_027.jpg',
    'anime__Twilight_Sakura_Swordsman_47_047.jpg',
    'anime__Valley_End_Waterfall_088.jpg',
    'anime__Vibrant_Mountain_Valley_065.jpg',
    'anime__Vibrant_Ocean_Sunset_063.jpg',
    'anime__Void_Domain_Sorcerer_18_018.jpg',
    'anime__Void_Domain_Sorcerer_38_038.jpg',
    'anime__Zenitsu_Neon_Thunder_062.jpg',
    'anime__Zenitsu_Rainy_Day_058.jpg',
    'anime__Zero_Two_Winter_Embrace_057.jpg',
    'black__Aang_Avatar_State_055.jpg',
    'black__Abyssal_Black_Aesthetic_113.jpg',
    'black__Acoustic_Starlight_Embers_044.jpg',
    'black__Amoled_Shadow_Dragon_02_002.jpg',
    'black__Amoled_Shadow_Dragon_10_010.jpg',
    'black__Amoled_Shadow_Dragon_18_018.jpg',
    'black__Amoled_Shadow_Dragon_26_026.jpg',
    'black__Amoled_Shadow_Dragon_34_034.jpg',
    'black__Astronaut_Deep_Void_095.jpg',
    'black__Astronaut_Fishing_Stars_091.jpg',
    'black__Astronaut_Starry_Void_063.jpg',
    'black__Attack_Titan_Emblem_071.jpg',
    'black__Back_To_Black_Minimalist_096.jpg',
    'black__Baka_Anime_Girl_086.jpg',
    'black__Black_Beauty_Abstract_Curves_097.jpg',
    'black__Black_Crown_Monarch_Gold_129.jpg',
    'black__Black_Dragon_Bamboo_065.jpg',
    'black__Black_Dragon_Silhouette_Wing_125.jpg',
    'black__Black_Luminescent_Halo_101.jpg',
    'black__Black_Matte_Geometric_Sphere_114.jpg',
    'black__Black_Minimal_Smiley_Face_102.jpg',
    'black__Black_Monolith_Shadow_098.jpg',
    'black__Black_Neon_Smiley_Glow_131.jpg',
    'black__Black_Obsidian_Rolling_Dice_124.jpg',
    'black__Black_Obsidian_Void_099.jpg',
    'black__Black_Velvet_Fluid_Silk_117.jpg',
    'black__Black_White_Typography_087.jpg',
    'black__Blindfolded_Guardian_White_Lotus_041.jpg',
    'black__Blue_Hexagon_Glitch_075.jpg',
    'black__Broken_Katana_Spirit_Butterfly_039.jpg',
    'black__Carbon_Fiber_Dark_Texture_112.jpg',
    'black__Charcoal_Silk_Folds_119.jpg',
    'black__Cliff_Edge_Moon_085.jpg',
    'black__Crimson_Embrace_Sword_068.jpg',
    'black__Curious_Black_Cat_061.jpg',
    'black__Dark_Floral_Bloom_060.jpg',
    'black__Dark_Geometric_Horizon_082.jpg',
    'black__Dark_Hexagonal_Cube_Mesh_115.jpg',
    'black__Dark_Matter_Glitch_05_005.jpg',
    'black__Dark_Matter_Glitch_13_013.jpg',
    'black__Dark_Matter_Glitch_21_021.jpg',
    'black__Dark_Matter_Glitch_29_029.jpg',
    'black__Dark_Melancholy_Ambient_Texture_127.jpg',
    'black__Dark_Minimal_Waveforms_118.jpg',
    'black__Dark_Monochrome_Flow_Lines_107.jpg',
    'black__Dark_Silhouette_Boy_Hoodie_122.jpg',
    'black__Dark_Smiley_Aesthetic_OLED_103.jpg',
    'black__Dark_Square_Cascade_079.jpg',
    'black__Deep_Charcoal_Horizon_106.jpg',
    'black__Deep_Green_Thorns_080.jpg',
    'black__Deep_Space_OLED_Darkness_120.jpg',
    'black__Deep_Void_Astronaut_04_004.jpg',
    'black__Deep_Void_Astronaut_12_012.jpg',
    'black__Deep_Void_Astronaut_20_020.jpg',
    'black__Deep_Void_Astronaut_28_028.jpg',
    'black__Demon_Butterfly_Night_050.jpg',
    'black__Dodge_Demon_Logo_064.jpg',
    'black__Elegant_Dark_Foliage_059.jpg',
    'black__Faceless_Red_Tie_046.jpg',
    'black__Fallen_Queen_Chess_066.jpg',
    'black__Floral_Woman_Silhouette_078.jpg',
    'black__Gaming_Hand_Controller_092.jpg',
    'black__Girl_On_Moon_073.jpg',
    'black__Glitch_Purple_Bust_070.jpg',
    'black__Glitch_Spider_Man_Logo_048.jpg',
    'black__Golden_Hand_Outline_094.jpg',
    'black__Gothic_Death_Clock_Timer_123.jpg',
    'black__Heart_On_Chopsticks_077.jpg',
    'black__Japanese_Wave_Art_069.jpg',
    'black__Jar_Of_Butterflies_053.jpg',
    'black__Kaneki_I_Don_T_Care_049.jpg',
    'black__Lone_Wolf_Falling_Star_035.jpg',
    'black__Low_Battery_Minimal_Dark_130.jpg',
    'black__Melting_Smiley_Face_084.jpg',
    'black__Midnight_Blue_Petals_057.jpg',
    'black__Midnight_Eclipse_Black_104.jpg',
    'black__Midnight_Eclipse_Ring_07_007.jpg',
    'black__Midnight_Eclipse_Ring_15_015.jpg',
    'black__Midnight_Eclipse_Ring_23_023.jpg',
    'black__Midnight_Eclipse_Ring_31_031.jpg',
    'black__Midnight_Shadow_Prism_110.jpg',
    'black__Minimal_Black_Cat_062.jpg',
    'black__Minimal_Camera_Outline_093.jpg',
    'black__Minimalist_Black_Canvas_108.jpg',
    'black__Minimalist_Black_Teapot_089.jpg',
    'black__Mirrored_Black_Text_088.jpg',
    'black__Molten_Compass_Spectral_Door_038.jpg',
    'black__Monochrome_Floral_Swirl_056.jpg',
    'black__Mood_Swing_Silhouette_083.jpg',
    'black__Moonlit_Knight_Runesword_Vigil_043.jpg',
    'black__Noir_Violinist_Starlight_Birds_040.jpg',
    'black__OLED_Pure_Dark_Grid_111.jpg',
    'black__OLED_Shadow_Monochrome_121.jpg',
    'black__Obito_Mangekyo_Sharingan_052.jpg',
    'black__Obsidian_Crown_Minimal_03_003.jpg',
    'black__Obsidian_Crown_Minimal_11_011.jpg',
    'black__Obsidian_Crown_Minimal_19_019.jpg',
    'black__Obsidian_Crown_Minimal_27_027.jpg',
    'black__Obsidian_Darkness_Layers_109.jpg',
    'black__Onyx_Prism_Facet_Shadows_116.jpg',
    'black__Orange_Hexagon_Glitch_076.jpg',
    'black__Paws_Off_Cat_081.jpg',
    'black__Pink_Roses_Black_054.jpg',
    'black__Pitch_Black_Neon_Halo_01_001.jpg',
    'black__Pitch_Black_Neon_Halo_09_009.jpg',
    'black__Pitch_Black_Neon_Halo_17_017.jpg',
    'black__Pitch_Black_Neon_Halo_25_025.jpg',
    'black__Pitch_Black_Neon_Halo_33_033.jpg',
    'black__Pitch_Black_Textured_Canvas_100.jpg',
    'black__Pure_Black_Cyber_Skull_06_006.jpg',
    'black__Pure_Black_Cyber_Skull_14_014.jpg',
    'black__Pure_Black_Cyber_Skull_22_022.jpg',
    'black__Pure_Black_Cyber_Skull_30_030.jpg',
    'black__Pure_Black_Minimal_Geometry_105.jpg',
    'black__Red_Orb_Skull_072.jpg',
    'black__Red_Thread_Of_Fate_036.jpg',
    'black__Shadow_Samurai_Moon_045.jpg',
    'black__Shadow_Samurai_Silhouette_08_008.jpg',
    'black__Shadow_Samurai_Silhouette_16_016.jpg',
    'black__Shadow_Samurai_Silhouette_24_024.jpg',
    'black__Shadow_Samurai_Silhouette_32_032.jpg',
    'black__Shattered_Amethyst_Kingdom_042.jpg',
    'black__Soft_Text_Repetition_090.jpg',
    'black__Somber_Dark_Atmospheric_Sky_128.jpg',
    'black__Sparkling_Black_Ring_051.jpg',
    'black__Subtle_Crimson_Flora_058.jpg',
    'black__Terminal_Error_Code_Glitched_126.jpg',
    'black__Volcanic_Lightning_Storm_047.jpg',
    'black__White_Oni_Mask_067.jpg',
    'black__Winter_Cabin_In_Silver_Drop_037.jpg',
    'black__World_Map_Journey_074.jpg',
    'game__Agent_47_Stealth_062.jpg',
    'game__Among_Us_Space_Impostor_067.jpeg',
    'game__Apex_Legends_Octane_Speed_068.jpeg',
    'game__Apex_Octane_Adrenaline_07_006.jpg',
    'game__Apex_Octane_Adrenaline_17_015.jpg',
    'game__Apex_Octane_Adrenaline_27_024.jpg',
    'game__Apex_Octane_Adrenaline_37_032.jpg',
    'game__Apex_Octane_Adrenaline_47_041.jpg',
    'game__Arctic_Combat_Unit_097.jpg',
    'game__Assassin_S_Creed_Archer_060.jpg',
    'game__Battlefield_Tank_Frontline_082.jpg',
    'game__Call_Of_Duty_Ghost_Skydive_109.jpeg',
    'game__Crimson_Eye_Gaze_055.jpg',
    'game__Cyber_Glitch_Arena_071.jpg',
    'game__Cyber_Ninja_Katana_088.jpeg',
    'game__Cyberpunk_Rogue_Agent_081.jpeg',
    'game__Dark_Masked_Warrior_061.jpg',
    'game__Dark_Souls_Knight_Campfire_084.jpeg',
    'game__Desert_Spec_Ops_096.jpg',
    'game__Devil_Hunter_Yamato_Blade_09_008.jpg',
    'game__Devil_Hunter_Yamato_Blade_19_017.jpg',
    'game__Devil_Hunter_Yamato_Blade_39_034.jpg',
    'game__Devil_Hunter_Yamato_Blade_49_043.jpg',
    'game__Devil_May_Cry_Vergil_Yamato_105.jpeg',
    'game__Elden_Ember_Guardian_086.jpeg',
    'game__Elden_Ring_Tarnished_Grace_10_009.jpg',
    'game__Elden_Ring_Tarnished_Grace_20_018.jpg',
    'game__Elden_Ring_Tarnished_Grace_30_026.jpg',
    'game__Elden_Ring_Tarnished_Grace_40_035.jpg',
    'game__Elden_Ring_Tarnished_Grace_50_044.jpg',
    'game__Esports_Championship_Trophy_078.jpeg',
    'game__Fantasy_Warrior_Aura_083.jpeg',
    'game__Free_Fire_Battle_Royale_Season_101.jpeg',
    'game__Futuristic_Sniper_Outpost_073.jpeg',
    'game__GTA_V_Franklin_Los_Santos_069.jpg',
    'game__GTA_V_Los_Santos_Sunset_103.jpeg',
    'game__GTA_Vice_City_Palm_Sunset_104.jpeg',
    'game__Gaming_Arcade_Neon_Retro_070.jpeg',
    'game__Gaming_Battle_Arena_085.jpg',
    'game__Genshin_Lantern_Festival_054.jpg',
    'game__Ghost_Masked_Gaze_049.jpg',
    'game__Ghost_Recon_Covert_095.jpg',
    'game__Ghost_Red_Ops_050.jpg',
    'game__Ghost_Tactical_Recon_05_005.jpg',
    'game__Ghost_Tactical_Recon_25_022.jpg',
    'game__Ghost_Tactical_Recon_35_031.jpg',
    'game__Ghost_Tactical_Recon_45_039.jpg',
    'game__Ghost_Urban_Recon_048.jpg',
    'game__God_Of_War_Kratos_Leviathan_102.jfif',
    'game__Green_Armored_Warrior_064.jpg',
    'game__Helicopter_Extraction_Zone_099.jpg',
    'game__Hollow_Knight_Emergence_066.jpg',
    'game__Holo_Combat_Armor_074.jpeg',
    'game__Hu_Tao_Serenity_053.jpg',
    'game__Meditating_Cyber_Ninja_052.jpg',
    'game__Miles_Morales_Relaxing_059.jpg',
    'game__Mythic_Hero_Summon_087.jpeg',
    'game__Neon_Controller_Gamepad_079.jpeg',
    'game__Neon_Mech_Assault_072.jpg',
    'game__Neon_Speed_Racer_Cockpit_089.jpeg',
    'game__Neon_Synthwave_Gaming_Hub_094.png',
    'game__Nier_Android_Ruins_16_014.jpg',
    'game__Nier_Android_Ruins_26_023.jpg',
    'game__Nier_Android_Ruins_46_040.jpg',
    'game__Nier_Automata_2b_065.jpg',
    'game__Nier_Automata_Battle_046.jpg',
    'game__Nier_Automata_Rooftop_051.jpg',
    'game__Night_City_Cyber_Mercenary_03_003.jpg',
    'game__Night_City_Cyber_Mercenary_13_012.jpg',
    'game__Night_City_Cyber_Mercenary_23_021.jpg',
    'game__Night_City_Cyber_Mercenary_33_029.jpg',
    'game__Night_City_Cyber_Mercenary_43_038.jpg',
    'game__Overwatch_Heroes_Assemble_107.jpeg',
    'game__Overwatch_Sombra_Cyber_Hack_110.jpeg',
    'game__Overwatch_Tracer_Chrono_Sprint_108.jpeg',
    'game__Post_Apocalyptic_Survivor_093.jpg',
    'game__Quantum_Portal_Gun_092.jpeg',
    'game__Raiden_Shogun_Ukiyo_045.jpg',
    'game__Retro_Gaming_Night_057.jpg',
    'game__Retro_Pixel_Dungeon_080.jpeg',
    'game__Rogue_Assassin_Daggers_100.jpeg',
    'game__Samurai_Falling_Leaves_056.jpg',
    'game__SciFi_Assault_Rifle_075.jpeg',
    'game__Scorpion_Dark_Profile_047.jpg',
    'game__Space_Marine_Citadel_090.jpeg',
    'game__Spartan_God_Of_War_Ember_001.jpg',
    'game__Spartan_God_Of_War_Ember_010.jpg',
    'game__Spartan_God_Of_War_Ember_019.jpg',
    'game__Spartan_God_Of_War_Ember_027.jpg',
    'game__Spartan_God_Of_War_Ember_036.jpg',
    'game__Spider_Man_Miles_Morales_Bio_111.jpeg',
    'game__Spider_Verse_Midnight_Leap_08_007.jpg',
    'game__Spider_Verse_Midnight_Leap_18_016.jpg',
    'game__Spider_Verse_Midnight_Leap_28_025.jpg',
    'game__Spider_Verse_Midnight_Leap_38_033.jpg',
    'game__Spider_Verse_Midnight_Leap_48_042.jpg',
    'game__Stealth_Recon_Soldier_076.jpeg',
    'game__Sub_Zero_Ice_Power_063.jpg',
    'game__Tactical_Operator_Night_077.jpeg',
    'game__Titan_Bipedal_Walker_091.jpeg',
    'game__Titanfall_2_War_Machine_Mech_119.jpeg',
    'game__Titanfall_Mech_Drop_04_004.jpg',
    'game__Titanfall_Mech_Drop_14_013.jpg',
    'game__Titanfall_Mech_Drop_34_030.jpg',
    'game__Urban_Warfare_Siege_098.jpeg',
    'game__Valorant_Defy_The_Limits_117.png',
    'game__Valorant_Jett_Cloud_Strike_112.jfif',
    'game__Valorant_Killjoy_Tech_Turret_116.jfif',
    'game__Valorant_Omen_Shadow_Walker_106.jpeg',
    'game__Valorant_Phantom_Agent_02_002.jpg',
    'game__Valorant_Phantom_Agent_12_011.jpg',
    'game__Valorant_Phantom_Agent_22_020.jpg',
    'game__Valorant_Phantom_Agent_32_028.jpg',
    'game__Valorant_Phantom_Agent_42_037.jpg',
    'game__Valorant_Phoenix_Ignite_Time_120.jpeg',
    'game__Valorant_Reyna_Empress_Leer_114.jfif',
    'game__Valorant_Sage_Healing_Orb_113.jfif',
    'game__Valorant_Sova_Hunter_Bow_115.jfif',
    'game__Valorant_Tactical_Player_Cards_118.png',
    'game__Wattson_Cyberpunk_Style_058.jpg',
    'minimal__Abstract_Coastal_Landscape_032.jpg',
    'minimal__Abstract_Red_Geometry_052.jpg',
    'minimal__Angel_Girl_Sitting_060.jpg',
    'minimal__Arctic_Fox_Ice_Floe_004.jpg',
    'minimal__Bamboo_Shadow_Texture_066.jpg',
    'minimal__Better_Things_Ahead_040.jpg',
    'minimal__Blue_Hexagon_Layers_024.jpg',
    'minimal__Blue_Neon_City_033.jpg',
    'minimal__Blue_Square_Flow_044.jpg',
    'minimal__Brutalist_Archway_Violet_Eclipse_007.jpg',
    'minimal__Brutalist_Staircase_Ring_Of_Light_012.jpg',
    'minimal__Cherry_Blossom_Breeze_063.jpg',
    'minimal__Colorful_Diamond_Grid_023.jpg',
    'minimal__Cozy_Bedroom_Night_039.jpg',
    'minimal__Creation_Of_Adam_071.jpg',
    'minimal__Crescent_Moon_Black_Iceberg_006.jpg',
    'minimal__Crimson_Leaf_Black_Mirror_005.jpg',
    'minimal__Cyan_Geometric_Pattern_051.jpg',
    'minimal__Diagonal_Capsule_Pattern_050.jpg',
    'minimal__Earth_Tone_Swirl_020.jpg',
    'minimal__Enso_Brush_Stroke_058.jpg',
    'minimal__Floral_Maiden_Birds_069.jpg',
    'minimal__Floral_Woman_Portrait_038.jpg',
    'minimal__Forest_Reflection_Child_018.jpg',
    'minimal__Gold_Leaf_Origami_Cranes_010.jpg',
    'minimal__Golden_Crane_Blossom_034.jpg',
    'minimal__Golden_Cranes_Hourglass_001.jpg',
    'minimal__Green_Hexagon_Pattern_065.jpg',
    'minimal__Hand_Holding_Monstera_059.jpg',
    'minimal__Ink_And_Moonlight_Koi_002.jpg',
    'minimal__Intersecting_Lines_Pattern_025.jpg',
    'minimal__Karma_Minimal_Design_062.jpg',
    'minimal__Liquid_Mercury_Sound_Wave_009.jpg',
    'minimal__Little_Ghost_Minimal_056.jpg',
    'minimal__Minimal_Mountain_Birds_015.jpg',
    'minimal__Minimalist_Forest_Dawn_035.jpg',
    'minimal__Minimalist_Forest_Mountains_067.jpg',
    'minimal__Minimalist_Tree_Silhouette_068.jpg',
    'minimal__Misty_Cityscape_Dawn_031.jpg',
    'minimal__Misty_Forest_Deer_061.jpg',
    'minimal__Misty_Meadow_Flowers_054.jpg',
    'minimal__Oni_Butterfly_Gradient_037.jpg',
    'minimal__Oni_Mask_Sketch_053.jpg',
    'minimal__Orange_Teal_Circles_046.jpg',
    'minimal__Oriental_Study_View_042.jpg',
    'minimal__Pastel_Forest_Flowers_055.jpg',
    'minimal__Pastel_Mountain_Mist_016.jpg',
    'minimal__Pastel_Wave_Swirl_021.jpg',
    'minimal__Pawn_Casting_King_Shadow_014.jpg',
    'minimal__Pink_Cherry_Blossoms_028.jpg',
    'minimal__Pixel_Plane_Cloud_026.jpg',
    'minimal__Razor_Horizon_Orange_Pulse_013.jpg',
    'minimal__Red_Blue_Pentagons_048.jpg',
    'minimal__Retro_Cassette_Pattern_041.jpg',
    'minimal__Rose_Gold_Ink_Ripples_011.jpg',
    'minimal__Serene_Pastel_Mountains_030.jpg',
    'minimal__Smoked_Glass_Laser_Prisms_008.jpg',
    'minimal__Soft_Mandala_Pattern_070.jpg',
    'minimal__Soft_Pink_Blossoms_027.jpg',
    'minimal__Solitary_Mountain_View_029.jpg',
    'minimal__Solitary_Paddleboarder_Mist_019.jpg',
    'minimal__Solitary_Tree_Silhouette_043.jpg',
    'minimal__Spiral_Staircase_Lightkeeper_003.jpg',
    'minimal__Sunny_Study_Room_017.jpg',
    'minimal__Teal_Circle_Layers_047.jpg',
    'minimal__Textured_Tree_Silhouette_064.jpg',
    'minimal__Vibrant_Rooted_Tree_036.jpg',
    'minimal__Wavy_Red_Lines_045.jpg',
    'minimal__Wavy_Striped_Texture_049.jpg',
    'minimal__Woven_Teal_Squares_022.jpg',
    'minimal__Yin_Yang_Dragon_057.jpg',
    'nature__Abyssal_Sunbeam_Freediver_012.jpg',
    'nature__Alpine_Glacier_Reflections_078.jpg',
    'nature__Alpine_Vista_Summit_Peak_071.jpg',
    'nature__Ancient_Woodland_Moss_086.jpg',
    'nature__Autumn_Leaves_Glow_052.jpg',
    'nature__Autumn_Multicolor_Foliage_067.jpg',
    'nature__Bioluminescent_Rainforest_Frog_014.jpg',
    'nature__Bioluminescent_Volcanic_Wave_003.jpg',
    'nature__Blooming_Wildflower_Macro_065.jpg',
    'nature__Cabin_Under_Moonlight_043.jpg',
    'nature__Castle_Waterfall_Sunset_029.jpg',
    'nature__Cherry_Blossom_Sunset_026.jpg',
    'nature__Clover_Field_Dewdrops_060.jpg',
    'nature__Crystal_Clear_Babbling_Stream_091.jpg',
    'nature__Dark_Green_Leaves_046.jpg',
    'nature__Deep_Blue_Ocean_061.jpg',
    'nature__Deep_Misty_Woods_094.jpg',
    'nature__Deep_Red_Hibiscus_062.jpg',
    'nature__Deep_Valley_Cascades_084.jpg',
    'nature__Emerald_Aurora_Alpine_Boat_002.jpg',
    'nature__Emerald_Wilderness_Trail_074.jpg',
    'nature__Enchanted_Forest_Lanterns_019.jpg',
    'nature__Enchanted_Moonlit_Forest_018.jpg',
    'nature__Enchanted_Mushroom_Moss_042.jpg',
    'nature__Enchanted_Waterfall_Glow_025.jpg',
    'nature__Floating_Lanterns_Lake_027.jpg',
    'nature__Frost_Rose_Volcanic_Twilight_011.jpg',
    'nature__Glowing_Beach_Pebbles_045.jpg',
    'nature__Glowworm_Cave_River_Kayak_008.jpg',
    'nature__Golden_Coastline_Waves_089.jpg',
    'nature__Golden_Fireflies_Hollow_Sequoia_015.jpg',
    'nature__Golden_Fountain_Park_054.jpg',
    'nature__Golden_Moon_Tree_056.jpg',
    'nature__Golden_Ocean_Sunset_039.jpg',
    'nature__Golden_Sunset_Savannah_076.jpg',
    'nature__Green_Meadow_Flowers_063.jpg',
    'nature__Heavenly_Cloudscape_Sunset_022.jpg',
    'nature__Himalayan_Ridge_Starlight_Flags_013.jpg',
    'nature__Japanese_Cherry_Blossom_Temple_021.jpg',
    'nature__Lightning_Oak_Storm_Hill_006.jpg',
    'nature__Lucky_Clover_Stone_048.jpg',
    'nature__Lush_Emerald_Lakeside_069.jpg',
    'nature__Lush_Jungle_Waterfall_040.jpg',
    'nature__Majestic_Eagle_Flight_050.jpg',
    'nature__Majestic_Mountain_Pines_070.jpg',
    'nature__Midnight_Bamboo_Stone_Lantern_010.jpg',
    'nature__Midnight_Storm_Cliff_Cabin_001.jpg',
    'nature__Milky_Way_Slot_Canyon_007.jpg',
    'nature__Mirror_Lake_Reflections_083.jpg',
    'nature__Misty_Cliffside_Retreat_035.jpg',
    'nature__Misty_Evergreen_Pines_081.png',
    'nature__Misty_Evergreen_Ridge_077.jpg',
    'nature__Misty_Mountain_Boat_038.jpg',
    'nature__Misty_Mountain_Layers_059.jpg',
    'nature__Molten_Lava_Ocean_Ridge_005.jpg',
    'nature__Monochrome_Dewdrops_Flower_053.jpg',
    'nature__Moonlit_Mist_Bonsai_Spire_004.jpg',
    'nature__Moonlit_Mountain_Peaks_073.jpg',
    'nature__Morning_Dew_Pine_Needles_088.jpg',
    'nature__Mountain_Forest_Creek_064.jpg',
    'nature__Mystical_Cloud_Lake_036.jpg',
    'nature__Neon_Waterfall_Moon_017.jpg',
    'nature__Obsidian_Lighthouse_Golden_Beam_016.jpg',
    'nature__Ocean_Wave_Sunset_037.jpg',
    'nature__Panoramic_Mountain_Horizon_072.jpg',
    'nature__Pastel_Mountain_Sunset_031.jpg',
    'nature__Pristine_Alpine_Wilderness_066.jpg',
    'nature__Purple_Moon_Tree_057.jpg',
    'nature__Rainy_Autumn_Drive_047.jpg',
    'nature__Rocky_Coastal_Bluff_082.jfif',
    'nature__Scenic_Wild_Landscape_087.jpg',
    'nature__Serene_Winter_Mountains_024.jpg',
    'nature__Snowy_Lakeside_Road_044.jpg',
    'nature__Snowy_Lakeside_Village_033.jpg',
    'nature__Solar_Eclipse_Desert_Saguaro_009.jpg',
    'nature__Solitary_Red_Tree_032.jpg',
    'nature__Starry_Mountain_Night_030.jpg',
    'nature__Starry_Night_Valley_049.jpg',
    'nature__Sunflower_Sunset_Glow_058.jpg',
    'nature__Sunlit_Forest_Canopy_075.jpg',
    'nature__Sunset_Mountain_Meadow_028.jpg',
    'nature__Swirling_Neon_Butterflies_051.jpg',
    'nature__Textured_White_Blossoms_055.jpg',
    'nature__Traditional_Waterfall_Painting_023.jpg',
    'nature__Tranquil_Glacial_Lake_068.jpg',
    'nature__Tropical_Mountain_Coast_041.jpg',
    'nature__Tropical_Rainforest_Ferns_079.jpg',
    'nature__Tropical_Sunset_Cabin_020.jpg',
    'nature__Turquoise_Ocean_Ripple_093.jpg',
    'nature__Verdant_Spring_Meadow_085.jpg',
    'nature__Wildflower_Valley_Meadow_080.jpg',
    'nature__Winding_Road_Through_Forest_092.jpg',
    'nature__Winter_Lake_Cabin_034.jpg',
    'nature__Winter_Snowy_Pine_Night_090.jpg',
    'quotes__Always_Believe_Yourself_012.jpg',
    'quotes__Always_Hope_Clover_026.jpg',
    'quotes__Awesome_Glitch_Text_015.jpg',
    'quotes__Beautiful_Peacock_Quote_019.jpg',
    'quotes__Believe_In_Yourself_038.jpg',
    'quotes__C_Est_La_Vie_008.jpg',
    'quotes__Crowned_Skull_Ongod_041.jpg',
    'quotes__Deserving_Universe_Affirmation_014.jpg',
    'quotes__Don_T_Kill_Kid_031.jpg',
    'quotes__Empty_Atelophobia_Quote_025.jpg',
    'quotes__God_Is_Always_037.jpg',
    'quotes__Gods_Plan_Heart_047.jpg',
    'quotes__Gojo_Study_Motivation_035.jpg',
    'quotes__Growth_Tree_Silhouettes_046.jpg',
    'quotes__Just_Do_It_009.jpg',
    'quotes__Just_Keep_Smiling_029.jpg',
    'quotes__Keep_Moving_Forward_048.jpg',
    'quotes__Limited_Edition_Quote_023.jpg',
    'quotes__Live_Fast_Die_Last_003.jpg',
    'quotes__Love_Your_Enemies_039.jpg',
    'quotes__Motivational_Life_Quotes_006.jpg',
    'quotes__Never_Forget_Memories_032.jpg',
    'quotes__Never_Give_Up_Lion_005.jpg',
    'quotes__Never_Settle_Abstract_022.jpg',
    'quotes__Never_Settle_Coast_042.jpg',
    'quotes__Never_Settle_Dynamic_018.jpg',
    'quotes__Never_Settle_Gradient_016.jpg',
    'quotes__Never_Settle_Grunge_044.jpg',
    'quotes__Never_Settle_Lion_004.jpg',
    'quotes__Never_Settle_Marble_017.jpg',
    'quotes__Never_Settle_Ocean_002.jpg',
    'quotes__Never_Settle_Planet_021.jpg',
    'quotes__Never_Settle_Spirit_024.jpg',
    'quotes__Never_Settle_Stars_020.jpg',
    'quotes__No_One_Except_You_007.jpg',
    'quotes__Rise_Like_Toji_045.jpg',
    'quotes__Shoot_For_Moon_028.jpg',
    'quotes__Show_Me_Possibilities_033.jpg',
    'quotes__Starts_And_Ends_036.jpg',
    'quotes__Stay_Focused_Committed_011.jpg',
    'quotes__Stay_Humble_Hands_043.jpg',
    'quotes__Take_Leap_Faith_027.jpg',
    'quotes__Think_Outside_Box_013.jpg',
    'quotes__Tyler_Joseph_Lyrics_034.jpg',
    'quotes__Warrior_Mindset_Quote_001.jpg',
    'quotes__Winning_Streak_Arrow_040.jpg',
    'quotes__Words_Our_Hearts_030.jpg',
    'quotes__Work_For_It_010.jpg',
    'random__Adorable_Doodle_Cats_035.jpg',
    'random__Ambient_Gradient_Haze_074.jpg',
    'random__Anonymous_Masked_Figure_039.jpg',
    'random__Antique_Pocket_Watch_Time_051.jpg',
    'random__Artistic_Casino_Dice_054.jpg',
    'random__Autumn_Tram_Ride_015.jpg',
    'random__Black_Cat_Notes_022.jpg',
    'random__Cat_Butterfly_Spring_029.jpg',
    'random__Celestial_Library_Star_Reader_008.jpg',
    'random__Celestial_Whale_Above_Rooftops_001.jpg',
    'random__Chalkboard_Math_Formulas_033.jpg',
    'random__Chaotic_Doodle_World_034.jpg',
    'random__Chess_King_Strategy_048.jpg',
    'random__City_Sunset_Dream_010.jpg',
    'random__Classic_Pair_Of_Dice_055.jpg',
    'random__Cool_Aesthetic_Abstract_052.jfif',
    'random__Cool_Lion_Sunglasses_024.jpg',
    'random__Cosmic_Stardust_Vortex_076.jpg',
    'random__Cosmic_Violet_Constellation_042.jpeg',
    'random__Cozy_Blanket_Cat_018.jpg',
    'random__Cozy_Night_Study_014.jpg',
    'random__Crimson_Abstract_Fractal_047.jpg',
    'random__Crowned_Pawn_Victory_020.jpg',
    'random__Crystal_Cavern_Luminescence_082.jpg',
    'random__Cute_Doodle_Characters_036.jpg',
    'random__Cyan_Fluid_Energy_064.jpg',
    'random__Dark_Urban_Neon_Pulse_041.jpeg',
    'random__Deep_Ocean_Blue_Whale_089.jpg',
    'random__Digital_Ocean_Dreamscape_056.jfif',
    'random__Dome_Of_Doves_025.jpg',
    'random__Dynamic_Urban_Perspective_071.jpg',
    'random__Electric_Blue_Panther_013.jpg',
    'random__Ethereal_Aurora_Sky_078.jpg',
    'random__Falling_Snowflakes_Blue_037.jpg',
    'random__Ferris_Wheel_Night_031.jpg',
    'random__Fiery_Warrior_Woman_009.jpg',
    'random__Finn_Jake_Relaxing_030.jpg',
    'random__Fluid_Liquid_Chrome_084.jpg',
    'random__Forest_Spirit_Cocoon_016.jpg',
    'random__Full_Moon_Celestial_Night_065.jpg',
    'random__Futuristic_Cyber_Grid_073.jpg',
    'random__Geometric_Prism_Cascade_077.jpg',
    'random__Geometric_Prism_Shadow_046.jpeg',
    'random__Glowing_Night_Lantern_067.jpg',
    'random__Golden_City_Architecture_050.jpg',
    'random__Golden_Hour_Sunbeams_080.jpg',
    'random__Golden_Hundred_Dollar_017.jpg',
    'random__Holographic_Stardust_Vinyl_Turntable_005.jpg',
    'random__Into_The_Spider_Verse_085.jpg',
    'random__Islamic_Geometric_Architecture_045.jpg',
    'random__Lantern_Sky_Ship_Crescent_Moon_006.jpg',
    'random__Leaning_Cartoon_Boy_032.jpg',
    'random__Lone_Samurai_Wanderer_062.jpg',
    'random__Majestic_Nocturnal_Owl_068.jpg',
    'random__Marvel_Cinematic_Universe_063.jpg',
    'random__Metropolis_Skyline_Night_049.jpg',
    'random__Minimal_Human_Figure_061.jpg',
    'random__Minimalist_Geometric_Lines_088.jpeg',
    'random__Minimalist_Paper_Cut_079.jpg',
    'random__Minions_Rope_Balance_023.jpg',
    'random__Monochrome_Ethereal_Mist_059.jpg',
    'random__Mountain_Alpine_Pass_069.png',
    'random__Muted_Atmospheric_Sky_058.jpg',
    'random__Mythical_Beast_Guardian_044.jpg',
    'random__Naruto_And_Jiraiya_Legacy_066.jpg',
    'random__Neon_Labyrinth_Lines_083.jpg',
    'random__Noir_Detective_Whiskey_Radio_007.jpg',
    'random__Obsidian_Velvet_Aura_043.jpg',
    'random__Overhead_Apartment_View_019.jpg',
    'random__Overwhelmed_By_Books_028.jpg',
    'random__Pocket_Watch_Stormy_Lighthouse_004.jpg',
    'random__Poker_Cards_And_Dice_070.png',
    'random__Post_Apocalyptic_Sunset_027.jpg',
    'random__Prismatic_Abstract_Waves_075.jpg',
    'random__Rainy_City_Night_011.jpg',
    'random__Rainy_Train_Window_Neon_Platform_002.jpg',
    'random__Red_Basketball_Court_021.jpg',
    'random__Retro_Good_Game_060.jpg',
    'random__Sakura_Dragon_Forest_012.jpg',
    'random__Snowfall_Streetlamp_Barn_Owl_003.jpg',
    'random__Spider_Man_Web_Slinger_086.jpg',
    'random__Strawberry_Water_Splash_038.jpg',
    'random__Stylized_Character_Portrait_053.jpg',
    'random__Techno_Pattern_Tapestry_081.jpg',
    'random__Underwater_Dog_Surprise_040.jpg',
    'random__Vibrant_Neon_Horizon_072.jpg',
    'random__Warm_Ambient_Texture_057.jpg',
    'random__Wizard_Forest_Entrance_026.jpg',
    'random__Zen_Balancing_River_Stones_087.jpg',
    'scifi__Abyssal_Planet_Campfire_007.jpg',
    'scifi__Alien_Mountain_Planet_030.jpg',
    'scifi__Astronaut_Streetlamp_In_Space_008.jpg',
    'scifi__Autumn_Road_King_037.jpg',
    'scifi__Blade_Runner_Desert_028.jpg',
    'scifi__Blade_Runner_Glitch_053.jpg',
    'scifi__Blade_Runner_Hologram_017.jpg',
    'scifi__Blade_Runner_Logo_051.jpg',
    'scifi__Bumblebee_Blue_Sky_039.jpg',
    'scifi__Carbon_Biomech_Amber_Core_012.jpg',
    'scifi__Code_Breaker_Hacker_062.jpg',
    'scifi__Colorful_Cosmic_Swirl_045.jpg',
    'scifi__Colorful_Vintage_Car_038.jpg',
    'scifi__Cosmic_Mountain_Highway_032.jpg',
    'scifi__Cosmic_Nebula_Planet_023.jpg',
    'scifi__Cosmic_Nebula_Planets_022.jpg',
    'scifi__Cosmic_Road_Journey_034.jpg',
    'scifi__Custom_Porsche_Gt3_033.jpg',
    'scifi__Cyber_Noir_Stray_Cat_009.jpg',
    'scifi__Cybernetic_Human_Interface_056.jpg',
    'scifi__Cyberpunk_Hooded_Smoker_025.jpg',
    'scifi__Cyberpunk_Neon_City_016.jpg',
    'scifi__Cyberpunk_Night_Apex_06_001.jpg',
    'scifi__Cyberpunk_Night_Apex_15_002.jpg',
    'scifi__Cyberpunk_Night_Apex_29_004.jpg',
    'scifi__Cyberpunk_Night_Apex_36_005.jpg',
    'scifi__Cyberpunk_Night_Apex_44_006.jpg',
    'scifi__Deadpool_Red_Logo_057.jpg',
    'scifi__Desert_Race_Car_040.jpg',
    'scifi__Desert_Race_Car_042.jpg',
    'scifi__Dreamy_Cosmic_Night_018.jpg',
    'scifi__Dune_Desert_Landscape_049.jpg',
    'scifi__Dune_Sandworm_Attack_026.jpg',
    'scifi__Dusty_Barn_Muscle_054.jpg',
    'scifi__Emerald_Nebula_Dimensional_Rift_011.jpg',
    'scifi__Fiery_Cosmic_Planet_047.jpg',
    'scifi__Fiery_Sports_Car_036.jpg',
    'scifi__Floating_Village_Planet_015.jpg',
    'scifi__Futuristic_Car_Speed_058.jpg',
    'scifi__Giant_Robot_Guardian_041.jpg',
    'scifi__Green_Challenger_Headlights_043.jpg',
    'scifi__Joi_Neon_Gaze_052.jpg',
    'scifi__Lamborghini_Forest_Drive_031.jpg',
    'scifi__Mandalorian_Holocron_Shrine_003.jpg',
    'scifi__Midnight_Highway_Retro_Payphone_014.jpg',
    'scifi__Midnight_Salt_Flat_Motorcycle_010.jpg',
    'scifi__Neon_City_Train_019.jpg',
    'scifi__Neon_Joi_Reflection_027.jpg',
    'scifi__Neon_Tokyo_Alley_060.jpg',
    'scifi__Never_Settle_Mclaren_024.jpg',
    'scifi__Pagani_Never_Settle_029.jpg',
    'scifi__Palm_Tree_Boulevard_044.jpg',
    'scifi__Pink_Moon_Night_046.jpg',
    'scifi__Planetary_Solar_System_Orbit_064.jpg',
    'scifi__Porsche_911_Gt3rs_021.jpg',
    'scifi__Purple_Neon_Fog_050.jpg',
    'scifi__Purple_Spider_Web_063.jpg',
    'scifi__Red_Moon_Cityscape_035.jpg',
    'scifi__Rooftop_Hacker_View_055.jpg',
    'scifi__Skyscrapers_Night_Glow_059.jpg',
    'scifi__Sliced_Obelisk_Cyan_Energy_013.jpg',
    'scifi__Spider_Web_Symbol_061.jpg',
    'scifi__Steampunk_Skull_Soldier_020.jpg',
    'scifi__Tactical_Metro_Escalator_048.jpg',
  ];
```

---

## 4. Independent Verification & Testing Protocol

To verify that `lib/data/services/wallpaper_catalog_service.dart` is correctly synchronized:

1. **Array Length & Uniqueness Check**:
   - `fallbackAssetFileNames.length == 900`
   - `Set.from(fallbackAssetFileNames).length == 900`
2. **Deterministic O(1) Prefix Routing Check**:
   - `WallpaperCatalogService.categorizeFileName('abstract__Abstract_Prism_Geometry_056.jpg')` -> `catAbstract`
   - `WallpaperCatalogService.categorizeFileName('anime__Anime_Boy_Sunset_Horizon_137.jpg')` -> `catAnime`
   - `WallpaperCatalogService.categorizeFileName('black__Pitch_Black_Textured_Canvas_100.jpg')` -> `catBlack`
   - `WallpaperCatalogService.categorizeFileName('game__Gaming_Battle_Arena_085.jpg')` -> `catGame`
   - `WallpaperCatalogService.categorizeFileName('minimal__Brutalist_Archway_Violet_Eclipse_001.jpg')` -> `catMinimal`
   - `WallpaperCatalogService.categorizeFileName('nature__Scenic_Wild_Landscape_087.jpg')` -> `catNature`
   - `WallpaperCatalogService.categorizeFileName('quotes__Keep_Moving_Forward_048.jpg')` -> `catQuotes`
   - `WallpaperCatalogService.categorizeFileName('scifi__Planetary_Solar_System_Orbit_064.jpg')` -> `catSciFiCars`
   - `WallpaperCatalogService.categorizeFileName('random__Dark_Urban_Neon_Pulse_041.jpeg')` -> `catRandom`
3. **Fallback Safety Check**:
   - `WallpaperCatalogService.categorizeFileName('game22.jpg')` -> `catGame`
   - `WallpaperCatalogService.categorizeFileName('waterfall anime.jpg')` -> `catAnime`
   - `WallpaperCatalogService.categorizeFileName('nature_bg.jpg')` -> `catNature`
   - `WallpaperCatalogService.categorizeFileName('black halo.jpg')` -> `catBlack`
   - `WallpaperCatalogService.categorizeFileName('Feels bg.jpg')` -> `catRandom`
4. **Display Title Humanization Check**:
   - `WallpaperCatalogService.formatDisplayName('random__Dark_Urban_Neon_Pulse_041.jpeg')` -> `'Dark Urban Neon Pulse'`
   - `WallpaperCatalogService.formatDisplayName('random__Dark_Urban_Neon_Pulse_041.jpeg', includeIndex: true)` -> `'Dark Urban Neon Pulse 041'`
   - `WallpaperCatalogService.humanizeTitle('anime__Sukuna_Crimson_Shrine_001.jpg')` -> `'Sukuna Crimson Shrine'`
5. **Project Test Suite Pass**:
   ```powershell
   flutter test test/wallpaper_catalog_test.dart
   flutter test
   ```
   *Expected Result*: All 32+ tests execute and pass with 0 failures.
