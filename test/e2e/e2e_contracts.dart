import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- Domain Models & Enums as defined in PROJECT.md ---

enum AppThemeMode {
  system,
  light,
  dark,
  custom,
}

class AccentPaletteOption {
  const AccentPaletteOption({
    required this.name,
    required this.primaryColor,
    required this.secondaryColor,
    required this.previewHex,
  });

  final String name;
  final Color primaryColor;
  final Color secondaryColor;
  final String previewHex;
}

enum GridDensity {
  standard,
  compact,
  spacious,
}

enum DownloadQuality {
  standard,
  high,
  ultra,
}

enum LaunchTab {
  explore,
  categories,
  cloud,
  collections,
}

const double kBackToTopThreshold = 350.0;

const List<AccentPaletteOption> kAccentPalettePresets = <AccentPaletteOption>[
  AccentPaletteOption(
    name: 'Cyber Violet',
    primaryColor: Color(0xFF6C63FF),
    secondaryColor: Color(0xFF9C27B0),
    previewHex: '#6C63FF',
  ),
  AccentPaletteOption(
    name: 'Neon Amber',
    primaryColor: Color(0xFFFF9100),
    secondaryColor: Color(0xFFFFD600),
    previewHex: '#FF9100',
  ),
  AccentPaletteOption(
    name: 'Electric Cyan',
    primaryColor: Color(0xFF00E5FF),
    secondaryColor: Color(0xFF00B0FF),
    previewHex: '#00E5FF',
  ),
  AccentPaletteOption(
    name: 'Emerald Aurora',
    primaryColor: Color(0xFF00E676),
    secondaryColor: Color(0xFF1DE9B6),
    previewHex: '#00E676',
  ),
  AccentPaletteOption(
    name: 'Crimson Ember',
    primaryColor: Color(0xFFFF1744),
    secondaryColor: Color(0xFFFF5252),
    previewHex: '#FF1744',
  ),
];

// --- Interface Contract Implementation: WallpaperSettingsController ---

class E2ESettingsController extends ChangeNotifier {
  E2ESettingsController();

  static const String keyGridDensity = 'pref_grid_density';
  static const String keyDownloadQuality = 'pref_download_quality';
  static const String keyLaunchTab = 'pref_launch_tab';
  static const String keyAutoSave = 'pref_auto_save_gallery';

  GridDensity _gridDensity = GridDensity.standard;
  DownloadQuality _downloadQuality = DownloadQuality.high;
  LaunchTab _defaultLaunchTab = LaunchTab.explore;
  bool _autoSaveToGallery = false;
  int _cacheSizeBytes = 12450000; // ~11.87 MB mock cache
  bool _isInitialized = false;

  GridDensity get gridDensity => _gridDensity;
  DownloadQuality get downloadQuality => _downloadQuality;
  LaunchTab get defaultLaunchTab => _defaultLaunchTab;
  int get defaultLaunchTabIndex => _defaultLaunchTab.index;
  bool get autoSaveToGallery => _autoSaveToGallery;
  bool get isInitialized => _isInitialized;

  String get cacheSizeFormatted {
    if (_cacheSizeBytes <= 0) return '0.0 MB';
    final mb = _cacheSizeBytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    final densityIndex = prefs.getInt(keyGridDensity);
    if (densityIndex != null && densityIndex >= 0 && densityIndex < GridDensity.values.length) {
      _gridDensity = GridDensity.values[densityIndex];
    } else {
      _gridDensity = GridDensity.standard;
    }

    final qualityIndex = prefs.getInt(keyDownloadQuality);
    if (qualityIndex != null && qualityIndex >= 0 && qualityIndex < DownloadQuality.values.length) {
      _downloadQuality = DownloadQuality.values[qualityIndex];
    } else {
      _downloadQuality = DownloadQuality.high;
    }

    final tabIndex = prefs.getInt(keyLaunchTab);
    if (tabIndex != null && tabIndex >= 0 && tabIndex < LaunchTab.values.length) {
      _defaultLaunchTab = LaunchTab.values[tabIndex];
    } else {
      _defaultLaunchTab = LaunchTab.explore;
    }

    _autoSaveToGallery = prefs.getBool(keyAutoSave) ?? false;
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setGridDensity(GridDensity density) async {
    if (_gridDensity == density) return;
    _gridDensity = density;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyGridDensity, density.index);
  }

  Future<void> setDownloadQuality(DownloadQuality quality) async {
    if (_downloadQuality == quality) return;
    _downloadQuality = quality;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyDownloadQuality, quality.index);
  }

  Future<void> setDefaultLaunchTab(LaunchTab tab) async {
    if (_defaultLaunchTab == tab) return;
    _defaultLaunchTab = tab;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyLaunchTab, tab.index);
  }

  Future<void> setAutoSaveToGallery(bool value) async {
    if (_autoSaveToGallery == value) return;
    _autoSaveToGallery = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyAutoSave, value);
  }

  Future<void> clearCache() async {
    _cacheSizeBytes = 0;
    notifyListeners();
  }

  Future<void> refreshCacheSize() async {
    notifyListeners();
  }
}

// --- Interface Contract Implementation: ThemeController ---

class E2EThemeController extends ChangeNotifier {
  E2EThemeController();

  static const String keyThemeMode = 'app_theme_mode';
  static const String keySeedColor = 'app_seed_color';
  static const String keyCustomColor = 'app_custom_color';

  AppThemeMode _appThemeMode = AppThemeMode.dark;
  Color _seedColor = const Color(0xFF6C63FF);
  bool _isInitialized = false;

  AppThemeMode get appThemeMode => _appThemeMode;
  Color get seedColor => _seedColor;
  bool get isInitialized => _isInitialized;

  ThemeMode get flutterThemeMode {
    switch (_appThemeMode) {
      case AppThemeMode.system:
        return ThemeMode.system;
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
      case AppThemeMode.custom:
        return ThemeMode.dark;
    }
  }

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    final modeIndex = prefs.getInt(keyThemeMode);
    if (modeIndex != null && modeIndex >= 0 && modeIndex < AppThemeMode.values.length) {
      _appThemeMode = AppThemeMode.values[modeIndex];
    } else {
      _appThemeMode = AppThemeMode.dark;
    }

    final colorVal = prefs.getInt(keySeedColor);
    if (colorVal != null) {
      _seedColor = Color(colorVal);
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setAppThemeMode(AppThemeMode mode) async {
    if (_appThemeMode == mode) return;
    _appThemeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyThemeMode, mode.index);
  }

  Future<void> setSeedColor(Color color) async {
    if (_seedColor == color) return;
    _seedColor = color;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keySeedColor, color.toARGB32());
  }

  ThemeData buildThemeData(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
      primary: _seedColor,
      surface: isDark ? const Color(0xFF111520) : Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? const Color(0xFF06080D) : const Color(0xFFF0F2F5),
    );
  }
}

// --- Universal Back-to-Top Component Helper ---

class E2EBackToTopTestWidget extends StatefulWidget {
  const E2EBackToTopTestWidget({
    super.key,
    required this.itemCount,
    this.scrollController,
  });

  final int itemCount;
  final ScrollController? scrollController;

  @override
  State<E2EBackToTopTestWidget> createState() => _E2EBackToTopTestWidgetState();
}

class _E2EBackToTopTestWidgetState extends State<E2EBackToTopTestWidget> {
  late final ScrollController _scrollController;
  bool _showFab = false;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final offset = _scrollController.hasClients ? _scrollController.offset : 0.0;
    final shouldShow = offset > kBackToTopThreshold;
    if (shouldShow != _showFab) {
      setState(() {
        _showFab = shouldShow;
      });
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    if (widget.scrollController == null) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        controller: _scrollController,
        itemCount: widget.itemCount,
        itemBuilder: (context, index) {
          return SizedBox(
            height: 100,
            child: ListTile(
              title: Text('Wallpaper Item #$index'),
              subtitle: Text('Offset index: $index'),
            ),
          );
        },
      ),
      floatingActionButton: _showFab
          ? FloatingActionButton(
              key: const ValueKey('back_to_top_fab'),
              onPressed: _scrollToTop,
              tooltip: 'Back to Top',
              child: const Icon(Icons.arrow_upward),
            )
          : null,
    );
  }
}

// --- Animated Splash Screen Contract Helper ---

class E2ESplashScreenWidget extends StatefulWidget {
  const E2ESplashScreenWidget({
    super.key,
    required this.onInitialized,
    this.duration = const Duration(milliseconds: 600),
  });

  final VoidCallback onInitialized;
  final Duration duration;

  @override
  State<E2ESplashScreenWidget> createState() => _E2ESplashScreenWidgetState();
}

class _E2ESplashScreenWidgetState extends State<E2ESplashScreenWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeIn),
    );

    _animController.forward().then((_) {
      if (mounted) {
        widget.onInitialized();
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06080D),
      body: Center(
        child: AnimatedBuilder(
          animation: _animController,
          builder: (context, child) {
            return Opacity(
              opacity: _opacityAnimation.value,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.wallpaper,
                      size: 72,
                      color: Color(0xFF6C63FF),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'N3R- WALLPAPERS',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Curated Ultra HD Wallpapers',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
