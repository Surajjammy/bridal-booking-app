import 'package:cloud_firestore/cloud_firestore.dart';

/// Field names of a `users/{uid}` document.
class UserFields {
  UserFields._();

  static const String phone = 'phone';
  static const String createdAt = 'createdAt';
}

/// Single place that knows how a customer profile is stored in Firestore.
class UserModel {
  UserModel._();

  /// What is written the first time someone logs in.
  static Map<String, dynamic> toCreateMap({required String? phoneNumber}) {
    return {
      UserFields.phone: phoneNumber,
      UserFields.createdAt: FieldValue.serverTimestamp(),
    };
  }
}
