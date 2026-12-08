/// The desktop frame: header with search, left navigation, history and keyboard shortcuts.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/content_loader.dart';
import '../../domain/models/bundle.dart';
import '../../domain/navigation/history.dart';
import '../../domain/navigation/routes.dart';
import '../../domain/progress/progress.dart';
import '../../domain/search/search_index.dart';
import '../about/about_page.dart';
import '../diagrams/gallery_page.dart';
import '../diagrams/viewer_page.dart';
import '../encyclopedia/browse_page.dart';
import '../encyclopedia/common.dart';
import '../encyclopedia/entry_page.dart';
import '../encyclopedia/glossary_page.dart';
import '../encyclopedia/search_results.dart';
import '../theme/theme.dart';
import '../study/study_page.dart';
import '../topics/topic_pages.dart';
import '../walkthroughs/walkthrough_pages.dart';

/// Hosts the current page.
class Shell extends StatefulWidget {
  const Shell({
    super.key,
    required this.content,
    required this.progress,
    required this.onProgress,
    required this.onToggleDark,
    required this.openLink,
    required this.savePng,
    this.startupNotice,
  });

  final ContentState content;
  final Progress progress;
  final ValueChanged<Progress> onProgress;
  final VoidCallback onToggleDark;
  final Future<bool> Function(String url) openLink;

  final SavePng savePng;

  /// A one-time message, for example after recovering a damaged progress file.
  final String? startupNotice;

  /// Creates the shell state.
  @override
  State<Shell> createState() => _ShellState();
}

/// Tracks history, the search box and browse filters.
class _ShellState extends State<Shell> {
  final History<AppRoute> _history = History(const PlaceRoute(Destination.encyclopedia));
  final FocusNode _searchFocus = FocusNode(debugLabel: 'search');
  final TextEditingController _search = TextEditingController();
  final BrowseFilters _filters = BrowseFilters();
  late final SearchIndex? _index = switch (widget.content) {
    ContentReady(:final bundle) => SearchIndex(bundle.entries),
    ContentFailed() => null,
  };
  late String? _notice = widget.startupNotice;

  /// Releases controllers.
  @override
  void dispose() {
    _searchFocus.dispose();
    _search.dispose();
    super.dispose();
  }

  /// Goes to a page and closes the search.
  void _go(AppRoute route) => setState(() {
    _search.clear();
    _history.go(route);
  });

  /// Moves through history.
  void _move(VoidCallback step) => setState(() {
    _search.clear();
    step();
  });

  /// Opens an entry by id.
  void _open(String id) => _go(EntryRoute(id));

  /// Cmd on macOS, Ctrl elsewhere.
  SingleActivator _command(LogicalKeyboardKey key) {
    final mac = defaultTargetPlatform == TargetPlatform.macOS;
    return SingleActivator(key, meta: mac, control: !mac);
  }

  /// The destination the current page belongs to.
  Destination get _destination => switch (_history.current) {
    PlaceRoute(:final destination) => destination,
    EntryRoute() || GlossaryRoute() => Destination.encyclopedia,
    DiagramRoute() => Destination.diagrams,
    TopicRoute() => Destination.topics,
    WalkthroughRoute() => Destination.walkthroughs,
  };

  /// Builds the frame.
  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      _command(LogicalKeyboardKey.keyK): _searchFocus.requestFocus,
      _command(LogicalKeyboardKey.keyD): widget.onToggleDark,
      const SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true): () => _move(_history.back),
      const SingleActivator(LogicalKeyboardKey.arrowRight, alt: true): () => _move(_history.forward),
      const SingleActivator(LogicalKeyboardKey.escape): () => setState(_search.clear),
    },
    // A scope, so that focus stays inside the shortcuts when a focused widget disappears.
    child: FocusScope(
      autofocus: true,
      child: Scaffold(
        body: Column(
          children: [
            _header(context),
            if (_notice case final notice?)
              MaterialBanner(
                content: Text(notice),
                actions: [TextButton(onPressed: () => setState(() => _notice = null), child: const Text('Dismiss'))],
              ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: MediaQuery.textScalerOf(context).scale(190).clamp(190, 300),
                    child: ListView(
                      padding: const EdgeInsets.all(Space.s),
                      children: [
                        for (final d in Destination.values)
                          ListTile(
                            title: Text(d.title),
                            selected: d == _destination,
                            selectedTileColor: tokensOf(context).surface2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.large)),
                            onTap: () => _go(PlaceRoute(d)),
                          ),
                      ],
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: _page()),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// Gradient bar with the name, history buttons, search and theme toggle.
  Widget _header(BuildContext context) {
    final white = ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => Tokens.onHeader.withValues(alpha: s.contains(WidgetState.disabled) ? 0.65 : 1),
      ),
      side: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.focused) ? const BorderSide(color: Tokens.onHeader, width: 3) : null,
      ),
    );
    final t = tokensOf(context);
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: LinearGradient(colors: Tokens.header)),
      padding: const EdgeInsets.all(10),
      // A Wrap lets the controls flow onto a second line at large text sizes.
      child: Wrap(
        spacing: Space.m,
        runSpacing: Space.s,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            'ImmunoAtlas',
            style: TextStyle(color: Tokens.onHeader, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          TextButton(
            style: white,
            onPressed: _history.canGoBack ? () => _move(_history.back) : null,
            child: const Text('‹ Back'),
          ),
          TextButton(
            style: white,
            onPressed: _history.canGoForward ? () => _move(_history.forward) : null,
            child: const Text('Forward ›'),
          ),
          SizedBox(
            width: 440,
            child: TextField(
              controller: _search,
              focusNode: _searchFocus,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: t.text),
              decoration: InputDecoration(
                isDense: true,
                hintText: defaultTargetPlatform == TargetPlatform.macOS ? 'Search (Cmd+K)' : 'Search (Ctrl+K)',
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Radii.medium),
                  borderSide: const BorderSide(color: Tokens.onHeader, width: 3),
                ),
              ),
            ),
          ),
          TextButton(
            style: white,
            onPressed: widget.onToggleDark,
            child: Text(Theme.of(context).brightness == Brightness.dark ? 'Light mode' : 'Dark mode'),
          ),
        ],
      ),
    );
  }

  /// A heading and a message, for empty and not-yet-available states.
  Widget _message(String title, String text) =>
      ListView(padding: const EdgeInsets.all(Space.xxl), children: [Heading(title, large: true), Text(text)]);

  /// Chooses the page for the current route or search.
  Widget _page() {
    final ContentBundle bundle;
    switch (widget.content) {
      case ContentFailed(:final details):
        return _message(
          'Content could not be loaded',
          kDebugMode ? details : 'ImmunoAtlas could not load its content. Please reinstall the app.',
        );
      case ContentReady(bundle: final ready):
        bundle = ready;
    }
    final query = _search.text.trim();
    if (query.isNotEmpty) {
      return SearchResults(query: query, hits: _index?.search(query) ?? const [], onOpen: _open);
    }
    switch (_history.current) {
      case EntryRoute(:final entryId):
        final entry = bundle.entries.where((e) => e.id == entryId).firstOrNull;
        return entry == null
            ? _message('Not found', 'That entry is not in this version.')
            // The key resets scroll position for each entry.
            : EntryPage(
                key: ValueKey(entryId),
                entry: entry,
                bundle: bundle,
                onOpen: _open,
                onOpenDiagram: (id) => _go(DiagramRoute(id)),
                openLink: widget.openLink,
              );
      case DiagramRoute(:final diagramId):
        final diagram = bundle.diagrams.where((d) => d.id == diagramId).firstOrNull;
        return diagram == null
            ? _message('Not found', 'That diagram is not in this version.')
            : DiagramViewerPage(
                key: ValueKey(diagramId),
                diagram: diagram,
                bundle: bundle,
                onOpenEntry: _open,
                savePng: widget.savePng,
              );
      case TopicRoute(:final topicId):
        final topic = bundle.topics.where((t) => t.id == topicId).firstOrNull;
        return topic == null
            ? _message('Not found', 'That topic is not in this version.')
            : TopicPage(
                key: ValueKey(topicId),
                topic: topic,
                bundle: bundle,
                onOpen: _open,
                onOpenDiagram: (id) => _go(DiagramRoute(id)),
                openLink: widget.openLink,
              );
      case WalkthroughRoute(:final walkthroughId):
        final walkthrough = bundle.walkthroughs.where((w) => w.id == walkthroughId).firstOrNull;
        return walkthrough == null
            ? _message('Not found', 'That walkthrough is not in this version.')
            : WalkthroughPlayerPage(
                key: ValueKey(walkthroughId),
                walkthrough: walkthrough,
                bundle: bundle,
                openLink: widget.openLink,
              );
      case GlossaryRoute():
        return GlossaryPage(entries: bundle.entries, onOpen: _open);
      case PlaceRoute(:final destination):
        return switch (destination) {
          Destination.encyclopedia => BrowsePage(
            entries: bundle.entries,
            filters: _filters,
            onOpen: _open,
            onGlossary: () => _go(const GlossaryRoute()),
          ),
          Destination.topics => TopicListPage(topics: bundle.topics, onOpen: (id) => _go(TopicRoute(id))),
          Destination.about => AboutPage(bundle: bundle, openLink: widget.openLink),
          Destination.diagrams => DiagramGalleryPage(diagrams: bundle.diagrams, onOpen: (id) => _go(DiagramRoute(id))),
          Destination.walkthroughs => WalkthroughListPage(
            walkthroughs: bundle.walkthroughs,
            onOpen: (id) => _go(WalkthroughRoute(id)),
          ),
          Destination.study => StudyPage(
            bundle: bundle,
            progress: widget.progress,
            onProgress: widget.onProgress,
            onOpenEntry: _open,
            openLink: widget.openLink,
            save: widget.savePng,
          ),
        };
    }
  }
}
