import 'package:flutter/material.dart';
import '../../domain/models/wallpaper_item.dart';
import '../../domain/models/wallpaper_settings_models.dart';
import '../state/wallpaper_controller.dart';
import '../state/wallpaper_settings_controller.dart';
import '../widgets/wallpaper_card.dart';
import '../widgets/back_to_top_fab.dart';
import 'wallpaper_detail_screen.dart';
import '../../data/services/wallpaper_catalog_service.dart';

class CategoryWallpapersScreen extends StatefulWidget {
  const CategoryWallpapersScreen({
    super.key,
    required this.category,
    required this.controller,
    this.settingsController,
  });

  final String category;
  final WallpaperController controller;
  final WallpaperSettingsController? settingsController;

  @override
  State<CategoryWallpapersScreen> createState() => _CategoryWallpapersScreenState();
}

class _CategoryWallpapersScreenState extends State<CategoryWallpapersScreen> {
  final TextEditingController _searchTextController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late List<WallpaperItem> _wallpapers;
  late List<WallpaperItem> _filteredWallpapers;

  @override
  void initState() {
    super.initState();
    _wallpapers = widget.controller.offlineWallpapers
        .where((item) => item.category == widget.category)
        .toList();
    _filteredWallpapers = List.from(_wallpapers);
  }

  @override
  void dispose() {
    _searchTextController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _filterWallpapers(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    setState(() {
      _filteredWallpapers = _wallpapers.where((item) {
        return normalizedQuery.isEmpty ||
            item.title.toLowerCase().contains(normalizedQuery) ||
            item.fileName.toLowerCase().contains(normalizedQuery);
      }).toList();
    });
  }

  void _openWallpaperDetail(WallpaperItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WallpaperDetailScreen(
          item: item,
          controller: widget.controller,
          settingsController: widget.settingsController,
          playlist: _filteredWallpapers,
        ),
      ),
    );
  }

  int _computeGridColumns(double maxWidth, bool compact) {
    final density =
        widget.settingsController?.gridDensity ?? GridDensity.standard;
    if (density == GridDensity.spacious) {
      if (maxWidth >= 1100) return 4;
      if (maxWidth >= 820) return 3;
      if (maxWidth >= 560) return 2;
      return 1;
    }
    final isCompactMode = compact || density == GridDensity.compact;
    if (maxWidth >= 1100) return isCompactMode ? 6 : 5;
    if (maxWidth >= 820) return isCompactMode ? 5 : 4;
    if (maxWidth >= 560) return isCompactMode ? 4 : 3;
    return isCompactMode ? 3 : 2;
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeAccent = WallpaperImageView.parseHexColor(
      WallpaperCatalogService.accentForCategory(widget.category),
    );

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          floatingActionButton: BackToTopFab(
            scrollController: _scrollController,
            heroTag: 'category_wallpapers_fab',
          ),
          appBar: AppBar(
            backgroundColor: theme.scaffoldBackgroundColor,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
            title: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: activeAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${widget.category} Wallpapers',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = widget.controller.compactGrid;
              final cols = _computeGridColumns(constraints.maxWidth, isCompact);

              return CustomScrollView(
                controller: _scrollController,
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          TextField(
                            controller: _searchTextController,
                            onChanged: _filterWallpapers,
                            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                            decoration: InputDecoration(
                              hintText: 'Search in ${widget.category}...',
                              hintStyle: TextStyle(
                                color: isDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096),
                                fontSize: 13,
                              ),
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: isDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096),
                              ),
                              suffixIcon: _searchTextController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.close_rounded, size: 18),
                                      onPressed: () {
                                        _searchTextController.clear();
                                        _filterWallpapers('');
                                      },
                                    )
                                  : null,
                              filled: true,
                              fillColor: isDark ? const Color(0xFF111520) : Colors.white,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: <Widget>[
                              Text(
                                '${_filteredWallpapers.length} Wallpapers Available',
                                style: TextStyle(
                                  color: isDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: isCompact ? 'Comfortable view' : 'Compact grid',
                                onPressed: widget.controller.toggleCompactGrid,
                                icon: Icon(
                                  isCompact ? Icons.view_comfy_alt_outlined : Icons.grid_view_rounded,
                                  color: isDark ? Colors.white70 : Colors.black87,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_filteredWallpapers.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              Icons.image_not_supported_outlined,
                              size: 48,
                              color: isDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No wallpapers match your query.',
                              style: TextStyle(
                                color: isDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.62,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final item = _filteredWallpapers[index];
                            final isFav = widget.controller.isFavorite(item.id);

                            return WallpaperCard(
                              item: item,
                              isFavorite: isFav,
                              onTap: () => _openWallpaperDetail(item),
                              onToggleFavorite: () => widget.controller.toggleFavorite(item.id),
                            );
                          },
                          childCount: _filteredWallpapers.length,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
