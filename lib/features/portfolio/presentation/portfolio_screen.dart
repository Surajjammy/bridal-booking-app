import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makeup_booking_app/core/widgets/async_states.dart';
import 'package:makeup_booking_app/features/artist/presentation/provider/artist_provider.dart';

import 'portfolio_viewer_screen.dart';
import 'widgets/portfolio_tile.dart';

class PortfolioScreen extends ConsumerWidget {
  final String artistId;

  const PortfolioScreen({super.key, required this.artistId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portfolioAsync = ref.watch(portfolioProvider(artistId));

    return Scaffold(
      appBar: AppBar(title: const Text('Portfolio')),
      body: portfolioAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              message: 'No work added yet.',
              icon: Icons.photo_library_outlined,
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.7,
            ),
            itemBuilder: (context, index) => PortfolioTile(
              artistId: artistId,
              item: items[index],
              onTap: () => openPortfolioViewer(
                context,
                artistId: artistId,
                items: items,
                initialIndex: index,
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => ErrorRetry(
          onRetry: () => ref.invalidate(portfolioProvider(artistId)),
        ),
      ),
    );
  }
}
