import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makeup_booking_app/core/providers/clock_provider.dart';
import 'package:makeup_booking_app/core/utils/formatters.dart';
import 'package:makeup_booking_app/features/artist/domain/entity/artist.dart';
import 'package:makeup_booking_app/features/booking/domain/booking.dart';
import 'package:makeup_booking_app/features/booking/domain/booking_transitions.dart';
import 'package:makeup_booking_app/utils/color_resource.dart';

import 'artist_booking_actions.dart';
import 'artist_booking_status_chip.dart';
import 'customer_phone_line.dart';

/// One booking: what the artist needs to decide, and what they can do now.
class ArtistBookingCard extends ConsumerWidget {
  final Booking booking;

  const ArtistBookingCard({super.key, required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final actions = BookingTransitions.nextActions(booking, now);
    final text = Theme.of(context).textTheme;

    return Card(
      color: ColorResource.colorCards,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.serviceName,
                    style: text.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                ArtistBookingStatusChip(status: booking.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(booking.artistName, style: text.bodySmall),
            const SizedBox(height: 12),
            _DetailLine(
              icon: Icons.schedule,
              text: '${formatDate(booking.startAt)} · '
                  '${formatTime(booking.startAt)} – ${formatTime(booking.endAt)}',
            ),
            _DetailLine(
              icon: booking.mode == ServiceMode.home
                  ? Icons.home_outlined
                  : Icons.storefront_outlined,
              text: _where(booking),
            ),
            _DetailLine(
              icon: Icons.payments_outlined,
              text: formatRupees(booking.amount),
            ),
            CustomerPhoneLine(booking: booking),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              ArtistBookingActions(booking: booking, actions: actions),
            ],
          ],
        ),
      ),
    );
  }

  static String _where(Booking booking) {
    final address = booking.address ?? '';
    return booking.mode == ServiceMode.home && address.isNotEmpty
        ? '${booking.mode.label} · $address'
        : booking.mode.label;
  }
}

class _DetailLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _DetailLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: ColorResource.colorPrimaryAccent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
