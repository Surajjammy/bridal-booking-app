import 'package:flutter_test/flutter_test.dart';
import 'package:makeup_booking_app/features/auth/domain/entity/artist_user.dart';
import 'package:makeup_booking_app/features/auth/domain/entity/base_user.dart';
import 'package:makeup_booking_app/features/auth/domain/entity/customer_user.dart';
import 'package:makeup_booking_app/features/auth/domain/entity/user_role.dart';
import 'package:makeup_booking_app/features/auth/domain/user_resolver.dart';
import 'package:makeup_booking_app/features/provider/domain/entity/provider_account.dart';
import 'package:makeup_booking_app/features/provider/domain/provider_repository.dart';

class _FakeProviderRepository implements ProviderRepository {
  final List<ProviderAccount> providers;
  final List<({String providerId, String uid})> links = [];
  Object? failWith;

  _FakeProviderRepository(this.providers);

  @override
  Future<ProviderAccount?> findByOwnerPhone(String phoneNumber) async {
    if (failWith != null) throw failWith!;
    for (final provider in providers) {
      if (provider.ownerPhone == phoneNumber) return provider;
    }
    return null;
  }

  @override
  Future<void> linkOwner({required String providerId, required String uid}) async {
    links.add((providerId: providerId, uid: uid));
  }
}

ProviderAccount _provider({String ownerUid = ''}) => ProviderAccount(
      id: 'provider-1',
      commissionRate: 0.15,
      repeatCommissionRate: 0.05,
      ownerPhone: '+919100000001',
      ownerUid: ownerUid,
      artistIds: const ['artist-1'],
    );

void main() {
  group('UserResolver', () {
    test('a number no provider uses is a customer', () async {
      final repository = _FakeProviderRepository([_provider()]);

      final user = await UserResolver(repository)
          .resolve(uid: 'u1', phoneNumber: '+919100000009');

      expect(user, isA<CustomerUser>());
      expect(user.role, UserRole.customer);
      expect(repository.links, isEmpty);
    });

    test('an account with no phone number is a customer', () async {
      final repository = _FakeProviderRepository([_provider()]);

      final user =
          await UserResolver(repository).resolve(uid: 'u1', phoneNumber: null);

      expect(user, isA<CustomerUser>());
    });

    test('the number an admin entered makes an artist, and links the account',
        () async {
      final repository = _FakeProviderRepository([_provider()]);

      final user = await UserResolver(repository)
          .resolve(uid: 'u1', phoneNumber: '+919100000001');

      expect(user, isA<ArtistUser>());
      expect(user.role, UserRole.artist);
      final artist = user as ArtistUser;
      expect(artist.providerId, 'provider-1');
      expect(artist.artistIds, ['artist-1']);
      expect(repository.links, [(providerId: 'provider-1', uid: 'u1')]);
    });

    test('an artist who is already linked is not linked again', () async {
      final repository = _FakeProviderRepository([_provider(ownerUid: 'u1')]);

      final user = await UserResolver(repository)
          .resolve(uid: 'u1', phoneNumber: '+919100000001');

      expect(user, isA<ArtistUser>());
      expect(repository.links, isEmpty);
    });

    test('a new account on the same number re-links', () async {
      // The artist reinstalled and got a new uid; the verified number is what
      // proves who they are.
      final repository = _FakeProviderRepository([_provider(ownerUid: 'old')]);

      await UserResolver(repository)
          .resolve(uid: 'new', phoneNumber: '+919100000001');

      expect(repository.links, [(providerId: 'provider-1', uid: 'new')]);
    });

    test('a failed lookup is an error, never a silent customer', () async {
      final repository = _FakeProviderRepository([_provider()])
        ..failWith = StateError('offline');

      expect(
        UserResolver(repository)
            .resolve(uid: 'u1', phoneNumber: '+919100000001'),
        throwsStateError,
      );
    });
  });

  group('BaseUser', () {
    test('users of the same kind with the same data are equal', () {
      const a = CustomerUser(uid: 'u1', phoneNumber: '+919100000009');
      const b = CustomerUser(uid: 'u1', phoneNumber: '+919100000009');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('a customer and an artist with the same uid are not equal', () {
      const BaseUser customer =
          CustomerUser(uid: 'u1', phoneNumber: '+919100000001');
      const BaseUser artist = ArtistUser(
        uid: 'u1',
        phoneNumber: '+919100000001',
        providerId: 'p',
      );
      expect(customer, isNot(artist));
      expect(artist.isArtist, isTrue);
      expect(customer.isArtist, isFalse);
    });

    test('artists differ by provider and by their artists', () {
      const base = ArtistUser(
        uid: 'u1',
        phoneNumber: '+91',
        providerId: 'p',
        artistIds: ['a1'],
      );
      expect(
        base,
        const ArtistUser(
          uid: 'u1',
          phoneNumber: '+91',
          providerId: 'p',
          artistIds: ['a1'],
        ),
      );
      expect(
        base,
        isNot(const ArtistUser(
          uid: 'u1',
          phoneNumber: '+91',
          providerId: 'p',
          artistIds: ['a2'],
        )),
      );
      expect(
        base,
        isNot(const ArtistUser(
          uid: 'u1',
          phoneNumber: '+91',
          providerId: 'other',
          artistIds: ['a1'],
        )),
      );
    });
  });

  group('UserRole.fromName', () {
    test('reads a known role and falls back to customer', () {
      expect(UserRole.fromName('artist'), UserRole.artist);
      expect(UserRole.fromName('customer'), UserRole.customer);
      expect(UserRole.fromName('admin'), UserRole.customer);
      expect(UserRole.fromName(null), UserRole.customer);
    });
  });
}
