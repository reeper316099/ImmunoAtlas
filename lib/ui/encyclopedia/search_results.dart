/// Instant results, grouped by type, with matches highlighted and an explanation.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/entry.dart';
import '../../domain/search/search_index.dart';
import '../../domain/search/tokenizer.dart';
import '../theme/components.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Plain-words reason a result appeared.
String explain(SearchHit hit) => switch (hit.tier) {
  MatchTier.exactTitle => 'Your search is exactly this title.',
  MatchTier.exactAlias => 'Your search is exactly another name for this entry.',
  MatchTier.ranked => [
    for (final MapEntry(key: term, value: fields) in hit.matches.entries)
      '"$term" found in ${fields.map((f) => switch (f) {
        SearchField.title => 'the title',
        SearchField.aliases => 'another name',
        SearchField.oneLine => 'the short description',
        SearchField.body => 'the text',
      }).join(', ')}',
  ].join('; '),
};

/// Splits [text] into spans, marking words whose folded form is a matched term.
List<TextSpan> highlight(String text, Set<String> terms, TextStyle marked) {
  final spans = <TextSpan>[];
  var end = 0;
  for (final match in RegExp(r'[^\s\-.,;:()/]+').allMatches(text)) {
    final word = match.group(0) ?? '';
    if (!terms.contains(compactKey(word))) continue;
    spans
      ..add(TextSpan(text: text.substring(end, match.start)))
      ..add(TextSpan(text: word, style: marked));
    end = match.end;
  }
  return spans..add(TextSpan(text: text.substring(end)));
}

/// The results list.
class SearchResults extends StatelessWidget {
  const SearchResults({super.key, required this.query, required this.hits, required this.onOpen});

  final String query;
  final List<SearchHit> hits;
  final ValueChanged<String> onOpen;

  /// Builds groups in the order of their best result.
  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    final marked = TextStyle(backgroundColor: t.accentFill, color: t.onAccentFill, fontWeight: FontWeight.bold);
    final groups = <EntryType, List<SearchHit>>{};
    for (final h in hits) {
      groups.putIfAbsent(h.entry.type, () => []).add(h);
    }
    return ListView(
      padding: const EdgeInsets.all(Space.xxl),
      children: [
        const Heading('Search results', large: true),
        if (hits.isEmpty)
          ReadingColumn(
            child: EmptyState(
              icon: Icons.search_off,
              title: 'No results for "$query"',
              text: 'Try another spelling, or open the glossary.',
            ),
          )
        else
          Text(
            '${hits.length} ${hits.length == 1 ? 'result' : 'results'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        for (final MapEntry(key: type, value: group) in groups.entries) ...[
          ReadingColumn(child: Heading(typeName(type))),
          for (final hit in group)
            ReadingColumn(
              child: RowCard(
                title: Text.rich(TextSpan(children: highlight(hit.entry.title, hit.matches.keys.toSet(), marked))),
                subtitle: Text.rich(
                  TextSpan(children: highlight(hit.entry.oneLine.text, hit.matches.keys.toSet(), marked)),
                ),
                trailing: _Why(explain(hit)),
                onTap: () => onOpen(hit.entry.id),
              ),
            ),
        ],
      ],
    );
  }
}

/// "Why this result?". A button, so the explanation can be opened by keyboard as well as by pointer.
class _Why extends StatefulWidget {
  const _Why(this.reason);

  final String reason;

  /// Creates the state.
  @override
  State<_Why> createState() => _WhyState();
}

/// Holds the handle that opens the tooltip.
class _WhyState extends State<_Why> {
  final GlobalKey<TooltipState> _tooltip = GlobalKey();

  /// Builds the button; hovering still shows the tooltip too.
  @override
  Widget build(BuildContext context) => Tooltip(
    key: _tooltip,
    message: widget.reason,
    triggerMode: TooltipTriggerMode.manual,
    child: TextButton(
      onPressed: () => _tooltip.currentState?.ensureTooltipVisible(),
      child: Text('Why?', semanticsLabel: 'Why this result: ${widget.reason}'),
    ),
  );
}
