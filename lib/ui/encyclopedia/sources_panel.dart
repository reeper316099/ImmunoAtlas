/// The side panel that shows where a fact can be checked.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/entry.dart';
import 'common.dart';
import '../theme/theme.dart';

/// Slides a panel in from the right. Esc or Close dismisses it.
Future<void> showSources(BuildContext context, List<Citation> citations, Future<bool> Function(String) openLink) =>
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close sources',
      transitionDuration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.panel,
      transitionBuilder: (context, animation, _, child) => SlideTransition(
        position: animation.drive(Tween(begin: const Offset(1, 0), end: Offset.zero)),
        child: child,
      ),
      pageBuilder: (dialog, _, _) => Align(
        alignment: Alignment.centerRight,
        child: Material(
          elevation: Elevations.dialog,
          child: SizedBox(
            width: 420,
            height: double.infinity,
            child: ListView(
              padding: const EdgeInsets.all(Space.xl),
              children: [
                const Heading('Source', large: true),
                for (final c in citations) ...[
                  Text(c.source),
                  const SizedBox(height: Space.s),
                  Text('Section: ${c.locator}'),
                  Text('License: ${c.license}'),
                  Text('Accessed: ${c.accessed}'),
                  SelectableText(c.url),
                  const SizedBox(height: Space.s),
                  OutlinedButton(onPressed: () => openLink(c.url), child: const Text('Open in your web browser')),
                ],
                const SizedBox(height: Space.m),
                TextButton(autofocus: true, onPressed: () => Navigator.of(dialog).pop(), child: const Text('Close')),
              ],
            ),
          ),
        ),
      ),
    );
