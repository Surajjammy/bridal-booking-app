import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makeup_booking_app/utils/app_text_styles.dart';
import 'package:makeup_booking_app/utils/color_resource.dart';

import '../../domain/entity/artist_user.dart';
import '../../domain/entity/user_role.dart';
import '../provider/auth_provider.dart';
import '../provider/welcome_provider.dart';
import 'login_screen.dart';

/// The first screen for someone who is not logged in. Customers go straight to
/// browsing; artists go to a login that is worded for them.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  Future<void> _artistLogin(BuildContext context, WidgetRef ref) async {
    // Kept before the await: logging in swaps this screen for the artist's
    // home (or the customer list), so this widget's context and ref are gone
    // by the time the login screen closes.
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context);

    final loggedIn = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(intent: UserRole.artist),
      ),
    );
    if (loggedIn != true) return;

    final user = await container.read(currentUserProvider.future);
    if (user is ArtistUser) return;

    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          "That number isn't registered as an artist, so you're logged in as "
          'a customer.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Icon(
                Icons.brush_outlined,
                size: 56,
                color: ColorResource.colorPrimaryAccent,
              ),
              const SizedBox(height: 20),
              const Text(
                'Makeup Artist Booking',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Book trusted bridal and makeup artists near you.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () =>
                    ref.read(welcomeDismissedProvider.notifier).dismiss(),
                child: const Text('Find an artist'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _artistLogin(context, ref),
                child: const Text("I'm an artist"),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
