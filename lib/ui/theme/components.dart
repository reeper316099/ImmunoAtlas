/// Small building blocks shared by screens: focus ring, clickable card, segmented control,
/// badge, empty state and the style for destructive buttons. See lib/dev/component_gallery.dart.
library;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Draws a coral ring while anything inside has keyboard focus. It does not take focus itself.
class FocusRing extends StatefulWidget {
  const FocusRing({super.key, required this.child, this.inset = EdgeInsets.zero, this.radius = Radii.large});

  final Widget child;

  /// Space between this widget's bounds and the visible shape, such as a card's margin.
  final EdgeInsets inset;
  final double radius;

  /// Creates the state.
  @override
  State<FocusRing> createState() => _FocusRingState();
}

/// Remembers whether to show the ring.
class _FocusRingState extends State<FocusRing> {
  bool _show = false;

  /// Builds the child with the ring laid over it.
  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    // A mouse click also focuses, so only keyboard focus shows the ring.
    onFocusChange: (has) =>
        setState(() => _show = has && FocusManager.instance.highlightMode == FocusHighlightMode.traditional),
    child: Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        if (_show)
          Positioned.fill(
            child: IgnorePointer(
              child: Padding(
                padding: widget.inset,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: tokensOf(context).accent, width: 3),
                    borderRadius: BorderRadius.circular(widget.radius),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// A whole-card button that rises a little under the pointer.
class LiftCard extends StatefulWidget {
  const LiftCard({super.key, required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  /// Creates the state.
  @override
  State<LiftCard> createState() => _LiftCardState();
}

/// Tracks hover.
class _LiftCardState extends State<LiftCard> {
  bool _hover = false;

  /// Builds the card. Material animates the shadow between the two depths.
  @override
  Widget build(BuildContext context) => FocusRing(
    inset: const EdgeInsets.all(Space.xs),
    child: Card(
      clipBehavior: Clip.antiAlias,
      elevation: _hover ? Elevations.menu : Elevations.card,
      child: InkWell(onTap: widget.onTap, onHover: (h) => setState(() => _hover = h), child: widget.child),
    ),
  );
}

/// A pill-shaped tray for a set of choice chips where exactly one is picked.
class Segmented extends StatelessWidget {
  const Segmented({super.key, required this.children});

  final List<Widget> children;

  /// Builds the tray. Chips wrap onto more lines when space runs out.
  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(Radii.large + 8)),
      child: Padding(
        padding: const EdgeInsets.all(Space.xs),
        // Each chip sits on its own Material painted in the canvas colour; make that see-through.
        child: Theme(
          data: Theme.of(context).copyWith(canvasColor: Colors.transparent),
          child: ChipTheme(
            data: Theme.of(context).chipTheme.copyWith(
              color: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.selected) ? t.surface : Colors.transparent,
              ),
              // The edge, not only the fill, marks the picked chip.
              side: WidgetStateBorderSide.resolveWith(
                (s) => s.contains(WidgetState.focused)
                    ? BorderSide(color: t.accent, width: 3)
                    : BorderSide(color: s.contains(WidgetState.selected) ? t.primary : Colors.transparent),
              ),
            ),
            child: Wrap(spacing: Space.xs, runSpacing: Space.xs, children: children),
          ),
        ),
      ),
    );
  }
}

/// A coloured dot and its name in a pill, so colour is never the only clue.
class DotBadge extends StatelessWidget {
  const DotBadge({super.key, required this.color, required this.label});

  final Color color;
  final String label;

  /// Builds the pill.
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: tokensOf(context).surface2, borderRadius: BorderRadius.circular(Radii.pill)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    ),
  );
}

/// What a page shows when it has nothing to list: an icon, what happened and what to do next.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.text, this.action});

  final IconData icon;
  final String title, text;
  final Widget? action;

  /// Builds the centred block.
  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    final styles = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(Space.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: t.surface2, shape: BoxShape.circle),
                child: Padding(
                  padding: const EdgeInsets.all(Space.l),
                  child: Icon(icon, size: 32, color: t.primary),
                ),
              ),
              const SizedBox(height: Space.m),
              Text(title, style: styles.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: Space.xs),
              Text(text, textAlign: TextAlign.center),
              if (action case final action?) ...[const SizedBox(height: Space.l), action],
            ],
          ),
        ),
      ),
    );
  }
}

/// A solid button for the action that destroys something.
ButtonStyle dangerFilled(Tokens t) =>
    FilledButton.styleFrom(backgroundColor: t.danger, foregroundColor: t.surface, shadowColor: Colors.transparent);

/// An outlined button that leads to a destructive step. Keeps the coral focus ring.
ButtonStyle dangerOutlined(Tokens t) => ButtonStyle(
  foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? null : t.danger),
  side: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.focused)
        ? BorderSide(color: t.accent, width: 3)
        : BorderSide(color: s.contains(WidgetState.disabled) ? t.border : t.danger),
  ),
);
