/// Kinds of business that can be paid for artists' bookings.
enum ProviderType {
  individual,
  salon;

  static ProviderType fromName(String? name) =>
      name == salon.name ? salon : individual;
}

/// The business behind one or more artists: who gets paid, on what terms, and
/// which signed-in person may manage its bookings.
class ProviderAccount {
  final String id;
  final ProviderType type;
  final String name;
  final String city;

  /// Platform share of a first booking, as a fraction (0.15 = 15%).
  final double commissionRate;

  /// Platform share when the customer has booked this provider before.
  final double repeatCommissionRate;

  /// The number the artist signs in with, E.164. Empty if they have no app
  /// login. Set by the admin.
  final String ownerPhone;

  /// The auth uid that signed in with [ownerPhone]. Empty until the first
  /// login links it.
  final String ownerUid;

  /// The artist profiles that belong to this provider.
  final List<String> artistIds;

  const ProviderAccount({
    required this.id,
    this.type = ProviderType.individual,
    this.name = '',
    this.city = '',
    required this.commissionRate,
    required this.repeatCommissionRate,
    this.ownerPhone = '',
    this.ownerUid = '',
    this.artistIds = const [],
  });

  bool get hasLogin => ownerPhone.isNotEmpty;

  /// True once the artist has signed in with [ownerPhone].
  bool get isLinked => ownerUid.isNotEmpty;
}
