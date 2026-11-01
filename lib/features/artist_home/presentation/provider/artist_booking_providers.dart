import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makeup_booking_app/core/providers/clock_provider.dart';
import 'package:makeup_booking_app/features/auth/domain/entity/artist_user.dart';
import 'package:makeup_booking_app/features/auth/presentation/provider/auth_provider.dart';
import 'package:makeup_booking_app/features/booking/domain/booking.dart';
import 'package:makeup_booking_app/features/booking/domain/customer_contact.dart';

import '../../data/firestore_artist_booking_repository.dart';
import '../../domain/artist_booking_groups.dart';
import '../../domain/artist_booking_repository.dart';

final artistBookingRepositoryProvider = Provider<ArtistBookingRepository>((
  ref,
) {
  return FirestoreArtistBookingRepository(FirebaseFirestore.instance);
});

/// The artist profiles the signed-in artist runs. Empty for anyone else.
final _ownArtistIdsProvider = Provider.autoDispose<List<String>>((ref) {
  final user = ref.watch(currentUserProvider.select((value) => value.value));
  return user is ArtistUser ? user.artistIds : const [];
});

final artistBookingsProvider = StreamProvider.autoDispose<List<Booking>>((ref) {
  return ref
      .watch(artistBookingRepositoryProvider)
      .watchBookings(ref.watch(_ownArtistIdsProvider));
});

/// The bookings sorted for the screen. Recomputed only when the bookings
/// change, not on every rebuild of the list.
final artistBookingGroupsProvider =
    Provider.autoDispose<AsyncValue<ArtistBookingGroups>>((ref) {
  final now = ref.watch(clockProvider)();
  return ref
      .watch(artistBookingsProvider)
      .whenData((bookings) => ArtistBookingGroups.from(bookings, now));
});

/// How many requests wait for a reply, for a badge.
final pendingRequestCountProvider = Provider.autoDispose<int>((ref) {
  return ref.watch(
    artistBookingGroupsProvider.select(
      (groups) => groups.value?.needsAction.length ?? 0,
    ),
  );
});

/// The customer's contact for a booking. Read only after the booking is
/// confirmed; the rules refuse it earlier.
final customerContactProvider =
    FutureProvider.autoDispose.family<CustomerContact?, String>((
  ref,
  bookingId,
) {
  return ref
      .watch(artistBookingRepositoryProvider)
      .getCustomerContact(bookingId);
});

/// Confirm, decline, cancel and complete. Returns whether it worked and
/// leaves any failure in [state] for the screen to show.
class ArtistBookingController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> changeStatus(Booking booking, BookingStatus to) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(artistBookingRepositoryProvider)
          .changeStatus(booking, to),
    );
    return !state.hasError;
  }
}

final artistBookingControllerProvider =
    AsyncNotifierProvider<ArtistBookingController, void>(
  ArtistBookingController.new,
);
