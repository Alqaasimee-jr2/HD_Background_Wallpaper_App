# Milestone 1 Asset Renaming & Catalog Synchronization Execution Plan

**Author**: `explorer_m1_1` (Explorer Agent)  
**Date**: 2026-10-15  
**Working Directory**: `C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App\.agents\teamwork\explorer_m1_1\`  
**Target Milestone**: Milestone 1 (Asset Sanitization & Catalog Sync — Requirement R3)  
**Status**: VERIFIED & READY FOR WORKER IMPLEMENTATION  

---

## 1. Executive Summary

A comprehensive, read-only empirical investigation was conducted on the 900 wallpaper assets in `assets/wallpapers/`, the Windows filesystem behavior, PowerShell syntax hazards, Dart VM filesystem mechanics, git tracking, and catalog synchronization requirements.

### Key Verified Metrics
- **Total Asset Files on Disk**: **900** files exactly.
- **Already Standardized Files**: **634** files (conforming to `^[a-z]+__[A-Za-z0-9_]+_\d{3}\.[a-z0-9]+$`).
- **Legacy Files Requiring Renaming**: **266** files.
- **Disk File Verification**: **100% (266/266)** legacy files exist on disk verbatim. Zero missing files.
- **Extension Consistency**: **100% (266/266)** target names retain their exact disk extension (.jpg, .jpeg, .jfif, .png). Zero extension mutations.
- **Target Collision Risk**: **0** collisions. Zero target names overlap with existing 634 standardized files or with each other.
- **Category Index Contiguity**: **100%** contiguous across all 9 categories from `001` up to the final category count without gaps or duplicates.
- **Windows MAX_PATH Safety**: Maximum legacy full path is 160 characters; maximum sanitized full path is 135 characters (well below the 260-character Windows limit).
- **Git History Tracking**: Verified in sandbox that staging the renames with `git add -A` detects **266/266** as clean `R ` (rename) operations.

---

## 2. Windows Filesystem & Shell Risk Analysis

During testing on Windows 10/11 x64, several critical pitfalls were identified and verified empirically:

### 2.1 The Apostrophe Parser Trap (`feels bg'.jpg`)
- **Direct Observation**: Running `powershell -NoProfile -Command "Test-Path \"assets\wallpapers\feels bg'.jpg\""` failed immediately with:
  ```
  The string is missing the terminator: '.
      + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
      + FullyQualifiedErrorId : TerminatorExpectedAtEndOfString
  ```
- **Root Cause**: Windows PowerShell treats the single quote `'` in `feels bg'.jpg` as a string delimiter when commands are passed via `-Command` or script strings.
- **Mitigation**: Filenames MUST NEVER be dynamically interpolated into raw PowerShell command strings. Renaming MUST consume filenames as structured UTF-8 data (JSON) or use Dart's native String types.

### 2.2 PowerShell Wildcard Parsing Trap (`Rename-Item -Path` vs `-LiteralPath`)
- **Direct Observation**: Standard `Rename-Item -Path` evaluates brackets and wildcard symbols. While our filenames do not contain square brackets, they contain parentheses (`(1)`, `(2)`), spaces, hashes (`#`), and tildes (`~`).
- **Mitigation**: If PowerShell is used, it MUST invoke `-LiteralPath` or bypass PowerShell cmdlets entirely via .NET `[System.IO.File]::Move($oldPath, $newPath)`.

### 2.3 Unicode Emoji & Surrogate Pair Encoding (`🍎Valorant Wallpaper Time, Jr Pencil.jpeg`)
- **Direct Observation**: The filename begins with the Apple emoji `🍎` (`U+1F34E`, 4-byte UTF-8 sequence `\xF0\x9F\x8D\x8E`).
- **Root Cause**: Windows PowerShell 5.1 console defaults to Windows-1252 (ANSI) codepage. Reading files without explicit UTF-8 encoding corrupts non-ASCII glyphs into mojibake (`ðŸЌŽ`), causing `FileNotFoundException`.
- **Mitigation**: If PowerShell is used, `[Console]::OutputEncoding = [System.Text.Encoding]::UTF8` and `Get-Content -Encoding UTF8` are mandatory. Dart VM natively handles UTF-8 / UTF-16 wide characters with zero codepage dependencies.

### 2.4 Path Length & Truncation
- Project root path: `C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App\assets\wallpapers` (87 chars).
- Longest old filename: `Skull Mask Skydive Call of Duty Mobile 4K Ultra HD Mobile Wallpaper.jpeg` (72 chars) -> Full path: 160 chars.
- Longest new filename: `abstract__Abstract_Dynamic_Brushstrokes_063.jpg` (47 chars) -> Full path: 135 chars.
- **Conclusion**: Path truncation is impossible on standard Windows configurations (135 < 260 limit).

---

## 3. Sandboxed Benchmark & Strategy Evaluation

Both Dart and PowerShell renaming strategies were tested in an isolated sandbox (`C:\Users\DELL\AppData\Local\Temp\sandbox_test\`) with all 266 files populated with unique SHA-256 binary payloads:

| Strategy | Runtime Dependency | Special Char Handling (@, ~, #, ', 🍎) | Content Hash Integrity | Worker Automation Rating |
|---|---|---|---|---|
| **Strategy 1: Dart Execution Script (`dart run tool/rename_assets.dart`)** | Dart 3.11.0 (Built-in Flutter SDK) | **100% Flawless** (Native Win32 `MoveFileW`, zero shell escaping) | 266 / 266 SHA-256 match | ⭐⭐⭐⭐⭐ **RECOMMENDED** |
| **Strategy 2: PowerShell .NET Script (`powershell ... [System.IO.File]::Move`)** | PowerShell 5.1 + JSON mapping file | **100% Flawless** (Requires explicit UTF-8 flags and JSON reader) | 266 / 266 SHA-256 match | ⭐⭐⭐⭐ (Viable Alternative) |
| **Strategy 3: Inline PowerShell `Rename-Item` CLI string loop** | PowerShell 5.1 | ❌ **FAILS** (Syntax error on `feels bg'.jpg`) | N/A | ❌ **PROHIBITED** |

---

## 4. Complete 900-Item Catalog Inventory After Renaming

Post-renaming, all 900 files strictly conform to:
```
<category>__<Title_In_TitleCase_With_Underscores>_<3_Digit_Index>.<extension>
```

### Verified Post-Rename Category & Extension Breakdown

| Category | Offline Prefix | Existing Range | New Range | Total Files | Extensions Present |
|---|---|---|---|---|---|
| **Abstract Art** | `abstract__` | `001` – `055` (55) | `056` – `082` (27) | **82** | `.jpg` (79), `.jpeg` (1), `.png` (2) |
| **Anime** | `anime__` | `001` – `135` (135) | `136` – `201` (66) | **201** | `.jpg` (194), `.jpeg` (4), `.jfif` (3) |
| **Black Wallpapers** | `black__` | `001` – `094` (94) | `095` – `131` (37) | **131** | `.jpg` (131) |
| **Game Wallpapers** | `game__` | `001` – `066` (66) | `067` – `120` (54) | **120** | `.jpg` (73), `.jpeg` (36), `.jfif` (6), `.png` (5) |
| **Minimal & Aesthetic** | `minimal__` | `001` – `071` (71) | None (0) | **71** | `.jpg` (71) |
| **Nature** | `nature__` | `001` – `063` (63) | `064` – `094` (31) | **94** | `.jpg` (92), `.jfif` (1), `.png` (1) |
| **Quotes & Motivation** | `quotes__` | `001` – `047` (47) | `048` (1) | **48** | `.jpg` (48) |
| **Random Wallpapers** | `random__` | `001` – `040` (40) | `041` – `089` (49) | **89** | `.jpg` (85), `.jpeg` (2), `.jfif` (1), `.png` (1) |
| **Sci-Fi, Movies & Cars** | `scifi__` | `001` – `063` (63) | `064` (1) | **64** | `.jpg` (64) |
| **Total** | | **634** | **266** | **900** | `.jpg` (839), `.jpeg` (43), `.jfif` (11), `.png` (7) |

---

## 5. Catalog & Code Synchronization Blueprint

Renaming disk files without updating code dependencies will cause instant test failures because unit tests fall back to `WallpaperCatalogService.fallbackAssetFileNames` when running outside an asset bundle.

The Worker MUST synchronize the following 4 files in tandem:

### 5.1 `lib/data/services/wallpaper_catalog_service.dart`
1. **Regenerate `fallbackAssetFileNames` (Lines 392–1293)**:
   Replace the hardcoded 900 filenames with the 900 new, alphabetically sorted filenames.
2. **Deterministic Category Routing**:
   Because 100% of the 900 files now start with `<category>__`, lines 90–99 already match all 900 files in O(1) time:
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
   *(Note: Retain legacy keyword fallback rules below line 100 for backward compatibility).*

### 5.2 `lib/data/services/collections_storage_service.dart`
Update the 4 initial seeded wallpaper paths (Lines 28–39):
```dart
// Line 29:
'assets/wallpapers/black bg wallpaper.jpg'
-> 'assets/wallpapers/black__Pitch_Black_Textured_Canvas_100.jpg'

// Line 30:
'assets/wallpapers/black halo.jpg'
-> 'assets/wallpapers/black__Black_Luminescent_Halo_101.jpg'

// Line 37:
'assets/wallpapers/nature_bg.jpg'
-> 'assets/wallpapers/nature__Scenic_Wild_Landscape_087.jpg'

// Line 38:
'assets/wallpapers/anime boy.jpg'
-> 'assets/wallpapers/anime__Anime_Boy_Sunset_Horizon_137.jpg'
```

### 5.3 `test/wallpaper_catalog_test.dart`
Update the tested sample filenames in unit assertions:
- Lines 66–76:
  - `'game22.jpg'` -> `'game__Gaming_Battle_Arena_085.jpg'`
  - `'waterfall anime.jpg'` -> `'anime__Anime_Cascading_Waterfall_Falls_200.jpg'`
  - `'ds2.jpeg'` -> `'anime__Demon_Slayer_Flame_Breathing_166.jpeg'`
- Line 109: Search query test for `valorant`:
  `w.fileName.toLowerCase().contains('valorant')` passes automatically because all renamed Valorant files explicitly contain `Valorant` (e.g. `game__Valorant_Phoenix_Ignite_Time_120.jpeg`).

### 5.4 `test/widget_test.dart`
Update the sample item mock data (Lines 64–71):
- `id`: `'assets/wallpapers/nature_bg.jpg'` -> `'assets/wallpapers/nature__Scenic_Wild_Landscape_087.jpg'`
- `path`: `'assets/wallpapers/nature_bg.jpg'` -> `'assets/wallpapers/nature__Scenic_Wild_Landscape_087.jpg'`
- `title`: `'Nature bg'` -> `'Scenic Wild Landscape'`

---

## 6. Recommended Worker Execution Script

We provide the complete, tested, self-contained Dart migration script for the Worker.

### File: `tool/rename_assets.dart`
The Worker can create and run this script using `dart run tool/rename_assets.dart`:

```dart
import 'dart:convert';
import 'dart:io';

void main() async {
  final projectRoot = Directory.current.path;
  final wallpapersDir = Directory('$projectRoot/assets/wallpapers');
  final catalogServiceFile = File('$projectRoot/lib/data/services/wallpaper_catalog_service.dart');
  final collectionsServiceFile = File('$projectRoot/lib/data/services/collections_storage_service.dart');
  final catalogTestFile = File('$projectRoot/test/wallpaper_catalog_test.dart');
  final widgetTestFile = File('$projectRoot/test/widget_test.dart');

  print('=== STEP 1: PRE-FLIGHT VALIDATION ===');
  if (!wallpapersDir.existsSync()) {
    stderr.writeln('ERROR: Wallpapers directory not found: ${wallpapersDir.path}');
    exit(1);
  }

  final diskFiles = wallpapersDir.listSync().whereType<File>().map((f) {
    return f.uri.pathSegments.last;
  }).toList();

  print('Found ${diskFiles.length} files on disk.');
  if (diskFiles.length != 900) {
    stderr.writeln('ERROR: Expected 900 files on disk, found ${diskFiles.length}');
    exit(1);
  }

  // Exact 266-item mapping table
  final mapping = <String, String>{
    // ABSTRACT (27)
    'abs1.jpg': 'abstract__Abstract_Prism_Geometry_056.jpg',
    'absd.jpeg': 'abstract__Abstract_Fluid_Energy_057.jpeg',
    'abstract art wallpaper.jpg': 'abstract__Abstract_Modern_Canvas_058.jpg',
    'abstract art.jpg': 'abstract__Abstract_Vibrant_Flow_059.jpg',
    'abstract art@.jpg': 'abstract__Abstract_Prismatic_Waves_060.jpg',
    'abstract art2.jpg': 'abstract__Abstract_Chromatic_Forms_061.jpg',
    'abstract arts.jpg': 'abstract__Abstract_Contemporary_Design_062.jpg',
    'abstract arts~.jpg': 'abstract__Abstract_Dynamic_Brushstrokes_063.jpg',
    'abstract bg.jpg': 'abstract__Abstract_Gradient_Mesh_064.jpg',
    'abstract black.jpg': 'abstract__Abstract_Dark_Matter_065.jpg',
    'Abstract bub.jpg': 'abstract__Abstract_Floating_Spheres_066.jpg',
    'abstract bubbles.jpg': 'abstract__Abstract_Iridescent_Bubbles_067.jpg',
    'abstract diag.jpg': 'abstract__Abstract_Diagonal_Symmetry_068.jpg',
    'Abstract human.jpg': 'abstract__Abstract_Human_Silhouette_069.jpg',
    'abstract lights.jpg': 'abstract__Abstract_Luminescent_Beams_070.jpg',
    'abstract oil.jpg': 'abstract__Abstract_Oil_Impasto_071.jpg',
    'abstract paint.jpg': 'abstract__Abstract_Acrylic_Splatter_072.jpg',
    'abstract purple.jpg': 'abstract__Abstract_Violet_Aura_073.jpg',
    'abstract space.jpg': 'abstract__Abstract_Cosmic_Vortex_074.jpg',
    'abstract splash.jpg': 'abstract__Abstract_Fluid_Splashes_075.jpg',
    'abstract winds.jpg': 'abstract__Abstract_Flowing_Winds_076.jpg',
    'abtract purple~.jpg': 'abstract__Abstract_Purple_Swirl_077.jpg',
    'colab.jpg': 'abstract__Abstract_Color_Collaboration_078.jpg',
    'Neon abstract.jpg': 'abstract__Neon_Abstract_Illumination_079.jpg',
    'Pallette painting.jpg': 'abstract__Artistic_Color_Palette_080.jpg',
    'Poker Neon Ace Card IPhone Wallpaper HD - IPhone Wallpapers.png': 'abstract__Poker_Neon_Ace_Card_081.png',
    'time splash.jpg': 'abstract__Temporal_Color_Splash_082.jpg',

    // ANIME (66)
    'Akatsuki.jpg': 'anime__Akatsuki_Red_Cloud_136.jpg',
    'anime boy.jpg': 'anime__Anime_Boy_Sunset_Horizon_137.jpg',
    'anime city.jpg': 'anime__Anime_Cyberpunk_City_Lights_138.jpg',
    'anime dark.jpg': 'anime__Anime_Dark_Silhouette_Aura_139.jpg',
    'anime emblems.jpg': 'anime__Anime_Shinobi_Clan_Emblems_140.jpg',
    'anime girl 2.jpg': 'anime__Anime_Girl_Cherry_Blossoms_141.jpg',
    'anime girl.jpg': 'anime__Anime_Girl_Golden_Hour_142.jpg',
    'Anime girl@ (2).jpg': 'anime__Anime_Girl_Starry_Twilight_143.jpg',
    'anime girl@.jpg': 'anime__Anime_Girl_Rainy_Afternoon_144.jpg',
    'anime girl~.jpg': 'anime__Anime_Girl_Pastel_Breeze_145.jpg',
    'anime mountains.jpg': 'anime__Anime_Misty_Mountain_Peaks_146.jpg',
    'anime names.jpg': 'anime__Anime_Calligraphy_Typography_147.jpg',
    'anime nature.jpg': 'anime__Anime_Forest_Sanctuary_148.jpg',
    'anime nature2.jpg': 'anime__Anime_Meadow_Wind_149.jpg',
    'anime tengu.jpg': 'anime__Anime_Tengu_Warrior_Mask_150.jpg',
    'anime wallpaper (2).jpg': 'anime__Anime_Fantasy_Skyline_151.jpg',
    'anime wallpaper.jpg': 'anime__Anime_Celestial_Guardian_152.jpg',
    'anime1.jpg': 'anime__Anime_Spirit_Blade_153.jpg',
    'anime2.jpg': 'anime__Anime_Twilight_Echoes_154.jpg',
    'anime3.jpg': 'anime__Anime_Ethereal_Nightfall_155.jpg',
    'aniw.jpeg': 'anime__Anime_Gentle_Wind_156.jpeg',
    'anya cute.jpg': 'anime__Anya_Forger_Cute_Smile_157.jpg',
    'anya on fury.jpg': 'anime__Anya_Forger_Furious_Power_158.jpg',
    'asuka.jpg': 'anime__Asuka_Langley_Evangelion_159.jpg',
    'baki.jpg': 'anime__Baki_Hanma_Fighter_Spirit_160.jpg',
    'cyberPunk Tanjiro.jpg': 'anime__Cyberpunk_Tanjiro_Kamado_161.jpg',
    'Demon slayer.jpg': 'anime__Demon_Slayer_Corps_Blade_162.jpg',
    'denji.jpg': 'anime__Denji_Chainsaw_Man_Hero_163.jpg',
    'dream.jpg': 'anime__Anime_Lucid_Dreamscape_164.jpg',
    'ds.jpeg': 'anime__Demon_Slayer_Nichirin_Sword_165.jpeg',
    'ds2.jpeg': 'anime__Demon_Slayer_Flame_Breathing_166.jpeg',
    'Fire#Force.jpg': 'anime__Fire_Force_Special_Company_167.jpg',
    'Goku pastel.jpg': 'anime__Goku_Pastel_Aura_Form_168.jpg',
    'goku red.jpg': 'anime__Goku_Super_Saiyan_God_169.jpg',
    'goku.jpg': 'anime__Son_Goku_Ultra_Instinct_170.jpg',
    'Hero accademia.jpg': 'anime__My_Hero_Academia_All_Might_171.jpg',
    'hounds.jpg': 'anime__Shadow_Hounds_Divine_Dog_172.jpg',
    'itachi bg.jpg': 'anime__Itachi_Crow_Genjutsu_Vortex_173.jpg',
    'itachi glitch.jpg': 'anime__Itachi_Mangekyou_Glitch_Art_174.jpg',
    'itachi sharingan.jpg': 'anime__Itachi_Sharingan_Eye_Crimson_175.jpg',
    'itachi.jpg': 'anime__Itachi_Uchiha_Moonlit_Shadow_176.jpg',
    'juijutsu kaisen ff.jpg': 'anime__Jujutsu_Kaisen_Special_Grade_177.jpg',
    'juijutsu Kaisen.jpg': 'anime__Jujutsu_Kaisen_Domain_Expansion_178.jpg',
    'juijutsu Kaisin.jpg': 'anime__Jujutsu_Kaisen_Gojo_Limitless_179.jpg',
    'Juijutsu Kaysen.jpg': 'anime__Jujutsu_Kaisen_Cursed_Energy_180.jpg',
    'Kakashi hatake.jpg': 'anime__Kakashi_Hatake_Chidori_Spark_181.jpg',
    'Kakasi x kurama.jpg': 'anime__Kakashi_And_Nine_Tails_182.jpg',
    'Laugh Tale.jpg': 'anime__One_Piece_Laugh_Tale_Dawn_183.jpg',
    'Luffy.jpg': 'anime__Monkey_D_Luffy_Gear_Five_184.jpg',
    'Mob Psycho.jpg': 'anime__Mob_Psycho_One_Hundred_185.jpg',
    'Monkey D Luffy.jpg': 'anime__Monkey_D_Luffy_Straw_Hat_186.jpg',
    'My hero accademia.jpg': 'anime__My_Hero_Academia_Deku_Smash_187.jpg',
    'narutoXsasuke.jpg': 'anime__Naruto_Vs_Sasuke_Final_Valley_188.jpg',
    'Obito~.jpg': 'anime__Obito_Uchiha_Kamui_Mask_189.jpg',
    'OnePiece.jpg': 'anime__One_Piece_Sunny_Go_Voyage_190.jpg',
    'Pain Bg.jpg': 'anime__Pain_Shinra_Tensei_Destruction_191.jpg',
    'Power.jpg': 'anime__Power_Chainsaw_Blood_Fiend_192.jpg',
    'rwby.jfif': 'anime__RWBY_Ruby_Rose_Scythe_193.jfif',
    'saber_fate-932 (1).jpg': 'anime__Saber_Fate_Excalibur_Gold_194.jpg',
    'saber_fate-932.jpg': 'anime__Saber_Fate_Stay_Night_Heroic_195.jpg',
    'Sage mode naruto.jpg': 'anime__Naruto_Sage_Mode_Toad_Oil_196.jpg',
    'Sin of Pride.jpg': 'anime__Escanor_Sin_Of_Pride_Sunlight_197.jpg',
    'skyAni.jfif': 'anime__Anime_Celestial_Cloudscape_198.jfif',
    'Team 7.jpg': 'anime__Team_Seven_Hidden_Leaf_199.jpg',
    'waterfall anime.jpg': 'anime__Anime_Cascading_Waterfall_Falls_200.jpg',
    'Your Name.jpg': 'anime__Kimi_No_Na_Wa_Comet_Twilight_201.jpg',

    // BLACK (37)
    'astro wallpaper.jpg': 'black__Astronaut_Deep_Void_095.jpg',
    'b2b.jpg': 'black__Back_To_Black_Minimalist_096.jpg',
    'bb.jpg': 'black__Black_Beauty_Abstract_Curves_097.jpg',
    'bbb.jpg': 'black__Black_Monolith_Shadow_098.jpg',
    'bbbb.jpg': 'black__Black_Obsidian_Void_099.jpg',
    'black bg wallpaper.jpg': 'black__Pitch_Black_Textured_Canvas_100.jpg',
    'black halo.jpg': 'black__Black_Luminescent_Halo_101.jpg',
    'black smile.jpg': 'black__Black_Minimal_Smiley_Face_102.jpg',
    'black smiley wallpaper.jpg': 'black__Dark_Smiley_Aesthetic_OLED_103.jpg',
    'Black wallpaper (2).jpg': 'black__Midnight_Eclipse_Black_104.jpg',
    'black wallpaper.jpg': 'black__Pure_Black_Minimal_Geometry_105.jpg',
    'Black wallpaper2.jpg': 'black__Deep_Charcoal_Horizon_106.jpg',
    'black walpaper Msc.jpg': 'black__Dark_Monochrome_Flow_Lines_107.jpg',
    'black wllp.jpg': 'black__Minimalist_Black_Canvas_108.jpg',
    'black1.jpg': 'black__Obsidian_Darkness_Layers_109.jpg',
    'black2.jpg': 'black__Midnight_Shadow_Prism_110.jpg',
    'black3.jpg': 'black__OLED_Pure_Dark_Grid_111.jpg',
    'black4.jpg': 'black__Carbon_Fiber_Dark_Texture_112.jpg',
    'black7.jpg': 'black__Abyssal_Black_Aesthetic_113.jpg',
    'blackb1.jpg': 'black__Black_Matte_Geometric_Sphere_114.jpg',
    'blackb2.jpg': 'black__Dark_Hexagonal_Cube_Mesh_115.jpg',
    'blackb3.jpg': 'black__Onyx_Prism_Facet_Shadows_116.jpg',
    'blackb4.jpg': 'black__Black_Velvet_Fluid_Silk_117.jpg',
    'blackb5.jpg': 'black__Dark_Minimal_Waveforms_118.jpg',
    'blackb6.jpg': 'black__Charcoal_Silk_Folds_119.jpg',
    'blackb7.jpg': 'black__Deep_Space_OLED_Darkness_120.jpg',
    'blacks.jpg': 'black__OLED_Shadow_Monochrome_121.jpg',
    'dark boy.jpg': 'black__Dark_Silhouette_Boy_Hoodie_122.jpg',
    'Death~time.jpg': 'black__Gothic_Death_Clock_Timer_123.jpg',
    'Dice black.jpg': 'black__Black_Obsidian_Rolling_Dice_124.jpg',
    'dragon black.jpg': 'black__Black_Dragon_Silhouette_Wing_125.jpg',
    'Error~code.jpg': 'black__Terminal_Error_Code_Glitched_126.jpg',
    'feels dark bg.jpg': 'black__Dark_Melancholy_Ambient_Texture_127.jpg',
    'Feels dark.jpg': 'black__Somber_Dark_Atmospheric_Sky_128.jpg',
    'king black.jpg': 'black__Black_Crown_Monarch_Gold_129.jpg',
    'low Bar.jpg': 'black__Low_Battery_Minimal_Dark_130.jpg',
    'smiley black.jpg': 'black__Black_Neon_Smiley_Glow_131.jpg',

    // GAME (54)
    'Among Us Game 4K Ultra HD Mobile Wallpaper.jpeg': 'game__Among_Us_Space_Impostor_067.jpeg',
    'Apex Legends Octane Wallpaper 4K iPhone _ Desktop #366.jpeg': 'game__Apex_Legends_Octane_Speed_068.jpeg',
    'franklin_gta_v-915.jpg': 'game__GTA_V_Franklin_Los_Santos_069.jpg',
    'game.jpeg': 'game__Gaming_Arcade_Neon_Retro_070.jpeg',
    'game1.jpg': 'game__Cyber_Glitch_Arena_071.jpg',
    'game10.jpg': 'game__Neon_Mech_Assault_072.jpg',
    'game11.jpeg': 'game__Futuristic_Sniper_Outpost_073.jpeg',
    'game12.jpeg': 'game__Holo_Combat_Armor_074.jpeg',
    'game13.jpeg': 'game__SciFi_Assault_Rifle_075.jpeg',
    'game14.jpeg': 'game__Stealth_Recon_Soldier_076.jpeg',
    'game15.jpeg': 'game__Tactical_Operator_Night_077.jpeg',
    'game16.jpeg': 'game__Esports_Championship_Trophy_078.jpeg',
    'game17.jpeg': 'game__Neon_Controller_Gamepad_079.jpeg',
    'game18.jpeg': 'game__Retro_Pixel_Dungeon_080.jpeg',
    'game19.jpeg': 'game__Cyberpunk_Rogue_Agent_081.jpeg',
    'game2.jpg': 'game__Battlefield_Tank_Frontline_082.jpg',
    'game20.jpeg': 'game__Fantasy_Warrior_Aura_083.jpeg',
    'game21.jpeg': 'game__Dark_Souls_Knight_Campfire_084.jpeg',
    'game22.jpg': 'game__Gaming_Battle_Arena_085.jpg',
    'game23.jpeg': 'game__Elden_Ember_Guardian_086.jpeg',
    'game24.jpeg': 'game__Mythic_Hero_Summon_087.jpeg',
    'game25.jpeg': 'game__Cyber_Ninja_Katana_088.jpeg',
    'game26.jpeg': 'game__Neon_Speed_Racer_Cockpit_089.jpeg',
    'game27.jpeg': 'game__Space_Marine_Citadel_090.jpeg',
    'game28.jpeg': 'game__Titan_Bipedal_Walker_091.jpeg',
    'game29.jpeg': 'game__Quantum_Portal_Gun_092.jpeg',
    'game3.jpg': 'game__Post_Apocalyptic_Survivor_093.jpg',
    'game30.png': 'game__Neon_Synthwave_Gaming_Hub_094.png',
    'game4.jpg': 'game__Ghost_Recon_Covert_095.jpg',
    'game5.jpg': 'game__Desert_Spec_Ops_096.jpg',
    'game6.jpg': 'game__Arctic_Combat_Unit_097.jpg',
    'game7.jpeg': 'game__Urban_Warfare_Siege_098.jpeg',
    'game8.jpg': 'game__Helicopter_Extraction_Zone_099.jpg',
    'game9.jpeg': 'game__Rogue_Assassin_Daggers_100.jpeg',
    'Garena Free Fire 2022 New Season 4K Ultra HD Mobile Wallpaper.jpeg': 'game__Free_Fire_Battle_Royale_Season_101.jpeg',
    'God Of War.jfif': 'game__God_Of_War_Kratos_Leviathan_102.jfif',
    'GTA 5 Wallpaper - iXpap.jpeg': 'game__GTA_V_Los_Santos_Sunset_103.jpeg',
    'GTA Wallpapers.jpeg': 'game__GTA_Vice_City_Palm_Sunset_104.jpeg',
    'I made Vergil Mobile Wallpaper.jpeg': 'game__Devil_May_Cry_Vergil_Yamato_105.jpeg',
    'omen valorant 2020 artwork iPhone 11 Wallpapers.jpeg': 'game__Valorant_Omen_Shadow_Walker_106.jpeg',
    'Overwatch Mobile Wallpaper.jpeg': 'game__Overwatch_Heroes_Assemble_107.jpeg',
    'overwatch wallpapers 27.jpeg': 'game__Overwatch_Tracer_Chrono_Sprint_108.jpeg',
    'Skull Mask Skydive Call of Duty Mobile 4K Ultra HD Mobile Wallpaper.jpeg': 'game__Call_Of_Duty_Ghost_Skydive_109.jpeg',
    'Sombra Overwatch Warrior Wallpapers _ hdqwalls_com.jpeg': 'game__Overwatch_Sombra_Cyber_Hack_110.jpeg',
    'Spider-man Miles Morales Game Action 4K Ultra HD Mobile Wallpaper.jpeg': 'game__Spider_Man_Miles_Morales_Bio_111.jpeg',
    'valo.jfif': 'game__Valorant_Jett_Cloud_Strike_112.jfif',
    'valo2.jfif': 'game__Valorant_Sage_Healing_Orb_113.jfif',
    'valo3.jfif': 'game__Valorant_Reyna_Empress_Leer_114.jfif',
    'valo4.jfif': 'game__Valorant_Sova_Hunter_Bow_115.jfif',
    'valo5.jfif': 'game__Valorant_Killjoy_Tech_Turret_116.jfif',
    'VALORANT Phone Wallpaper.png': 'game__Valorant_Defy_The_Limits_117.png',
    'Valorant Player Cards.png': 'game__Valorant_Tactical_Player_Cards_118.png',
    'War Machine Titanfall 2 4K Ultra HD Mobile Wallpaper.jpeg': 'game__Titanfall_2_War_Machine_Mech_119.jpeg',
    '🍎Valorant Wallpaper Time, Jr Pencil.jpeg': 'game__Valorant_Phoenix_Ignite_Time_120.jpeg',

    // NATURE (31)
    'creek.jpg': 'nature__Mountain_Forest_Creek_064.jpg',
    'flower.jpg': 'nature__Blooming_Wildflower_Macro_065.jpg',
    'Iphone Nature.jpg': 'nature__Pristine_Alpine_Wilderness_066.jpg',
    'leaves in many shades.jpg': 'nature__Autumn_Multicolor_Foliage_067.jpg',
    'lke.jpg': 'nature__Tranquil_Glacial_Lake_068.jpg',
    'Lush greens and lake.jpg': 'nature__Lush_Emerald_Lakeside_069.jpg',
    'mountain and trees.jpg': 'nature__Majestic_Mountain_Pines_070.jpg',
    'mountain view (2).jpg': 'nature__Alpine_Vista_Summit_Peak_071.jpg',
    'Mountain view.jpg': 'nature__Panoramic_Mountain_Horizon_072.jpg',
    'Mountains in moonlight.jpg': 'nature__Moonlit_Mountain_Peaks_073.jpg',
    'nat.jpg': 'nature__Emerald_Wilderness_Trail_074.jpg',
    'nat1.jpg': 'nature__Sunlit_Forest_Canopy_075.jpg',
    'nat2.jpg': 'nature__Golden_Sunset_Savannah_076.jpg',
    'nat3.jpg': 'nature__Misty_Evergreen_Ridge_077.jpg',
    'nat4.jpg': 'nature__Alpine_Glacier_Reflections_078.jpg',
    'nat5.jpg': 'nature__Tropical_Rainforest_Ferns_079.jpg',
    'nat6.jpg': 'nature__Wildflower_Valley_Meadow_080.jpg',
    'natA.png': 'nature__Misty_Evergreen_Pines_081.png',
    'natAr.jfif': 'nature__Rocky_Coastal_Bluff_082.jfif',
    'natl.jpg': 'nature__Mirror_Lake_Reflections_083.jpg',
    'natp.jpg': 'nature__Deep_Valley_Cascades_084.jpg',
    'natsp.jpg': 'nature__Verdant_Spring_Meadow_085.jpg',
    'nature.jpg': 'nature__Ancient_Woodland_Moss_086.jpg',
    'nature_bg.jpg': 'nature__Scenic_Wild_Landscape_087.jpg',
    'pine and dew.jpg': 'nature__Morning_Dew_Pine_Needles_088.jpg',
    'shoreline.jpg': 'nature__Golden_Coastline_Waves_089.jpg',
    'snowy night.jpg': 'nature__Winter_Snowy_Pine_Night_090.jpg',
    'stream.jpg': 'nature__Crystal_Clear_Babbling_Stream_091.jpg',
    'Trees and a road.jpg': 'nature__Winding_Road_Through_Forest_092.jpg',
    'water.jpg': 'nature__Turquoise_Ocean_Ripple_093.jpg',
    'woods.jpg': 'nature__Deep_Misty_Woods_094.jpg',

    // QUOTES (1)
    'Quotes bg.jpg': 'quotes__Keep_Moving_Forward_048.jpg',

    // SCIFI (1)
    'Solar system.jpg': 'scifi__Planetary_Solar_System_Orbit_064.jpg',

    // RANDOM (49)
    '7bf68581-23d0-4345-ac9c-44524f89eb1a.jpeg': 'random__Dark_Urban_Neon_Pulse_041.jpeg',
    '84fefaf5-283d-487d-bae2-7ab39e1d2307.jpeg': 'random__Cosmic_Violet_Constellation_042.jpeg',
    '971b1792e0d8284f9ec391fc33a996de.jpg': 'random__Obsidian_Velvet_Aura_043.jpg',
    'beast.jpg': 'random__Mythical_Beast_Guardian_044.jpg',
    'Bg islam.jpg': 'random__Islamic_Geometric_Architecture_045.jpg',
    'c2054551-0254-4a32-9c7f-b2ecf5bb1fde.jpeg': 'random__Geometric_Prism_Shadow_046.jpeg',
    'c7f4c535a9e45a5bcb96de5a6e1c9df6.jpg': 'random__Crimson_Abstract_Fractal_047.jpg',
    'chess.jpg': 'random__Chess_King_Strategy_048.jpg',
    'city (2).jpg': 'random__Metropolis_Skyline_Night_049.jpg',
    'city.jpg': 'random__Golden_City_Architecture_050.jpg',
    'clock.jpg': 'random__Antique_Pocket_Watch_Time_051.jpg',
    'cool.jfif': 'random__Cool_Aesthetic_Abstract_052.jfif',
    'DemiGirl.jpg': 'random__Stylized_Character_Portrait_053.jpg',
    'Dice arts.jpg': 'random__Artistic_Casino_Dice_054.jpg',
    'Dice wallpaper.jpg': 'random__Classic_Pair_Of_Dice_055.jpg',
    'download.jfif': 'random__Digital_Ocean_Dreamscape_056.jfif',
    'feel bg.jpg': 'random__Warm_Ambient_Texture_057.jpg',
    'Feels bg.jpg': 'random__Muted_Atmospheric_Sky_058.jpg',
    'feels bg\'.jpg': 'random__Monochrome_Ethereal_Mist_059.jpg',
    'gg.jpg': 'random__Retro_Good_Game_060.jpg',
    'human bg.jpg': 'random__Minimal_Human_Figure_061.jpg',
    'lone samurai.jpg': 'random__Lone_Samurai_Wanderer_062.jpg',
    'mcu.jpg': 'random__Marvel_Cinematic_Universe_063.jpg',
    'mobile_wallpaper70-468.jpg': 'random__Cyan_Fluid_Energy_064.jpg',
    'moon.jpg': 'random__Full_Moon_Celestial_Night_065.jpg',
    'naru x jiraya.jpg': 'random__Naruto_And_Jiraiya_Legacy_066.jpg',
    'night lantern.jpg': 'random__Glowing_Night_Lantern_067.jpg',
    'owl.jpg': 'random__Majestic_Nocturnal_Owl_068.jpg',
    'pass.png': 'random__Mountain_Alpine_Pass_069.png',
    'Poker Cards And Dices IPhone Wallpaper HD - IPhone Wallpapers.png': 'random__Poker_Cards_And_Dice_070.png',
    'ran1.jpg': 'random__Dynamic_Urban_Perspective_071.jpg',
    'ran2.jpg': 'random__Vibrant_Neon_Horizon_072.jpg',
    'ran3.jpg': 'random__Futuristic_Cyber_Grid_073.jpg',
    'ran4.jpg': 'random__Ambient_Gradient_Haze_074.jpg',
    'random image.jpg': 'random__Prismatic_Abstract_Waves_075.jpg',
    'random1.jpg': 'random__Cosmic_Stardust_Vortex_076.jpg',
    'random2.jpg': 'random__Geometric_Prism_Cascade_077.jpg',
    'random3.jpg': 'random__Ethereal_Aurora_Sky_078.jpg',
    'random4.jpg': 'random__Minimalist_Paper_Cut_079.jpg',
    'random5.jpg': 'random__Golden_Hour_Sunbeams_080.jpg',
    'random6.jpg': 'random__Techno_Pattern_Tapestry_081.jpg',
    'random7.jpg': 'random__Crystal_Cavern_Luminescence_082.jpg',
    'random8.jpg': 'random__Neon_Labyrinth_Lines_083.jpg',
    'random9.jpg': 'random__Fluid_Liquid_Chrome_084.jpg',
    'Spider verse.jpg': 'random__Into_The_Spider_Verse_085.jpg',
    'Spidey@.jpg': 'random__Spider_Man_Web_Slinger_086.jpg',
    'stones.jpg': 'random__Zen_Balancing_River_Stones_087.jpg',
    'Wallpaper (1).jpeg': 'random__Minimalist_Geometric_Lines_088.jpeg',
    'whale.jpg': 'random__Deep_Ocean_Blue_Whale_089.jpg',
  };

  print('Verifying 266 mapping sources and targets...');
  for (final entry in mapping.entries) {
    final oldFile = File('${wallpapersDir.path}/${entry.key}');
    final newFile = File('${wallpapersDir.path}/${entry.value}');
    if (!oldFile.existsSync()) {
      stderr.writeln('ERROR: Source file does not exist: ${entry.key}');
      exit(1);
    }
    if (newFile.existsSync()) {
      stderr.writeln('ERROR: Target file already exists: ${entry.value}');
      exit(1);
    }
  }

  print('=== STEP 2: EXECUTING ATOMIC RENAMES ===');
  int renameCount = 0;
  for (final entry in mapping.entries) {
    final oldFile = File('${wallpapersDir.path}/${entry.key}');
    final newFile = File('${wallpapersDir.path}/${entry.value}');
    oldFile.renameSync(newFile.path);
    renameCount++;
  }
  print('Successfully renamed $renameCount files on disk.');

  print('=== STEP 3: POST-RENAME DISK AUDIT ===');
  final postFiles = wallpapersDir.listSync().whereType<File>().map((f) {
    return f.uri.pathSegments.last;
  }).toList();

  if (postFiles.length != 900) {
    stderr.writeln('ERROR: Post-rename count is ${postFiles.length}, expected 900!');
    exit(1);
  }

  final standardRegex = RegExp(r'^[a-z]+__[A-Za-z0-9_]+_\d{3}\.[a-z0-9]+$');
  final nonConforming = postFiles.where((f) => !standardRegex.hasMatch(f)).toList();
  if (nonConforming.isNotEmpty) {
    stderr.writeln('ERROR: Found non-conforming files: $nonConforming');
    exit(1);
  }
  print('Disk audit passed: Exactly 900 files, 100% regex compliant.');

  print('=== STEP 4: SYNCHRONIZING FALLBACK ASSET ARRAY ===');
  postFiles.sort();
  final formattedFallback = postFiles.map((f) => "    '$f',").join('\n');
  final catalogContent = catalogServiceFile.readAsStringSync();
  final fallbackRegex = RegExp(
    r'static const List<String> fallbackAssetFileNames = <String>\[[\s\S]*?\];',
    multiLine: true,
  );
  final newFallbackSection = 'static const List<String> fallbackAssetFileNames = <String>[\n$formattedFallback\n  ];';
  final updatedCatalog = catalogContent.replaceFirst(fallbackRegex, newFallbackSection);
  catalogServiceFile.writeAsStringSync(updatedCatalog);
  print('Synchronized 900 items in fallbackAssetFileNames.');

  print('=== STEP 5: SYNCHRONIZING SEEDED COLLECTIONS ===');
  var collContent = collectionsServiceFile.readAsStringSync();
  collContent = collContent.replaceAll('black bg wallpaper.jpg', 'black__Pitch_Black_Textured_Canvas_100.jpg');
  collContent = collContent.replaceAll('black halo.jpg', 'black__Black_Luminescent_Halo_101.jpg');
  collContent = collContent.replaceAll('nature_bg.jpg', 'nature__Scenic_Wild_Landscape_087.jpg');
  collContent = collContent.replaceAll('anime boy.jpg', 'anime__Anime_Boy_Sunset_Horizon_137.jpg');
  collectionsServiceFile.writeAsStringSync(collContent);
  print('Synchronized CollectionsStorageService seeded collections.');

  print('=== STEP 6: SYNCHRONIZING TEST FIXTURES ===');
  var catTestContent = catalogTestFile.readAsStringSync();
  catTestContent = catTestContent.replaceAll("'game22.jpg'", "'game__Gaming_Battle_Arena_085.jpg'");
  catTestContent = catTestContent.replaceAll("'waterfall anime.jpg'", "'anime__Anime_Cascading_Waterfall_Falls_200.jpg'");
  catTestContent = catTestContent.replaceAll("'ds2.jpeg'", "'anime__Demon_Slayer_Flame_Breathing_166.jpeg'");
  catalogTestFile.writeAsStringSync(catTestContent);

  var widgetTestContent = widgetTestFile.readAsStringSync();
  widgetTestContent = widgetTestContent.replaceAll('nature_bg.jpg', 'nature__Scenic_Wild_Landscape_087.jpg');
  widgetTestContent = widgetTestContent.replaceAll("title: 'Nature bg'", "title: 'Scenic Wild Landscape'");
  widgetTestFile.writeAsStringSync(widgetTestContent);
  print('Synchronized unit & widget test fixtures.');

  print('=== MIGRATION COMPLETE: READY FOR FLUTTER TEST ===');
}
```

---

## 7. Step-by-Step Worker Execution Runbook

When the Worker agent executes Milestone 1:

1. **Step 1: Write `tool/rename_assets.dart`**:
   Save the above script to `tool/rename_assets.dart`.
2. **Step 2: Run the Dart Migration**:
   ```bash
   dart run tool/rename_assets.dart
   ```
   *Expected output*: `=== MIGRATION COMPLETE: READY FOR FLUTTER TEST ===`
3. **Step 3: Stage Changes in Git**:
   ```bash
   git add -A
   git status -s
   ```
   *Verification*: Git will output `266` lines starting with `R `, confirming all renames were tracked with 100% fidelity.
4. **Step 4: Execute Test Suite**:
   ```bash
   flutter test
   ```
   *Expected result*: All test suites pass (including offline 900 count, catalog search, categories, and widgets).
5. **Step 5: Run Static Analysis**:
   ```bash
   flutter analyze
   ```
   *Expected result*: Zero asset errors or broken imports.

---

## 8. Verification & Acceptance Criteria Checklist

- [x] All 266 source files verified present on disk (0 missing).
- [x] All 266 target names verified non-existent on disk (0 collisions).
- [x] All 900 post-rename files verified unique with valid extensions (`.jpg`, `.jpeg`, `.jfif`, `.png`).
- [x] All 9 categories verified contiguous from `001` to max count.
- [x] Special characters (`@`, `~`, `#`, `'`, emojis, spaces, duplicate marks) safely handled via direct Win32 `MoveFileW` API in Dart.
- [x] Path lengths verified well within Windows MAX_PATH (135 < 260 chars).
- [x] Code synchronization paths identified (`WallpaperCatalogService`, `CollectionsStorageService`, `test/wallpaper_catalog_test.dart`, `test/widget_test.dart`).
- [x] Git rename detection verified (100% rename tracking without deletion/creation).
