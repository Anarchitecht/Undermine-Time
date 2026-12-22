# A playable game first; every question is answered by the session and kept for a later review

On 2026-12-22 the owner wrote: "the shaped charges must also be able to be xyz not just xy. and you should be able to save your designs in the UI so you can select from the shapes you make. anyways this game is taking forever to make and all the questions i just want you to answer them optimally for me and we can always go back, just keep all those questions and your answers and i will review them later when we have a playable game. for now i want you to build out everything"

## Effect

1. **Questions.** No session asks the owner a question until the owner has reviewed `docs/review-later.md`. That file holds every question that was open on 2026-12-22, every question that came up after it, and the answer the session chose. The approval cards of `docs/approval-form.html` count as answered with their first option.
2. **Order of work.** The playable game comes before further rule files. The procedure of three tasks for each rule file (`2026-12-10-faster-procedure.md`) is suspended. `GDD.md` stays as it is; where `docs/review-later.md` states an answer, the answer holds over the text of `GDD.md` until the owner's review, and one session then writes the confirmed answers into `GDD.md`.
3. **Where the rules of the game are built.** `crates/sim/src/game/` holds the rules of the playable game. It obeys §19.4: no floating-point types, no hash maps, no standard library. It keeps the whole reversible state in one value that is copied for a snapshot, so every system can be rewound from the day it is written. It does not use the state registry of `crates/sim/src/state/`, which requires a rule file for each value.
4. **Numbers.** `crates/sim/src/game/tune.rs` holds every number of the playable game in one place, each with the section it belongs to. The numbers that `spec/params.toml` states are the same there. The numbers that the GDD leaves open (§21) are the session's choice and are listed in `docs/review-later.md`.
5. **Claims.** The tasks that `STATUS.md` shows as "in work" from sessions that ended before 2026-12-17 are stale. The playable game replaces the tasks of the milestones of `PLAN.md` Part 6 that it covers.

## Shaped charges in three dimensions, and saved designs

The card `HX31-SHAPED` already let each part of a charge have its own top and bottom level. The owner's words go further, and this holds:

- **x, y and z.** After the research item shaped charges, a charge is any set of prisms in which every prism shares a face with another prism of the charge. The player draws it level by level in a design window: each of the 15 levels has its own cells, so a design can be hollow, stepped, slanted or hooked in height as well as across.
- **Saved designs.** The design window saves a design under a name the player types. Saved designs belong to the player's installation of the game, not to a match, so they are there in the next match. When a spy sets a charge, the player selects a design from the list, turns it in steps of 60 degrees, moves it up or down, and places it.
- **Unchanged.** A charge uses one blast prism for each prism of its shape, from the spy's 343 (§12.4). The volume must hold the prism in which the spy sets the charge.
