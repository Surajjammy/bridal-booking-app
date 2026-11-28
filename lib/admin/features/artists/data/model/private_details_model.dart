import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/artist_draft.dart';

/// Field names of an `artistPrivate/{artistId}` document (admin-only).
class PrivateFields {
  PrivateFields._();

  static const String contactPhone = 'contactPhone';
  static const String instagram = 'instagram';
  static const String notes = 'notes';
  static const String updatedAt = 'updatedAt';
}

/// Single place that knows how [ArtistPrivateDetails] are stored.
class PrivateDetailsModel {
  PrivateDetailsModel._();

  static ArtistPrivateDetails fromMap(Map<String, dynamic> map) {
    return ArtistPrivateDetails(
      contactPhone: (map[PrivateFields.contactPhone] ?? '').toString(),
      instagram: (map[PrivateFields.instagram] ?? '').toString(),
      notes: (map[PrivateFields.notes] ?? '').toString(),
    );
  }

  static Map<String, dynamic> toMap(ArtistPrivateDetails details) {
    return {
      PrivateFields.contactPhone: details.contactPhone.trim(),
      PrivateFields.instagram: details.instagram.trim().replaceFirst('@', ''),
      PrivateFields.notes: details.notes.trim(),
      PrivateFields.updatedAt: FieldValue.serverTimestamp(),
    };
  }
}
