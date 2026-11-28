import '../../domain/customer_contact.dart';
import 'booking_fields.dart';

class CustomerContactModel {
  CustomerContactModel._();

  static CustomerContact fromMap(Map<String, dynamic> map) {
    return CustomerContact(
      phone: (map[CustomerContactFields.phone] ?? '').toString(),
    );
  }

  static Map<String, dynamic> toCreateMap({
    required String userId,
    required String phone,
  }) {
    return {
      CustomerContactFields.userId: userId,
      CustomerContactFields.phone: phone,
    };
  }
}
