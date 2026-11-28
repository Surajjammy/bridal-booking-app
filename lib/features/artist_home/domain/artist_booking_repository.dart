import 'package:makeup_booking_app/features/booking/domain/booking.dart';
import 'package:makeup_booking_app/features/booking/domain/customer_contact.dart';

/// What an artist can read and do with the bookings made with them.
abstract class ArtistBookingRepository {
  /// Bookings for any of [artistIds], kept live. Sorting is up to the caller.
  Stream<List<Booking>> watchBookings(List<String> artistIds);

  /// Moves [booking] to [to] if the rules allow it. Declining or cancelling
  /// also frees the calendar. Throws [BookingChangedException] if the booking
  /// is no longer in the state the artist saw.
  Future<void> changeStatus(Booking booking, BookingStatus to);

  /// How to reach the customer, or null when the artist may not see it yet
  /// (the booking is not confirmed) or it was never stored.
  Future<CustomerContact?> getCustomerContact(String bookingId);
}
