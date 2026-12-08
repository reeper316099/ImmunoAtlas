# ImmunoAtlas

An offline desktop app for learning how the immune system works: cited encyclopedia entries, original diagrams,
walkthroughs, flashcards and quizzes. Built with Flutter for macOS, Windows and Linux.

> **Educational only, not medical advice.** The content is a **draft**: written with AI help, based on a single 2018
> review article, and not yet checked by a person.

![Browsing the encyclopedia](docs/screenshots/browse-light.png)

| Diagram | Walkthrough |
|---|---|
| ![Antigen presentation](docs/screenshots/diagram-antigen-presentation-light.png) | ![Walkthrough](docs/screenshots/walkthrough-dark.png) |

Screenshots come from Flutter's test renderer, so they differ slightly from the real window. They show the
current source; the v0.1.0 installers have the earlier look.

## Download
Get the v0.1.0 installers for macOS, Windows and Linux from the
[Releases page](https://github.com/reeper316099/ImmunoAtlas/releases). They are unsigned; see
[install steps](docs/INSTALL.md).

## What is in it
- 35 entries (16 cells, 7 molecules, 4 processes, 3 organs, 3 disorder concepts, 2 other concepts), 121 cited facts
- Search with ranking and typo tolerance, glossary, cell lineage view
- 7 original diagrams, 4 topic pages, 3 walkthroughs
- 103 flashcards with spaced repetition, 31 quiz questions, progress view
- Export diagrams (PNG), flashcards (CSV) and study sheets (PDF)

## How it works
```
Cell Ontology release ── Python pipeline (checksum, extract) ──> cells_base.json ─┐
content/ (JSON + sources.yaml) ── validators ── build_content ────────────────────┴─> content.json
                                                                                        │ bundled in the app
 lib/domain  models, search, scheduling, quiz, timeline (no UI code)  <─────────────────┘
 lib/ui      screens and CustomPainter diagrams
 lib/data    one local progress file, save dialogs, https-only links
```
Algorithms are written from scratch and described in [ALGORITHMS.md](ALGORITHMS.md).

## Honest-science notes
- Every fact has a citation you can open from the app.
- "Simplified" labels say what a page or diagram leaves out.
- Diagrams are schematics: shapes, sizes and movement are not literal.
- Disorders are described at concept level only.
- Nothing is marked reviewed, because no person has reviewed it.

## Checks and results
Measured on 2026-12-03; details in the [testing report](docs/PHASE7-REPORT.md) and [review log](docs/REVIEW-LOG.md).
- 160 unit, widget, property and picture tests pass. Line coverage: domain 95.8%, UI 96.7%, data 84.7%.
- The later redesign was checked separately on 2026-12-07, on macOS only:
  [verification report](docs/GLOWUP-VERIFICATION.md).
- An end-to-end test passed on macOS and, in CI, on Linux. It has not run on Windows.
- Spot-check: 40 of 121 facts compared with the source by the same AI that wrote them; 1 was overstated and fixed.
  This is not an independent review.
- Offline: no networking package, API or entitlement; no sockets seen while the idle app ran.
- CI builds all three installers, installs each and checks the app stays running.

## Run from source
Needs Flutter 3.50.1 and your platform's desktop build tools.
```
flutter pub get
flutter run -d macos      # or windows, linux
scripts/check.sh          # all checks
```

## Limitations
- One source, no second opinion, may be out of date.
- Little on antibody structure and organs; nothing on the spleen, transplants or cancer immunity.
- Fewer cards and questions than planned (150 and 100). Wrong quiz options are unchecked.
- Quiz results are not saved. Labelling questions use drop-downs.
- Diagram labels shrink at large text sizes. A zoomed diagram can only be moved with a pointer.
- Windows does not pass its reduce-motion setting to the app.
- Not tried by hand: save dialogs, screen readers, use with the network off, and the Windows and Linux windows.
- Installers are unsigned. Linux package needs Ubuntu 24.04 or newer.

## How this was made
Built with substantial AI help (Claude): code, content drafts, diagrams and tests. The project owner set the
requirements and approved each phase.

## What I learned
_TODO: to be written by the project owner, in their own words._

## More
[Design](docs/DESIGN.md) · [Content guide](docs/CONTENT-GUIDE.md) · [Diagram style](docs/DIAGRAM-STYLE.md) ·
[Diagram provenance](docs/DIAGRAM-PROVENANCE.md) · [Data sources](DATA-SOURCES.md) ·
[Releasing](docs/RELEASING.md) · [Changelog](CHANGELOG.md)

## Possible next steps
1. A person reviews every entry, with a second source.
2. New CC BY sources for antibody structure and lymphoid organs, with diagrams.
3. Save quiz results and include them in progress.
4. Drag-and-drop diagram labelling.
5. Signed installers.

## License
Code: [MIT](LICENSE). Content, diagrams and icon: [CC BY 4.0](LICENSE-CONTENT.md).
