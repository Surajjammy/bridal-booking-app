import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:makeup_booking_app/core/constants/firestore_paths.dart';
import 'package:makeup_booking_app/features/portfolio/data/portfolio_model.dart';
import 'package:makeup_booking_app/features/portfolio/domain/portfolio_entity.dart';

import '../domain/entity/artist.dart';
import 'model/artist_model.dart';

class ArtistRepository {
  final FirebaseFirestore _firestore;

  ArtistRepository(this._firestore);

  /// Active artists only; admins deactivate an artist instead of deleting it.
  ///
  /// Filtered in the query, as the security rules require. Prototype
  /// documents without `isActive` are therefore hidden until re-entered
  /// through the admin panel.
  Future<List<Artist>> getArtists() async {
    final snapshot = await _firestore
        .collection(FirestorePaths.artists)
        .where(ArtistFields.isActive, isEqualTo: true)
        .get();
    return snapshot.docs.map(ArtistModel.fromDoc).toList();
  }

  /// The artists with these ids, hidden ones included: this is for the
  /// artists themselves, who must see their own profile either way. Ids that
  /// no longer exist are skipped.
  Future<List<Artist>> getArtistsByIds(List<String> artistIds) async {
    final snapshots = await Future.wait(
      artistIds.map(
        (id) => _firestore.collection(FirestorePaths.artists).doc(id).get(),
      ),
    );
    return [
      for (final snapshot in snapshots)
        if (snapshot.exists) ArtistModel.fromDoc(snapshot),
    ];
  }

  Future<List<PortfolioEntity>> getPortfolio(String artistId) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.artists)
        .doc(artistId)
        .collection(FirestorePaths.portfolio)
        .get();
    return snapshot.docs.map(PortfolioModel.fromDoc).toList();
  }
}
