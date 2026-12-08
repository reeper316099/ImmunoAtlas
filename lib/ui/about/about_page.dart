/// Sources, licenses, attributions and limitations.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/bundle.dart';
import '../encyclopedia/common.dart';
import '../theme/components.dart';
import '../theme/theme.dart';

/// Where the ontology data comes from (mirrors pipeline/release.json).
const String ontologyRelease = 'v2026-11-13';
const String ontologyUrl = 'https://github.com/obophenotype/cell-ontology/releases/tag/$ontologyRelease';

/// The About page.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key, required this.bundle, required this.openLink});

  final ContentBundle bundle;
  final Future<bool> Function(String url) openLink;

  /// Builds the statements and the source list.
  @override
  Widget build(BuildContext context) {
    // One block per distinct source, listing the sections used.
    final sources = <String, List<String>>{};
    for (final c in bundle.citations) {
      sources.putIfAbsent(c.source, () => []).add(c.locator);
    }
    Widget link(String url) => TextButton(onPressed: () => openLink(url), child: Text(url));
    final small = Theme.of(context).textTheme.bodySmall;
    return ListView(
      padding: const EdgeInsets.all(Space.xxl),
      children: [
        ReadingColumn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Heading('About ImmunoAtlas', large: true),
              const Notice(label: 'Educational use', text: 'This app teaches immunology. It is not medical advice.'),
              const Notice(
                label: 'Offline',
                text: 'The app makes no network requests. Source links open in your own web browser.',
              ),
              const Notice(
                label: 'Review status',
                text:
                    'Content was written with AI help. Entries marked Draft have not been checked by a person against '
                    'the source.',
              ),
              const Notice(
                label: 'Limitations',
                text:
                    'The explanatory facts currently rest on a single review article from 2018, so they are brief, '
                    'have no second source to compare against, and may not reflect newer research.',
              ),
              const Notice(
                label: 'Diagrams',
                text:
                    'Every diagram was drawn from scratch for this project with AI help, from the cited facts. None is '
                    'copied, traced or adapted from an existing figure. They are schematic and not to scale.',
              ),
              const Heading('Sources for facts'),
              for (final MapEntry(key: source, value: sections) in sources.entries)
                Panel(
                  children: [
                    Text(source, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: Space.s),
                    Text('Sections cited: ${sections.join('; ')}'),
                    for (final c in bundle.citations.where((c) => c.source == source).take(1)) ...[
                      const SizedBox(height: Space.s),
                      Text(
                        'License: ${c.license}. Accessed ${c.accessed}. Our text restates facts in our own words.',
                        style: small,
                      ),
                      link(c.url),
                    ],
                  ],
                ),
              const Heading('Cell Ontology'),
              Panel(
                children: [
                  const Text(
                    'Names and definitions of cell types come from the Cell Ontology, release $ontologyRelease, '
                    'licensed CC BY 4.0. A subset of terms was selected and reformatted.',
                  ),
                  link(ontologyUrl),
                  link('https://creativecommons.org/licenses/by/4.0/'),
                ],
              ),
              const Heading('Licences'),
              Panel(
                children: [
                  const Text('ImmunoAtlas code: MIT. Its text, diagrams and icon: CC BY 4.0, by reeper316099.'),
                  const Text('Interface icons: Material Icons by Google, CC BY 4.0.'),
                  const SizedBox(height: Space.s),
                  OutlinedButton(
                    onPressed: () => showLicensePage(context: context, applicationName: 'ImmunoAtlas'),
                    child: const Text('Open-source licences'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
