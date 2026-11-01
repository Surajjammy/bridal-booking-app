import 'entity/provider_account.dart';

abstract class ProviderRepository {
  /// The provider whose artist signs in with [phoneNumber] (E.164), or null
  /// when no provider has that number.
  Future<ProviderAccount?> findByOwnerPhone(String phoneNumber);

  /// Records that [uid] is the signed-in owner of [providerId]. Allowed only
  /// for the person who verified the provider's own phone number.
  Future<void> linkOwner({required String providerId, required String uid});
}
