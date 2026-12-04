# Phase 7: testing report (2026-12-03)

Run on one machine: macOS 27, Apple Silicon, Flutter 3.50.1. "PASS" means run and passed here.

| Check | Result | Notes |
|---|---|---|
| Format, strict analyze | PASS | No findings. |
| Unit, widget and property tests | PASS | 159 passed. 6 opt-in tests (screenshots, timings) skipped in the normal run. |
| Coverage (lines) | PASS | domain 95.8%, data 84.7%, ui 96.7%. |
| Validators on real content | PASS | 35 entries, 7 diagrams, 103 flashcards, 31 questions. |
| Validators on broken content | PASS | `validation_test.dart`, `tools_test.dart`. |
| Fact spot-check | PASS after one fix | 40 of 121 facts; 1 overstated and fixed. AI checked its own writing; see REVIEW-LOG. |
| Diagram audit | PASS | Provenance and validator rules pass; the 7 light-mode renders were looked at for overlap and labels. Not a science review by a person. |
| Offline: static | PASS | No networking package or API in the app, no network entitlement. |
| Offline: running release app | PASS (limited) | Three launches, no network socket open 4 s after the window appeared. Idle only, not clicked through. |
| Offline: with the network turned off | NOT RUN | Needs a person: turn Wi-Fi off and use the app. |
| Integration test, macOS | PASS | `integration_test/app_test.dart`: search, entry, hotspot, walkthrough, flashcard, quiz start, PNG and CSV export, restart keeps dark mode and progress, damaged file set aside. The save dialog is replaced by a stand-in. |
| Integration test, Linux (xvfb) | PASS | Ran in CI on cb119b2 (run 47247226731), not on a local machine. |
| Integration test, Windows | NOT RUN | |
| Text contrast and control labels | PASS | Flutter's guideline checks on every destination, light and dark. Does not cover text drawn inside diagrams. |
| 150% and 200% text | PASS | No overflow. Diagram labels shrink: 43 of 67 at 150% (worst keeps 82%), 64 of 67 at 200% (worst keeps 61%). |
| Keyboard only | PASS (limited) | Tab and Enter reach every destination and open an entry; flashcard keys work. Not every control on every page. |
| Screen reader (VoiceOver) | NOT RUN | Needs a person. |
| Golden tests | PASS (limited) | 7 diagrams, light and dark, macOS only. Created today, so they only catch future changes. Skipped on CI's Linux job. |
| Screenshots | PASS | `docs/screenshots`, from the test renderer, not the real window. |
| Save dialogs | NOT RUN | Never clicked on any OS. |

## Performance
- Release app: 46 MB on disk, about 85 MB memory when idle.
- Window on screen: 4.7 s on the first launch of a fresh build, then 0.40 s and 0.42 s.
- Debug-mode timings (median): parse content 1.5 ms, build search index 7.2 ms, one search under 1 ms.
  Rerun with `PERF=1 flutter test test/screenshots/performance_test.dart`.

## Open
- `integration_test` (Flutter SDK, development only) brings in `flutter_driver`, `webdriver` and `sync_http`.
  None ship in the app.
- The release build is ad hoc signed and still has `get-task-allow`; fix in packaging.
- Content: one source, nothing reviewed by a person, below the flashcard and question targets.
