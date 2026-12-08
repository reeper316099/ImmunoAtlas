# Glow-up verification (7 December 2026)

Everything here was run on one Apple Silicon Mac. Windows and Linux were **not run**.
Pictures and audits use the shipped demo content, with no personal data.

## Checklist

| Item | Result | How it was checked |
|---|---|---|
| Colour contrast, both themes | PASS | `CONTRAST=1 flutter test test/unit/theme_test.dart`: every pair listed, text at least 4.5:1, edges and focus at least 3:1, including diagram labels |
| Keyboard reach and visible focus | PASS, one gap | `AUDIT=1 flutter test test/screenshots/keyboard_audit_test.dart`: 22 screen states in both themes. Gap below: panning a zoomed diagram |
| Text at 100, 150, 200% | PASS | `AUDIT=1 flutter test test/screenshots/layout_audit_test.dart`: no layout errors |
| Smallest, HiDPI and large windows | PASS | Same audit: 1100x720 at 1x and 2x, and 2560x1440; 65 screen states each |
| Reduced motion | PASS on macOS by simulation | `test/widget/motion_test.dart`. The real system switch has not been tried. Windows does not report it |
| Hover, pressed, focus, disabled states | PASS by construction | Standard Material controls plus the component gallery; not checked one by one by hand |
| Empty and error states | PASS | Every list page has one; content loads before the first screen, so there is no loading state |
| Colours from tokens only | PASS | No colour literals outside `lib/ui/theme/tokens.dart` |
| Motion cost | PASS | Profile build: 5 of about 990 frames over 16.7 ms, the same with and without motion |
| App size | PASS | Release app 47,856 KB before, 48,044 KB after (+0.4%) |
| Startup time | PASS | Same as before within the spread; see below |
| macOS integration test | PASS, one unexplained hang | `flutter test integration_test -d macos` on 2b3cbbe; see below |
| No new packages | PASS | `pubspec.lock` has no added dependency |

## Startup time

Time to first frame, profile builds, `flutter run --trace-startup --use-application-binary`, both
apps in sibling folders, run alternately, one copy at a time.

| Build | Runs 1 to 4 (ms) | Median |
|---|---|---|
| Before the glow-up (adc71cb) | 260, 142, 113, 147 | 145 |
| After (2b3cbbe) | 191, 142, 141, 133 | 141 |

An earlier comparison suggested the new build was about 0.2 s slower. It ran each version as one block
from a different folder, and the result did not repeat with this method. Four runs each is a small sample.

## Integration test

The first run on 2b3cbbe stopped partway through the main journey and was killed after ten minutes. The
cause is not known. The same steps passed in a headless replay, and an unchanged rerun passed in 17 s.
Both real runs printed "Failed to foreground app", so a hidden test window is a guess, not a finding.

## Fixed during this pass

- No visible focus on the flashcard keyboard area or on quiz drop-downs.
- The search result "Why?" explanation could not be opened by keyboard. It is now a button, so it adds a tab stop.
- Quiz diagram number badges used colours from outside the tokens.
- Lineage table and encyclopedia list view still had the old look.
- Topic and walkthrough lists had no empty state.
- On very large windows a diagram grew taller than the screen.
- Progress said "1 reviews".

## Known gaps

- A zoomed diagram can only be panned with a pointer. This predates the glow-up; fixing it needs new keys.
- Diagram labels shrink at larger text (64 of 67 at 200%). Predates the glow-up.
- Windows does not tell Flutter about reduced motion.
- Not run: VoiceOver, save dialogs by hand, the real "Reduce motion" switch, Windows, Linux.
- Large windows leave empty space to the right of reading columns.
