import 'package:material_ui/material_ui.dart';
import 'package:makeup_booking_app/core/widgets/app_network_image.dart';
import 'package:makeup_booking_app/features/artist/domain/entity/artist.dart';
import 'package:makeup_booking_app/utils/app_text_styles.dart';
import 'package:makeup_booking_app/utils/color_resource.dart';

/// An artist's own profile at a glance: photo, name, city, and whether
/// customers can currently find them.
class ManagedArtistCard extends StatelessWidget {
  final Artist artist;

  const ManagedArtistCard({super.key, required this.artist});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ColorResource.colorCards,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child:
                  AppNetworkImage(url: artist.imageUrl, width: 76, height: 76),
            ),
            const SizedBox(width: 14),
            Expanded(child: _Details(artist: artist)),
          ],
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  final Artist artist;

  const _Details({required this.artist});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          artist.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.artistName,
        ),
        if (artist.city.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            artist.city,
            style: AppTextStyles.body.copyWith(
              color: ColorResource.colorSoftText.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
        ],
        const SizedBox(height: 8),
        _VisibilityChip(isVisible: artist.isActive),
      ],
    );
  }
}

class _VisibilityChip extends StatelessWidget {
  final bool isVisible;

  const _VisibilityChip({required this.isVisible});

  @override
  Widget build(BuildContext context) {
    final color =
        isVisible ? ColorResource.colorPrimaryAccent : Colors.orangeAccent;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 6),
        Text(
          isVisible ? 'Visible to customers' : 'Hidden from customers',
          style: TextStyle(color: color, fontSize: 12),
        ),
      ],
    );
  }
}
