# Data sources

## Explanatory facts
Marshall JS, Warrington R, Watson W, Kim HL. "An introduction to immunology and immunopathology."
*Allergy, Asthma & Clinical Immunology* (2018). PMC6156898, <https://europepmc.org/article/PMC/PMC6156898>.
License: CC BY 4.0. Accessed 2026-12-02.

Changes made: facts were restated in our own words, shortened and reorganised. The authors do not endorse this app.
No figure or table was copied.

Every fact in the app currently rests on this one article. `content/sources.yaml` records which section each
citation key points to.

## Cell Ontology
Release v2026-11-13, <https://github.com/obophenotype/cell-ontology>. License: CC BY 4.0.
A hand-picked list of terms (`pipeline/immune_terms.json`) is extracted and reformatted into
`assets/data/cells_base.json`. The download is pinned by SHA-256 in `pipeline/release.json`.

## Not used
- **OpenStax** textbooks: licensed CC BY-NC-SA and their notice forbids use with generative AI. A helper fetched some
  introduction pages before the notice was found; nothing from them is used.
- Figures from any source: none. Diagrams are original (`docs/DIAGRAM-PROVENANCE.md`).

## Software shipped in the app
| Package | Version | License |
|---|---|---|
| Flutter | 3.50.1 | BSD-3-Clause |
| material_ui | 1.12.0 | BSD-3-Clause |
| path_provider | 2.1.6 | BSD-3-Clause |
| url_launcher | 6.3.3 | BSD-3-Clause |
| pdf | 3.13.1 | Apache-2.0 |

Their full notices, and those of packages they depend on, are in the app: About → Open-source licences.
Development only: flutter_lints, yaml, flutter_test, integration_test.
