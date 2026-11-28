import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makeup_booking_app/core/widgets/async_states.dart';

import '../provider/managed_artists_provider.dart';
import 'managed_artist_card.dart';

/// The signed-in artist's profile cards, with loading, error and empty states.
class ManagedArtistsSection extends ConsumerWidget {
  const ManagedArtistsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artists = ref.watch(managedArtistsProvider);

    return artists.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => ErrorRetry(
        onRetry: () => ref.invalidate(managedArtistsProvider),
      ),
      data: (artists) {
        if (artists.isEmpty) {
          return const EmptyState(
            icon: Icons.person_off_outlined,
            message: 'No artist profile is linked to this number yet. '
                'Please contact support.',
          );
        }
        return Column(
          children: [
            for (final artist in artists) ...[
              ManagedArtistCard(artist: artist),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}
