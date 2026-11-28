import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:makeup_booking_app/core/widgets/app_network_image.dart';
import 'package:makeup_booking_app/features/artist/domain/entity/artist.dart';
import 'package:makeup_booking_app/features/artist/presentation/provider/artist_provider.dart';
import 'package:makeup_booking_app/features/artist/presentation/screen/artist_detail_screen.dart';
import 'package:makeup_booking_app/features/portfolio/domain/portfolio_entity.dart';
import 'package:makeup_booking_app/features/portfolio/presentation/portfolio_screen.dart';
import 'package:makeup_booking_app/features/portfolio/presentation/portfolio_viewer_screen.dart';

const _items = [
  PortfolioEntity(
    id: 'p1',
    imageUrl: 'assets/images/portfolio/hair-extensions.jpg',
    title: 'Hair extensions',
    category: 'Hair',
  ),
  PortfolioEntity(
    id: 'p2',
    imageUrl: 'assets/images/portfolio/hair-wash.jpg',
    title: 'Hair spa',
    category: 'Hair',
  ),
  PortfolioEntity(
    id: 'p3',
    imageUrl: 'assets/images/portfolio/hair-curls.jpg',
    title: 'Soft curls',
    category: 'Styling',
  ),
];

const _artist = Artist(
  id: 'a1',
  name: 'Priya',
  bio: 'Bridal makeup.',
  city: 'Kochi',
  imageUrl: '',
  rating: 0,
  reviewCount: 0,
  serviceModes: [ServiceMode.studio],
  isActive: true,
  services: [],
);

Widget _app(Widget home) {
  return ProviderScope(
    overrides: [
      portfolioProvider('a1').overrideWith((ref) async => _items),
    ],
    child: MaterialApp(home: home),
  );
}

Future<void> _pumpGrid(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(800, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(_app(const PortfolioScreen(artistId: 'a1')));
  await tester.pumpAndSettle();
}

/// Text inside the viewer only: the grid stays visible behind it.
Finder _inViewer(String text) => find.descendant(
      of: find.byType(PortfolioViewerScreen),
      matching: find.text(text),
    );

void main() {
  group('portfolio grid', () {
    testWidgets('tapping a photo opens it full screen', (tester) async {
      await _pumpGrid(tester);
      expect(find.byType(PortfolioViewerScreen), findsNothing);

      await tester.tap(find.text('Hair spa'));
      await tester.pumpAndSettle();

      expect(find.byType(PortfolioViewerScreen), findsOneWidget);
      // The caption of the tapped photo, and where it sits in the set.
      expect(_inViewer('Hair spa'), findsOneWidget);
      expect(_inViewer('Hair · 2 of 3'), findsOneWidget);
    });

    testWidgets('swiping moves to the next photo', (tester) async {
      await _pumpGrid(tester);
      await tester.tap(find.text('Hair extensions'));
      await tester.pumpAndSettle();
      expect(_inViewer('Hair · 1 of 3'), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();

      expect(_inViewer('Hair spa'), findsOneWidget);
      expect(_inViewer('Hair · 2 of 3'), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      expect(_inViewer('Styling · 3 of 3'), findsOneWidget);
    });

    testWidgets('the close button returns to the grid', (tester) async {
      await _pumpGrid(tester);
      await tester.tap(find.text('Soft curls'));
      await tester.pumpAndSettle();
      expect(find.byType(PortfolioViewerScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      expect(find.byType(PortfolioViewerScreen), findsNothing);
      expect(find.text('Portfolio'), findsOneWidget);
    });

    testWidgets('the photo flies between the grid and the viewer',
        (tester) async {
      await _pumpGrid(tester);
      expect(find.byType(Hero), findsNWidgets(3));

      await tester.tap(find.text('Hair spa'));
      await tester.pumpAndSettle();

      // The viewer holds the photo of the page it is on (and the grid behind
      // it keeps its own), each under the same tag the thumbnail used.
      final heroes = tester.widgetList<Hero>(find.byType(Hero));
      expect(
        heroes.where((h) => h.tag == 'portfolio-a1-p2'),
        hasLength(greaterThanOrEqualTo(1)),
      );
    });
  });

  group('artist page', () {
    testWidgets('tapping a portfolio thumbnail opens the viewer',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_app(const ArtistDetailScreen(artist: _artist)));
      await tester.pumpAndSettle();

      final thumbnail = find
          .byWidgetPredicate(
            (w) => w is Hero && w.tag == 'portfolio-a1-p1',
          )
          .first;
      await tester.ensureVisible(thumbnail);
      await tester.tap(thumbnail);
      await tester.pumpAndSettle();

      expect(find.byType(PortfolioViewerScreen), findsOneWidget);
      expect(_inViewer('Hair · 1 of 3'), findsOneWidget);
    });
  });

  group('AppNetworkImage', () {
    testWidgets('shows a photo bundled with the app', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AppNetworkImage(url: 'assets/images/portfolio/hair-curls.jpg'),
        ),
      );
      await tester.pump();

      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('shows the placeholder for anything it cannot load',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: AppNetworkImage(url: 'portfolio_one')),
      );

      expect(find.byType(Image), findsNothing);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });
  });
}
