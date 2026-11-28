import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makeup_booking_app/core/widgets/async_states.dart';
import 'package:makeup_booking_app/utils/color_resource.dart';

import 'package:makeup_booking_app/features/booking/domain/booking.dart';

import '../../domain/artist_booking_groups.dart';
import '../provider/artist_booking_providers.dart';
import 'artist_booking_card.dart';

/// The artist's bookings, grouped by what needs doing.
class BookingRequestsSection extends ConsumerWidget {
  const BookingRequestsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(artistBookingGroupsProvider);

    return groups.when(
      skipLoadingOnReload: true,
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => ErrorRetry(
        message: "We couldn't load your bookings.",
        onRetry: () => ref.invalidate(artistBookingsProvider),
      ),
      data: (data) {
        if (data.isEmpty) {
          return const EmptyState(
            icon: Icons.event_note_outlined,
            message: 'No bookings yet. Requests will appear here.',
          );
        }
        return _Groups(groups: data);
      },
    );
  }
}

class _Groups extends StatelessWidget {
  final ArtistBookingGroups groups;

  const _Groups({required this.groups});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BookingGroup(title: 'Needs your reply', bookings: groups.needsAction),
        _BookingGroup(title: 'Upcoming', bookings: groups.upcoming),
        _BookingGroup(title: 'Past', bookings: groups.past),
      ],
    );
  }
}

class _BookingGroup extends StatelessWidget {
  final String title;
  final List<Booking> bookings;

  const _BookingGroup({required this.title, required this.bookings});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Text(
            '$title (${bookings.length})',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: ColorResource.colorPrimaryAccent,
                ),
          ),
        ),
        for (final booking in bookings)
          ArtistBookingCard(key: ValueKey(booking.id), booking: booking),
      ],
    );
  }
}
