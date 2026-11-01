import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:makeup_booking_app/core/constants/firestore_paths.dart';

import '../domain/entity/provider_account.dart';
import '../domain/provider_repository.dart';
import 'model/provider_model.dart';

class FirestoreProviderRepository implements ProviderRepository {
  final FirebaseFirestore _firestore;

  FirestoreProviderRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> get _providers =>
      _firestore.collection(FirestorePaths.providers);

  @override
  Future<ProviderAccount?> findByOwnerPhone(String phoneNumber) async {
    final snapshot = await _providers
        .where(ProviderFields.ownerPhone, isEqualTo: phoneNumber)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return ProviderModel.fromDoc(snapshot.docs.first);
  }

  @override
  Future<void> linkOwner({required String providerId, required String uid}) {
    return _providers.doc(providerId).update(ProviderModel.toLinkMap(uid));
  }
}
