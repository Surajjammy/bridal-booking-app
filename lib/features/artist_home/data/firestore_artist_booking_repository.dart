import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:makeup_booking_app/core/constants/firestore_paths.dart';
import 'package:makeup_booking_app/features/booking/data/booking_status_updater.dart';
import 'package:makeup_booking_app/features/booking/data/model/booking_fields.dart';
import 'package:makeup_booking_app/features/booking/data/model/booking_model.dart';
import 'package:makeup_booking_app/features/booking/data/model/customer_contact_model.dart';
import 'package:makeup_booking_app/features/booking/domain/booking.dart';
import 'package:makeup_booking_app/features/booking/domain/customer_contact.dart';

import '../domain/artist_booking_repository.dart';

class FirestoreArtistBookingRepository implements ArtistBookingRepository {
  /// Firestore allows at most 30 values in a `whereIn`.
  static const int _maxArtists = 30;

  final FirebaseFirestore _firestore;
  final BookingStatusUpdater _statusUpdater;

  FirestoreArtistBookingRepository(this._firestore)
      : _statusUpdater = BookingStatusUpdater(_firestore);

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection(FirestorePaths.bookings);

  @override
  Stream<List<Booking>> watchBookings(List<String> artistIds) {
    if (artistIds.isEmpty) return Stream.value(const []);

    return _bookings
        .where(
          BookingFields.artistId,
          whereIn: artistIds.take(_maxArtists).toList(),
        )
        .snapshots()
        .map((snapshot) {
      final bookings = <Booking>[];
      for (final doc in snapshot.docs) {
        try {
          bookings.add(BookingModel.fromDoc(doc));
        } catch (error) {
          // One malformed document must not hide every other booking.
          debugPrint('Skipping unreadable booking ${doc.id}: $error');
        }
      }
      return bookings;
    });
  }

  @override
  Future<void> changeStatus(Booking booking, BookingStatus to) =>
      _statusUpdater.changeStatus(booking, to);

  @override
  Future<CustomerContact?> getCustomerContact(String bookingId) async {
    final doc = await _bookings
        .doc(bookingId)
        .collection(FirestorePaths.bookingContact)
        .doc(FirestorePaths.customerContactDoc)
        .get();
    final data = doc.data();
    if (data == null) return null;

    final contact = CustomerContactModel.fromMap(data);
    return contact.hasPhone ? contact : null;
  }
}
