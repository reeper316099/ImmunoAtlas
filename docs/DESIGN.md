# Design

The look is called "Layers": a faintly lavender page with raised white cards (dark: deep indigo with
edged cards), pill-shaped controls and an indigo-to-teal header. Calm, for reading and short study sessions.

## Tokens
Tokens are named design values, so screens say "card spacing" instead of "16". All live in
[`lib/ui/theme/tokens.dart`](../lib/ui/theme/tokens.dart); [`theme.dart`](../lib/ui/theme/theme.dart)
turns them into the app theme. Get colours with `tokensOf(context)`.

| Group | Values |
|---|---|
| `Space` | `xs` 4, `s` 8, `m` 12, `l` 16, `xl` 20, `xxl` 24 (page padding), `xxxl` 32 |
| `Radii` | `small` 8, `medium` 12 (fields, notices), `large` 16 (cards), `pill` |
| `Elevations` (shadow depth) | `flat`, `card`, `raised`, `menu`, `dialog` |
| `Motion` | `fast` 120 ms, `panel` 180 ms, `base` 200 ms, ease-out |

| Colour role | Use |
|---|---|
| `bg`, `surface`, `surface2`, `surface3` | page, card, tinted box, progress track |
| `border`, `control` | quiet divider; edge of something you can press |
| `text`, `textMuted` | body; secondary lines |
| `primary`, `onPrimary` | main action, selected navigation, links |
| `secondary` | second brand colour (teal) |
| `accent` | keyboard focus rings and diagram highlights only |
| `success`, `warning`, `danger` | states, always with words and an icon |
| `granulocytes`, `monocytes`, `lymphocytes`, `otherCells` | cell families, always with the family name |

There is no z-index scale: Flutter stacks things in widget order.

**Type:** the system font. `headlineMedium` for the page title, `titleLarge` for sections, `titleMedium`
for card titles, `bodyMedium` (15) for text, `bodySmall` for muted detail. Use tabular figures for numbers
that change or line up.

## Components
In [`lib/ui/theme/components.dart`](../lib/ui/theme/components.dart) unless noted. See them all with:

```bash
flutter run -d macos -t lib/dev/component_gallery.dart
```

| Component | When |
|---|---|
| `ReadingColumn` | keep text and lists at a comfortable width (760) |
| `Panel` | group related things in a card |
| `RowCard` | one clickable row of a list |
| `LiftCard` | a whole card that is one button |
| `Segmented` | pick exactly one of a few choices |
| `DotBadge` | a colour that needs its name |
| `EmptyState` | nothing to show: icon, what happened, what to do |
| `Heading`, `Notice` (`encyclopedia/common.dart`) | section headings; draft, simplified and safety notes |
| `FocusRing`, `KeyAreaRing` | visible keyboard focus where a control does not draw its own |
| `Appear`, `Pop` | entrance motion |
| `dangerFilled`, `dangerOutlined` | destructive actions |

Buttons: `FilledButton` for the one main action on a screen, `OutlinedButton` for others, `TextButton`
for quiet ones. Chips are for filters and links to related things.

## Motion
Five moments: a new page, a revealed flashcard answer, quiz feedback, mastery bars filling and the check
when a deck is finished. All are 200 ms or less and change only opacity or paint, never layout.

Anything that moves must check `MediaQuery.disableAnimationsOf(context)` and use no duration when it is
true. On macOS that value comes from [`motion_preference.dart`](../lib/ui/theme/motion_preference.dart)
and the Swift runner, because Flutter's macOS engine does not report "Reduce motion". Windows does not
report it either.

## Adding a screen
1. Add a route in `lib/domain/navigation/routes.dart`. Give it `==` and `hashCode`: the page fade and
   history both rely on equal routes being the same page.
2. Add a case to `_page()` and `_destination` in `lib/ui/shell/shell.dart`. A new sidebar entry also
   needs a `Destination` and an icon in `_navIcons`.
3. Build it as: page padding `Space.xxl`, `Heading(title, large: true)`, then content in a `ReadingColumn`.
4. Give every list an `EmptyState`.
5. Add the screen to both audits in `test/screenshots/`, then run:

```bash
scripts/check.sh
```

```bash
AUDIT=1 flutter test test/screenshots/keyboard_audit_test.dart test/screenshots/layout_audit_test.dart
```

## Do and don't
- Do take colours, spacing and radii from tokens. Don't write a colour anywhere else.
- Do pair colour with words, an icon or a shape. Don't let colour carry meaning alone.
- Do keep one main action per screen. Don't add a second glowing button.
- Do keep the four flashcard ratings looking equal, so none is suggested.
- Don't put a card around something that pushes the main picture off screen.
- Don't add blur, gradients on text, emoji as icons or decorative movement.
- Don't add a package, font or icon set without recording its licence in
  [THIRD-PARTY-LICENSES.md](../THIRD-PARTY-LICENSES.md) and getting approval.

## Checks
| What | Command |
|---|---|
| Contrast of every colour pair | `CONTRAST=1 flutter test test/unit/theme_test.dart` |
| Keyboard reach and visible focus (macOS) | `AUDIT=1 flutter test test/screenshots/keyboard_audit_test.dart` |
| Window sizes and text up to 200% | `AUDIT=1 flutter test test/screenshots/layout_audit_test.dart` |
| Pictures (set `SHOTS_DIR` to an existing folder) | `SCREENSHOTS=1 flutter test test/screenshots/screenshots_test.dart` |

Without `SHOTS_DIR`, the last one overwrites `docs/screenshots`. Results from the redesign are in
[GLOWUP-VERIFICATION.md](GLOWUP-VERIFICATION.md).
