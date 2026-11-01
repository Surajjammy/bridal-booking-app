import 'package:flutter/material.dart';
import 'package:makeup_booking_app/features/artist/presentation/screen/artist_list_screen.dart';
import 'package:makeup_booking_app/features/auth/presentation/screen/account_screen.dart';

import '../widgets/booking_requests_placeholder.dart';
import '../widgets/managed_artists_section.dart';

/// What a signed-in artist sees first. Artists can still browse the app the
/// way a customer does.
class ArtistHomeScreen extends StatelessWidget {
  const ArtistHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My studio'),
        actions: const [_AccountButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ManagedArtistsSection(),
          SizedBox(height: 8),
          BookingRequestsPlaceholder(),
          SizedBox(height: 24),
          _BrowseAsCustomerButton(),
        ],
      ),
    );
  }
}

class _AccountButton extends StatelessWidget {
  const _AccountButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Account',
      icon: const Icon(Icons.person_outline),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AccountScreen()),
      ),
    );
  }
}

class _BrowseAsCustomerButton extends StatelessWidget {
  const _BrowseAsCustomerButton();

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.storefront_outlined),
      label: const Text('Browse as a customer'),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ArtistListScreen()),
      ),
    );
  }
}
