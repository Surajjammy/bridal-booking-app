import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:makeup_booking_app/core/providers/clock_provider.dart';
import 'package:makeup_booking_app/features/artist/domain/entity/artist.dart';
import 'package:makeup_booking_app/features/artist_home/domain/artist_booking_repository.dart';
import 'package:makeup_booking_app/features/artist_home/presentation/provider/artist_booking_providers.dart';
import 'package:makeup_booking_app/features/artist_home/presentation/widgets/booking_requests_section.dart';
import 'package:makeup_booking_app/features/booking/domain/booking.dart';
import 'package:makeup_booking_app/features/booking/domain/customer_contact.dart';

final _now = DateTime(2026, 11, 1, 12);

Booking _booking(
  String id,
  BookingStatus status, {
  Duration startsIn = const Duration(days: 2),
}) {
  final start = _now.add(startsIn);
  return Booking(
    id: id,
    userId: 'u-$id',
    artistId: 'a',
    artistName: 'Priya Nair',
    serviceName: 'Bridal makeup',
    mode: ServiceMode.studio,
    address: null,
    startAt: start,
    endAt: start.add(const Duration(hours: 2)),
    blockedUntil: start.add(const Duration(hours: 2, minutes: 30)),
    amount: 15000,
    status: status,
  );
}

class _FakeRepository implements ArtistBookingRepository {
  final List<Booking> bookings;
  final List<({String id, BookingStatus to})> changes = [];
  final List<String> contactReads = [];
  Object? failWith;

  _FakeRepository(this.bookings);

  @override
  Stream<List<Booking>> watchBookings(List<String> artistIds) =>
      Stream.value(bookings);

  @override
  Future<void> changeStatus(Booking booking, BookingStatus to) async {
    if (failWith != null) throw failWith!;
    changes.add((id: booking.id, to: to));
  }

  @override
  Future<CustomerContact?> getCustomerContact(String bookingId) async {
    contactReads.add(bookingId);
    return const CustomerContact(phone: '+919000000009');
  }
}

Widget _app(_FakeRepository repository) {
  return ProviderScope(
    overrides: [
      artistBookingRepositoryProvider.overrideWithValue(repository),
      artistBookingsProvider.overrideWith(
        (ref) => repository.watchBookings(const []),
      ),
      clockProvider.overrideWithValue(() => _now),
    ],
    child: const MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(child: BookingRequestsSection()),
      ),
    ),
  );
}

void main() {
  testWidgets('says so when there are no bookings', (tester) async {
    await tester.pumpWidget(_app(_FakeRepository([])));
    await tester.pumpAndSettle();

    expect(find.textContaining('No bookings yet'), findsOneWidget);
  });

  testWidgets('lists requests with the phone held back', (tester) async {
    final repository =
        _FakeRepository([_booking('r1', BookingStatus.requested)]);
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('Needs your reply (1)'), findsOneWidget);
    expect(find.text('New request'), findsOneWidget);
    expect(find.text('Confirm'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
    expect(find.textContaining('shared once you confirm'), findsOneWidget);
    expect(find.textContaining('+919000000009'), findsNothing);
    // The number is never even requested before confirmation.
    expect(repository.contactReads, isEmpty);
  });

  testWidgets('a confirmed booking shows the customer phone', (tester) async {
    final repository =
        _FakeRepository([_booking('c1', BookingStatus.confirmed)]);
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('Upcoming (1)'), findsOneWidget);
    expect(find.text('+919000000009'), findsOneWidget);
    expect(repository.contactReads, ['c1']);
    expect(find.text('Cancel booking'), findsOneWidget);
    expect(find.text('Mark completed'), findsNothing); // not over yet
  });

  testWidgets('confirming a request goes through the repository',
      (tester) async {
    final repository =
        _FakeRepository([_booking('r1', BookingStatus.requested)]);
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(repository.changes, [(id: 'r1', to: BookingStatus.confirmed)]);
    expect(find.text('Booking confirmed'), findsOneWidget);
  });

  testWidgets('declining asks first, and does nothing if kept',
      (tester) async {
    final repository =
        _FakeRepository([_booking('r1', BookingStatus.requested)]);
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    expect(find.text('Decline this request?'), findsOneWidget);

    await tester.tap(find.text('Keep as is'));
    await tester.pumpAndSettle();
    expect(repository.changes, isEmpty);

    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Decline'));
    await tester.pumpAndSettle();
    expect(repository.changes, [(id: 'r1', to: BookingStatus.declined)]);
  });

  testWidgets('a booking changed by someone else shows why', (tester) async {
    final repository =
        _FakeRepository([_booking('r1', BookingStatus.requested)])
          ..failWith = const BookingChangedException();
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.textContaining('just changed by someone else'), findsOneWidget);
  });

  testWidgets('a finished confirmed booking can be marked completed',
      (tester) async {
    final repository = _FakeRepository([
      _booking('c1', BookingStatus.confirmed,
          startsIn: const Duration(days: -1)),
    ]);
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('Needs your reply (1)'), findsOneWidget);
    await tester.tap(find.text('Mark completed'));
    await tester.pumpAndSettle();

    expect(repository.changes, [(id: 'c1', to: BookingStatus.completed)]);
  });

  testWidgets('past bookings show no actions and no phone', (tester) async {
    final repository = _FakeRepository([
      _booking('x1', BookingStatus.declined,
          startsIn: const Duration(days: -1)),
    ]);
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('Past (1)'), findsOneWidget);
    expect(find.text('Declined'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(repository.contactReads, isEmpty);
  });
}
