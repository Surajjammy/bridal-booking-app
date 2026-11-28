import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the logged-out visitor has already chosen "Find an artist" in this
/// run of the app. The welcome screen shows again on the next launch, so an
/// artist who logged out can always find the artist login.
class WelcomeDismissed extends Notifier<bool> {
  @override
  bool build() => false;

  void dismiss() => state = true;
}

final welcomeDismissedProvider = NotifierProvider<WelcomeDismissed, bool>(
  WelcomeDismissed.new,
);
