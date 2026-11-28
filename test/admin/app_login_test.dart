import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:makeup_booking_app/admin/features/artists/domain/artist_draft.dart';
import 'package:makeup_booking_app/admin/features/artists/presentation/widgets/app_login_section.dart';
import 'package:makeup_booking_app/features/artist/domain/entity/artist.dart';
import 'package:makeup_booking_app/features/provider/domain/entity/provider_account.dart';

ArtistDraft _draft({String loginPhone = ''}) => ArtistDraft(
      name: '  Priya ',
      bio: '',
      city: ' Kochi ',
      serviceModes: const {ServiceMode.studio},
      services: const [],
      isActive: true,
      workingHours: WorkingHours.standard,
      weeklyOffDays: const {},
      bufferMinutes: 15,
      travelBufferMinutes: 60,
      commissionRate: 0.2,
      repeatCommissionRate: 0.1,
      loginPhone: loginPhone,
      privateDetails: const ArtistPrivateDetails(),
    );

Widget _section(
  TextEditingController controller, {
  ProviderAccount? provider,
}) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: Form(
          child: AppLoginSection(
            phoneController: controller,
            savedProvider: provider,
          ),
        ),
      ),
    ),
  );
}

ProviderAccount _provider({String ownerPhone = '', String ownerUid = ''}) =>
    ProviderAccount(
      id: 'p1',
      commissionRate: 0.15,
      repeatCommissionRate: 0.05,
      ownerPhone: ownerPhone,
      ownerUid: ownerUid,
    );

void main() {
  group('ArtistDraft.toProvider', () {
    test('turns the typed login number into the form Firebase reports', () {
      final provider = _draft(loginPhone: '9876543210').toProvider(id: 'p1');

      expect(provider.id, 'p1');
      expect(provider.ownerPhone, '+919876543210');
      expect(provider.name, 'Priya');
      expect(provider.city, 'Kochi');
      expect(provider.commissionRate, 0.2);
      expect(provider.repeatCommissionRate, 0.1);
    });

    test('no login number means no app login', () {
      expect(_draft().toProvider(id: 'p1').ownerPhone, isEmpty);
      expect(_draft().toProvider(id: 'p1').hasLogin, isFalse);
    });
  });

  group('AppLoginSection', () {
    testWidgets('shows the field with the country code', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_section(controller));

      expect(find.text('App login'), findsOneWidget);
      expect(find.text('Login phone'), findsOneWidget);
      expect(find.text('+91 '), findsOneWidget);
      // New artist: nothing to report about a sign-in yet.
      expect(find.textContaining('Signed in'), findsNothing);
      expect(find.textContaining('Waiting'), findsNothing);
    });

    testWidgets('says the artist is waiting to sign in', (tester) async {
      final controller = TextEditingController(text: '9100000001');
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _section(controller, provider: _provider(ownerPhone: '+919100000001')),
      );

      expect(find.textContaining('Waiting for the artist'), findsOneWidget);
    });

    testWidgets('says the artist has signed in', (tester) async {
      final controller = TextEditingController(text: '9100000001');
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _section(
          controller,
          provider: _provider(ownerPhone: '+919100000001', ownerUid: 'uid'),
        ),
      );

      expect(find.textContaining('this artist has used the number'), findsOneWidget);
    });

    testWidgets('says nothing when the artist has no login', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_section(controller, provider: _provider()));

      expect(find.textContaining('Waiting'), findsNothing);
      expect(find.textContaining('Signed in'), findsNothing);
    });
  });
}
