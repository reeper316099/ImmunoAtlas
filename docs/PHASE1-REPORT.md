# Phase 1 report (2026-12-02)

## Differences from the spec that need a decision
1. **OpenStax is out.** Microbiology and A&P 2e say CC BY-NC-SA 4.0 (not CC BY) and: "This book may not be used in the
   training of large language models or otherwise be ingested into large language models or generative AI offerings
   without OpenStax's prior written permission." Biology 2e: same, per a helper's read. Before the notice was found, a
   helper agent had fetched some chapter introduction pages. Nothing from them is used.
2. **flutter_svg depends on `http`**, a networking package.
3. **Flutter 3.50 moved Material** into the `material_ui` package (the new template imports it).
4. **glados** (property testing) was last published 2023-12. Use our own seeded random tests.

## Content sources
| Source | Version | License (quoted) | Attribution | Access |
|---|---|---|---|---|
| Cell Ontology | v2026-11-13 | file metadata: `creativecommons.org/licenses/by/4.0/` | creator, license link, note changes, release | GitHub release |
| Marshall et al., "An introduction to immunology and immunopathology" (2018), PMC6156898 | article | "distributed under the terms of the Creative Commons Attribution 4.0 International License" | authors, source, license link, note changes | Europe PMC XML |
| "Introduction to immunology and immune disorders" (2024), PMC11656891 | article | "licensed under a Creative Commons Attribution 4.0 International License" | same | Europe PMC XML |
| Other CC BY reviews, one per topic | per article | checked per article before citing | same | Europe PMC XML |
| NCI (cancer.gov) text | page date | "all text within National Cancer Institute (NCI) products is free of copyright" (helper's read) | credit NCI | web |
| Gene Ontology | release date | "licensed under the Creative Commons Attribution 4.0 Unported License" (helper's read) | state release | web |

Not usable or not checked: NIAID refused the fetch (403); NCBI Bookshelf and StatPearls showed a bot check; CD marker
lists (HCDM) were not checked.

- CD markers: no separate list. Use only those found in a cited source.
- Figures: none used from anywhere.
- Review articles are narrower and less uniform than a textbook. A human check against your own course textbook would help.
- Coverage gaps found by title search: antibody structure, lymph node, spleen, hypersensitivity. Vaccines, tolerance and
  mucosal tissue searches failed (server 503) and need a retry.

## Cell Ontology
- File: `cl-basic.json`, 8,109,710 bytes, SHA-256 `a52f630de5ed1649541835a5fe2f1417c282dac5e173b563e5d79afcbeb64a96`.
- 3,967 CL classes, 278 obsolete.
- `leukocyte` (CL:0000738) subtree: 576 terms, 573 with definitions, 401 with synonyms, 145 with several parents.
- `hematopoietic cell` (CL:0000988) subtree: 722 terms, 714 with definitions.
- 50 labels in the leukocyte subtree mention human, mouse or murine.
- Synonyms are typed (for example broad synonyms), so they are not all safe as aliases.
- Import plan: do not import 576 entries. Keep a hand-written list of IDs for our cells and pull label, definition,
  exact synonyms and `is_a` parents. Fail if an ID is missing or obsolete.

## Toolchain
- Flutter 3.50.1 stable, Dart 3.14.0, Xcode 27.2, CocoaPods 1.17.0.
- A release macOS build of the prototype ran successfully (about 40 MB, x86_64 + arm64, ad-hoc signed). The app window
  was not clicked through by hand.
- `flutter doctor`: remaining warnings are Android tools and iOS simulator runtimes; neither blocked the Mac build.
- Linux packages (Flutter docs): `clang cmake ninja-build pkg-config libgtk-3-dev libstdc++-12-dev`.
- Windows: Visual Studio (not VS Code) with the desktop C++ workload.
- `integration_test` under xvfb: not run (no Linux here); CI only.
- Minimum window size: macOS `contentMinSize`, Windows `WM_GETMINMAXINFO`, Linux GTK geometry hints. Not tested.
- Remembering size and position: try `window_manager` 0.7.2. It was published 2026-12-01 on a new 0.x `nativeapi`
  base, so verify it in Phase 2.

## Packages (latest on 2026-12-02)
path_provider 2.1.6, file_selector 1.1.0, url_launcher 6.3.3, pdf 3.13.1, xml 7.1.0, window_manager 0.7.2,
flutter_lints 6.0.0; pipeline: requests 2.34.2, pytest 9.2.0, ruff 0.17.6.
Skip `printing` (pdf plus a save dialog is enough).

## Diagram engines
Prototype in `prototypes/diagram_engine`; screenshots in its `shots/` folder. `flutter analyze`: no issues. 9 tests passed
(hotspot taps, one semantics label, renders for step, layer and 150% text). The biology in it is placeholder.

| | (a) SVG + overlay | (b) JSON + CustomPainter |
|---|---|---|
| Authoring and review | Easier; any SVG viewer | Verbose; needs our renderer to preview |
| Hotspots | Separate rectangles | Same overlay; can also hit-test real shapes (not built) |
| Step animation | Re-parse and cross-fade whole image | Per-element fade |
| Layer toggles | Edit XML | Skip elements |
| 150% text scale | **Ignored** | Scales, but labels spill out of shapes |
| PNG export | RepaintBoundary works | RepaintBoundary works |
| Accessibility | Overlay semantics | Overlay semantics |
| Per frame, debug build | ~142 us XML filtering only | ~61 us drawing commands only (not comparable totals) |
| Dependencies | flutter_svg, which pulls in `http` | none |

**Recommendation: (b).** It respects text scaling and keeps networking packages out. Cost: we write the format, renderer and
validator, and need rules for label wrapping. The `xml` package is then not needed.

## Algorithms
See `../ALGORITHMS.md`.

## Packaging
| OS | Format | Tool | Status |
|---|---|---|---|
| macOS | .dmg | built-in `hdiutil` | built and verified here (17 MB prototype) |
| Linux | .deb | `dpkg-deb` | CI only. AppImage avoided: appimagetool only offers a "continuous" release |
| Windows | installer .exe | Inno Setup (7.1.1) | CI only; availability on the runner not verified |

## Offline proof plan
1. CI reads `flutter pub deps --no-dev` and fails on a denylist (`http`, `dio`, `web_socket_channel`, `grpc`, and similar).
2. A test scans `lib/` for `HttpClient`, sockets, `Image.network` and `NetworkImage`.
3. A test fails if `Release.entitlements` contains `com.apple.security.network.client`. The template does not.
   `DebugProfile.entitlements` has `network.server` for developer tools; it is not in release.
4. Check the signed release app's entitlements too. The prototype shows `app-sandbox` and `get-task-allow`.
5. Manual run with networking off.

Also for Phase 2: file save dialogs need the user-selected file entitlement; the template bundles Material icons
(a font, license to record) and `cupertino_icons` (remove).

## Correction (Milestone B)
`file_selector` cannot be used: `file_selector_platform_interface` depends on `http`. Phase 1 checked only direct
dependencies. Save dialogs are now native runner code.
