import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:makeup_booking_app/core/constants/firestore_paths.dart';

import '../domain/booking.dart';
import '../domain/booking_transitions.dart';
import 'booking_slots.dart';
import 'model/booking_fields.dart';

/// Moves a booking to its next status. The admin panel and the artist screens
/// both go through here, so the rulebook and the calendar release exist once.
class BookingStatusUpdater {
  final FirebaseFirestore _firestore;
  final BookingSlots _slots;

  BookingStatusUpdater(this._firestore) : _slots = BookingSlots(_firestore);

  /// Moves [booking] to [to] if [BookingTransitions] allows it. Declining or
  /// cancelling also frees the artist's calendar, in the same step. Throws
  /// [BookingChangedException] if the booking is no longer in the state the
  /// caller saw.
  Future<void> changeStatus(Booking booking, BookingStatus to) async {
    if (!BookingTransitions.isAllowed(booking, to, DateTime.now())) {
      throw StateError(
        'A ${booking.status.name} booking cannot become ${to.name}.',
      );
    }

    final ref =
        _firestore.collection(FirestorePaths.bookings).doc(booking.id);

    await _firestore.runTransaction((tx) async {
      // Reads first: is the booking still as the caller saw it?
      final current = (await tx.get(ref)).data()?[BookingFields.status];
      if (current != booking.status.name) throw const BookingChangedException();

      tx.update(ref, {BookingFields.status: to.name});

      if (BookingTransitions.freesCalendar(to)) {
        for (final lock in _slots.refsForBooking(booking)) {
          tx.delete(lock);
        }
      }
    });
  }
}
