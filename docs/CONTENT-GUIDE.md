# Content guide

## Rules
- Every claim needs a fact, and every fact needs at least one citation key. If you cannot check it, leave it out.
- Write in your own words. Never paste from a source. No figures from anywhere.
- New source? Confirm its license on its own page first, then add it to `content/sources.yaml` and `DATA-SOURCES.md`.
- Disorders stay concept-level: no diagnosis, treatment or dosing. Tag disease content `disease` so the banner shows.
- Say what you left out: `"simplified": true` needs a `note`. Where sources disagree, set `differs`.

## Files
| Folder | One file holds |
|---|---|
| `content/cells`, `organs`, `molecules`, `processes`, `concepts` | one entry |
| `content/diagrams` | one diagram (see `DIAGRAM-STYLE.md`) |
| `content/topics` | one page: `heading`, `facts`, `diagram` and `entries` blocks; no free prose |
| `content/walkthroughs` | one walkthrough |
| `content/flashcards`, `content/questions` | a list |
| `content/quiz_rules.json` (optional, not present yet) | relation pairs a person has signed off |

Copy an existing file as a template. Unknown or misspelled fields are rejected.

- **Entry:** `type`, `title`, `aliases`, `oneLine`, `summary`, `sections` (text plus `factIds`), `facts`, `relations`
  (type, target, `factIds`), `diagrams`, `tags`, `cdMarkers`, `status`, optional `ontologyId`.
- **Question:** `type` is `mcq`, `trueFalse`, `match` or `labelDiagram`. Check that every wrong option is really wrong.
- A card or question shows up in a topic's deck only if that topic cites its fact or links its entry.
- A new diagram needs a `## <id>` section in `DIAGRAM-PROVENANCE.md` listing its facts.

## Build and check
```
dart run tool/validate_content.dart
dart run tool/validate_diagrams.dart
dart run tool/build_content.dart
flutter test
```
Commit `assets/data/content.json` along with your change. If a diagram changed on purpose, update its golden
pictures on macOS: `flutter test --update-goldens test/golden`.

## Reviewing (people only)
1. `dart run tool/export_review_sheet.dart` writes `build/review_sheet.md`.
2. Open the cited section and compare each fact with it.
3. Only when every fact in an entry holds, set `status` to `reviewed` with `reviewedBy` and `lastReviewed`.
4. Note what you checked in `REVIEW-LOG.md`.

An AI must never set `reviewed`.
