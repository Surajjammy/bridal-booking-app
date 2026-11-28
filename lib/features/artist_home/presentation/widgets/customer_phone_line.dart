import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makeup_booking_app/features/booking/domain/booking.dart';
import 'package:makeup_booking_app/utils/color_resource.dart';

import '../provider/artist_booking_providers.dart';

/// The customer's number. Shown only once the booking is confirmed: before
/// that the artist sees a note saying so, and the rules refuse the read too.
class CustomerPhoneLine extends ConsumerWidget {
  final Booking booking;

  const CustomerPhoneLine({super.key, required this.booking});

  bool get _visible =>
      booking.status == BookingStatus.confirmed ||
      booking.status == BookingStatus.completed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (booking.status == BookingStatus.declined ||
        booking.status == BookingStatus.cancelled) {
      return const SizedBox.shrink();
    }

    final String text;
    final IconData icon;
    if (!_visible) {
      text = "Customer's phone is shared once you confirm";
      icon = Icons.lock_outline;
    } else {
      icon = Icons.phone_outlined;
      text = ref.watch(customerContactProvider(booking.id)).when(
            data: (contact) => contact?.phone ?? 'Customer phone not available',
            loading: () => 'Loading phone…',
            error: (_, __) => 'Customer phone not available',
          );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: ColorResource.colorPrimaryAccent),
          const SizedBox(width: 8),
          Expanded(
            child: SelectableText(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
