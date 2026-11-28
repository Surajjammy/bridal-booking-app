/// Firestore field names of a booking document, so no repository spells them.
class BookingFields {
  BookingFields._();

  static const String userId = 'userId';
  static const String artistId = 'artistId';
  static const String artistName = 'artistName';
  static const String serviceId = 'serviceId';
  static const String serviceName = 'serviceName';
  static const String items = 'items';
  static const String durationMinutes = 'durationMinutes';
  static const String bufferMinutes = 'bufferMinutes';
  static const String mode = 'mode';
  static const String address = 'address';
  static const String startAt = 'startAt';
  static const String endAt = 'endAt';
  static const String blockedUntil = 'blockedUntil';
  static const String amount = 'amount';
  static const String commissionRate = 'commissionRate';
  static const String status = 'status';
  static const String createdAt = 'createdAt';
}

/// Field names of one line of a booking's `items` list.
class BookingItemFields {
  BookingItemFields._();

  static const String serviceId = 'serviceId';
  static const String name = 'name';
  static const String price = 'price';
  static const String durationMinutes = 'durationMinutes';
  static const String quantity = 'quantity';
  static const String isAddOn = 'isAddOn';
}

/// Field names of `bookings/{id}/contact/customer`.
class CustomerContactFields {
  CustomerContactFields._();

  static const String userId = 'userId';
  static const String phone = 'phone';
}

/// Field names of a `bookingSlots` calendar lock.
class SlotFields {
  SlotFields._();

  static const String artistId = 'artistId';
  static const String bookingId = 'bookingId';
  static const String userId = 'userId';
  static const String dateKey = 'dateKey';
  static const String startAt = 'startAt';
}
