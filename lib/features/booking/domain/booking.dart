import 'package:makeup_booking_app/features/artist/domain/entity/artist.dart';

import 'booking_quote.dart';

/// requested -> confirmed | declined (by artist); requested/confirmed ->
/// cancelled (by customer or artist); confirmed -> completed (after service).
enum BookingStatus { requested, confirmed, declined, cancelled, completed }

class Booking {
  final String id;

  /// The customer who made the booking.
  final String userId;
  final String artistId;
  final String artistName;

  /// Short label such as "Bridal makeup + 2 add-ons".
  final String serviceName;
  final ServiceMode mode;
  final String? address;
  final DateTime startAt;

  /// When the service itself finishes.
  final DateTime endAt;

  /// When the artist is free again: [endAt] plus the buffer, in whole steps.
  /// The calendar is locked from [startAt] until here.
  final DateTime blockedUntil;
  final double amount;

  /// Platform share in force when the booking was made (0.15 = 15%).
  final double commissionRate;
  final BookingStatus status;

  /// When the request was made; null only while the server timestamp is
  /// still being written.
  final DateTime? createdAt;

  const Booking({
    required this.id,
    required this.userId,
    required this.artistId,
    required this.artistName,
    required this.serviceName,
    required this.mode,
    required this.address,
    required this.startAt,
    required this.endAt,
    required this.blockedUntil,
    required this.amount,
    this.commissionRate = 0,
    required this.status,
    this.createdAt,
  });

  /// What the platform keeps from this booking.
  double get commission => amount * commissionRate;

  /// Customers can cancel until the service has happened.
  bool get canCancel =>
      (status == BookingStatus.requested ||
          status == BookingStatus.confirmed) &&
      startAt.isAfter(DateTime.now());
}

class BookingRequest {
  final String userId;

  /// The customer's verified phone number. Kept in a private subdocument the
  /// artist can read only once the booking is confirmed.
  final String customerPhone;
  final BookingQuote quote;
  final String? address;
  final DateTime startAt;

  const BookingRequest({
    required this.userId,
    required this.customerPhone,
    required this.quote,
    required this.address,
    required this.startAt,
  });
}

class SlotUnavailableException implements Exception {
  const SlotUnavailableException();

  @override
  String toString() => 'That time was just booked. Please pick another.';
}

/// Thrown when a booking was changed by someone else (the customer cancelling,
/// the artist, an admin) after the person acting on it loaded it.
class BookingChangedException implements Exception {
  const BookingChangedException();

  @override
  String toString() =>
      'This booking was just changed by someone else. The list has been '
      'refreshed, please check it and try again.';
}
