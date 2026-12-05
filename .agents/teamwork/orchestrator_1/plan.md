# Project Orchestration Plan: Flutter HD Background Wallpaper Studio Modernization

## Mission & Scope
Modernize the Flutter HD Background Wallpaper Studio application across requirements R1 through R5:
- R1: Repository Documentation & Architecture Showcase (`README.md`, diagrams, build guides)
- R2: Custom App Icon & Branded Animated Splash Screen (`flutter_launcher_icons`, animated splash)
- R3: Image Asset Naming Sanitization & Catalog Synchronization (Clean up 900 wallpapers, fix cryptic names/hashes/symbols, sync `WallpaperCatalogService` & fallback manifests)
- R4: Centralized Categories Hub & Homepage UI/UX Optimization (Curated spotlight, category cards with counts, smooth Back-to-Top buttons past 350px)
- R5: Advanced Theming & Persisted Wallpaper Custom Settings (`ThemeController` Light/Dark/System/Custom with palettes, `WallpaperSettingsController` with SharedPreferences)

## Orchestration Strategy: Project Pattern & Dual Track
- **Survey Phase**: 3 Explorers dispatched in parallel to inspect codebase structure, assets, catalog services, UI screens, tests, and dependencies.
- **Track 1: E2E Testing Track**:
  - Independent requirement-driven test infrastructure & test suites (Tiers 1 to 4).
  - Publishes `TEST_READY.md`.
- **Track 2: Implementation Track**:
  - Milestone 1: Asset Sanitization & Catalog Synchronization (R3) - Base asset hygiene & indexing.
  - Milestone 2: Custom App Icon & Branded Animated Splash Screen (R2) - App launcher & branding entry point.
  - Milestone 3: Advanced Theming & Persisted Settings (R5) - State management, theme controllers, SharedPreferences.
  - Milestone 4: Centralized Categories Hub & Homepage UI/UX with Back-to-Top (R4) - UI revamp, categories, scrolling.
  - Milestone 5: Repository Documentation & Architecture Showcase (R1) - Modern `README.md` reflecting completed architecture.
  - Final Milestone: Pass 100% of E2E test suites + Adversarial coverage hardening (Tier 5).

## Gates & Verification Criteria
Each milestone undergoes the standard gate:
- Worker implements and runs tests.
- 2 independent Reviewers approve.
- 2 Challengers verify correctness.
- 1 Forensic Auditor verifies integrity (Binary veto: ZERO TOLERANCE for cheating/stubs/hardcoded tricks).
- Gate Result recorded in `GATE_STATUS.md`.
