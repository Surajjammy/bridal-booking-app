import 'package:flutter_test/flutter_test.dart';
import 'package:makeup_booking_app/core/utils/phone_number.dart';

void main() {
  group('PhoneNumber', () {
    test('turns ten digits into the form Firebase reports', () {
      expect(PhoneNumber.toE164('9876543210'), '+919876543210');
      expect(PhoneNumber.toE164(' 9876543210 '), '+919876543210');
    });

    test('blank stays blank, and a bad number is null', () {
      expect(PhoneNumber.toE164(''), '');
      expect(PhoneNumber.toE164('   '), '');
      expect(PhoneNumber.toE164('12345'), isNull);
      expect(PhoneNumber.toE164('5876543210'), isNull); // must start 6 to 9
      expect(PhoneNumber.toE164('98765432101'), isNull);
    });

    test('shows a stored number without the country code', () {
      expect(PhoneNumber.toTenDigits('+919876543210'), '9876543210');
      expect(PhoneNumber.toTenDigits(''), '');
      expect(PhoneNumber.toTenDigits('+14155550100'), '+14155550100');
    });
  });
}
