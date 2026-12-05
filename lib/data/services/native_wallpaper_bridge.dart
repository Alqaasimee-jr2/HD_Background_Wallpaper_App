import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../../domain/models/wallpaper_item.dart';
import '../../domain/models/wallpaper_settings_models.dart';

class NativeWallpaperBridge {
  static const MethodChannel _channel = MethodChannel(
    'com.example.hd_background_wallpaper/wallpaper',
  );

  Future<Uint8List> resolveBytes(
    WallpaperItem item, {
    DownloadQuality quality = DownloadQuality.high,
  }) async {
    switch (item.source) {
      case WallpaperSource.asset:
        final byteData = await rootBundle.load(item.path);
        return byteData.buffer.asUint8List();
      case WallpaperSource.cloud:
        var targetUrl = item.path;
        switch (quality) {
          case DownloadQuality.standard:
            targetUrl = targetUrl
                .replaceAll(RegExp(r'w=\d+'), 'w=1080')
                .replaceAll(RegExp(r'q=\d+'), 'q=75');
            break;
          case DownloadQuality.high:
            targetUrl = targetUrl
                .replaceAll(RegExp(r'w=\d+'), 'w=1440')
                .replaceAll(RegExp(r'q=\d+'), 'q=85');
            break;
          case DownloadQuality.ultra:
            targetUrl = targetUrl
                .replaceAll(RegExp(r'w=\d+'), 'w=3840')
                .replaceAll(RegExp(r'q=\d+'), 'q=100');
            break;
        }
        final response = await http
            .get(Uri.parse(targetUrl))
            .timeout(const Duration(seconds: 25));
        if (response.statusCode >= 200 && response.statusCode < 300) {
          return response.bodyBytes;
        }
        throw Exception('HTTP ${response.statusCode} while downloading image');
      case WallpaperSource.gallery:
        if (!kIsWeb) {
          final file = File(item.path);
          return file.readAsBytes();
        }
        throw UnsupportedError('Gallery file access is not supported on Web');
    }
  }

  Future<bool> setWallpaper({
    required WallpaperItem item,
    required String target,
    DownloadQuality quality = DownloadQuality.high,
  }) async {
    try {
      final bytes = await resolveBytes(item, quality: quality);
      final result = await _channel.invokeMethod<bool>(
        'setWallpaper',
        <String, dynamic>{
          'bytes': bytes,
          'target': target,
        },
      );
      return result ?? false;
    } on MissingPluginException {
      // Allows previewing/testing on desktop, web, or widget tests without crashing
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> saveToGallery(
    WallpaperItem item, {
    DownloadQuality quality = DownloadQuality.high,
  }) async {
    try {
      final bytes = await resolveBytes(item, quality: quality);
      final safeName = item.title
          .replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_')
          .toLowerCase();
      final result = await _channel.invokeMethod<bool>(
        'saveToGallery',
        <String, dynamic>{
          'bytes': bytes,
          'fileName':
              'hd_wallpaper_${safeName}_${DateTime.now().millisecondsSinceEpoch}.jpg',
        },
      );
      return result ?? false;
    } on MissingPluginException {
      return true;
    } catch (_) {
      return false;
    }
  }
}

