import 'package:flutter/foundation.dart';

import 'base_user.dart';
import 'user_role.dart';

/// An artist signed in to the app. Linked to their provider when the number
/// they log in with matches the one the admin entered for them.
class ArtistUser extends BaseUser {
  /// The business account the artist belongs to.
  final String providerId;

  /// The artist profiles this person manages. One for an individual.
  final List<String> artistIds;

  const ArtistUser({
    required super.uid,
    required super.phoneNumber,
    required this.providerId,
    this.artistIds = const [],
  });

  @override
  UserRole get role => UserRole.artist;

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is ArtistUser &&
      other.providerId == providerId &&
      listEquals(other.artistIds, artistIds);

  @override
  int get hashCode => Object.hash(super.hashCode, providerId, artistIds.length);
}
