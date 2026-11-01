import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:makeup_booking_app/core/constants/firestore_paths.dart';
import 'package:makeup_booking_app/features/booking/data/booking_status_updater.dart';
import 'package:makeup_booking_app/features/booking/data/model/booking_model.dart';
import 'package:makeup_booking_app/features/booking/domain/booking.dart';

import '../domain/admin_booking_repository.dart';

class FirestoreAdminBookingRepository implements AdminBookingRepository {
  /// More than a pilot will ever have; keeps the screen quick. Paging comes
  /// when volume needs it.
  static const int _listLimit = 300;

  final FirebaseFirestore _firestore;
  final BookingStatusUpdater _statusUpdater;

  FirestoreAdminBookingRepository(this._firestore)
      : _statusUpdater = BookingStatusUpdater(_firestore);

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection(FirestorePaths.bookings);

  @override
  Stream<List<Booking>> watchBookings() {
    return _bookings
        .orderBy('startAt', descending: true)
        .limit(_listLimit)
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
  Future<String?> getCustomerPhone(String userId) async {
    if (userId.isEmpty) return null;
    final doc =
        await _firestore.collection(FirestorePaths.users).doc(userId).get();
    final phone = doc.data()?['phone'];
    return phone is String && phone.isNotEmpty ? phone : null;
  }
}
