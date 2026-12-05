import 'package:flutter/material.dart';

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
  AccentPaletteOption(
    name: 'Sunset Rose',
    primaryColor: Color(0xFFFF6B81),
    secondaryColor: Color(0xFFFF4757),
    previewHex: '#FF6B81',
  ),
  AccentPaletteOption(
    name: 'Deep Sapphire',
    primaryColor: Color(0xFF1E90FF),
    secondaryColor: Color(0xFF3742FA),
    previewHex: '#1E90FF',
  ),
];
