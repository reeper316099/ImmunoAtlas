# Review log

## 2026-12-02: first pass (AI, same assistant that wrote the text)
This is a self-check, not an independent review. No person has checked any entry; all stay `draft`.

- Scope: the facts of all 35 entries compared with the text of Marshall et al. (2018), PMC6156898.
- Fixed: relations that cited a fact which did not support them (mostly "part of innate/adaptive immunity",
  and T and B cell derivations). Three facts added to support them.
- Fixed: "Simplified" notes that implied claims the source does not make (cross-presentation, other activation
  signals, innate memory, other vaccine types, plasma cell lifespans, Th classification debate).
- Fixed: wording that went beyond the source ("innate lymphoid cell" comparison, "antibody is a protein").
- Open: MHC class II distribution is internally inconsistent in the source (recorded on the entry).
- Open: single source. Nothing is cross-checked against a second reference.
- Not done: a person re-reading the cited sections. Use `dart run tool/export_review_sheet.dart`.
- Reworded 17 statements that shared 8 or more consecutive words with the article.

## Milestone B additions (2026-12-03)
- New facts (inflammation mediators; hypersensitivity types II, III and IV effects; helper T cell help to B cells) were written
  from the source text and checked for runs of eight words shared with it. No person has reviewed them.
- Immune organs topic page and the antibody structure, lymphoid organ, complement and primary/secondary response
  diagrams were not made: the current source does not support them.

## Milestone C additions (2026-12-03)
- 103 flashcards (target 150): each back is one cited fact, word for word. Fronts were written with AI help.
- 31 quiz questions (target 100): 12 multiple choice, 10 true/false, 4 matching, 5 diagram labelling. No templated
  questions: content/quiz_rules.json has no pairs a person has signed off. Wrong options have not been checked by a person.
- 3 walkthroughs: step text is cited facts word for word. "A cut in the skin" is our framing.

## Phase 7 spot-check (2026-12-03)
40 of 121 facts, picked at random (seed 20261203), compared with the article text. Done by the AI that wrote the
facts, so it is not independent and does not make anything `reviewed`. The "source says" column is our paraphrase.
Result: 39 match, 1 overstated and fixed (also in its flashcard and walkthrough step).

| Fact | Our text | Source says | Verdict |
|---|---|---|---|
| `adaptive-immunity.f2` | Memory lets adaptive immunity respond faster and more efficiently on later exposure. | Memory allows a quicker, more efficient response on later exposure. | Matches |
| `adaptive-immunity.f3` | Innate and adaptive immunity are complementary, and defects in either leave the host vulnerable. | The two are complementary; defects in either leave the host vulnerable. | Matches |
| `antibody.f2` | The five major antibody classes are IgA, IgD, IgE, IgG and IgM. | Names the same five classes. | Matches |
| `antibody.f3` | Secreted antibodies bind antigens on pathogens, marking them for complement activation, opsonization and removal. | Secreted antibodies flag pathogens for complement, opsonin-aided phagocytosis and removal. | Matches |
| `antibody.f4` | IgG has structurally distinct subclasses with differing abilities. | IgG splits into structurally distinct subclasses with differing abilities. | Matches |
| `antibody.f5` | Antibody-mediated immunity is the branch of acquired immunity carried out through antibodies made by B cells. | Antibody-mediated immunity is the acquired branch run by B cell antibody production. | Matches |
| `antigen-presentation.f1` | MHC molecules display peptides when a cell is infected from within or has phagocytosed foreign material. | MHC shows peptides after intracellular infection or phagocytosis of foreign material. | Matches |
| `antigen-presentation.f2` | Antigen presentation stimulates T cells to differentiate mainly into cytotoxic T cells or helper T cells. | Presentation drives T cells mainly to cytotoxic or helper types. | Matches |
| `autoimmunity.f1` | Autoimmunity is a loss of normal immune balance that produces an abnormal response to the body's own tissue. | Loss of immune homeostasis with an abnormal response to own tissue. | Matches |
| `autoimmunity.f2` | Its hallmarks are self-reactive T cells, autoantibodies and inflammation. | Hallmarks: self-reactive T cells, autoantibodies, inflammation. | Matches |
| `b-cell.f5` | Under some circumstances B cells can act as antigen-presenting cells. | B cells can sometimes act as antigen-presenting cells. | Matches |
| `b-cell.f6` | Cytokines from nearby helper T cells help a B cell multiply and influence which type of antibody it will make. | Local helper T cell cytokines aid multiplication and direct antibody type. | Matches |
| `complement-system.f2` | Coating by complement makes a pathogen easier to phagocytose; complement can also destroy certain pathogens and infected cells itself. | Complement coating aids phagocytosis and can kill some pathogens and infected cells. | Matches |
| `cytotoxic-t-cell.f1` | CD8+ cytotoxic T cells mainly destroy cells infected by agents such as viruses, and tumour cells that express suitable antigens. | CD8+ cells mainly destroy infected cells and tumour cells with suitable antigens. | Matches |
| `cytotoxic-t-cell.f2` | Cytotoxic T cells are activated when their receptor engages peptide bound to MHC class I. | Activated by receptor contact with peptide on MHC class I. | Matches |
| `dendritic-cell.f3` | T cells usually depend on dendritic cells to present antigen to them, although other cell types can also do this. | T cells need presenting cells, usually dendritic; several other types can also present. | Matches |
| `eosinophil.f2` | Parasites are frequently too big for phagocytosis, and eosinophils are important in destroying them. | Eosinophils are important against parasites often too large to phagocytose. | Matches |
| `helper-t-cell.f2` | Helper T cells do not kill infected cells themselves; they direct other cells to do so. | No cytotoxic or phagocytic action; they direct other cells. | Matches |
| `hypersensitivity.f4` | Type II involves IgG and IgM binding the body's own cell-surface molecules and activating complement. | IgG and IgM bind own cell-surface molecules and activate complement. | Matches |
| `hypersensitivity.f5` | Type III involves immune complexes with soluble proteins that deposit in tissues. | Immune complexes with soluble proteins can deposit in tissues. | Matches |
| `hypersensitivity.f8` | Deposited immune complexes in type III can set off complement, inflammation, an influx of neutrophils and release from mast cells. | Deposits lead to complement, inflammation, neutrophil influx and mast cell degranulation. | Matches |
| `hypersensitivity.f9` | In type IV, overstimulated T cells and macrophages release cytokines that damage tissue. | Overstimulated T cells and monocytes/macrophages release damaging cytokines. | Matches |
| `immunodeficiency.f1` | In immunodeficiency, defence against infectious disease is weakened or missing altogether. | The ability to fight infection is compromised or absent. | Matches |
| `immunodeficiency.f2` | Primary immunodeficiency comes from a genetic defect; secondary immunodeficiency is acquired from another cause. | Primary is genetic; secondary is acquired from another cause. | Matches |
| `inflammation.f2` | (old) Inflammation is driven by signalling proteins (...) and by incoming cells... (new) Important drivers of inflammation are an overproduction of inflammatory signalling proteins (including TNF, IL-1 and IL-6) and the recruitment of cells such as neutrophils and monocytes. | OVERproduction of these cytokines, and cell recruitment, are important drivers. | **Overstated, fixed.** Old text said "driven by" these proteins and cells, dropping "overproduction". |
| `inflammation.f3` | Inflammation can be a necessary part of clearing pathogens, or become uncontrolled and lead to chronic disease. | Can be a needed host response, or become uncontrolled and chronic. | Matches |
| `innate-immunity.f1` | Innate immunity is an antigen-independent defence used immediately or within hours of meeting an antigen. | Antigen-independent, used immediately or within hours. | Matches |
| `innate-immunity.f2` | The innate response has no immunologic memory. | States there is no immunologic memory. | Matches. **Needs a person:** it is a flat statement and innate memory is not covered by this source; consider a second source. |
| `innate-immunity.f4` | The innate response involves phagocytes (neutrophils and macrophages), mast cells, basophils, eosinophils, dendritic cells, natural killer cells, innate lymphoid cells and complement. | Lists the same cell types; the conclusion adds complement. | Matches |
| `macrophage.f3` | Macrophages take part in presenting antigen to T cells. | Macrophages take part in presenting antigen to T cells. | Matches |
| `mast-cell.f4` | In type I hypersensitivity, IgE bound to mast cells is cross-linked by an allergen and the cells release mediators such as histamine. | Allergen cross-links IgE on mast cells and basophils, releasing histamine and other mediators. | Matches |
| `mhc-class-ii.f3` | CD4+ helper T cells recognize antigen bound to MHC class II. | Helper T cells are activated by antigen on class II. | Matches |
| `mhc-class-ii.f4` | In humans, class II includes HLA-DP, HLA-DQ and HLA-DR. | Class II is also termed HLA DP, DQ and DR. | Matches |
| `neutrophil.f2` | Neutrophils contain granules and enzyme pathways that help eliminate pathogenic microbes. | Granules and enzyme pathways help eliminate microbes. | Matches |
| `plasma-cell.f2` | Plasma cells produce large amounts of antibody that enters the circulation and tissues. | Large amounts of antibody enter circulation and tissues. | Matches |
| `regulatory-t-cell.f3` | Regulatory T cells are critical for developing tolerance to some foreign antigens, such as those in food. | Critical for tolerance to some foreign antigens, e.g. food. | Matches |
| `t-cell-receptor.f2` | The wide range of T cell receptors allows binding to specific foreign peptides. | A wide range of receptors can bind specific foreign peptides. | Matches |
| `t-cell.f2` | T cells migrate to the thymus, where they mature. | T cells migrate and mature in the thymus. | Matches |
| `t-cell.f3` | A given T cell carries receptors of only one kind. | Each T cell expresses one type of receptor. | Matches |
| `t-cell.f5` | During development, T cells that would react to the body's own antigens are largely eliminated. | Cells reacting to normal body antigens are largely eliminated during development. | Matches |
