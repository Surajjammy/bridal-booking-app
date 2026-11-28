import 'package:material_ui/material_ui.dart';
import 'package:makeup_booking_app/core/widgets/app_network_image.dart';

import '../../domain/portfolio_entity.dart';
import '../portfolio_hero.dart';

/// One photo in the portfolio grid, with its title over a fade. Only the photo
/// travels with the hero animation; the text stays behind.
class PortfolioTile extends StatelessWidget {
  final String artistId;
  final PortfolioEntity item;
  final VoidCallback onTap;

  const PortfolioTile({
    super.key,
    required this.artistId,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: PortfolioHero.tag(artistId, item.id),
              child: AppNetworkImage(url: item.imageUrl),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.8),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    item.category,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
