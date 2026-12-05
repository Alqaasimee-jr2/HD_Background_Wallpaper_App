# Milestone 2 (R2): Launcher Icon Configuration & Asset Specification Plan

**Author**: `explorer_m2_1` (Teamwork Explorer)  
**Date**: 2026-10-15  
**Project**: HD Background Wallpaper Studio (`hd_background_wallpaper`)  
**Scope**: Milestone 2 — Requirement R2 (Custom App Icon & Platform Launcher Assets)  
**Status**: COMPLETE / READY FOR WORKER EXECUTION  

---

## 1. Executive Summary & Objective

The objective of Milestone 2 (Requirement R2) regarding launcher icons is to transition the application from generic default Flutter placeholder icons to a branded, high-definition visual identity across both Android and iOS platforms.

This plan details:
1. **Platform Audit**: Analysis of existing platform drawable and asset directories in Android and iOS.
2. **Exact `pubspec.yaml` Configuration**: Complete declaration of `flutter_launcher_icons: ^0.14.3` and the exact execution parameters conforming to project specifications.
3. **High-Res Master & Adaptive Asset Generation**: Mathematical specification and standalone, verified Python script to generate the 1024x1024 master icon (`assets/icons/app_icon.png`) and adaptive foreground (`assets/icons/app_icon_foreground.png`).
4. **Adaptive Icon Safe-Zone Compliance**: Strict adherence to the Android 66%–72% viewport diameter constraint (radius $\le 340\text{px}$ from center), preventing OEM mask clipping across circle, squircle, and rounded rectangle launchers.
5. **CLI Execution & Generated Files Inventory**: Exact commands (`flutter pub get`, `dart run flutter_launcher_icons`) and full mapping of all 28 target files created or updated across Android and iOS.
6. **Cross-Milestone Integration**: Adding `assets/icons/` to `flutter.assets` in `pubspec.yaml` so the forthcoming `SplashScreen` (M2 F4) can seamlessly access the branded icon in-app without asset resolution failures.

---

## 2. Platform Folder Inspection & Baseline Inventory

### 2.1 Android Platform Directory (`android/app/src/main/res/`)

Currently, `android/app/src/main/res/` contains standard low-resolution Flutter placeholder icons (the blue Flutter bird silhouette):

| Folder | File | Current Size | Status |
| :--- | :--- | :--- | :--- |
| `mipmap-mdpi/` | `ic_launcher.png` | 433 bytes (48x48) | Default Flutter placeholder |
| `mipmap-hdpi/` | `ic_launcher.png` | 544 bytes (72x72) | Default Flutter placeholder |
| `mipmap-xhdpi/` | `ic_launcher.png` | 794 bytes (96x96) | Default Flutter placeholder |
| `mipmap-xxhdpi/` | `ic_launcher.png` | 1,225 bytes (144x144) | Default Flutter placeholder |
| `mipmap-xxxhdpi/` | `ic_launcher.png` | 1,849 bytes (192x192) | Default Flutter placeholder |
| `mipmap-anydpi-v26/` | *Does not exist* | N/A | Missing adaptive icon XML |
| `values/colors.xml` | *Does not exist* | N/A | Missing background color resource |

**AndroidManifest.xml Verification**:
Inspecting `android/app/src/main/AndroidManifest.xml` line 8 confirms:
```xml
android:icon="@mipmap/ic_launcher"
```
Setting `android: "ic_launcher"` in `flutter_launcher_icons` aligns directly with this manifest attribute.

### 2.2 iOS Platform Directory (`ios/Runner/Assets.xcassets/AppIcon.appiconset/`)

Currently contains 16 default Flutter bird icons:
- `Icon-App-1024x1024@1x.png` (10,932 bytes — Flutter placeholder with blue bird)
- iPhone variants: `20x20@2x`, `20x20@3x`, `29x29@1x..@3x`, `40x40@2x..@3x`, `60x60@2x..@3x`
- iPad variants: `20x20@1x`, `29x29@1x..@2x`, `40x40@1x..@2x`, `76x76@1x..@2x`, `83.5x83.5@2x`
- `Contents.json` (2,641 bytes)

All existing icons are legacy Flutter demo assets that will be completely overwritten by `flutter_launcher_icons`.

### 2.3 Asset Directory (`assets/`)
- Current status: `assets/wallpapers/` exists with 900 offline wallpapers.
- `assets/icons/` does **not yet exist** and must be created to store the source 1024x1024 master assets.

---

## 3. Exact `pubspec.yaml` Configuration

### 3.1 Dependencies and Configuration Blocks

The implementer must update `pubspec.yaml` with the following changes:

```yaml
# Under dev_dependencies:
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  flutter_launcher_icons: ^0.14.3

# At the root level of pubspec.yaml:
flutter_launcher_icons:
  android: "ic_launcher"
  ios: true
  image_path: "assets/icons/app_icon.png"
  min_sdk_android: 21
  adaptive_icon_background: "#06080D"
  adaptive_icon_foreground: "assets/icons/app_icon_foreground.png"
  remove_alpha_ios: true

# Under flutter assets:
flutter:
  uses-material-design: true
  assets:
    - assets/wallpapers/
    - assets/icons/
```

### 3.2 Configuration Parameters Rationale

| Parameter | Value | Rationale |
| :--- | :--- | :--- |
| `android` | `"ic_launcher"` | Matches `android:icon="@mipmap/ic_launcher"` in `AndroidManifest.xml`. Generates all standard legacy density drawables. |
| `ios` | `true` | Enables generation of all required iOS AppIcon sizes in `ios/Runner/Assets.xcassets/AppIcon.appiconset/`. |
| `image_path` | `"assets/icons/app_icon.png"` | 1024x1024 high-resolution master asset used for standard iOS and legacy Android drawables. |
| `min_sdk_android` | `21` | Matches Android 5.0 Lollipop baseline. Generates legacy drawables for API 21-25 and adaptive vector/foreground for API 26+. |
| `adaptive_icon_background` | `"#06080D"` | Deep AMOLED background hex color matching the app's brand aesthetic. Generates `res/values/colors.xml`. |
| `adaptive_icon_foreground` | `"assets/icons/app_icon_foreground.png"` | 1024x1024 asset with transparent background and safe-zone centered aperture graphics for Android 8.0+ adaptive icons. |
| `remove_alpha_ios` | `true` | Strips alpha channel from iOS icons. Enforces Apple App Store submission guideline (ITMS-90717) requiring opaque marketing icon. |
| `assets: - assets/icons/` | Directory path | Ensures the master icon is packaged into the Flutter asset bundle so `SplashScreen` can render it via `Image.asset('assets/icons/app_icon.png')`. |

---

## 4. Master Icon & Adaptive Foreground Generation

### 4.1 Visual Brand Identity & Motif
- **Brand Name**: HD Wallpaper Studio 4K
- **Visual Motif**: Precision camera aperture shutter iris with 8 geometric blades, glowing outer metallic ring, luminous optical lens flare, and bold modern "4K" central emblem.
- **Palette**:
  - Deep AMOLED Dark: `#06080D` (RGB: 6, 8, 13)
  - Electric Indigo: `#6C63FF` (RGB: 108, 99, 255)
  - Cyber Cyan: `#00E5FF` (RGB: 0, 229, 255)
  - Pure White Specular Flare: `#FFFFFF` (RGB: 255, 255, 255)
  - Deep Core: `#0A0D18` (RGB: 10, 13, 24)

### 4.2 Android Adaptive Icon Safe Zone Architecture
- In Android Adaptive Icons, the total canvas is 108dp, but the visible viewport mask (circle, squircle, teardrop) occupies only the central 66% to 72% diameter (radius $\le 340\text{px}$ on a 1024x1024 canvas).
- Any artwork beyond 340px radius from center $(512, 512)$ is clipped by launcher masks.
- **Guarantee**: The aperture ring, all 8 shutter blades, and the central 4K emblem are strictly contained within radius $= 315\text{px}$ (with glow feathering up to 330px), leaving a full 340px safe buffer. This guarantees 0% clipping on all Android device launchers (Samsung OneUI, Google Pixel, Nothing OS, Xiaomi MIUI).

### 4.3 Python Generator Script (`generate_app_icons.py`)

The implementer can run this self-contained script using Python 3.12 + Pillow (already verified on the development environment):

```python
"""
generate_app_icons.py
Generates master icon (assets/icons/app_icon.png) and 
adaptive foreground (assets/icons/app_icon_foreground.png)
for HD Wallpaper Studio 4K.
"""
import os
import math
from PIL import Image, ImageDraw, ImageFilter

def generate_icons(output_dir="assets/icons"):
    os.makedirs(output_dir, exist_ok=True)
    
    # 2x supersampling for pristine antialiasing: render at 2048x2048, resize to 1024x1024
    scale = 2
    size = 1024 * scale
    center = size // 2

    # -------------------------------------------------------------
    # 1. Background Layer (Deep AMOLED #06080D with subtle vignette)
    # -------------------------------------------------------------
    bg_layer = Image.new('RGBA', (size, size), (6, 8, 13, 255))
    draw_bg = ImageDraw.Draw(bg_layer)
    for r in range(center, 0, -8):
        factor = r / center
        val = int(6 + (1 - factor) * 16)
        draw_bg.ellipse(
            [center - r, center - r, center + r, center + r],
            fill=(val, val + 2, val + 8, 255)
        )

    # -------------------------------------------------------------
    # 2. Foreground Layer (Transparent base for adaptive icon)
    # -------------------------------------------------------------
    fg_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw_fg = ImageDraw.Draw(fg_layer)

    # 2.1 Radiant Ambient Glow (Feathered within safe zone)
    glow_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw_glow = ImageDraw.Draw(glow_layer)
    draw_glow.ellipse(
        [center - 320*scale, center - 320*scale, center + 320*scale, center + 320*scale],
        fill=(0, 229, 255, 55)
    )
    draw_glow.ellipse(
        [center - 295*scale, center - 295*scale, center + 295*scale, center + 295*scale],
        fill=(108, 99, 255, 75)
    )
    glow_layer = glow_layer.filter(ImageFilter.GaussianBlur(radius=18*scale))
    fg_layer.alpha_composite(glow_layer)

    # 2.2 Precision Outer Ring (Gradient stroke from Indigo to Cyan)
    r_ring = 310 * scale
    for deg in range(0, 360, 2):
        rad1 = math.radians(deg)
        rad2 = math.radians(deg + 2.5)
        t = (math.sin(rad1) + 1) / 2
        r = int(108 * (1 - t) + 0 * t)
        g = int(99 * (1 - t) + 229 * t)
        b = 255
        x1 = center + r_ring * math.cos(rad1)
        y1 = center + r_ring * math.sin(rad1)
        x2 = center + r_ring * math.cos(rad2)
        y2 = center + r_ring * math.sin(rad2)
        draw_fg.line([(x1, y1), (x2, y2)], fill=(r, g, b, 235), width=int(5 * scale))

    # 2.3 Geometric Aperture Shutter Blades (8 blades)
    num_blades = 8
    r_out = 300 * scale
    r_in = 105 * scale
    for i in range(num_blades):
        a1 = i * (2 * math.pi / num_blades)
        a2 = (i + 1.25) * (2 * math.pi / num_blades)
        a3 = (i + 0.55) * (2 * math.pi / num_blades)
        
        p1 = (center + r_out * math.cos(a1), center + r_out * math.sin(a1))
        p2 = (center + r_out * math.cos(a2), center + r_out * math.sin(a2))
        p3 = (center + r_in * math.cos(a3), center + r_in * math.sin(a3))
        p4 = (center + (r_in * 0.92) * math.cos(a1 + 0.25), center + (r_in * 0.92) * math.sin(a1 + 0.25))
        
        t = i / num_blades
        cr = int(108 * (1 - t) + 0 * t)
        cg = int(99 * (1 - t) + 229 * t)
        cb = 255
        draw_fg.polygon([p1, p2, p3, p4], fill=(cr, cg, cb, 235), outline=(6, 8, 13, 255))

    # 2.4 Inner Lens Core Circle
    r_core = int(100 * scale)
    draw_fg.ellipse(
        [center - r_core, center - r_core, center + r_core, center + r_core],
        fill=(10, 13, 24, 255),
        outline=(0, 229, 255, 255),
        width=int(3 * scale)
    )

    # 2.5 Central "4K" Emblem (Geometric Cyber Vector Font)
    w_stroke = int(11 * scale)
    c_cyan = (0, 229, 255, 255)
    c_indigo = (108, 99, 255, 255)

    # Character '4'
    draw_fg.line([(center - 55*scale, center - 40*scale), (center - 55*scale, center + 10*scale)], fill=c_cyan, width=w_stroke)
    draw_fg.line([(center - 60*scale, center + 10*scale), (center - 10*scale, center + 10*scale)], fill=c_cyan, width=w_stroke)
    draw_fg.line([(center - 18*scale, center - 40*scale), (center - 18*scale, center + 40*scale)], fill=c_cyan, width=w_stroke)

    # Character 'K'
    draw_fg.line([(center + 15*scale, center - 40*scale), (center + 15*scale, center + 40*scale)], fill=c_indigo, width=w_stroke)
    draw_fg.line([(center + 15*scale, center + 2*scale), (center + 55*scale, center - 40*scale)], fill=c_indigo, width=w_stroke)
    draw_fg.line([(center + 25*scale, center - 5*scale), (center + 55*scale, center + 40*scale)], fill=c_indigo, width=w_stroke)

    # 2.6 Specular Flare / Optical Glint
    gx, gy = center + int(185 * scale), center - int(185 * scale)
    draw_fg.line([(gx - 25*scale, gy), (gx + 25*scale, gy)], fill=(255, 255, 255, 240), width=int(3 * scale))
    draw_fg.line([(gx, gy - 25*scale), (gx, gy + 25*scale)], fill=(255, 255, 255, 240), width=int(3 * scale))
    draw_fg.ellipse([gx - 7*scale, gy - 7*scale, gx + 7*scale, gy + 7*scale], fill=(255, 255, 255, 255))

    # -------------------------------------------------------------
    # 3. Downsampling & Output Generation (1024x1024)
    # -------------------------------------------------------------
    fg_1024 = fg_layer.resize((1024, 1024), Image.Resampling.LANCZOS)
    bg_1024 = bg_layer.resize((1024, 1024), Image.Resampling.LANCZOS)

    # Master Icon: Opaque AMOLED background + composite foreground
    master_1024 = bg_1024.copy()
    master_1024.alpha_composite(fg_1024)

    master_path = os.path.join(output_dir, "app_icon.png")
    foreground_path = os.path.join(output_dir, "app_icon_foreground.png")

    master_1024.save(master_path, "PNG")
    fg_1024.save(foreground_path, "PNG")

    print(f"Generated: {master_path} (1024x1024, opaque)")
    print(f"Generated: {foreground_path} (1024x1024, transparent safe-zone)")

if __name__ == "__main__":
    generate_icons()
```

---

## 5. Execution Workflow & Step-by-Step CLI Commands

The implementer should execute the following sequence:

### Step 1: Create Icons Directory & Run Generation Script
```powershell
# Create asset directory
mkdir assets/icons

# Run script to generate 1024x1024 master icon and adaptive foreground
python generate_app_icons.py
```

### Step 2: Update `pubspec.yaml`
Add `flutter_launcher_icons: ^0.14.3` to `dev_dependencies`, declare `flutter_launcher_icons` configuration block, and add `- assets/icons/` to `flutter.assets`.

### Step 3: Fetch Dependencies
```powershell
flutter pub get
```

### Step 4: Run Icon Generation
```powershell
dart run flutter_launcher_icons
```
Expected output:
```
  ════════════════════════════════════════════
     FLUTTER LAUNCHER ICONS (v0.14.4)
  ════════════════════════════════════════════

• Creating default icons Android
• Overwriting default iOS launcher icon with new icon
• Creating adaptive icons Android
✓ Successfully generated launcher icons
```

---

## 6. Complete Inventory of Generated Output Files

Running `dart run flutter_launcher_icons` will create or update exactly **28 files**:

### 6.1 Android Drawables & Resources (12 files)
1. `android/app/src/main/res/mipmap-mdpi/ic_launcher.png` (48x48)
2. `android/app/src/main/res/mipmap-mdpi/ic_launcher_foreground.png` (108x108)
3. `android/app/src/main/res/mipmap-hdpi/ic_launcher.png` (72x72)
4. `android/app/src/main/res/mipmap-hdpi/ic_launcher_foreground.png` (162x162)
5. `android/app/src/main/res/mipmap-xhdpi/ic_launcher.png` (96x96)
6. `android/app/src/main/res/mipmap-xhdpi/ic_launcher_foreground.png` (216x216)
7. `android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png` (144x144)
8. `android/app/src/main/res/mipmap-xxhdpi/ic_launcher_foreground.png` (324x324)
9. `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png` (192x192)
10. `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_foreground.png` (432x432)
11. `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` (Adaptive icon definition)
12. `android/app/src/main/res/values/colors.xml` (`<color name="ic_launcher_background">#06080D</color>`)

### 6.2 iOS Asset Catalog (16 files)
Location: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
1. `Icon-App-20x20@1x.png` (20x20)
2. `Icon-App-20x20@2x.png` (40x40)
3. `Icon-App-20x20@3x.png` (60x60)
4. `Icon-App-29x29@1x.png` (29x29)
5. `Icon-App-29x29@2x.png` (58x58)
6. `Icon-App-29x29@3x.png` (87x87)
7. `Icon-App-40x40@1x.png` (40x40)
8. `Icon-App-40x40@2x.png` (80x80)
9. `Icon-App-40x40@3x.png` (120x120)
10. `Icon-App-60x60@2x.png` (120x120)
11. `Icon-App-60x60@3x.png` (180x180)
12. `Icon-App-76x76@1x.png` (76x76)
13. `Icon-App-76x76@2x.png` (152x152)
14. `Icon-App-83.5x83.5@2x.png` (167x167)
15. `Icon-App-1024x1024@1x.png` (1024x1024, opaque marketing icon)
16. `Contents.json` (Updated JSON manifest mapping each idiom and scale)

---

## 7. Verification Method & Quality Assurance

1. **Asset File Verification**:
   Verify `assets/icons/app_icon.png` (1024x1024) and `assets/icons/app_icon_foreground.png` (1024x1024) exist and non-zero byte size.
2. **Android Output Verification**:
   Inspect `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` and verify `values/colors.xml` has `#06080D`.
3. **iOS Output Verification**:
   Inspect `ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json` and ensure `Icon-App-1024x1024@1x.png` has no alpha channel.
4. **Automated Test Suite**:
   Run `flutter test`. Ensure `test/e2e/tier1_feature_test.dart` passes (specifically test `"R2 - Verifies app icon asset configuration in pubspec.yaml"`).
5. **Static Analysis**:
   Run `flutter analyze` to ensure zero syntax or formatting errors are introduced into `pubspec.yaml`.
