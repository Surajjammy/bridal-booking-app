/// The shared name that lets a thumbnail grow into the full-screen photo and
/// shrink back. Tags must be unique per photo, so they include the artist.
class PortfolioHero {
  PortfolioHero._();

  static Object tag(String artistId, String itemId) =>
      'portfolio-$artistId-$itemId';
}
