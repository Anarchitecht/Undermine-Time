# HX-31, part C: unit ranges in whole cells

Applying the approved wording `HX2-CELLS` (task `HX-31`, part A, `docs/proposals/HX-31a.md` section 2) left a conflict: §10.2 gives unit ranges of 5 + 0.4 cells per soldier beyond the first, and a range counted in whole steps cannot hold 5.4 or 5.8. Units of 1, 2 and 3 soldiers then reach 5 steps each, and the paragraph "Range head start" of §10.2 no longer holds for them.

The card `HX31-RANGE` in `docs/proposals/HX-31c-cards.json` puts this to the owner, because it changes what the owner sees (range rings) and which unit strikes first. The recommended option rounds ranges down to whole cells and states the head start directly as 0.2 s per soldier of difference, the time §10.2 gives on flat ground, so the 195 fights of §10.3 keep their winners. The other options and their effects are on the card.

No `Q-GEN` question is added: the card is the question, and its answer is recorded with the other answers of the approval form.
