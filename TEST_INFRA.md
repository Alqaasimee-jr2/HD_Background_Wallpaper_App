# Test Infrastructure & E2E Testing Architecture
**HD Background Wallpaper Studio Modernization**

---

## 1. Overview & Strategy

This document details the test infrastructure, methodology, and execution framework for the **HD Background Wallpaper Studio** modernization project.

Testing follows an **opaque-box, requirement-driven, 4-tier E2E testing methodology** designed to guarantee that all functional requirements (R1–R5) and interface contracts outlined in `PROJECT.md` are rigorously validated without depending on internal implementation private states.

```
+-------------------------------------------------------------------------+
|                         E2E TEST ARCHITECTURE                           |
+-------------------------------------------------------------------------+
|  Tier 1: Feature Coverage        | Happy path validation for R1-R5      |
|  Tier 2: Boundary & Corner Cases | Edges, nulls, limits, rapid toggles  |
|  Tier 3: Cross-Feature Combos    | Multi-subsystem state interactions   |
|  Tier 4: Real-World Scenarios    | Realistic user journey workflows     |
+-------------------------------------------------------------------------+
|                  Hermetic Testing Harness & Contracts                   |
|  (SharedPreferences Mock, Asset Manifest, Viewport Sizing, Test Models)  |
+-------------------------------------------------------------------------+
```

---

## 2. The 4-Tier E2E Test Suite Matrix

| Tier | Test File | Target Requirements | Focus & Scope |
|------|-----------|---------------------|---------------|
| **Tier 1** | `test/e2e/tier1_feature_test.dart` | R1, R2, R3, R4, R5 | **Feature Coverage (Happy Path)**<br>• Offline 900-item catalog loading and 9-category classification<br>• Cloud 4K wallpaper stream and topic filtering<br>• Favorites toggling and Custom Collection management<br>• Animated splash screen lifecycle and initialization<br>• Custom app icon configuration verification<br>• Multi-mode theming (`system`, `light`, `dark`, `custom`)<br>• Persisted settings (`GridDensity`, `DownloadQuality`, `LaunchTab`) |
| **Tier 2** | `test/e2e/tier2_boundary_test.dart` | R3, R4, R5 | **Boundary & Corner Cases**<br>• Empty, whitespace-only, and special-character search queries<br>• Unrecognized category strings and fallback handling<br>• Out-of-bounds tab navigation indices (`-1`, `999`)<br>• Scroll offsets at boundaries (`350.0px`, `0.0px`, negative overscroll)<br>• Rapid state toggles (theme switches, duplicate favorites)<br>• Null or corrupted `SharedPreferences` keys |
| **Tier 3** | `test/e2e/tier3_combination_test.dart` | R3 ↔ R4 ↔ R5 | **Cross-Feature Combinations**<br>• Theme mode change + settings update + category navigation<br>• Search filtering + favorites toggle + custom folder creation<br>• Offline catalog & Cloud feed simultaneous favorites management<br>• Full settings persistence across simulated application restarts<br>• Custom collection deletion preserving active favorites |
| **Tier 4** | `test/e2e/tier4_scenario_test.dart` | End-to-End Workflows | **Real-World Application Scenarios**<br>• *Scenario 1*: Cold launch onboarding journey (splash → home shell)<br>• *Scenario 2*: Explore feed browsing to 350px Back-to-Top reset<br>• *Scenario 3*: Fullscreen wallpaper inspection with live mockups (Clean, Lock Screen, Home Screen)<br>• *Scenario 4*: Personalization session (AMOLED custom theme, compact grid, cache clearing) |

---

## 3. Test Environment & Harness

### 3.1 Hermetic State Isolation
All tests execute in a clean, self-contained environment:
- **`SharedPreferences`**: Each test invokes `SharedPreferences.setMockInitialValues(<String, Object>{})` in `setUp()` to ensure no state leakage between test runs.
- **Flutter Widget Binding**: Tests utilize `TestWidgetsFlutterBinding.ensureInitialized()` and `WidgetTester` to simulate user touches, scrolling, and UI lifecycle events.
- **Adaptive Screen Viewports**: Tests explicitly configure `tester.view.physicalSize` and `tester.view.devicePixelRatio` to test mobile (`390 x 844`), tablet (`1024 x 600`), and compact viewports (`800 x 420`), registering cleanup via `addTearDown(tester.view.reset)`.

### 3.2 Parallel Milestone Interface Bindings
To enable parallel development across project milestones (M1–M5), `test/e2e/e2e_contracts.dart` provides standard interface definitions matching `PROJECT.md`:
- `AppThemeMode` & `AccentPaletteOption` (M3)
- `GridDensity`, `DownloadQuality`, `LaunchTab` (M3)
- `kBackToTopThreshold = 350.0` (M4)
- Standard settings controller interface contract for test verification

---

## 4. Test Runner & Execution Commands

### Run Complete E2E Suite
```bash
flutter test test/e2e/
```

### Run Individual Tiers
```bash
# Tier 1: Feature Coverage
flutter test test/e2e/tier1_feature_test.dart

# Tier 2: Boundary & Corner Cases
flutter test test/e2e/tier2_boundary_test.dart

# Tier 3: Cross-Feature Combinations
flutter test test/e2e/tier3_combination_test.dart

# Tier 4: Real-World Scenarios
flutter test test/e2e/tier4_scenario_test.dart
```

### Run All Project Tests (Unit + Widget + E2E)
```bash
flutter test
```

### Run with Code Coverage
```bash
flutter test --coverage
# Generates coverage/lcov.info
```

---

## 5. Quality & Coverage Gates

1. **Pass Rate**: 100% of all E2E tests must pass without errors or unhandled exceptions.
2. **Analysis**: `flutter analyze` must report **0 errors** and **0 warnings**.
3. **Determinism**: Tests must be 100% deterministic with zero flaky asynchronous race conditions.
4. **Clean Tear Down**: All widget viewports, animations, and preferences must be properly reset.
