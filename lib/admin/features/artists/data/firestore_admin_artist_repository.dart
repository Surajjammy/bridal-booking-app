import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:makeup_booking_app/core/constants/firestore_paths.dart';
import 'package:makeup_booking_app/core/utils/phone_number.dart';
import 'package:makeup_booking_app/features/artist/data/model/artist_model.dart';
import 'package:makeup_booking_app/features/artist/domain/entity/artist.dart';
import 'package:makeup_booking_app/features/provider/data/model/provider_model.dart';
import 'package:makeup_booking_app/features/provider/domain/entity/provider_account.dart';

import '../../../core/domain/photo_storage.dart';
import '../../../core/domain/picked_image.dart';
import '../domain/admin_artist_repository.dart';
import '../domain/artist_draft.dart';
import 'model/private_details_model.dart';

class ArtistSaveFailure implements Exception {
  final String message;
  const ArtistSaveFailure(this.message);

  @override
  String toString() => message;
}

class FirestoreAdminArtistRepository implements AdminArtistRepository {
  final FirebaseFirestore _firestore;
  final PhotoStorage _photoStorage;

  FirestoreAdminArtistRepository(this._firestore, this._photoStorage);

  CollectionReference<Map<String, dynamic>> get _artists =>
      _firestore.collection(FirestorePaths.artists);
  CollectionReference<Map<String, dynamic>> get _providers =>
      _firestore.collection(FirestorePaths.providers);
  CollectionReference<Map<String, dynamic>> get _private =>
      _firestore.collection(FirestorePaths.artistPrivate);

  @override
  Stream<List<Artist>> watchArtists() {
    return _artists
        .orderBy(ArtistFields.name)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(ArtistModel.fromDoc).toList());
  }

  @override
  Future<ArtistEditorData?> getEditorData(String artistId) async {
    final artistDoc = await _artists.doc(artistId).get();
    if (!artistDoc.exists) return null;
    final artist = ArtistModel.fromDoc(artistDoc);

    final privateDoc = await _private.doc(artistId).get();

    final provider = artist.providerId.isEmpty
        ? ProviderModel.fromMap('', const {})
        : ProviderModel.fromDoc(await _providers.doc(artist.providerId).get());

    return ArtistEditorData(
      artist: artist,
      privateDetails: PrivateDetailsModel.fromMap(privateDoc.data() ?? {}),
      provider: provider,
    );
  }

  @override
  Future<String> saveArtist({
    String? artistId,
    required ArtistDraft draft,
    PickedImage? profilePhoto,
  }) async {
    final artistRef =
        artistId == null ? _artists.doc() : _artists.doc(artistId);
    final existing =
        artistId == null ? null : ArtistModel.fromDoc(await artistRef.get());

    if (existing == null && profilePhoto == null) {
      throw const ArtistSaveFailure('A profile photo is required.');
    }

    // Upload first: if it fails nothing has been written, so no artist is
    // left without a photo.
    final imageUrl = profilePhoto != null
        ? await _photoStorage.uploadArtistProfile(artistRef.id, profilePhoto)
        : existing!.imageUrl;

    final hasProvider = existing != null && existing.providerId.isNotEmpty;
    final providerRef =
        hasProvider ? _providers.doc(existing.providerId) : _providers.doc();

    final artist = draft.toArtist(
      id: artistRef.id,
      imageUrl: imageUrl,
      providerId: providerRef.id,
    );
    final provider = draft.toProvider(id: providerRef.id);
    final loginChanged = await _checkLoginPhone(
      provider: provider,
      loginPhone: draft.loginPhone,
      hasProvider: hasProvider,
    );
    final now = FieldValue.serverTimestamp();

    final batch = _firestore.batch();

    if (existing == null) {
      batch.set(artistRef, {
        ...ArtistModel.toEditableMap(artist),
        ArtistFields.rating: 0,
        ArtistFields.reviewCount: 0,
        ArtistFields.createdAt: now,
        ArtistFields.updatedAt: now,
      });
    } else {
      batch.update(artistRef, {
        ...ArtistModel.toEditableMap(artist),
        ArtistFields.updatedAt: now,
      });
    }

    batch.set(
      providerRef,
      {
        ...ProviderModel.toAdminMap(provider),
        ProviderFields.artistIds: FieldValue.arrayUnion([artistRef.id]),
        // A different number means a different person: they link themselves
        // when they first sign in, so forget the previous link.
        if (loginChanged) ProviderFields.ownerUid: FieldValue.delete(),
        if (!hasProvider) ProviderFields.createdAt: now,
        ProviderFields.updatedAt: now,
      },
      SetOptions(merge: true),
    );

    batch.set(
      _private.doc(artistRef.id),
      PrivateDetailsModel.toMap(draft.privateDetails),
      SetOptions(merge: true),
    );

    await batch.commit();
    return artistRef.id;
  }

  /// Checks the login number can be used and says whether it changed.
  ///
  /// Throws if it is not a valid number, or already belongs to another
  /// provider: two artists sharing a number could not be told apart.
  Future<bool> _checkLoginPhone({
    required ProviderAccount provider,
    required String loginPhone,
    required bool hasProvider,
  }) async {
    if (PhoneNumber.toE164(loginPhone) == null) {
      throw const ArtistSaveFailure('Enter a valid 10-digit login number.');
    }

    if (provider.hasLogin) {
      final sameNumber = await _providers
          .where(ProviderFields.ownerPhone, isEqualTo: provider.ownerPhone)
          .limit(2)
          .get();
      final usedElsewhere = sameNumber.docs.any((doc) => doc.id != provider.id);
      if (usedElsewhere) {
        throw const ArtistSaveFailure(
          'That login number already belongs to another artist.',
        );
      }
    }

    if (!hasProvider) return false;
    final previous =
        ProviderModel.fromDoc(await _providers.doc(provider.id).get());
    return previous.ownerPhone != provider.ownerPhone;
  }

  @override
  Future<void> setActive(String artistId, {required bool isActive}) {
    return _artists.doc(artistId).update({
      ArtistFields.isActive: isActive,
      ArtistFields.updatedAt: FieldValue.serverTimestamp(),
    });
  }
}
