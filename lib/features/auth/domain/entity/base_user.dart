import 'user_role.dart';

/// A signed-in person. One concrete type per [UserRole], so each role carries
/// only the data it needs and screens can switch on the type.
abstract class BaseUser {
  final String uid;

  /// E.164, for example `+919876543210`. Empty if the account has none.
  final String phoneNumber;

  const BaseUser({required this.uid, required this.phoneNumber});

  UserRole get role;

  bool get isArtist => role == UserRole.artist;

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType &&
      other is BaseUser &&
      other.uid == uid &&
      other.phoneNumber == phoneNumber;

  @override
  int get hashCode => Object.hash(runtimeType, uid, phoneNumber);
}
