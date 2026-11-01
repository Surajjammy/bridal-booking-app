import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makeup_booking_app/features/artist/domain/entity/artist.dart';
import 'package:makeup_booking_app/features/artist/presentation/provider/artist_provider.dart';
import 'package:makeup_booking_app/features/auth/domain/entity/artist_user.dart';
import 'package:makeup_booking_app/features/auth/presentation/provider/auth_provider.dart';

/// The artist profiles the signed-in artist manages, hidden ones included.
/// Empty when the signed-in person is not an artist.
final managedArtistsProvider = FutureProvider.autoDispose<List<Artist>>((
  ref,
) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user is! ArtistUser) return const [];

  return ref.watch(artistRepositoryProvider).getArtistsByIds(user.artistIds);
});
