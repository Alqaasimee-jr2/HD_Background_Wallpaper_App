import 'dart:io' show Directory, File;
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show PaintingBinding;
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/wallpaper_settings_models.dart';

class WallpaperSettingsController extends ChangeNotifier {
  WallpaperSettingsController() {
    _loadSettings();
  }

  static const String keyGridDensity = 'pref_grid_density';
  static const String keyDownloadQuality = 'pref_download_quality';
  static const String keyLaunchTab = 'pref_launch_tab';
  static const String keyAutoSave = 'pref_auto_save_gallery';

  GridDensity _gridDensity = GridDensity.standard;
  DownloadQuality _downloadQuality = DownloadQuality.high;
  LaunchTab _defaultLaunchTab = LaunchTab.explore;
  bool _autoSaveToGallery = false;
  int _cacheSizeBytes = 0;
  bool _isInitialized = false;

  GridDensity get gridDensity => _gridDensity;
  DownloadQuality get downloadQuality => _downloadQuality;
  LaunchTab get defaultLaunchTab => _defaultLaunchTab;
  int get defaultLaunchTabIndex => _defaultLaunchTab.index;
  bool get autoSaveToGallery => _autoSaveToGallery;
  int get cacheSizeBytes => _cacheSizeBytes;
  bool get isInitialized => _isInitialized;

  String get cacheSizeFormatted {
    if (_cacheSizeBytes <= 0) return '0.0 MB';
    final mb = _cacheSizeBytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  Future<void> initialize() async {
    await _loadSettings();
    await refreshCacheSize();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final densityIndex = prefs.getInt(keyGridDensity);
    if (densityIndex != null && densityIndex < GridDensity.values.length) {
      _gridDensity = GridDensity.values[densityIndex];
    }

    final qualityIndex = prefs.getInt(keyDownloadQuality);
    if (qualityIndex != null && qualityIndex < DownloadQuality.values.length) {
      _downloadQuality = DownloadQuality.values[qualityIndex];
    }

    final tabIndex = prefs.getInt(keyLaunchTab);
    if (tabIndex != null && tabIndex < LaunchTab.values.length) {
      _defaultLaunchTab = LaunchTab.values[tabIndex];
    }

    _autoSaveToGallery = prefs.getBool(keyAutoSave) ?? false;
    _isInitialized = true;
    notifyListeners();
    await refreshCacheSize();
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

  Future<void> setAutoSaveToGallery(bool autoSave) async {
    if (_autoSaveToGallery == autoSave) return;
    _autoSaveToGallery = autoSave;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyAutoSave, autoSave);
  }

  Future<void> clearCache() async {
    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (_) {}

    if (!kIsWeb) {
      try {
        final tempDir = Directory.systemTemp;
        if (tempDir.existsSync()) {
          for (final entity in tempDir.listSync(followLinks: false)) {
            if (entity is File) {
              try {
                final name = entity.uri.pathSegments.last.toLowerCase();
                if (name.contains('wallpaper') ||
                    name.contains('image_picker') ||
                    name.endsWith('.jpg') ||
                    name.endsWith('.png') ||
                    name.endsWith('.tmp')) {
                  entity.deleteSync();
                }
              } catch (_) {}
            }
          }
        }
      } catch (_) {}
    }

    _cacheSizeBytes = 0;
    await refreshCacheSize();
  }

  Future<void> refreshCacheSize() async {
    int totalBytes = 0;
    try {
      totalBytes += PaintingBinding.instance.imageCache.currentSizeBytes;
    } catch (_) {}

    if (!kIsWeb) {
      try {
        final tempDir = Directory.systemTemp;
        if (tempDir.existsSync()) {
          for (final entity in tempDir.listSync(followLinks: false)) {
            if (entity is File) {
              try {
                final name = entity.uri.pathSegments.last.toLowerCase();
                if (name.contains('wallpaper') ||
                    name.contains('image_picker') ||
                    name.endsWith('.jpg') ||
                    name.endsWith('.png') ||
                    name.endsWith('.tmp')) {
                  totalBytes += entity.lengthSync();
                }
              } catch (_) {}
            }
          }
        }
      } catch (_) {}
    }

    _cacheSizeBytes = totalBytes;
    notifyListeners();
  }
}

