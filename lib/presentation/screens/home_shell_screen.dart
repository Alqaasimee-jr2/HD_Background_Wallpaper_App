import 'package:flutter/material.dart';
import '../../data/services/wallpaper_catalog_service.dart';
import '../../domain/models/custom_collection.dart';
import '../../domain/models/wallpaper_item.dart';
import '../state/wallpaper_controller.dart';
import '../widgets/wallpaper_card.dart';
import 'wallpaper_detail_screen.dart';
import 'categories_tab.dart';
import 'settings_tab.dart';
import '../state/theme_controller.dart';
import '../state/wallpaper_settings_controller.dart';
import '../../domain/models/wallpaper_settings_models.dart';

class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({
    super.key,
    required this.controller,
    required this.themeController,
    this.settingsController,
  });

  final WallpaperController controller;
  final ThemeController themeController;
  final dynamic settingsController;

  static IconData iconForCategory(String category) {
    switch (category) {
      case WallpaperCatalogService.catAll:
        return Icons.auto_awesome_rounded;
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
        return Icons.explore_rounded;
    }
  }

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  late final WallpaperSettingsController _settingsController;
  int _selectedIndex = 0;
  final TextEditingController _searchTextController = TextEditingController();
  final ScrollController _exploreScrollController = ScrollController();
  final ScrollController _cloudScrollController = ScrollController();
  bool _showBackToTop = false;

  void _scrollListener(ScrollController controller) {
    if (controller.hasClients) {
      if (controller.offset > 350.0 && !_showBackToTop) {
        setState(() => _showBackToTop = true);
      } else if (controller.offset <= 350.0 && _showBackToTop) {
        setState(() => _showBackToTop = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _settingsController = widget.settingsController is WallpaperSettingsController
        ? (widget.settingsController as WallpaperSettingsController)
        : WallpaperSettingsController();
    _selectedIndex = _settingsController.defaultLaunchTabIndex;
    _exploreScrollController.addListener(() => _scrollListener(_exploreScrollController));
    _cloudScrollController.addListener(() => _scrollListener(_cloudScrollController));
  }

  @override
  void dispose() {
    _searchTextController.dispose();
    _exploreScrollController.dispose();
    _cloudScrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    final activeController = _selectedIndex == 0 ? _exploreScrollController : _cloudScrollController;
    if (!activeController.hasClients) return;
    activeController.animateTo(
      0,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  void _openWallpaperDetail(
    WallpaperItem item, {
    List<WallpaperItem>? playlist,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WallpaperDetailScreen(
          item: item,
          controller: widget.controller,
          settingsController: _settingsController,
          playlist: playlist,
        ),
      ),
    );
  }


  void _handleSurpriseMe() {
    final randomPick = widget.controller.pickRandomWallpaper();
    if (randomPick == null) return;
    _openWallpaperDetail(
      randomPick,
      playlist: widget.controller.filteredOfflineWallpapers,
    );
  }

  int _computeGridColumns(double maxWidth, bool compact) {
    if (_settingsController.gridDensity == GridDensity.spacious) {
      if (maxWidth >= 1100) return 4;
      if (maxWidth >= 820) return 3;
      if (maxWidth >= 560) return 2;
      return 1;
    }
    final isCompactMode = compact || _settingsController.gridDensity == GridDensity.compact;
    if (maxWidth >= 1100) return isCompactMode ? 6 : 5;
    if (maxWidth >= 820) return isCompactMode ? 5 : 4;
    if (maxWidth >= 560) return isCompactMode ? 4 : 3;
    return isCompactMode ? 3 : 2;
  }

  void _showCreateCollectionDialog() {
    final folderController = TextEditingController();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeAccent = theme.colorScheme.primary;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF111520) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.15)),
          ),
          title: Text(
            'New Wallpaper Folder',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1A202C),
              fontWeight: FontWeight.w800,
            ),
          ),
          content: TextField(
            controller: folderController,
            autofocus: true,
            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
            decoration: InputDecoration(
              hintText: 'e.g., Favorites Setup',
              hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.black38),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: activeAccent),
              onPressed: () async {
                final name = folderController.text.trim();
                if (name.isEmpty) return;
                final navigator = Navigator.of(dialogContext);
                await widget.controller.createCollection(name);
                if (!mounted) return;
                navigator.pop();
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleImportFromGallery() async {
    final imported = await widget.controller.importFromDeviceGallery();
    if (!mounted || imported == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Imported "${imported.title}" from device gallery'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    _openWallpaperDetail(
      imported,
      playlist: widget.controller.galleryWallpapers,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.controller, widget.themeController]),
      builder: (context, _) {
        final currentTheme = Theme.of(context);
        final currentIsDark = currentTheme.brightness == Brightness.dark;
        final currentAccent = currentTheme.colorScheme.primary;

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWideScreen = constraints.maxWidth >= 720;

            return Scaffold(
              backgroundColor: currentTheme.scaffoldBackgroundColor,
              appBar: AppBar(
                backgroundColor: currentTheme.scaffoldBackgroundColor,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                iconTheme: IconThemeData(
                  color: currentIsDark ? Colors.white : const Color(0xFF1A202C),
                ),
                title: Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[currentAccent, const Color(0xFF00E5FF)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_mosaic_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'N3R- WALLPAPERS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: currentIsDark ? Colors.white : const Color(0xFF1A202C),
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            '${widget.controller.offlineWallpapers.length} Offline • ${widget.controller.offlineCategories.length - 1} Curated Categories',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: currentIsDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                actions: <Widget>[
                  IconButton(
                    tooltip: 'Surprise Me (Random Wallpaper)',
                    onPressed: _handleSurpriseMe,
                    icon: const Icon(
                      Icons.casino_outlined,
                      color: Color(0xFFFF9F43),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Import from Gallery',
                    onPressed: _handleImportFromGallery,
                    icon: Icon(
                      Icons.add_photo_alternate_rounded,
                      color: currentAccent,
                    ),
                  ),
                ],
              ),
              floatingActionButton: _showBackToTop && (_selectedIndex == 0 || _selectedIndex == 2)
                  ? FloatingActionButton(
                      key: const ValueKey('back_to_top_fab'),
                      onPressed: _scrollToTop,
                      backgroundColor: currentAccent,
                      foregroundColor: Colors.white,
                      mini: true,
                      child: const Icon(Icons.arrow_upward_rounded),
                    )
                  : null,
              body: isWideScreen
                  ? Row(
                      children: <Widget>[
                        NavigationRail(
                          selectedIndex: _selectedIndex,
                          backgroundColor: currentIsDark ? const Color(0xFF0B0E17) : Colors.white,
                          indicatorColor: currentAccent.withValues(alpha: currentIsDark ? 0.25 : 0.18),
                          labelType: NavigationRailLabelType.all,
                          unselectedIconTheme: IconThemeData(
                            color: currentIsDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096),
                          ),
                          selectedIconTheme: IconThemeData(
                            color: currentAccent,
                          ),
                          unselectedLabelTextStyle: TextStyle(
                            color: currentIsDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096),
                            fontSize: 11,
                          ),
                          selectedLabelTextStyle: TextStyle(
                            color: currentAccent,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                          onDestinationSelected: (index) {
                            setState(() => _selectedIndex = index);
                          },
                          destinations: <NavigationRailDestination>[
                            NavigationRailDestination(
                              icon: const Icon(Icons.explore_outlined),
                              selectedIcon: Icon(
                                Icons.explore_rounded,
                                color: currentAccent,
                              ),
                              label: const Text('Explore'),
                            ),
                            NavigationRailDestination(
                              icon: const Icon(Icons.category_outlined),
                              selectedIcon: Icon(
                                Icons.category_rounded,
                                color: currentAccent,
                              ),
                              label: const Text('Categories'),
                            ),
                            NavigationRailDestination(
                              icon: const Icon(Icons.cloud_outlined),
                              selectedIcon: Icon(
                                Icons.cloud_rounded,
                                color: currentAccent,
                              ),
                              label: const Text('Cloud 4K'),
                            ),
                            NavigationRailDestination(
                              icon: const Icon(Icons.collections_bookmark_outlined),
                              selectedIcon: Icon(
                                Icons.collections_bookmark_rounded,
                                color: currentAccent,
                              ),
                              label: const Text('Collections'),
                            ),
                            NavigationRailDestination(
                              icon: const Icon(Icons.settings_outlined),
                              selectedIcon: Icon(
                                Icons.settings_rounded,
                                color: currentAccent,
                              ),
                              label: const Text('Settings'),
                            ),
                          ],
                        ),
                        VerticalDivider(
                          width: 1,
                          color: currentTheme.dividerColor.withValues(alpha: 0.12),
                        ),
                        Expanded(
                          child: _buildActiveTabBody(
                            constraints.maxWidth - 88,
                          ),
                        ),
                      ],
                    )
                  : _buildActiveTabBody(constraints.maxWidth),
              bottomNavigationBar: isWideScreen
                  ? null
                  : NavigationBar(
                      selectedIndex: _selectedIndex,
                      backgroundColor: currentIsDark ? const Color(0xFF0C101A) : Colors.white,
                      indicatorColor: currentAccent.withValues(alpha: currentIsDark ? 0.25 : 0.18),
                      onDestinationSelected: (index) {
                        setState(() => _selectedIndex = index);
                      },
                      destinations: <NavigationDestination>[
                        NavigationDestination(
                          icon: const Icon(Icons.explore_outlined),
                          selectedIcon: Icon(
                            Icons.explore_rounded,
                            color: currentAccent,
                          ),
                          label: 'Explore',
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.category_outlined),
                          selectedIcon: Icon(
                            Icons.category_rounded,
                            color: currentAccent,
                          ),
                          label: 'Categories',
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.cloud_outlined),
                          selectedIcon: Icon(
                            Icons.cloud_rounded,
                            color: currentAccent,
                          ),
                          label: 'Cloud 4K',
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.collections_bookmark_outlined),
                          selectedIcon: Icon(
                            Icons.collections_bookmark_rounded,
                            color: currentAccent,
                          ),
                          label: 'Collections',
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.settings_outlined),
                          selectedIcon: Icon(
                            Icons.settings_rounded,
                            color: currentAccent,
                          ),
                          label: 'Settings',
                        ),
                      ],
                    ),
            );
          },
        );
      },
    );
  }

  Widget _buildActiveTabBody(double availableWidth) {
    return IndexedStack(
      index: _selectedIndex,
      children: <Widget>[
        _buildExploreTab(availableWidth),
        CategoriesTab(
          controller: widget.controller,
          settingsController: _settingsController,
        ),
        _buildCloudTab(availableWidth),
        _buildCollectionsTab(),

        SettingsTab(
          themeController: widget.themeController,
          settingsController: _settingsController,
        ),
      ],
    );
  }

  Widget _buildExploreTab(double availableWidth) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeAccent = theme.colorScheme.primary;
    final cardColor = isDark ? const Color(0xFF111520) : Colors.white;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1A202C);
    final subtextColor = isDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096);

    final items = widget.controller.filteredOfflineWallpapers;
    final isCompact = widget.controller.compactGrid;
    final cols = _computeGridColumns(availableWidth, isCompact);
    final showSpotlight =
        widget.controller.searchQuery.trim().isEmpty &&
        widget.controller.spotlightWallpapers.isNotEmpty;

    return CustomScrollView(
      controller: _exploreScrollController,
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextField(
                  key: const Key('wallpaper_search_field'),
                  controller: _searchTextController,
                  onChanged: (val) {
                     widget.controller.setSelectedCategory(WallpaperCatalogService.catAll);
                     widget.controller.setSearchQuery(val);
                  },
                  style: TextStyle(color: primaryTextColor),
                  decoration: InputDecoration(
                    hintText:
                        'Search ${widget.controller.offlineWallpapers.length} wallpapers (anime, cars, quotes, nature...)',
                    hintStyle: TextStyle(
                      color: subtextColor,
                      fontSize: 13,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: activeAccent,
                    ),
                    suffixIcon: widget.controller.searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchTextController.clear();
                              widget.controller.setSearchQuery('');
                            },
                            icon: Icon(
                              Icons.clear_rounded,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          )
                        : null,
                    filled: true,
                    fillColor: cardColor,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: theme.dividerColor.withValues(alpha: 0.12)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: theme.dividerColor.withValues(alpha: 0.12)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: activeAccent, width: 1.6),
                    ),
                  ),
                ),
                if (showSpotlight) ...<Widget>[
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.nights_stay_rounded,
                        color: activeAccent,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Story-Mode & AMOLED Spotlight',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: primaryTextColor,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Negative Space',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark ? Colors.white.withValues(alpha: 0.45) : Colors.black45,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 156,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.controller.spotlightWallpapers.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final spot =
                            widget.controller.spotlightWallpapers[index];
                        return SizedBox(
                          width: 112,
                          child: WallpaperCard(
                            item: spot,
                            compact: true,
                            isFavorite: widget.controller.isFavorite(spot.id),
                            onTap: () => _openWallpaperDetail(
                              spot,
                              playlist: widget.controller.spotlightWallpapers,
                            ),
                            onToggleFavorite: () =>
                                widget.controller.toggleFavorite(spot.id),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.category_rounded,
                      color: activeAccent,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Browse Categories',
                        style: TextStyle(
                          color: primaryTextColor,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => setState(() => _selectedIndex = 1),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'View Hub',
                              style: TextStyle(
                                color: activeAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.arrow_forward_rounded, size: 13, color: activeAccent),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.controller.offlineCategories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = widget.controller.offlineCategories[index];
                      final isSelected = widget.controller.selectedCategory == cat;
                      final accent = WallpaperImageView.parseHexColor(
                        WallpaperCatalogService.accentForCategory(cat),
                      );
                      return ChoiceChip(
                        avatar: Icon(
                          HomeShellScreen.iconForCategory(cat),
                          size: 15,
                          color: isSelected ? Colors.white : accent,
                        ),
                        label: Text(cat),
                        selected: isSelected,
                        selectedColor: activeAccent,
                        backgroundColor: cardColor,
                        side: BorderSide(
                          color: isSelected ? activeAccent : theme.dividerColor.withValues(alpha: 0.15),
                        ),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : subtextColor,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 12,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            widget.controller.setSelectedCategory(cat);
                          }
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Explore Wallpapers',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: primaryTextColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${items.length} results',
                            style: TextStyle(
                              color: activeAccent,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Shuffle Feed',
                      onPressed: widget.controller.shuffleWallpapers,
                      icon: Icon(
                        Icons.shuffle_rounded,
                        size: 19,
                        color: widget.controller.isShuffled
                            ? activeAccent
                            : (isDark ? Colors.white70 : Colors.black54),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: isCompact ? '2-Column View' : '3-Column Compact View',
                      onPressed: widget.controller.toggleCompactGrid,
                      icon: Icon(
                        isCompact
                            ? Icons.grid_view_rounded
                            : Icons.apps_rounded,
                        size: 19,
                        color: isCompact
                            ? activeAccent
                            : (isDark ? Colors.white70 : Colors.black54),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.search_off_rounded,
                      color: isDark ? Colors.white38 : Colors.black26,
                      size: 42,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No wallpapers match your search filter.',
                      style: TextStyle(
                        color: primaryTextColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () {
                        _searchTextController.clear();
                        widget.controller.setSearchQuery('');
                        widget.controller.setSelectedCategory(
                          WallpaperCatalogService.catAll,
                        );
                      },
                      style: TextButton.styleFrom(foregroundColor: activeAccent),
                      child: const Text('Reset Filters'),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: isCompact ? 10 : 14,
                crossAxisSpacing: isCompact ? 10 : 14,
                childAspectRatio: 0.62,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = items[index];
                  return WallpaperCard(
                    item: item,
                    compact: isCompact,
                    isFavorite: widget.controller.isFavorite(item.id),
                    onTap: () => _openWallpaperDetail(item, playlist: items),
                    onToggleFavorite: () =>
                        widget.controller.toggleFavorite(item.id),
                  );
                },
                childCount: items.length,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCloudTab(double availableWidth) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeAccent = theme.colorScheme.primary;
    final cardColor = isDark ? const Color(0xFF111520) : Colors.white;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1A202C);
    final subtextColor = isDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096);

    final topics = widget.controller.cloudTopics;
    final selectedTopic = widget.controller.selectedCloudTopic;
    final cloudItems = widget.controller.filteredCloudWallpapers;
    final cols = _computeGridColumns(
      availableWidth,
      widget.controller.compactGrid,
    );

    return CustomScrollView(
      controller: _cloudScrollController,
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? const <Color>[Color(0xFF151931), Color(0xFF0B1922)]
                          : <Color>[activeAccent.withValues(alpha: 0.14), activeAccent.withValues(alpha: 0.05)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? Colors.white12 : activeAccent.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.bolt_rounded,
                        color: activeAccent,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Cloud 4K Ultra HD Stream',
                              style: TextStyle(
                                color: primaryTextColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Curated online 4K drops with live Lock/Home screen preview.',
                              style: TextStyle(
                                color: subtextColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: topics.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final topic = topics[index];
                      final isSelected = topic == selectedTopic;
                      return ChoiceChip(
                        showCheckmark: false,
                        label: Text(topic),
                        selected: isSelected,
                        onSelected: (_) =>
                            widget.controller.setSelectedCloudTopic(topic),
                        selectedColor: activeAccent,
                        backgroundColor: cardColor,
                        side: BorderSide(
                          color: isSelected ? activeAccent : theme.dividerColor.withValues(alpha: 0.15),
                        ),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : subtextColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.62,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = cloudItems[index];
                return WallpaperCard(
                  item: item,
                  isFavorite: widget.controller.isFavorite(item.id),
                  onTap: () => _openWallpaperDetail(
                    item,
                    playlist: cloudItems,
                  ),
                  onToggleFavorite: () =>
                      widget.controller.toggleFavorite(item.id),
                );
              },
              childCount: cloudItems.length,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCollectionsTab() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeAccent = theme.colorScheme.primary;
    final cardColor = isDark ? const Color(0xFF111520) : Colors.white;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1A202C);
    final subtextColor = isDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096);

    final favorites = widget.controller.favoriteWallpapers;
    final collections = widget.controller.collections;
    final galleryItems = widget.controller.galleryWallpapers;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: activeAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _showCreateCollectionDialog,
                    icon: const Icon(Icons.create_new_folder_rounded, size: 18),
                    label: const Text('+ New Folder'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: activeAccent,
                      side: BorderSide(color: activeAccent),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _handleImportFromGallery,
                    icon: const Icon(Icons.photo_library_rounded, size: 18),
                    label: const Text('Import Gallery'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Favorites (${favorites.length})',
              style: TextStyle(
                color: primaryTextColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            if (favorites.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.dividerColor.withValues(alpha: 0.12)),
                ),
                child: Text(
                  'Tap the heart icon on any offline or cloud wallpaper to pin it here.',
                  style: TextStyle(color: subtextColor, fontSize: 13),
                ),
              )
            else
              SizedBox(
                height: 210,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: favorites.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final item = favorites[index];
                    return SizedBox(
                      width: 136,
                      child: WallpaperCard(
                        item: item,
                        isFavorite: true,
                        onTap: () => _openWallpaperDetail(
                          item,
                          playlist: favorites,
                        ),
                        onToggleFavorite: () =>
                            widget.controller.toggleFavorite(item.id),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 24),
            Text(
              'Custom Collections (${collections.length})',
              style: TextStyle(
                color: primaryTextColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ...collections.map(_buildCollectionCard),
            const SizedBox(height: 24),
            Text(
              'Imported from Device Gallery (${galleryItems.length})',
              style: TextStyle(
                color: primaryTextColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            if (galleryItems.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.dividerColor.withValues(alpha: 0.12)),
                ),
                child: Text(
                  'Use "Import Gallery" to test your own photos with the Lock/Home Screen mockup overlays.',
                  style: TextStyle(color: subtextColor, fontSize: 13),
                ),
              )
            else
              SizedBox(
                height: 210,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: galleryItems.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final item = galleryItems[index];
                    return SizedBox(
                      width: 136,
                      child: WallpaperCard(
                        item: item,
                        isFavorite: widget.controller.isFavorite(item.id),
                        onTap: () => _openWallpaperDetail(
                          item,
                          playlist: galleryItems,
                        ),
                        onToggleFavorite: () =>
                            widget.controller.toggleFavorite(item.id),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollectionCard(CustomCollection collection) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeAccent = theme.colorScheme.primary;
    final cardColor = isDark ? const Color(0xFF111520) : Colors.white;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1A202C);
    final subtextColor = isDark ? const Color(0xFFA0AAB8) : const Color(0xFF718096);

    final items = widget.controller.wallpapersForCollection(collection);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.folder_special_rounded,
                color: activeAccent,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  collection.name,
                  style: TextStyle(
                    color: primaryTextColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              Text(
                '${items.length} items',
                style: TextStyle(color: subtextColor, fontSize: 12),
              ),
              if (collection.name != 'AMOLED Setup') ...<Widget>[
                const SizedBox(width: 4),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Delete Folder',
                  onPressed: () {
                    widget.controller.deleteCollection(collection.name);
                  },
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: isDark ? Colors.white54 : Colors.black45,
                    size: 18,
                  ),
                ),
              ],
            ],
          ),
          if (items.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return SizedBox(
                    width: 100,
                    child: WallpaperCard(
                      item: item,
                      compact: true,
                      isFavorite: widget.controller.isFavorite(item.id),
                      onTap: () => _openWallpaperDetail(
                        item,
                        playlist: items,
                      ),
                      onToggleFavorite: () =>
                          widget.controller.toggleFavorite(item.id),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
