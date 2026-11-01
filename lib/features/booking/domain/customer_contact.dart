/// How to reach the customer of a booking. Only the customer and admins can
/// read it at any time; the artist can read it once the booking is confirmed.
class CustomerContact {
  final String phone;

  const CustomerContact({required this.phone});

  bool get hasPhone => phone.isNotEmpty;
}
