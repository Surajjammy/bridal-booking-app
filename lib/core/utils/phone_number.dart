/// Indian mobile numbers, as people type them and as Firebase stores them.
class PhoneNumber {
  PhoneNumber._();

  static const String countryCode = '+91';

  /// 10 digits starting 6 to 9.
  static final RegExp _tenDigits = RegExp(r'^[6-9]\d{9}$');

  static bool isValidTenDigits(String value) => _tenDigits.hasMatch(value);

  /// `9876543210` -> `+919876543210`, the form Firebase Auth reports.
  /// Returns an empty string for blank input and null when it is not valid.
  static String? toE164(String tenDigits) {
    final digits = tenDigits.trim();
    if (digits.isEmpty) return '';
    return isValidTenDigits(digits) ? '$countryCode$digits' : null;
  }

  /// `+919876543210` -> `9876543210`, for showing in a form. Anything that is
  /// not an Indian number comes back unchanged.
  static String toTenDigits(String e164) {
    return e164.startsWith(countryCode)
        ? e164.substring(countryCode.length)
        : e164;
  }
}
