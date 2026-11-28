import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makeup_booking_app/core/widgets/async_states.dart';
import 'package:makeup_booking_app/features/artist/presentation/screen/artist_list_screen.dart';
import 'package:makeup_booking_app/features/artist_home/presentation/screen/artist_home_screen.dart';

import '../domain/entity/user_role.dart';
import 'provider/auth_provider.dart';
import 'provider/welcome_provider.dart';
import 'screen/welcome_screen.dart';

/// The app's first screen, chosen by who is signed in: artists get their own
/// home, customers browse artists, and anyone not logged in starts at the
/// welcome screen.
class RoleRouter extends ConsumerWidget {
  const RoleRouter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Only the role matters here, so a change that leaves it the same (for
    // example a refreshed profile) does not rebuild the whole app.
    final role = ref.watch(
      currentUserProvider.select((user) => user.whenData((u) => u?.role)),
    );

    return role.when(
      // Keep showing the current screen while the role is looked up again
      // after logging in or out, instead of flashing a spinner.
      skipLoadingOnReload: true,
      data: (role) => switch (role) {
        UserRole.artist => const ArtistHomeScreen(),
        UserRole.customer => const ArtistListScreen(),
        null => const _LoggedOutHome(),
      },
      loading: () => const _RoleLoading(),
      error: (_, __) => const _RoleError(),
    );
  }
}

/// The welcome screen until the visitor chooses to browse, then browsing.
class _LoggedOutHome extends ConsumerWidget {
  const _LoggedOutHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final browsing = ref.watch(welcomeDismissedProvider);
    return browsing ? const ArtistListScreen() : const WelcomeScreen();
  }
}

class _RoleLoading extends StatelessWidget {
  const _RoleLoading();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _RoleError extends ConsumerWidget {
  const _RoleError();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: ErrorRetry(
        message: "We couldn't check your account. Please try again.",
        onRetry: () => ref.invalidate(currentUserProvider),
      ),
    );
  }
}
