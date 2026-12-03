# Diagram style

Simple flat schematics. Not to scale, not literal. Sources are JSON in `content/diagrams/`, one element per line.

## Shape language
| Thing | Shape |
|---|---|
| Lymphocyte (T, B, NK) | circle with a large central dot |
| Dendritic cell | eight-pointed star outline with a small centre |
| Macrophage | large circle, off-centre nucleus, one small ring (a vesicle) |
| Neutrophil | circle with three dots (a lobed nucleus) |
| Mast cell | circle filled with small granules |
| Plasma cell | oval with an off-centre dot |
| Generic or any cell | wide rounded rectangle |
| MHC molecule | cup (square U) holding the peptide |
| Peptide or antigen | coral circle |
| T cell receptor | two parallel dark bars |
| Antibody or B cell receptor | Y |
| Complement | cluster of three dots |

## Arrows
One kind: solid line with an open head, meaning "leads to" or "acts on". The legend or a label says which.

## Colour roles
Files name roles, never hex values; the theme supplies light and dark colours.
`primary` (indigo): adaptive immunity and MHC class I. `secondary` (teal): innate immunity, MHC class II, helper cells.
`accent` (coral): peptides, antigens and selection. `ink`: receptors and text. `muted`: arrows and dividers.
Colour is never the only signal: shape and label repeat it.

## Lines and labels
Outlines and arrows 3 units. Selection ring 4 units, coral. Canvas 1000 units wide.
Labels 13-24 units, centred in a box they wrap within. A label that cannot fit at a larger text size shrinks just
enough to fit; the text description and legend always follow the full text size.

## Layers and steps
Layers: `shapes`, `arrows`, `labels`. Steps fade in (200 ms), or appear at once with reduced motion.

## Drawing conventions are not facts
Shapes such as the Y for antibodies or the star for dendritic cells are conventions for recognising a thing.
They are not claims about its structure, which the current source does not describe.

## Keyboard order
Tab visits hotspots in reading order: top to bottom, then left to right.
