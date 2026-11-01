import 'package:flutter_test/flutter_test.dart';
import 'package:makeup_booking_app/features/artist/domain/entity/artist.dart';
import 'package:makeup_booking_app/features/artist_home/domain/artist_booking_groups.dart';
import 'package:makeup_booking_app/features/booking/domain/booking.dart';

final _now = DateTime(2026, 11, 1, 12);

Booking _booking(
  String id,
  BookingStatus status, {
  required Duration startsIn,
}) {
  final start = _now.add(startsIn);
  return Booking(
    id: id,
    userId: 'u',
    artistId: 'a',
    artistName: 'Priya',
    serviceName: 'Bridal',
    mode: ServiceMode.studio,
    address: null,
    startAt: start,
    endAt: start.add(const Duration(hours: 2)),
    blockedUntil: start.add(const Duration(hours: 2, minutes: 30)),
    amount: 1000,
    status: status,
  );
}

List<String> _ids(List<Booking> bookings) => bookings.map((b) => b.id).toList();

void main() {
  group('ArtistBookingGroups.from', () {
    test('sorts bookings by what the artist has to do', () {
      final groups = ArtistBookingGroups.from([
        _booking('later', BookingStatus.requested,
            startsIn: const Duration(days: 5)),
        _booking('soon', BookingStatus.requested,
            startsIn: const Duration(days: 1)),
        _booking('ahead', BookingStatus.confirmed,
            startsIn: const Duration(days: 2)),
        _booking('done', BookingStatus.completed,
            startsIn: const Duration(days: -3)),
        _booking('no', BookingStatus.declined,
            startsIn: const Duration(days: -1)),
      ], _now);

      expect(_ids(groups.needsAction), ['soon', 'later']);
      expect(_ids(groups.upcoming), ['ahead']);
      expect(_ids(groups.past), ['no', 'done']);
    });

    test('a confirmed booking that has taken place needs marking completed', () {
      final groups = ArtistBookingGroups.from([
        _booking('over', BookingStatus.confirmed,
            startsIn: const Duration(days: -1)),
        _booking('now', BookingStatus.confirmed,
            startsIn: const Duration(hours: -1)),
      ], _now);

      expect(_ids(groups.needsAction), ['over']);
      // Still in progress, so not yet due to be completed.
      expect(_ids(groups.upcoming), ['now']);
    });

    test('only the latest finished bookings are kept', () {
      final groups = ArtistBookingGroups.from([
        for (var i = 1; i <= ArtistBookingGroups.pastLimit + 5; i++)
          _booking('p$i', BookingStatus.completed,
              startsIn: Duration(days: -i)),
      ], _now);

      expect(groups.past, hasLength(ArtistBookingGroups.pastLimit));
      expect(groups.past.first.id, 'p1');
    });

    test('no bookings is empty', () {
      expect(ArtistBookingGroups.from(const [], _now).isEmpty, isTrue);
      expect(ArtistBookingGroups.empty.isEmpty, isTrue);
    });
  });
}
