import 'package:material_ui/material_ui.dart';
import 'package:makeup_booking_app/core/utils/phone_number.dart';
import 'package:makeup_booking_app/features/provider/domain/entity/provider_account.dart';

import '../../../../core/theme/admin_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/section_card.dart';

/// Where the admin enters the number an artist signs in to the app with.
///
/// Signing in with it links the artist to this profile, and from then on the
/// app shows them their own studio instead of the customer screens.
class AppLoginSection extends StatelessWidget {
  final TextEditingController phoneController;

  /// The saved provider when editing an artist, or null for a new one. Only
  /// used to show whether the artist has signed in yet.
  final ProviderAccount? savedProvider;

  const AppLoginSection({
    super.key,
    required this.phoneController,
    this.savedProvider,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'App login',
      description: 'The mobile number this artist signs in to the app with. '
          'Leave it empty if they will not use the app.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: phoneController,
            validator: Validators.optionalIndianMobile,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: const InputDecoration(
              labelText: 'Login phone',
              prefixText: '${PhoneNumber.countryCode} ',
              counterText: '',
            ),
          ),
          if (savedProvider != null && savedProvider!.hasLogin) ...[
            const SizedBox(height: 12),
            _LoginStatus(isLinked: savedProvider!.isLinked),
          ],
        ],
      ),
    );
  }
}

class _LoginStatus extends StatelessWidget {
  final bool isLinked;

  const _LoginStatus({required this.isLinked});

  @override
  Widget build(BuildContext context) {
    final color = isLinked ? AdminColors.success : AdminColors.textSecondary;

    return Row(
      children: [
        Icon(
          isLinked ? Icons.check_circle_outline : Icons.schedule,
          size: 18,
          color: color,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            isLinked
                ? 'Signed in: this artist has used the number.'
                : 'Waiting for the artist to sign in with this number.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
