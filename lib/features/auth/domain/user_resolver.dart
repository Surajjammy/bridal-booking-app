import 'package:makeup_booking_app/features/provider/domain/provider_repository.dart';

import 'entity/artist_user.dart';
import 'entity/base_user.dart';
import 'entity/customer_user.dart';

/// Decides which kind of [BaseUser] a signed-in account is.
///
/// Anyone whose verified phone number matches the one an admin entered for a
/// provider is that provider's artist; everyone else is a customer. The first
/// time an artist signs in, their account is linked to the provider so the
/// security rules recognise them from then on.
class UserResolver {
  final ProviderRepository _providers;

  UserResolver(this._providers);

  Future<BaseUser> resolve({
    required String uid,
    required String? phoneNumber,
  }) async {
    final phone = phoneNumber ?? '';
    if (phone.isEmpty) return CustomerUser(uid: uid, phoneNumber: phone);

    final provider = await _providers.findByOwnerPhone(phone);
    if (provider == null) return CustomerUser(uid: uid, phoneNumber: phone);

    if (provider.ownerUid != uid) {
      await _providers.linkOwner(providerId: provider.id, uid: uid);
    }

    return ArtistUser(
      uid: uid,
      phoneNumber: phone,
      providerId: provider.id,
      artistIds: provider.artistIds,
    );
  }
}
