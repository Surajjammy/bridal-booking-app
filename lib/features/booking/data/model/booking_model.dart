import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:makeup_booking_app/core/config/app_config.dart';
import 'package:makeup_booking_app/features/artist/domain/entity/artist.dart';

import '../../domain/booking.dart';
import '../../domain/booking_quote.dart';
import '../../domain/slot_math.dart';
import 'booking_fields.dart';

/// The one place that knows how a [Booking] is read from and written to
/// Firestore. The customer app, the artist screens and the admin panel all
/// use it.
class BookingModel {
  BookingModel._();

  static Booking fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return fromMap(doc.id, doc.data() ?? {});
  }

  static Booking fromMap(String id, Map<String, dynamic> map) {
    final startAt = (map[BookingFields.startAt] as Timestamp).toDate();
    final duration = (map[BookingFields.durationMinutes] as num?)?.toInt() ??
        AppConfig.slotStepMinutes;

    return Booking(
      id: id,
      userId: (map[BookingFields.userId] ?? '').toString(),
      artistId: (map[BookingFields.artistId] ?? '').toString(),
      artistName: (map[BookingFields.artistName] ?? '').toString(),
      serviceName: (map[BookingFields.serviceName] ?? '').toString(),
      mode: ServiceMode.fromName(map[BookingFields.mode]?.toString()) ??
          ServiceMode.studio,
      address: map[BookingFields.address] as String?,
      startAt: startAt,
      // Bookings made before durations were tracked fall back to one step.
      endAt: (map[BookingFields.endAt] as Timestamp?)?.toDate() ??
          startAt.add(Duration(minutes: duration)),
      blockedUntil: (map[BookingFields.blockedUntil] as Timestamp?)?.toDate() ??
          SlotMath.blockedUntil(startAt, duration),
      amount: (map[BookingFields.amount] as num?)?.toDouble() ?? 0,
      commissionRate:
          (map[BookingFields.commissionRate] as num?)?.toDouble() ?? 0,
      status: BookingStatus.values.firstWhere(
        (s) => s.name == map[BookingFields.status],
        orElse: () => BookingStatus.requested,
      ),
      createdAt: (map[BookingFields.createdAt] as Timestamp?)?.toDate(),
    );
  }

  /// A new booking, always `requested`.
  static Map<String, dynamic> toCreateMap(BookingRequest request) {
    final quote = request.quote;
    final artist = quote.artist;

    return {
      BookingFields.userId: request.userId,
      BookingFields.artistId: artist.id,
      BookingFields.artistName: artist.name,
      BookingFields.serviceId: quote.mainService.id,
      BookingFields.serviceName: quote.summary,
      BookingFields.items: quote.items.map(_itemToMap).toList(),
      BookingFields.durationMinutes: quote.durationMinutes,
      BookingFields.bufferMinutes: quote.bufferMinutes,
      BookingFields.mode: quote.mode.name,
      BookingFields.address: request.address,
      BookingFields.startAt: Timestamp.fromDate(request.startAt),
      BookingFields.endAt: Timestamp.fromDate(quote.endAt(request.startAt)),
      BookingFields.blockedUntil:
          Timestamp.fromDate(quote.blockedUntil(request.startAt)),
      BookingFields.amount: quote.totalPrice,
      // Placeholder: money rules move to the server with payments.
      BookingFields.commissionRate: AppConfig.commissionRate,
      BookingFields.status: BookingStatus.requested.name,
      BookingFields.createdAt: FieldValue.serverTimestamp(),
    };
  }

  static Map<String, dynamic> _itemToMap(BookingItem item) => {
        BookingItemFields.serviceId: item.serviceId,
        BookingItemFields.name: item.name,
        BookingItemFields.price: item.price,
        BookingItemFields.durationMinutes: item.durationMinutes,
        BookingItemFields.quantity: item.quantity,
        BookingItemFields.isAddOn: item.isAddOn,
      };
}
