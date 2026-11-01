import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:makeup_booking_app/core/constants/firestore_paths.dart';
import 'package:makeup_booking_app/core/utils/formatters.dart';

import '../domain/booking.dart';
import '../domain/slot_math.dart';
import 'booking_slots.dart';
import 'model/booking_fields.dart';
import 'model/booking_model.dart';
import 'model/customer_contact_model.dart';

class BookingRepository {
  final FirebaseFirestore _firestore;
  final BookingSlots _slots;

  BookingRepository(this._firestore) : _slots = BookingSlots(_firestore);

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection(FirestorePaths.bookings);

  /// The customer's bookings, newest first. Sorted here rather than in the
  /// query so no composite Firestore index is needed.
  Stream<List<Booking>> watchUserBookings(String userId) {
    return _bookings
        .where(BookingFields.userId, isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final bookings = snapshot.docs.map(BookingModel.fromDoc).toList()
        ..sort((a, b) => b.startAt.compareTo(a.startAt));
      return bookings;
    });
  }

  /// Marks the booking cancelled and frees every step it locked, atomically.
  Future<void> cancelBooking(Booking booking) {
    final batch = _firestore.batch();

    batch.update(_bookings.doc(booking.id), {
      BookingFields.status: BookingStatus.cancelled.name,
    });
    for (final lock in _slots.refsForBooking(booking)) {
      batch.delete(lock);
    }
    return batch.commit();
  }

  /// Calendar steps already taken for [artistId] on [day].
  Future<Set<DateTime>> getBookedSlots(String artistId, DateTime day) async {
    final snapshot = await _slots.collection
        .where(SlotFields.artistId, isEqualTo: artistId)
        .where(SlotFields.dateKey, isEqualTo: dateKey(day))
        .get();

    return snapshot.docs
        .map((doc) => (doc.data()[SlotFields.startAt] as Timestamp).toDate())
        .toSet();
  }

  /// Creates a `requested` booking and locks every calendar step it needs in
  /// one transaction, so two customers can never overlap on the same artist.
  Future<String> createBooking(BookingRequest request) async {
    final quote = request.quote;
    final artist = quote.artist;
    final steps = SlotMath.lockSteps(request.startAt, quote.blockedMinutes);
    final lockRefs = _slots.refsFor(
      artist.id,
      request.startAt,
      quote.blockedMinutes,
    );
    final bookingRef = _bookings.doc();

    await _firestore.runTransaction((tx) async {
      // All reads come before any write.
      for (final ref in lockRefs) {
        if ((await tx.get(ref)).exists) throw const SlotUnavailableException();
      }

      for (var i = 0; i < steps.length; i++) {
        tx.set(lockRefs[i], {
          SlotFields.artistId: artist.id,
          SlotFields.bookingId: bookingRef.id,
          SlotFields.userId: request.userId,
          SlotFields.dateKey: dateKey(steps[i]),
          SlotFields.startAt: Timestamp.fromDate(steps[i]),
        });
      }

      tx.set(bookingRef, BookingModel.toCreateMap(request));
      tx.set(
        bookingRef
            .collection(FirestorePaths.bookingContact)
            .doc(FirestorePaths.customerContactDoc),
        CustomerContactModel.toCreateMap(
          userId: request.userId,
          phone: request.customerPhone,
        ),
      );
    });

    return bookingRef.id;
  }
}
