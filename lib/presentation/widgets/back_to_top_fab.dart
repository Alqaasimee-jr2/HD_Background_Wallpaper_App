import 'package:flutter/material.dart';
import '../../domain/models/wallpaper_settings_models.dart';

class BackToTopFab extends StatefulWidget {
  const BackToTopFab({
    super.key,
    required this.scrollController,
    this.threshold = kBackToTopThreshold,
    this.heroTag,
  });

  final ScrollController scrollController;
  final double threshold;
  final Object? heroTag;

  @override
  State<BackToTopFab> createState() => _BackToTopFabState();
}

class _BackToTopFabState extends State<BackToTopFab> {
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant BackToTopFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_onScroll);
      widget.scrollController.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (!widget.scrollController.hasClients) return;
    final shouldShow = widget.scrollController.offset > widget.threshold;
    if (shouldShow != _isVisible) {
      setState(() => _isVisible = shouldShow);
    }
  }

  void _scrollToTop() {
    if (!widget.scrollController.hasClients) return;
    widget.scrollController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return AnimatedScale(
      scale: _isVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutBack,
      child: AnimatedOpacity(
        opacity: _isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: FloatingActionButton(
          key: const ValueKey('back_to_top_fab'),
          heroTag: widget.heroTag,
          onPressed: _isVisible ? _scrollToTop : null,
          mini: true,
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.arrow_upward_rounded, size: 20),
        ),
      ),
    );
  }
}
