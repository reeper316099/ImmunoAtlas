/// Every place the app can be, so back and forward work across pages.
library;

/// Top-level destinations.
enum Destination {
  encyclopedia('Encyclopedia'),
  topics('Topics'),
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

/// One diagram.
final class DiagramRoute extends AppRoute {
  const DiagramRoute(this.diagramId);

  final String diagramId;

  /// Equal when the diagram is equal.
  @override
  bool operator ==(Object other) => other is DiagramRoute && other.diagramId == diagramId;

  /// Matches [==].
  @override
  int get hashCode => diagramId.hashCode;
}

/// One topic page.
final class TopicRoute extends AppRoute {
  const TopicRoute(this.topicId);

  final String topicId;

  /// Equal when the topic is equal.
  @override
  bool operator ==(Object other) => other is TopicRoute && other.topicId == topicId;

  /// Matches [==].
  @override
  int get hashCode => topicId.hashCode;
}

/// One walkthrough.
final class WalkthroughRoute extends AppRoute {
  const WalkthroughRoute(this.walkthroughId);

  final String walkthroughId;

  /// Equal when the walkthrough is equal.
  @override
  bool operator ==(Object other) => other is WalkthroughRoute && other.walkthroughId == walkthroughId;

  /// Matches [==].
  @override
  int get hashCode => walkthroughId.hashCode;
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
