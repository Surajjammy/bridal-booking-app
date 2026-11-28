import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makeup_booking_app/core/utils/formatters.dart';
import 'package:makeup_booking_app/core/widgets/confirm_dialog.dart';
import 'package:makeup_booking_app/features/booking/domain/booking.dart';
import 'package:makeup_booking_app/features/booking/domain/booking_transitions.dart';
import 'package:makeup_booking_app/utils/color_resource.dart';

import '../provider/artist_booking_providers.dart';

/// The buttons that are valid for a booking right now. Declining and
/// cancelling ask first, because they free the time for other customers.
class ArtistBookingActions extends ConsumerWidget {
  final Booking booking;
  final List<BookingStatus> actions;

  const ArtistBookingActions({
    super.key,
    required this.booking,
    required this.actions,
  });

  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    BookingStatus to,
  ) async {
    final messenger = ScaffoldMessenger.of(context);

    if (BookingTransitions.freesCalendar(to)) {
      final confirmed = await showConfirmDialog(
        context,
        title: to == BookingStatus.declined
            ? 'Decline this request?'
            : 'Cancel this booking?',
        message: 'This frees your time on ${formatDate(booking.startAt)}, '
            '${formatTime(booking.startAt)} – '
            '${formatTime(booking.blockedUntil)}. The customer will see it as '
            '${to.name}.',
        confirmLabel:
            to == BookingStatus.declined ? 'Decline' : 'Cancel booking',
        destructive: true,
      );
      if (!confirmed || !context.mounted) return;
    }

    final ok = await ref
        .read(artistBookingControllerProvider.notifier)
        .changeStatus(booking, to);

    final error = ref.read(artistBookingControllerProvider).error;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Booking ${_pastTense(to)}'
              : error is Exception
                  ? error.toString()
                  : "Couldn't update the booking. Please try again.",
        ),
      ),
    );
  }

  static String _pastTense(BookingStatus status) => switch (status) {
        BookingStatus.confirmed => 'confirmed',
        BookingStatus.declined => 'declined',
        BookingStatus.cancelled => 'cancelled',
        BookingStatus.completed => 'marked as completed',
        BookingStatus.requested => 'updated',
      };

  static String _label(BookingStatus status) => switch (status) {
        BookingStatus.confirmed => 'Confirm',
        BookingStatus.declined => 'Decline',
        BookingStatus.cancelled => 'Cancel booking',
        BookingStatus.completed => 'Mark completed',
        BookingStatus.requested => '',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(artistBookingControllerProvider).isLoading;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final action in actions)
          action == BookingStatus.confirmed
              ? FilledButton(
                  onPressed: busy ? null : () => _change(context, ref, action),
                  child: Text(_label(action)),
                )
              : OutlinedButton(
                  style: BookingTransitions.freesCalendar(action)
                      ? OutlinedButton.styleFrom(
                          foregroundColor: ColorResource.colorRoseGoldCTA,
                        )
                      : null,
                  onPressed: busy ? null : () => _change(context, ref, action),
                  child: Text(_label(action)),
                ),
      ],
    );
  }
}
