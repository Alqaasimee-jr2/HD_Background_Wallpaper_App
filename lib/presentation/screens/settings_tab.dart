import 'package:flutter/material.dart';
import '../state/theme_controller.dart';
import '../state/wallpaper_settings_controller.dart';
import '../../domain/models/wallpaper_settings_models.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({
    super.key,
    required this.themeController,
    required this.settingsController,
  });

  final ThemeController themeController;
  final WallpaperSettingsController settingsController;

  static String _launchTabName(LaunchTab tab) {
    switch (tab) {
      case LaunchTab.explore:
        return 'Explore (Featured Feed)';
      case LaunchTab.categories:
        return 'Categories Hub';
      case LaunchTab.cloud:
        return 'Cloud 4K Stream';
      case LaunchTab.collections:
        return 'My Collections';
    }
  }

  static String _gridDensityName(GridDensity density) {
    switch (density) {
      case GridDensity.standard:
        return 'Standard (2–3 Columns)';
      case GridDensity.compact:
        return 'Compact (3–4 Columns)';
      case GridDensity.spacious:
        return 'Spacious (1–2 Columns)';
    }
  }

  static String _downloadQualityName(DownloadQuality quality) {
    switch (quality) {
      case DownloadQuality.standard:
        return 'Standard (Balanced Bandwidth)';
      case DownloadQuality.high:
        return 'High (Full HD 1080p)';
      case DownloadQuality.ultra:
        return 'Ultra (Original 4K UHD)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final cardColor = isDark ? const Color(0xFF111520) : Colors.white;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1A202C);
    final subtextColor = isDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096);

    return ListenableBuilder(
      listenable: Listenable.merge([themeController, settingsController]),
      builder: (context, _) {
        final activeSeed = themeController.seedColor;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          children: [
            // --- HEADER ---
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: isDark ? 0.22 : 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: primary.withValues(alpha: isDark ? 0.4 : 0.25),
                      ),
                    ),
                    child: Icon(Icons.tune_rounded, color: primary, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preferences & Customization',
                          style: TextStyle(
                            color: primaryTextColor,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Themes, accent colors & wallpaper studio settings',
                          style: TextStyle(
                            color: subtextColor,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // --- SECTION 1: APPEARANCE & THEME ---
            _SectionHeader(
              title: 'App Theme & Appearance',
              icon: Icons.palette_outlined,
            ),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.12)),
              ),
              color: cardColor,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theme Mode',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose between Light, Dark AMOLED, or System appearance:',
                      style: TextStyle(fontSize: 12, color: subtextColor),
                    ),
                    const SizedBox(height: 14),

                    // Modern Theme Mode Cards (System, Light, Dark)
                    Row(
                      children: [
                        Expanded(
                          child: _ThemeModeOptionCard(
                            title: 'Light',
                            subtitle: 'Bright & Crisp',
                            icon: Icons.light_mode_rounded,
                            iconColor: const Color(0xFFFF9100),
                            isSelected: themeController.appThemeMode == AppThemeMode.light,
                            accentColor: primary,
                            isDarkTheme: isDark,
                            onTap: () => themeController.setAppThemeMode(AppThemeMode.light),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ThemeModeOptionCard(
                            title: 'Dark',
                            subtitle: 'AMOLED Black',
                            icon: Icons.dark_mode_rounded,
                            iconColor: const Color(0xFF6C63FF),
                            isSelected: themeController.appThemeMode == AppThemeMode.dark ||
                                themeController.appThemeMode == AppThemeMode.custom,
                            accentColor: primary,
                            isDarkTheme: isDark,
                            onTap: () => themeController.setAppThemeMode(AppThemeMode.dark),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ThemeModeOptionCard(
                            title: 'System',
                            subtitle: 'Follows OS',
                            icon: Icons.brightness_auto_rounded,
                            iconColor: const Color(0xFF00E5FF),
                            isSelected: themeController.appThemeMode == AppThemeMode.system,
                            accentColor: primary,
                            isDarkTheme: isDark,
                            onTap: () => themeController.setAppThemeMode(AppThemeMode.system),
                          ),
                        ),
                      ],
                    ),

                    const Divider(height: 32),

                    // Accent Color Palette Header
                    Row(
                      children: [
                        Text(
                          'Accent Color Palette',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: primaryTextColor,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: isDark ? 0.25 : 0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: primary.withValues(alpha: isDark ? 0.5 : 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Applied Live',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tints buttons, glow rings, navigation indicators, and active badges across the app:',
                      style: TextStyle(fontSize: 12, color: subtextColor),
                    ),
                    const SizedBox(height: 14),

                    // Large vibrant palette cards
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: kAccentPalettePresets.map((preset) {
                        final isSelected = activeSeed.toARGB32() == preset.primaryColor.toARGB32();
                        return GestureDetector(
                          onTap: () {
                            themeController.setSeedColor(preset.primaryColor);
                          },
                          child: Container(
                            width: 148,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: preset.primaryColor.withValues(
                                alpha: isSelected ? (isDark ? 0.25 : 0.14) : (isDark ? 0.08 : 0.05),
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? preset.primaryColor
                                    : theme.dividerColor.withValues(alpha: 0.15),
                                width: isSelected ? 2.0 : 1.0,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: preset.primaryColor.withValues(alpha: 0.25),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [preset.primaryColor, preset.secondaryColor],
                                    ),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.6),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: preset.primaryColor.withValues(alpha: 0.4),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                  child: isSelected
                                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        preset.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                          color: isSelected
                                              ? (isDark ? Colors.white : Colors.black87)
                                              : primaryTextColor,
                                        ),
                                      ),
                                      Text(
                                        preset.previewHex,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w500,
                                          color: isSelected ? preset.primaryColor : subtextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 18),

                    // Live Studio Theme Preview Box
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0C101A) : const Color(0xFFF7FAFC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: primary.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Live Studio Theme',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: primaryTextColor,
                                  ),
                                ),
                                Text(
                                  '${isDark ? 'Dark Mode' : 'Light Mode'} • Active accent is applied',
                                  style: TextStyle(fontSize: 11.5, color: subtextColor),
                                ),
                              ],
                            ),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: primary,
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                            ),
                            onPressed: () {},
                            child: const Text('Active', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // --- SECTION 2: WALLPAPER CUSTOM SETTINGS ---
            _SectionHeader(
              title: 'Wallpaper Custom Settings',
              icon: Icons.wallpaper_rounded,
            ),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.12)),
              ),
              color: cardColor,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.grid_view_rounded, color: primary),
                    title: Text(
                      'Default Grid Density',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: primaryTextColor,
                      ),
                    ),
                    subtitle: Text(
                      _gridDensityName(settingsController.gridDensity),
                      style: TextStyle(fontSize: 12, color: subtextColor),
                    ),
                    trailing: DropdownButton<GridDensity>(
                      value: settingsController.gridDensity,
                      underline: const SizedBox(),
                      borderRadius: BorderRadius.circular(14),
                      dropdownColor: cardColor,
                      items: GridDensity.values.map((d) {
                        return DropdownMenuItem(
                          value: d,
                          child: Text(
                            d.name[0].toUpperCase() + d.name.substring(1),
                            style: TextStyle(color: primaryTextColor),
                          ),
                        );
                      }).toList(),
                      onChanged: (d) {
                        if (d != null) settingsController.setGridDensity(d);
                      },
                    ),
                  ),
                  Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.1)),
                  ListTile(
                    leading: Icon(Icons.high_quality_rounded, color: primary),
                    title: Text(
                      'Download Quality Target',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: primaryTextColor,
                      ),
                    ),
                    subtitle: Text(
                      _downloadQualityName(settingsController.downloadQuality),
                      style: TextStyle(fontSize: 12, color: subtextColor),
                    ),
                    trailing: DropdownButton<DownloadQuality>(
                      value: settingsController.downloadQuality,
                      underline: const SizedBox(),
                      borderRadius: BorderRadius.circular(14),
                      dropdownColor: cardColor,
                      items: DownloadQuality.values.map((q) {
                        return DropdownMenuItem(
                          value: q,
                          child: Text(
                            q.name[0].toUpperCase() + q.name.substring(1),
                            style: TextStyle(color: primaryTextColor),
                          ),
                        );
                      }).toList(),
                      onChanged: (q) {
                        if (q != null) settingsController.setDownloadQuality(q);
                      },
                    ),
                  ),
                  Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.1)),
                  ListTile(
                    leading: Icon(Icons.start_rounded, color: primary),
                    title: Text(
                      'Default Launch Page',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: primaryTextColor,
                      ),
                    ),
                    subtitle: Text(
                      _launchTabName(settingsController.defaultLaunchTab),
                      style: TextStyle(fontSize: 12, color: subtextColor),
                    ),
                    trailing: DropdownButton<LaunchTab>(
                      value: settingsController.defaultLaunchTab,
                      underline: const SizedBox(),
                      borderRadius: BorderRadius.circular(14),
                      dropdownColor: cardColor,
                      items: LaunchTab.values.map((t) {
                        return DropdownMenuItem(
                          value: t,
                          child: Text(
                            t.name[0].toUpperCase() + t.name.substring(1),
                            style: TextStyle(color: primaryTextColor),
                          ),
                        );
                      }).toList(),
                      onChanged: (t) {
                        if (t != null) settingsController.setDefaultLaunchTab(t);
                      },
                    ),
                  ),
                  Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.1)),
                  SwitchListTile(
                    secondary: Icon(Icons.save_alt_rounded, color: primary),
                    title: Text(
                      'Auto-save Applied Wallpapers',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: primaryTextColor,
                      ),
                    ),
                    subtitle: Text(
                      'Automatically store applied lock/home wallpapers in device gallery',
                      style: TextStyle(fontSize: 12, color: subtextColor),
                    ),
                    value: settingsController.autoSaveToGallery,
                    activeColor: primary,
                    onChanged: (val) => settingsController.setAutoSaveToGallery(val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- SECTION 3: STORAGE & CACHE ---
            _SectionHeader(
              title: 'Storage & Cache Management',
              icon: Icons.storage_rounded,
            ),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.12)),
              ),
              color: cardColor,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.cleaning_services_rounded, color: Colors.amber),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cached Thumbnails & Data',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: primaryTextColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Estimated cache usage: ${settingsController.cacheSizeFormatted}',
                            style: TextStyle(fontSize: 12, color: subtextColor),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed: () async {
                        await settingsController.clearCache();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Wallpaper cache cleared successfully'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // --- SECTION 4: ABOUT APP ---
            _SectionHeader(
              title: 'About N3R- Wallpapers',
              icon: Icons.info_outline_rounded,
            ),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.12)),
              ),
              color: cardColor,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    _InfoRow(label: 'Version', value: '2.5.0 Studio Edition'),
                    Divider(height: 18),
                    _InfoRow(label: 'Offline Catalog', value: '900 Wallpapers (100% Curated)'),
                    Divider(height: 18),
                    _InfoRow(label: 'Categories', value: '9 Curated Categories + Cloud 4K'),
                    Divider(height: 18),
                    _InfoRow(label: 'Engine', value: 'Flutter 3.x Material 3'),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ThemeModeOptionCard extends StatelessWidget {
  const _ThemeModeOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.isSelected,
    required this.accentColor,
    required this.isDarkTheme,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final bool isSelected;
  final Color accentColor;
  final bool isDarkTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: isDarkTheme ? 0.22 : 0.12)
              : (isDarkTheme ? const Color(0xFF161B28) : const Color(0xFFF7FAFC)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? accentColor
                : Theme.of(context).dividerColor.withValues(alpha: 0.12),
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                if (isSelected)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, size: 10, color: Colors.white),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isDarkTheme ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: isDarkTheme ? const Color(0xFFA0AAB8) : const Color(0xFF718096),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }
}
