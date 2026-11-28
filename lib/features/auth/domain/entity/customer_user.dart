import 'base_user.dart';
import 'user_role.dart';

/// Someone who books artists. Everyone who is not linked to an artist is one.
class CustomerUser extends BaseUser {
  const CustomerUser({required super.uid, required super.phoneNumber});

  @override
  UserRole get role => UserRole.customer;
}
