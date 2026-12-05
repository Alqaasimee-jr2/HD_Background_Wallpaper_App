import 'package:flutter/material.dart';
import '../../data/services/wallpaper_catalog_service.dart';
import '../state/wallpaper_controller.dart';
import '../widgets/wallpaper_card.dart';
import '../widgets/back_to_top_fab.dart';
import 'category_wallpapers_screen.dart';
import '../state/wallpaper_settings_controller.dart';

class CategoriesTab extends StatefulWidget {
  const CategoriesTab({
    super.key,
    required this.controller,
    this.settingsController,
  });

  final WallpaperController controller;
  final WallpaperSettingsController? settingsController;

  @override
  State<CategoriesTab> createState() => _CategoriesTabState();
}


class _CategoriesTabState extends State<CategoriesTab> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _filterQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  static String _categorySubtitle(String category) {
    switch (category) {
      case WallpaperCatalogService.catNature:
        return 'Pristine mountains, tranquil lakes & forests';
      case WallpaperCatalogService.catAnime:
        return 'Iconic heroes, dark fantasy & studio art';
      case WallpaperCatalogService.catAbstract:
        return 'Prismatic fluids, geometric forms & vibrant mesh';
      case WallpaperCatalogService.catBlack:
        return 'Deep AMOLED true blacks & neon minimalist outlines';
      case WallpaperCatalogService.catGame:
        return 'Cyberpunk agents, epic battlefields & titles';
      case WallpaperCatalogService.catMinimal:
        return 'Clean negative space, pastel lines & calm geometry';
      case WallpaperCatalogService.catQuotes:
        return 'Typography, inspiring messages & bold thoughts';
      case WallpaperCatalogService.catSciFiCars:
        return 'Futuristic supercars, cosmic space & neon highways';
      case WallpaperCatalogService.catRandom:
        return 'Eclectic gems, artistic dice, chess & surreal art';
      default:
        return 'Curated ultra-high-definition wallpapers';
    }
  }

  static IconData _categoryIcon(String category) {
    switch (category) {
      case WallpaperCatalogService.catNature:
        return Icons.forest_rounded;
      case WallpaperCatalogService.catAnime:
        return Icons.bolt_rounded;
      case WallpaperCatalogService.catAbstract:
        return Icons.blur_on_rounded;
      case WallpaperCatalogService.catBlack:
        return Icons.dark_mode_rounded;
      case WallpaperCatalogService.catGame:
        return Icons.sports_esports_rounded;
      case WallpaperCatalogService.catMinimal:
        return Icons.architecture_rounded;
      case WallpaperCatalogService.catQuotes:
        return Icons.format_quote_rounded;
      case WallpaperCatalogService.catSciFiCars:
        return Icons.directions_car_filled_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final allCategories = widget.controller.offlineCategories
        .where((c) => c != WallpaperCatalogService.catAll)
        .toList();

    final filteredCategories = allCategories.where((c) {
      if (_filterQuery.isEmpty) return true;
      return c.toLowerCase().contains(_filterQuery.toLowerCase()) ||
          _categorySubtitle(c).toLowerCase().contains(_filterQuery.toLowerCase());
    }).toList();

    return Stack(
      children: [
        CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C63FF), Color(0xFF00E5FF)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.category_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Centralized Categories',
                                style: TextStyle(
                                  color: isDark ? Colors.white : const Color(0xFF1A202C),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${widget.controller.offlineWallpapers.length} Wallpapers organized into ${allCategories.length} Curated Hubs',
                                style: TextStyle(
                                  color: isDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 14,
                      ),
                      onChanged: (val) => setState(() => _filterQuery = val.trim()),
                      decoration: InputDecoration(
                        hintText: 'Filter categories (e.g. Anime, AMOLED, Minimal)...',
                        hintStyle: TextStyle(
                          color: isDark ? Colors.white38 : Colors.black38,
                          fontSize: 13,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        suffixIcon: _filterQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _filterQuery = '');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: isDark ? const Color(0xFF111520) : Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: theme.dividerColor.withValues(alpha: 0.1),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: theme.dividerColor.withValues(alpha: 0.1),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: theme.colorScheme.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 400,
                  mainAxisExtent: 180,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final category = filteredCategories[index];
                    final count = widget.controller.countForCategory(category);
                    final coverItem = widget.controller.coverForCategory(category);
                    final accent = WallpaperImageView.parseHexColor(
                      WallpaperCatalogService.accentForCategory(category),
                    );
                    final icon = _categoryIcon(category);
                    final subtitle = _categorySubtitle(category);

                    return Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CategoryWallpapersScreen(
                                category: category,
                                controller: widget.controller,
                                settingsController: widget.settingsController,
                              ),
                            ),
                          );

                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.35),
                              width: 1.2,
                            ),
                            color: isDark ? const Color(0xFF111520) : Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: accent.withValues(alpha: 0.12),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (coverItem != null)
                                Opacity(
                                  opacity: isDark ? 0.45 : 0.25,
                                  child: WallpaperImageView(
                                    item: coverItem,
                                    isThumbnail: true,
                                  ),
                                ),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: isDark
                                        ? [
                                            Colors.black.withValues(alpha: 0.3),
                                            Colors.black.withValues(alpha: 0.88),
                                          ]
                                        : [
                                            Colors.white.withValues(alpha: 0.75),
                                            Colors.white.withValues(alpha: 0.96),
                                          ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: accent.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: accent.withValues(alpha: 0.5),
                                              width: 1,
                                            ),
                                          ),
                                          child: Icon(icon, color: accent, size: 20),
                                        ),
                                        const Spacer(),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: accent.withValues(alpha: 0.22),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: accent.withValues(alpha: 0.6),
                                              width: 1,
                                            ),
                                          ),
                                          child: Text(
                                            '$count HD',
                                            style: TextStyle(
                                              color: accent,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          category,
                                          style: TextStyle(
                                            color: isDark ? Colors.white : Colors.black87,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.3,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          subtitle,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: isDark
                                                ? const Color(0xFFA0AAB8)
                                                : const Color(0xFF4A5568),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: filteredCategories.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 80),
            ),
          ],
        ),
        Positioned(
          right: 20,
          bottom: 24,
          child: BackToTopFab(
            scrollController: _scrollController,
            heroTag: 'categories_back_to_top',
          ),
        ),
      ],
    );
  }
}
