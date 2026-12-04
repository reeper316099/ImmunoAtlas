# Interview talking points

First person, so you can practise them. **Only say what is true when you say it.** Before using a point, open the
code and be able to explain it. If a "before you say this" line is not done, drop or change the point.

1. **What it is.** "An offline desktop app that teaches immunology, with every fact linked to a source."
2. **AI use.** "I built it with an AI assistant. I wrote the requirements and approved each stage; it wrote most of the
   code and drafts." Say this early. *Before: be ready to say what you changed or checked yourself.*
3. **Honest content.** "All content is still marked draft because no person has reviewed it, and it rests on one
   article." *Before: update if you have reviewed entries.*
4. **Licensing changed the plan.** "The textbook I wanted forbids use with generative AI, so we used a CC BY review
   article instead, which is narrower."
5. **Fact checking.** "A spot-check of 40 facts found one that dropped 'overproduction' and overstated the source. The
   AI did that check of its own writing, so I don't count it as independent." *Before: check some yourself.*
6. **Spaced repetition.** "Cards follow SM-2: each has an ease factor and an interval that grows after good answers."
   *Before: work one example by hand from ALGORITHMS.md.*
7. **Search.** "It ranks with BM25 across title, aliases and body, with exact title matches first."
   *Before: explain why long documents are normalised.*
8. **Offline by test.** "A check fails the build if a networking package, networking API or network permission appears.
   That is why SVG and file-picker packages were rejected: they pulled in `http`."
9. **Quiz safety.** "Auto-generated wrong answers could be true but just unrecorded, so generation needs a human to sign
   off each relation. Nobody has, so the questions are hand-listed."
10. **What testing does not show.** "Tests and CI show it builds, installs and behaves in the flows covered. They don't
    show the science is right or that it works well with a screen reader."
