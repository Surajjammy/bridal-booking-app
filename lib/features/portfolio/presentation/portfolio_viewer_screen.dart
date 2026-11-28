import 'package:material_ui/material_ui.dart';
import 'package:makeup_booking_app/core/widgets/app_network_image.dart';

import '../domain/portfolio_entity.dart';
import 'portfolio_hero.dart';
import 'widgets/portfolio_caption.dart';

/// Opens the full-screen viewer on [items], starting at [initialIndex]. The
/// photo grows out of the thumbnail that was tapped.
Future<void> openPortfolioViewer(
  BuildContext context, {
  required String artistId,
  required List<PortfolioEntity> items,
  required int initialIndex,
}) {
  return Navigator.push(
    context,
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => PortfolioViewerScreen(
        artistId: artistId,
        items: items,
        initialIndex: initialIndex,
      ),
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

/// One photo at a time on black: pinch to zoom, swipe for the next photo.
class PortfolioViewerScreen extends StatefulWidget {
  final String artistId;
  final List<PortfolioEntity> items;
  final int initialIndex;

  const PortfolioViewerScreen({
    super.key,
    required this.artistId,
    required this.items,
    required this.initialIndex,
  });

  @override
  State<PortfolioViewerScreen> createState() => _PortfolioViewerScreenState();
}

class _PortfolioViewerScreenState extends State<PortfolioViewerScreen> {
  late final PageController _controller =
      PageController(initialPage: widget.initialIndex);

  // Only the caption follows the page, so swiping rebuilds just that part.
  late final ValueNotifier<int> _page = ValueNotifier(widget.initialIndex);

  /// While a photo is zoomed in, dragging pans it instead of changing page.
  bool _zoomed = false;

  @override
  void dispose() {
    _controller.dispose();
    _page.dispose();
    super.dispose();
  }

  void _setZoomed(bool zoomed) {
    if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.items.length,
            physics: _zoomed
                ? const NeverScrollableScrollPhysics()
                : const PageScrollPhysics(),
            onPageChanged: (index) {
              _page.value = index;
              _setZoomed(false);
            },
            itemBuilder: (context, index) => _ZoomablePhoto(
              heroTag: PortfolioHero.tag(widget.artistId, widget.items[index].id),
              url: widget.items[index].imageUrl,
              onZoomChanged: _setZoomed,
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ValueListenableBuilder<int>(
              valueListenable: _page,
              builder: (context, index, _) => PortfolioCaption(
                item: widget.items[index],
                position: index + 1,
                total: widget.items.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A photo that can be pinched larger. It reports whether it is zoomed so the
/// pager can stop stealing the drag.
class _ZoomablePhoto extends StatefulWidget {
  static const double _maxScale = 4;

  final Object heroTag;
  final String url;
  final ValueChanged<bool> onZoomChanged;

  const _ZoomablePhoto({
    required this.heroTag,
    required this.url,
    required this.onZoomChanged,
  });

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  final _transform = TransformationController();

  @override
  void initState() {
    super.initState();
    _transform.addListener(_reportZoom);
  }

  @override
  void dispose() {
    _transform.removeListener(_reportZoom);
    _transform.dispose();
    super.dispose();
  }

  void _reportZoom() {
    widget.onZoomChanged(_transform.value.getMaxScaleOnAxis() > 1.01);
  }

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      transformationController: _transform,
      maxScale: _ZoomablePhoto._maxScale,
      child: Center(
        child: Hero(
          tag: widget.heroTag,
          child: AppNetworkImage(url: widget.url, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
