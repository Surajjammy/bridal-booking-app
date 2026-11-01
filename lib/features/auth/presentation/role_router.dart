import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makeup_booking_app/core/widgets/async_states.dart';
import 'package:makeup_booking_app/features/artist/presentation/screen/artist_list_screen.dart';
import 'package:makeup_booking_app/features/artist_home/presentation/screen/artist_home_screen.dart';

import '../domain/entity/user_role.dart';
import 'provider/auth_provider.dart';

/// The app's first screen, chosen by who is signed in: artists get their own
/// home, everyone else (including people not logged in) browses artists.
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
        UserRole.customer || null => const ArtistListScreen(),
      },
      loading: () => const _RoleLoading(),
      error: (_, __) => const _RoleError(),
    );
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
