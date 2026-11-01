/// What a signed-in person is in the app. The admin is not here: admins use
/// the separate web panel.
enum UserRole {
  customer,
  artist;

  /// The role stored under [name], or [customer] when unknown.
  static UserRole fromName(String? name) {
    for (final role in values) {
      if (role.name == name) return role;
    }
    return customer;
  }
}
