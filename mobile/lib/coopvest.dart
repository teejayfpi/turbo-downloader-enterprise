/// The partner this build promotes. One place to change the destination, so
/// the card, the settings row and the tests all read the same values.
class Coopvest {
  static const name = 'Coopvest Africa';
  static const tagline = 'Building wealth together';

  /// Copy is deliberately about the product, not about the app hosting it:
  /// the card is an advert, and the reader should not have to work out why a
  /// download manager is telling them about savings.
  static const headline = 'Save and borrow with your cooperative';
  static const body =
      'Contribute what you choose, on a schedule that fits, and build access '
      'to savings-based loans as your balance grows. Every naira recorded.';

  static const ctaLabel = 'Learn more';

  /// Opens the marketing site. Kept as the canonical destination: the site
  /// itself routes to member login and onboarding, so the card does not need
  /// to decide which of those the reader wants.
  static Uri get uri => Uri.parse('https://coopvest-website.vercel.app/');

  /// Shown in the settings row so the destination is legible before tapping.
  static const displayUrl = 'coopvest-website.vercel.app';
}
