import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:makeup_booking_app/core/config/app_config.dart';

import '../../domain/entity/provider_account.dart';

/// Field names of a `providers/{id}` document. Keep in sync with
/// `firestore.rules` and `docs/firestore-schema.md`.
class ProviderFields {
  ProviderFields._();

  static const String type = 'type';
  static const String name = 'name';
  static const String city = 'city';
  static const String commissionRate = 'commissionRate';
  static const String repeatCommissionRate = 'repeatCommissionRate';
  static const String ownerPhone = 'ownerPhone';
  static const String ownerUid = 'ownerUid';
  static const String artistIds = 'artistIds';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';
}

/// Single place that knows how a [ProviderAccount] is stored in Firestore.
class ProviderModel {
  ProviderModel._();

  static ProviderAccount fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return fromMap(doc.id, doc.data() ?? {});
  }

  /// Parses a `providers/{id}` document. Documents written before logins
  /// existed have no owner or artist list, and load as having none.
  static ProviderAccount fromMap(String id, Map<String, dynamic> map) {
    return ProviderAccount(
      id: id,
      type: ProviderType.fromName(map[ProviderFields.type]?.toString()),
      name: (map[ProviderFields.name] ?? '').toString(),
      city: (map[ProviderFields.city] ?? '').toString(),
      commissionRate:
          (map[ProviderFields.commissionRate] as num?)?.toDouble() ??
              AppConfig.commissionRate,
      repeatCommissionRate:
          (map[ProviderFields.repeatCommissionRate] as num?)?.toDouble() ??
              AppConfig.repeatCommissionRate,
      ownerPhone: (map[ProviderFields.ownerPhone] ?? '').toString(),
      ownerUid: (map[ProviderFields.ownerUid] ?? '').toString(),
      artistIds: (map[ProviderFields.artistIds] as List<dynamic>? ?? [])
          .map((artistId) => artistId.toString())
          .toList(),
    );
  }

  /// The fields an admin edits. [ProviderFields.ownerUid] is left out: only
  /// the artist's own first login sets it.
  static Map<String, dynamic> toAdminMap(ProviderAccount account) {
    return {
      ProviderFields.type: account.type.name,
      ProviderFields.name: account.name,
      ProviderFields.city: account.city,
      ProviderFields.commissionRate: account.commissionRate,
      ProviderFields.repeatCommissionRate: account.repeatCommissionRate,
      ProviderFields.ownerPhone: account.ownerPhone,
    };
  }

  /// The write that links a signed-in artist to their provider. The security
  /// rules allow exactly this field, and only for the owner's verified phone.
  static Map<String, dynamic> toLinkMap(String uid) {
    return {ProviderFields.ownerUid: uid};
  }
}
