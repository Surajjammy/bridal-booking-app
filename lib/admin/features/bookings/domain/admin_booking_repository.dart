import 'package:makeup_booking_app/features/booking/domain/booking.dart';

export 'package:makeup_booking_app/features/booking/domain/booking.dart'
    show BookingChangedException;

abstract class AdminBookingRepository {
  /// The most recent bookings, newest first, kept live.
  Stream<List<Booking>> watchBookings();

  /// Moves [booking] to [to] if the rules allow it. Declining or cancelling
  /// also frees the artist's calendar, in the same step. Throws
  /// [BookingChangedException] if the booking is no longer in the state the
  /// admin saw.
  Future<void> changeStatus(Booking booking, BookingStatus to);

  /// The customer's phone number from their profile, or null if unknown.
  Future<String?> getCustomerPhone(String userId);
}
