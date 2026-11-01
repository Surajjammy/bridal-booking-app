import 'package:makeup_booking_app/features/booking/domain/booking.dart';

/// An artist's bookings sorted into the three things they care about.
class ArtistBookingGroups {
  /// How many finished bookings the screen lists; older ones are not shown.
  static const int pastLimit = 10;

  /// Requests waiting for a reply, and confirmed bookings that have taken
  /// place and are waiting to be marked completed. Soonest first.
  final List<Booking> needsAction;

  /// Confirmed bookings still to come. Soonest first.
  final List<Booking> upcoming;

  /// Declined, cancelled and completed bookings. Latest first, capped.
  final List<Booking> past;

  const ArtistBookingGroups({
    required this.needsAction,
    required this.upcoming,
    required this.past,
  });

  static const empty = ArtistBookingGroups(
    needsAction: [],
    upcoming: [],
    past: [],
  );

  bool get isEmpty => needsAction.isEmpty && upcoming.isEmpty && past.isEmpty;

  factory ArtistBookingGroups.from(List<Booking> bookings, DateTime now) {
    final needsAction = <Booking>[];
    final upcoming = <Booking>[];
    final past = <Booking>[];

    for (final booking in bookings) {
      switch (booking.status) {
        case BookingStatus.requested:
          needsAction.add(booking);
        case BookingStatus.confirmed:
          (now.isBefore(booking.endAt) ? upcoming : needsAction).add(booking);
        case BookingStatus.declined:
        case BookingStatus.cancelled:
        case BookingStatus.completed:
          past.add(booking);
      }
    }

    int soonest(Booking a, Booking b) => a.startAt.compareTo(b.startAt);
    needsAction.sort(soonest);
    upcoming.sort(soonest);
    past.sort((a, b) => b.startAt.compareTo(a.startAt));

    return ArtistBookingGroups(
      needsAction: needsAction,
      upcoming: upcoming,
      past: past.take(pastLimit).toList(),
    );
  }
}
