import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:makeup_booking_app/features/artist/domain/entity/artist.dart';
import 'package:makeup_booking_app/features/artist/presentation/provider/artist_provider.dart';
import 'package:makeup_booking_app/features/artist_home/presentation/provider/artist_booking_providers.dart';
import 'package:makeup_booking_app/features/artist_home/presentation/provider/managed_artists_provider.dart';
import 'package:makeup_booking_app/features/booking/domain/booking.dart';
import 'package:makeup_booking_app/features/auth/domain/entity/artist_user.dart';
import 'package:makeup_booking_app/features/auth/domain/entity/base_user.dart';
import 'package:makeup_booking_app/features/auth/domain/entity/customer_user.dart';
import 'package:makeup_booking_app/features/auth/presentation/provider/auth_provider.dart';
import 'package:makeup_booking_app/features/auth/presentation/role_router.dart';
import 'package:makeup_booking_app/features/auth/presentation/screen/login_screen.dart';

const _artist = ArtistUser(
  uid: 'u1',
  phoneNumber: '+919100000001',
  providerId: 'provider-1',
  artistIds: ['artist-1'],
);

const _customer = CustomerUser(uid: 'u2', phoneNumber: '+919100000009');

const _profile = Artist(
  id: 'artist-1',
  name: 'Priya Nair',
  bio: '',
  city: 'Kochi',
  imageUrl: '',
  rating: 0,
  reviewCount: 0,
  serviceModes: [ServiceMode.studio],
  services: [],
  isActive: false,
);

Widget _app({
  required Future<BaseUser?> Function() user,
  List<Artist> managed = const [_profile],
}) {
  return ProviderScope(
    overrides: [
      currentUserProvider.overrideWith((ref) => user()),
      artistsProvider.overrideWith((ref) async => <Artist>[]),
      managedArtistsProvider.overrideWith((ref) async => managed),
      artistBookingsProvider.overrideWith((ref) => Stream.value(<Booking>[])),
    ],
    child: const MaterialApp(home: RoleRouter()),
  );
}

void main() {
  testWidgets('nobody logged in starts at the welcome screen', (tester) async {
    await tester.pumpWidget(_app(user: () async => null));
    await tester.pumpAndSettle();

    expect(find.text('Find an artist'), findsOneWidget);
    expect(find.text("I'm an artist"), findsOneWidget);
    expect(find.text('Makeup Artists'), findsNothing);
    expect(find.text('My studio'), findsNothing);
  });

  testWidgets('"Find an artist" goes to browsing', (tester) async {
    await tester.pumpWidget(_app(user: () async => null));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Find an artist'));
    await tester.pumpAndSettle();

    expect(find.text('Makeup Artists'), findsOneWidget);
    expect(find.text("I'm an artist"), findsNothing);
  });

  testWidgets('"I\'m an artist" opens a login worded for artists',
      (tester) async {
    await tester.pumpWidget(_app(user: () async => null));
    await tester.pumpAndSettle();

    await tester.tap(find.text("I'm an artist"));
    await tester.pumpAndSettle();

    expect(find.text('Artist log in'), findsOneWidget);
    expect(
      find.text('Log in with the mobile number your studio registered.'),
      findsOneWidget,
    );
  });

  testWidgets('a customer number on the artist login is told so',
      (tester) async {
    BaseUser? loggedInAs;
    await tester.pumpWidget(_app(user: () async => loggedInAs));
    await tester.pumpAndSettle();

    await tester.tap(find.text("I'm an artist"));
    await tester.pumpAndSettle();

    // The login succeeds with a number no studio registered.
    loggedInAs = _customer;
    ProviderScope.containerOf(tester.element(find.byType(LoginScreen)))
        .invalidate(currentUserProvider);
    tester.state<NavigatorState>(find.byType(Navigator)).pop(true);
    await tester.pumpAndSettle();

    expect(find.textContaining("isn't registered as an artist"), findsOneWidget);
    expect(find.text('Makeup Artists'), findsOneWidget);
  });

  testWidgets('an artist number on the artist login lands on their home',
      (tester) async {
    BaseUser? loggedInAs;
    await tester.pumpWidget(_app(user: () async => loggedInAs));
    await tester.pumpAndSettle();

    await tester.tap(find.text("I'm an artist"));
    await tester.pumpAndSettle();

    loggedInAs = _artist;
    ProviderScope.containerOf(tester.element(find.byType(LoginScreen)))
        .invalidate(currentUserProvider);
    tester.state<NavigatorState>(find.byType(Navigator)).pop(true);
    await tester.pumpAndSettle();

    expect(find.text('My studio'), findsOneWidget);
    expect(find.textContaining("isn't registered"), findsNothing);
  });

  testWidgets('a customer browses artists', (tester) async {
    await tester.pumpWidget(_app(user: () async => _customer));
    await tester.pumpAndSettle();

    expect(find.text('Makeup Artists'), findsOneWidget);
    expect(find.text('My studio'), findsNothing);
  });

  testWidgets('an artist lands on their own home', (tester) async {
    await tester.pumpWidget(_app(user: () async => _artist));
    await tester.pumpAndSettle();

    expect(find.text('My studio'), findsOneWidget);
    expect(find.text('Makeup Artists'), findsNothing);
    expect(find.text('Priya Nair'), findsOneWidget);
    expect(find.text('Hidden from customers'), findsOneWidget);
    expect(find.textContaining('No bookings yet'), findsOneWidget);
  });

  testWidgets('an artist can still browse as a customer', (tester) async {
    await tester.pumpWidget(_app(user: () async => _artist));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Browse as a customer'));
    await tester.tap(find.text('Browse as a customer'));
    await tester.pumpAndSettle();

    expect(find.text('Makeup Artists'), findsOneWidget);
  });

  testWidgets('an artist with no linked profile is told so', (tester) async {
    await tester.pumpWidget(
      _app(user: () async => _artist, managed: const []),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('No artist profile is linked'), findsOneWidget);
  });

  testWidgets('shows a spinner while the role is looked up', (tester) async {
    await tester.pumpWidget(_app(user: () async {
      await Future<void>.delayed(const Duration(seconds: 1));
      return _customer;
    }));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Makeup Artists'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('Makeup Artists'), findsOneWidget);
  });

  testWidgets('a failed lookup shows a retry, not the customer screen',
      (tester) async {
    await tester.pumpWidget(_app(user: () async => throw StateError('boom')));
    await tester.pumpAndSettle();

    expect(find.textContaining("couldn't check your account"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Makeup Artists'), findsNothing);
  });
}
