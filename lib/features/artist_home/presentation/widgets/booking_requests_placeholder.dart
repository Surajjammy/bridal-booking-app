import 'package:flutter/material.dart';
import 'package:makeup_booking_app/core/widgets/async_states.dart';

/// Stands where booking requests will appear once artists can act on them.
class BookingRequestsPlaceholder extends StatelessWidget {
  const BookingRequestsPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.event_note_outlined,
      message: 'Booking requests will appear here.',
    );
  }
}
