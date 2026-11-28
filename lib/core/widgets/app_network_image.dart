import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a photo from the network, or one bundled with the app.
///
/// An http(s) URL loads from the network with a neutral placeholder. A path
/// starting with `assets/` loads from the app bundle, which is how demo photos
/// ship before cloud storage is set up. Anything else (e.g. legacy asset names
/// left in old Firestore documents) shows the placeholder instead of crashing.
class AppNetworkImage extends StatelessWidget {
  static const String _bundlePrefix = 'assets/';

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (url.startsWith(_bundlePrefix)) {
      return Image.asset(
        url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _Placeholder(width, height),
      );
    }

    if (!url.startsWith('http')) return _Placeholder(width, height);

    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      placeholder: (_, __) => _Placeholder(width, height),
      errorWidget: (_, __, ___) => _Placeholder(width, height),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final double? width;
  final double? height;

  const _Placeholder(this.width, this.height);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: width,
      height: height,
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.person_outline,
        color: scheme.onSurface.withValues(alpha: 0.35),
        size: 32,
      ),
    );
  }
}
