/// Every place the app can be, so back and forward work across pages.
library;

/// Top-level destinations.
enum Destination {
  encyclopedia('Encyclopedia'),
  diagrams('Diagrams'),
  walkthroughs('Walkthroughs'),
  study('Study'),
  about('About');

  const Destination(this.title);

  final String title;
}

/// A page.
sealed class AppRoute {
  const AppRoute();
}

/// A destination's front page.
final class PlaceRoute extends AppRoute {
  const PlaceRoute(this.destination);

  final Destination destination;

  /// Equal when the destination is equal, so revisiting adds no history.
  @override
  bool operator ==(Object other) => other is PlaceRoute && other.destination == destination;

  /// Matches [==].
  @override
  int get hashCode => destination.hashCode;
}

/// One encyclopedia entry.
final class EntryRoute extends AppRoute {
  const EntryRoute(this.entryId);

  final String entryId;

  /// Equal when the entry is equal.
  @override
  bool operator ==(Object other) => other is EntryRoute && other.entryId == entryId;

  /// Matches [==].
  @override
  int get hashCode => entryId.hashCode;
}

/// The alphabetical glossary.
final class GlossaryRoute extends AppRoute {
  const GlossaryRoute();

  /// All glossary routes are the same page.
  @override
  bool operator ==(Object other) => other is GlossaryRoute;

  /// Matches [==].
  @override
  int get hashCode => (GlossaryRoute).hashCode;
}
