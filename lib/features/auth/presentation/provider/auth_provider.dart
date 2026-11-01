import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makeup_booking_app/features/artist/presentation/provider/artist_provider.dart';
import 'package:makeup_booking_app/features/provider/data/firestore_provider_repository.dart';
import 'package:makeup_booking_app/features/provider/domain/provider_repository.dart';

import '../../data/auth_repository.dart';
import '../../domain/entity/base_user.dart';
import '../../domain/user_resolver.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(FirebaseAuth.instance, ref.watch(firestoreProvider));
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

final providerRepositoryProvider = Provider<ProviderRepository>((ref) {
  return FirestoreProviderRepository(ref.watch(firestoreProvider));
});

final userResolverProvider = Provider<UserResolver>((ref) {
  return UserResolver(ref.watch(providerRepositoryProvider));
});

/// Who is signed in, as a role-specific [BaseUser]: null when logged out, a
/// customer, or an artist. Looked up again whenever someone signs in or out.
final currentUserProvider = FutureProvider<BaseUser?>((ref) async {
  final account = await ref.watch(authStateProvider.future);
  if (account == null) return null;

  return ref.watch(userResolverProvider).resolve(
        uid: account.uid,
        phoneNumber: account.phoneNumber,
      );
});

/// The signed-in user's uid, or null when logged out.
///
/// The stream has no value for a moment after launch, even when a saved
/// session is being restored. Reading only the stream at that moment would
/// wrongly say "nobody is logged in", so until it delivers we ask the auth
/// repository directly, which already knows.
final currentUserIdProvider = Provider<String?>((ref) {
  final fromStream = ref.watch(authStateProvider);
  if (fromStream.hasValue) return fromStream.value?.uid;
  return ref.read(authRepositoryProvider).currentUserId;
});

/// The signed-in customer's verified phone number, or empty when unknown.
final currentUserPhoneProvider = Provider<String>((ref) {
  final fromStream = ref.watch(authStateProvider);
  if (fromStream.hasValue) return fromStream.value?.phoneNumber ?? '';
  return ref.read(authRepositoryProvider).currentUser?.phoneNumber ?? '';
});
