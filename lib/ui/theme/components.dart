/// Small building blocks shared by screens: focus ring, reading column, panel, row card, clickable
/// card, segmented control, badge, empty state, entrance motion and destructive button styles. See lib/dev/component_gallery.dart.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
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

/// Fades something in while it rises a few pixels, once, when it first appears. Only opacity and
/// paint position change, so nothing is laid out again. Still when the system asks for less motion.
class Appear extends StatelessWidget {
  const Appear({super.key, required this.child, this.duration = Motion.base, this.rise = Space.s});

  final Widget child;
  final Duration duration;
  final double rise;

  /// Builds the entrance. The wrappers stay in place afterwards, so the child keeps its state.
  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: still ? Duration.zero : duration,
      curve: Motion.ease,
      child: RepaintBoundary(child: child),
      builder: (context, value, child) => Opacity(
        opacity: value,
        // Screen readers get the content at once, not when the fade ends.
        alwaysIncludeSemantics: true,
        child: Transform.translate(offset: Offset(0, rise * (1 - value)), child: child),
      ),
    );
  }
}

/// Grows something into place with a slight overshoot, once. A small reward for finishing.
class Pop extends StatelessWidget {
  const Pop({super.key, required this.child});

  final Widget child;

  /// Builds the entrance, or the child at full size when the system asks for less motion.
  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0.6, end: 1),
      duration: still ? Duration.zero : Motion.base,
      curve: Curves.easeOutBack,
      child: child,
      builder: (context, value, child) => Transform.scale(scale: value, child: child),
    );
  }
}

/// Keeps long text at a comfortable line length, against the left edge.
class ReadingColumn extends StatelessWidget {
  const ReadingColumn({super.key, required this.child, this.maxWidth = 760});

  final Widget child;
  final double maxWidth;

  /// Builds the column.
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

/// A full-width raised surface that groups related things. Lines up with notices.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.children});

  final List<Widget> children;

  /// Builds the card with its contents stacked.
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Card(
      margin: const EdgeInsets.symmetric(vertical: Space.xs),
      child: Padding(
        padding: const EdgeInsets.all(Space.l),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      ),
    ),
  );
}

/// One clickable row of a list, as its own card.
class RowCard extends StatelessWidget {
  const RowCard({super.key, required this.title, required this.onTap, this.subtitle, this.icon, this.trailing});

  final Widget title;
  final VoidCallback onTap;
  final Widget? subtitle, trailing;
  final IconData? icon;

  /// Builds the row. A chevron shows it opens something unless another trailing widget is given.
  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    return FocusRing(
      inset: const EdgeInsets.symmetric(vertical: Space.xs),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: Space.xs),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: icon == null ? null : Icon(icon, color: t.primary),
          title: title,
          subtitle: subtitle,
          trailing: trailing ?? Icon(Icons.chevron_right, color: t.textMuted),
          onTap: onTap,
        ),
      ),
    );
  }
}

/// A ring around a whole area that takes keys itself, such as flashcard review. It shows only while
/// [node] itself has focus and the last thing used was the keyboard, so mouse users never see it.
class KeyAreaRing extends StatefulWidget {
  const KeyAreaRing({super.key, required this.node, required this.child});

  final FocusNode node;
  final Widget child;

  /// Creates the state.
  @override
  State<KeyAreaRing> createState() => _KeyAreaRingState();
}

/// Watches focus, keys and clicks without handling any of them.
class _KeyAreaRingState extends State<KeyAreaRing> {
  bool _keyboard = false;

  /// Starts watching.
  @override
  void initState() {
    super.initState();
    widget.node.addListener(_refresh);
    HardwareKeyboard.instance.addHandler(_onKey);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
  }

  /// Stops watching.
  @override
  void dispose() {
    widget.node.removeListener(_refresh);
    HardwareKeyboard.instance.removeHandler(_onKey);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    super.dispose();
  }

  /// Redraws.
  void _refresh() {
    if (mounted) setState(() {});
  }

  /// Notes that the keyboard is in use, and leaves the key for others.
  bool _onKey(KeyEvent event) {
    if (!_keyboard) {
      _keyboard = true;
      _refresh();
    }
    return false;
  }

  /// Notes that the pointer is in use.
  void _onPointer(PointerEvent event) {
    if (_keyboard && event is PointerDownEvent) {
      _keyboard = false;
      _refresh();
    }
  }

  /// Builds the child with the ring just outside it, so nothing moves.
  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    fit: StackFit.passthrough,
    children: [
      widget.child,
      if (_keyboard && widget.node.hasPrimaryFocus)
        Positioned(
          left: -Space.s,
          top: -Space.s,
          right: -Space.s,
          bottom: -Space.s,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: tokensOf(context).accent, width: 3),
                borderRadius: BorderRadius.circular(Radii.large),
              ),
            ),
          ),
        ),
    ],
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
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.action,
    this.pop = false,
  });

  final IconData icon;
  final String title, text;
  final Widget? action;

  /// Whether the icon pops in, for good news.
  final bool pop;

  /// Builds the centred block.
  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    final styles = Theme.of(context).textTheme;
    final badge = DecoratedBox(
      decoration: BoxDecoration(color: t.surface2, shape: BoxShape.circle),
      child: Padding(
        padding: const EdgeInsets.all(Space.l),
        child: Icon(icon, size: 32, color: t.primary),
      ),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(Space.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (pop) Pop(child: badge) else badge,
              const SizedBox(height: Space.m),
              Semantics(
                header: true,
                child: Text(title, style: styles.titleLarge, textAlign: TextAlign.center),
              ),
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
