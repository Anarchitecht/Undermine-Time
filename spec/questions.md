# Open questions for the owner

This file holds every question about a rule that only the owner can answer. A session that finds a contradiction or a gap in `GDD.md` does not resolve it. The session writes the question here, and the owner decides (`PLAN.md` Part 5.7 and Part 9.2). A question that is not about a rule belongs in the task file of the session, not here.

## Format

Questions are grouped by file. Each group has a heading of level 2 with the name of the specification file. A question that concerns no single file stands under the heading `## General`.

Each question has this form:

```markdown
### Q-W2-001: <the question in one sentence>

- Status: open
- Asked: <date as YYYY-MM-DD>, task <task code>; if the work that raised the question had no task code, a description of that work
- Rules: <rule identifiers the answer affects, or "none yet">
- Parameters: <identifiers of the entries of params.toml the answer affects; the line is left out if there is none>
- GDD says: <what GDD.md states, with section numbers>
- Options:
  1. <option>. Effect: <practical effect>.
  2. <option>. Effect: <practical effect>.
- Recommendation: <option number and reason>
- Decision: <empty while the question is open>
```

Rules for entries:

1. The question identifier is `Q-`, the code of the file (`W2` for `W2-water.md`, `GEN` for the group "General"), a hyphen and a number of three digits. The number is assigned once per file code, in order of creation, and is never reused.
2. "Status" is `open` or `answered`.
3. When the owner answers, the session that records the answer sets "Status" to `answered` and writes into "Decision" the date and the decision file in `docs/decisions/`. The entry stays in this file.
4. A specification file cannot be accepted while one of its questions is open.
5. An entry of `params.toml` that a question concerns cites the question with the key `question` (`README.md` section 5.1). The tool `tools/spec-index` fails if the cited question is not a heading of this file.
6. While the owner is not available (`docs/decisions/2026-12-09-pipeline.md`), a session writes the rule in `GDD.md` for the recommended option of an open question and marks that rule with the question identifier in brackets. The question stays open. If the owner chooses another option, the marked rule is corrected by the change procedure.

## Questions

## General

The questions `Q-GEN-001` to `Q-GEN-017` concern `params.toml` and GDD §23. `Q-GEN-001` to `Q-GEN-007` are the seven differences between §23 and the sections it cites that the result of `docs/tasks/PP0-08.md` lists. `Q-GEN-008` to `Q-GEN-011` are the four numbers that the rules use and §23 does not list. `Q-GEN-012` to `Q-GEN-017` come from the review `docs/tasks/PP0-08-review.md`. The owner answered `Q-GEN-001` to `Q-GEN-010` and `Q-GEN-012` to `Q-GEN-017` on 2026-12-09; `Q-GEN-011` has no effect in play, and a session settled it by a default without asking the owner (`CLAUDE.md`, "What the owner is asked"). "GDD says" in each of these 17 restates the GDD as it was before that date. `Q-GEN-018` to `Q-GEN-022` were found while the answers were applied to `GDD.md`. `Q-GEN-023` to `Q-GEN-040` come from the three reviews of the changed design document (`docs/tasks/PP1-00a-review.md`, `PP1-00b-review.md`, `PP1-00c-review.md`) and were recorded by task `PP1-00d` (`docs/decisions/2026-12-09-gdd-review-corrections.md`). For `Q-GEN-019`, `Q-GEN-021` and `Q-GEN-023` to `Q-GEN-040`, `GDD.md` is written for the recommended option and marks the rule with the identifier (rule 6 above); `Q-GEN-018`, `Q-GEN-020` and `Q-GEN-022` concern points on which `GDD.md` states nothing. The owner answered `Q-GEN-019` to `Q-GEN-040` on 2026-12-10 (`docs/decisions/2026-12-10-form-answers.md`) and rejected both options of `Q-GEN-018`, which is closed as replaced by `Q-GEN-041`. `Q-GEN-041` to `Q-GEN-067` are the follow-up questions `FQ-01` to `FQ-27` of `docs/decisions/2026-12-10-gdd-change-proposal.md`: the points that the owner's answers of 2026-12-10 leave open. `Q-GEN-068` and `Q-GEN-069` are two further points that the proposal decided by a recommended reading without a follow-up question and that a player can see in a match. Task `PP1-21a` recorded them; for each, `GDD.md` is written for the recommended option and marks the rule with the identifier (`docs/decisions/2026-12-10-gdd-changes-applied.md`). `Q-GEN-070` comes from the review `docs/tasks/PP1-21b-review.md` and was recorded by task `PP1-21d`; `GDD.md` is written for its recommended option and marks the rule. "GDD says" in each question answered on 2026-12-10 restates the GDD as it was before that date. The owner answers the open questions in one form (`docs/decisions/2026-12-09-pipeline.md`, item 3).

### Q-GEN-001: Is the ladder climbing speed settled or provisional?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `ladder.climb.up_percent`, `ladder.climb.down_percent`
- GDD says: §23 gives the row "Ladder climbing speed" (90% of normal speed up, 110% down) the status settled. §5.6 states: "All timing and damage values in this section are provisional and need playtesting." §5.6 also defines the climbing speed as the hill speed of §10.5, and §23 gives the hill speed the status settled. The entries follow §23 and are derived from the hill speed.
- Options:
  1. The climbing speed is settled and always equals the hill speed. Effect: a climb over a 4-level wall takes 2.2 s up and 1.8 s down at 2 cells per second, and a balance round cannot change it without changing hill movement too.
  2. The climbing speed is provisional and separate from the hill speed. Effect: a balance round can make ladders slower or faster than hills, for example to give defenders more time to react; the two entries then receive values of their own.
- Recommendation: Option 1. §5.6 defines the speed by reference to §10.5, so one number serves both, and the sentence about provisional values in §5.6 then applies to the other timings of the section.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item SW-01. Option 2. The climbing speed is provisional and separate from the hill speed. The entries `ladder.climb.up_percent` (90) and `ladder.climb.down_percent` (110) hold values of their own; the hill speed changed to 61.8% and 161.8% under item TD-05.

### Q-GEN-002: Is the sluice discharge coefficient exactly 0.6?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `water.sluice.discharge_coefficient`
- GDD says: §23 gives 0.6 with the status settled. §7.8 writes \(C_d\approx0.6\), "about 0.6", in the formula \(Q=C_dA\sqrt{2g\,\Delta h}\). The entry holds 0.6.
- Options:
  1. The value is exactly 0.6. Effect: the flow through an open sluice is 60% of the ideal flow; the specification and the tests use 0.6.
  2. The value is provisional near 0.6. Effect: a balance round can change how fast a reservoir empties through a sluice; the status of the row in §23 becomes provisional.
- Recommendation: Option 1. The word "about" describes the physical constant of a sharp-edged opening; the game needs one exact number, and §23 already states it.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item SW-02. Option 2. The coefficient is provisional at 0.6.

### Q-GEN-003: Is the ducking speed the exact value of the formula or the rounded percentage?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `gate.ducking.speed_fraction`
- GDD says: §5.5 gives the formula \(v=v_0e^{-k}\) and says one soldier over gives "about 37%" and two soldiers over "about 14%". §23 gives "37% for 1 soldier over, 14% for 2" without "about". The formula gives 36.79% and 13.53%. The entry holds the formula and no value.
- Options:
  1. The formula is the rule. Effect: a unit one soldier too tall passes at 36.79% of its speed, 0.736 cells per second at 2 cells per second; the percentages of §23 are rounded results that a test checks to the nearest percent.
  2. The percentages are the rule: exactly 37% and 14%. Effect: the speeds are 0.74 and 0.28 cells per second; the two numbers become entries with values, and the formula is an explanation only.
- Recommendation: Option 1. The difference in play is below 1% of the speed, and the formula also covers tunnels (§6.1) with one rule.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item SW-03. Option 1. The formula is the rule; 37% and 14% are rounded results.

### Q-GEN-004: Is the surface deposit size \(S_0\) open or provisional?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `deposit.size.surface_amount`
- GDD says: §23 gives the row "Deposit size at level \(-d\)" the value "\(S_0\,2^d\); \(S_0\) open" and the status provisional. §8.5 says "\(S_0\) and the ratio of 2 per level are provisional" and states no value for \(S_0\). §21 lists \(S_0\) and the ratio as open decisions. The entry for \(S_0\) has no value.
- Options:
  1. \(S_0\) is open: the owner or a balance round supplies the first value. Effect: no deposit can be generated until the value exists; a deposit at level −7 holds 128 times this value.
  2. \(S_0\) receives a provisional value now. Effect: map generation can be programmed and tested at once; the value changes later by a balance change.
- Recommendation: Option 2, with a value proposed in the question of the file `E4-mining-recycling.md`, because the first playable version needs deposits. §8.5 should then state the value.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item SW-04. Option 2: the owner's answer is "Give S0 a starting number now". The number, 10 prisms, is the proposal's (`docs/decisions/2026-12-09-gdd-change-proposal.md`), which the owner approved as a provisional number (`docs/decisions/2026-12-09-gdd-changes-approved.md`, section 1, rule 4). Every prism yields one load (item EC-03).

### Q-GEN-005: Which section defines the hit points of a sluice?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `structure.sluice.hit_points`
- GDD says: §23 has one row "Tower, gate, sluice, and building hit points" with no value, the status open and the section §5.7. §21 cites "§5.7, §7.8" for the same decision. §7.8 says of a sluice: "Its hit points are open (§21)." The entry cites §5.7, as the row does.
- Options:
  1. §5.7 defines the hit points of every structure, sluices included, and §7.8 only refers to it. Effect: none in play; the row of §23 stays as it is.
  2. §7.8 defines the hit points of a sluice. Effect: none in play; the row of §23 cites "§5.7, §7.8", and the entry follows.
- Recommendation: Option 2. It makes §23 and §21 cite the same sections. The owner approves the changed cell of §23.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item SW-05. Option 2. §7.8 states the hit points of a sluice. §23 cites §5.7 in the row "Tower, gate, and building hit points" and §7.8 in the row "Sluice hit points", and the entry cites §7.8.

### Q-GEN-006: Does the wall fraction \(\beta\) apply to the depth cost of an underground wall?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `wall.underground.depth_cost`, `wall.build.cost_fraction`
- GDD says: §5.2: a wall costs \(\beta\) times the tower cost at the same height, with \(0<\beta<1\). §5.3 and §23: a wall extended \(D\) levels deep costs \(C\left(e^{D/a}-1\right)\) on top of its surface cost, "on the same curve as tower height (§4.2)". Neither states whether \(\beta\) multiplies the depth cost.
- Options:
  1. The depth cost is the full tower curve, without \(\beta\). Effect: one level of depth costs more than one level of height of the same wall, by the factor \(1/\beta\); deep walls are rare.
  2. The depth cost is \(\beta\) times the curve. Effect: a level of depth costs the same as a level of height counted from the ground; walling against tunnels is as cheap as walling against climbing.
- Recommendation: Option 1. It is what §5.3 and §23 write, and §5.3 states the intended consequence: "deep walls are possible but expensive".
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item WT-05. Option 2. The depth cost is \(\beta\) times the curve, and the depth is counted from the surface the wall is built on.

### Q-GEN-007: Are 100 hit points and 10 damage per second a rule for every soldier?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `soldier.base.hit_points`, `soldier.base.damage_rate` (named `soldier.reference.hit_points` and `soldier.reference.damage_rate` when the question was asked)
- GDD says: §23 has the row "Soldier hit points and damage, reference values": 100 hit points, 10 damage per second, provisional, §5.7. §5.7 uses the numbers in an example ("Example with soldiers of 100 hit points dealing 10 damage per second") and to set the wall hit points. §7.6 and §10.10 use the same numbers. No section states them as a rule, and no section states whether Melee, Ranged and Magic soldiers have the same numbers.
- Options:
  1. Every soldier of every type has 100 hit points and deals 10 damage per second; the types differ only by the resistance of §10.2. Effect: the examples of §5.7, §7.6 and §10.10 hold exactly, for example a single soldier dies 17 s after water reaches it.
  2. The numbers are reference values only, and each type receives its own hit points and damage. Effect: the examples hold only for a soldier with the reference values; six more numbers are needed before combat can be programmed.
- Recommendation: Option 1, with the status provisional. §10 should then state the two numbers as a rule, and the row of §23 should cite that section.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item UC-01. Option 1. Every soldier of every type has 100 hit points and deals 10 damage per second, provisional. §10.2 states the rule. The entries are now `soldier.base.hit_points` and `soldier.base.damage_rate`.

### Q-GEN-008: What value has the gravitational acceleration \(g\) of the sluice formula?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `water.gravity.acceleration`
- GDD says: §7.8 gives the flow through a sluice as \(Q=C_dA\sqrt{2g\,\Delta h}\) and calls \(g\) the gravitational acceleration. The GDD states no value and no unit for \(g\), §23 has no row for it and §21 does not list it. `params.toml` has no entry for it.
- Options:
  1. \(g\) is a parameter of its own with a provisional value in game units (cells, levels, seconds). Effect: a balance round can change how fast every sluice discharges without changing \(C_d\).
  2. \(g\) is combined with \(C_d\) into one flow constant. Effect: the same in play; the formula of §7.8 then has one number to tune, and \(C_d=0.6\) loses its physical meaning.
- Recommendation: Option 1. It keeps the formula of §7.8 as written. The value is proposed in the question of the file `W5-flooding-sluices-pumps.md`, and §23 receives a row.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item SW-06. Option 1: the owner's answer is that \(g\) gets its own starting value and a row in §23. The number, 7.0 levels per second squared, is the proposal's (`docs/decisions/2026-12-09-gdd-change-proposal.md`), which the owner approved as a provisional number (`docs/decisions/2026-12-09-gdd-changes-approved.md`, section 1, rule 4). The entry is `water.gravity.acceleration`.

### Q-GEN-009: Does §23 receive a row for the exponent 3 of the tree growth curve?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `forest.growth.curve_exponent`, `forest.burn.harvest_stock_fraction`
- GDD says: §8.4 gives the growth curve \(B(t)=B_{\max}\left(1-e^{-kt}\right)^3\). The exponent 3 fixes the table of §8.4 (25% of \(B_{\max}\) at the harvest age) and the burned fertility \(B_h=B_{\max}(1-e^{-1})^3\). §23 says it holds "every number the rules use" and has no row for the exponent. `params.toml` has the entry `forest.growth.curve_exponent` with the value 3 and the origin `PLAN.md` Part 5.4.
- Options:
  1. §23 receives the row "Tree growth curve exponent, 3, settled, §8.4". Effect: none in play; the table for readers is complete and the test compares the entry with it.
  2. §23 stays as it is. Effect: none in play; the entry keeps its origin in the plan, and the test does not compare it with the GDD.
- Recommendation: Option 1. The owner approves the new row.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item SW-07. Option 1. §23 has the row "Tree growth curve exponent".

### Q-GEN-010: Does §23 receive a row for the number of players?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `match.player.count_min`, `match.player.count_max`
- GDD says: §5.8: "A match has 2 to 8 players." §23 has no row for 2 or 8. `params.toml` has no entry for them.
- Options:
  1. §23 receives the row "Players in a match, 2 to 8, settled, §5.8", and `params.toml` two entries. Effect: none in play; the limits become parameters that the code reads.
  2. The limits stay outside §23 and `params.toml` and are stated only in the rule file. Effect: none in play; the code holds the two numbers, which rule 5 of `CLAUDE.md` forbids.
- Recommendation: Option 1.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item SW-08. Option 1. §23 has the row "Players in a match"; the entries are `match.player.count_min` and `match.player.count_max`.

### Q-GEN-011: Does §23 receive a row for the speed requirement of the server?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `sim.server.speed_factor`
- GDD says: §19.4: "The server must step the simulation at least 20 times faster than real time with no rendering." §23 has no row for 20. `params.toml` has no entry for it.
- Options:
  1. §23 receives the row "Server speed requirement, 20 times real time, settled, §19.4", and `params.toml` one entry. Effect: none in play; the performance test reads the number from the parameter file.
  2. The number stays a requirement on the program and is not a parameter. Effect: none in play; the performance test holds the number itself.
- Recommendation: Option 1. §19.4 derives a result from it (a rewind of 10 s takes at most 0.5 s), so a test needs the number.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-gdd-changes-applied.md`, section "Defaults". Option 1, taken by the session as a default. The owner did not answer this question and was not asked: it has no effect in play, and `CLAUDE.md` ("What the owner is asked") leaves such a point to the session. The row restates a sentence of §19.4. §23 has the row "Server speed requirement"; the entry is `sim.server.speed_factor`.

### Q-GEN-012: Is the interval of the permaculture timber bonus settled?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `farm.permaculture.timber_interval`
- GDD says: §8.2: "A permaculture farm also yields a small amount of timber every 15 minutes. The amount is open (§21)." §21 lists the amount. §23 has one row "Permaculture timber" with the value "every 15 minutes; amount open" and the single status open. The entry for the interval follows §23 and is provisional.
- Options:
  1. The interval of 15 minutes is settled; only the amount is open. Effect: the timber arrives every 15 minutes in every match; a balance round changes only the amount.
  2. Interval and amount are both open to balancing. Effect: a balance round can also give smaller amounts more often.
- Recommendation: Option 1. §8.2 states the interval without reservation. The status cell of the row then reads "settled; amount open".
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item SW-09. Option 1. The interval of 15 minutes is settled; the amount stays open. §23 has one row for each.

### Q-GEN-013: Is one worker per cell of a human chain settled?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: none; the entry `worker.chain.workers_per_cell` was removed with the answer
- GDD says: §6.2: "A chain needs one worker per cell of the route and passes one prism every 0.5 s (provisional)". §21 lists only the passing time of 0.5 s. §23 has one row "Human chain" with both numbers and the single status provisional. The entry for the workers per cell follows §23 and is provisional.
- Options:
  1. One worker per cell is settled; only the 0.5 s is provisional. Effect: 20 workers always form a chain of at most 20 cells; a balance round changes only the prisms per second.
  2. Both numbers are provisional. Effect: a balance round can also change the spacing of a chain, for example one worker per 2 cells.
- Recommendation: Option 1. §6.2 marks only the passing time. The status cell of the row then reads "settled; passing time provisional".
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item SW-10, and `docs/decisions/2026-12-09-gdd-changes-approved.md`, section 1, rule 2. The owner's answer left option 1 preselected and added a note that describes another chain ("they walk and pass to each other equidistant with no time penalty for passing") and ends "may need more work or be overcomplicated for benefit it brings to game". The proposal recommended to remove the human chain, and the owner approved every recommended reading. The human chain is removed from the GDD, and the two entries with it; §21 states when it is considered again.

### Q-GEN-014: Is the glider cost provisional?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `glider.build.timber_cost`, `glider.build.food_cost`, `glider.build.metal_cost`
- GDD says: §13.6: "A glider costs 25 timber, 25 food, and 25 metal for each soldier in the unit it is built for." The section states no reservation, and §21 does not list the cost. §23 gives the row "Glider cost" the status provisional. The entries follow §23.
- Options:
  1. The cost is provisional. Effect: a balance round can change the three numbers; §13.6 receives the word "provisional".
  2. The cost is settled. Effect: the numbers change only by the change procedure; the row of §23 receives the status settled.
- Recommendation: Option 1. No balance match has been played yet, and the cost of a glider decides how often air attacks occur.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item SW-11. Option 1. The cost is provisional, and §13.6 says so.

### Q-GEN-015: Are the gate times fixed numbers, or results of the formula of §5.5?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `gate.close.time`, `gate.open.time`, `gate.open.time_divisor`
- GDD says: §5.5 gives \(T_{\mathrm{close}}=(w+d)/v_0\) and \(T_{\mathrm{open}}=T_{\mathrm{close}}/3\), where \(w\) is the wall thickness, \(d\) the spacing between units in a column and \(v_0\) the speed of a single soldier. It then says: "The target values are \(T_{\mathrm{open}}=1\) s and \(T_{\mathrm{close}}=3\) s. Tune \(w\), \(d\), and \(v_0\) together to reach them." §23 states 1 s and 3 s, provisional, and \(v_0=2\) cells per second, settled. The GDD states no value for \(w\) and \(d\). In `params.toml` the closing time has the value 3, the divisor 3 has an entry, and the opening time is derived from the two.
- Options:
  1. The closing time of 3 s is the parameter, and the opening time is the closing time divided by 3. \(w\) and \(d\) are not parameters. Effect: gates close in 3 s and open in 1 s whatever the wall thickness and the unit spacing are.
  2. \(w\) and \(d\) are parameters, and both times are computed from them. Effect: with 2 cells per second, \(w+d\) must be 6 cells to give 3 s; a change of unit spacing or wall thickness changes the gate times.
  3. Both times are separate parameters. Effect: a balance round can change one time without the other, and the ratio of 3 is no longer a rule.
- Recommendation: Option 1. It keeps the relation of §5.5 with the fewest numbers, and it does not tie the gate to a wall thickness that the GDD does not state.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item WT-04. Option 1. The closing time of 3 s is the parameter that testing changes; the opening time is the closing time divided by 3; \(w\) and \(d\) are removed.

### Q-GEN-016: Which resources does a soldier cost?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `soldier.melee.food_cost`, `soldier.ranged.food_cost`, `soldier.magic.food_cost`, `worker.production.food_cost`, `unit.merge.food_cost`, `unit.merge.timber_cost`, `unit.merge.metal_cost` (the first four were named `soldier.melee.cost`, `soldier.ranged.cost`, `soldier.magic.cost` and `worker.production.cost` when the question was asked)
- GDD says: §5.6: "A siege brute costs timber on top of the food cost of its soldiers." §11.2: siege brutes "cost timber on top of food (§5.6)". §21 lists "Resource cost and production time of workers and of each soldier type (§11.1)" as open. §11.1, which the row of §23 cites, states no cost and does not mention workers. The GDD names food and does not say whether a soldier costs another resource. The entries have the unit food and no value.
- Options:
  1. A soldier costs food only. Effect: farms alone limit the size of an army; metal and timber go to buildings, gliders and siege brutes.
  2. A soldier costs food and a second resource that depends on its type. Effect: each soldier type needs its own supply, so a player who loses a mine can still produce some types; three more numbers are needed.
- Recommendation: Option 1. It is what §5.6 and §11.2 imply. The amounts stay open until the question of the file `P1-production-combining.md`.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item UC-08. Option 1. Workers and soldiers cost food only. Merging costs food, timber and metal (entries `unit.merge.food_cost`, `unit.merge.timber_cost` and `unit.merge.metal_cost`, open).

### Q-GEN-017: Does §23 receive a row for the splitting time?

- Status: answered
- Asked: 2026-12-08, task PP0-08 (correction)
- Rules: none yet
- Parameters: `unit.split.merge_time_divisor`
- GDD says: §10.8: "Splitting takes half as long as merging the same unit in the field, which equals the time the combining center takes to forge it." §23 states the result in the row "Forging time": "field merge 2×, split 1×". The divisor 2 has no row. `params.toml` has the entry `unit.split.merge_time_divisor` with the value 2 and the origin `PLAN.md` Part 5.4, and derives the split factor from it.
- Options:
  1. The rule is "half the field merge time", as §10.8 writes it. Effect: if a balance round changes the field merge factor from 2 to 3, splitting a 6-soldier unit takes 90 s in place of 60 s.
  2. The rule is "the forging time". Effect: splitting a 6-soldier unit always takes 60 s, whatever the field merge factor is; the split factor becomes an entry with the value 1 and the divisor is removed.
- Recommendation: Option 2. A player can then read the splitting time from the forging time alone, and §23 already states it as 1×.
- Decision: 2026-12-09, `docs/decisions/2026-12-09-form-answers.md` item SW-12. Neither option. Splitting takes a quarter of the field merging time: 30 s for a 6-soldier unit. The entry `unit.split.merge_time_divisor` holds 4, and `unit.split.time_factor` is removed.

### Q-GEN-018: When does the first hit of an attack land?

- Status: answered
- Asked: 2026-12-09, application of the approved GDD changes
- Rules: none yet
- Parameters: `soldier.hit.interval`
- GDD says: §10.2: "Each attack of a unit deals one hit every \(t_{\mathrm{hit}}\) seconds" and "A hit lands at the moment it is dealt". §10.2 gives \(t_{\mathrm{hit}}\) = 1 s (provisional). The GDD does not state whether the first hit lands at the moment the target comes into range or \(t_{\mathrm{hit}}\) later. The fight tables of §10 were computed with damage as an even flow.
- Options:
  1. The first hit lands in the tick in which the target comes into range, and the next ones every \(t_{\mathrm{hit}}\) after it. Effect: with \(t_{\mathrm{hit}}\) = 1 s, a unit that reaches its range 1 s before its enemy lands 1 hit before the enemy's first hit, and its second hit in the same tick as the enemy's first; both of those land (§10.2). A longer range is worth one more hit than with option 2.
  2. The first hit lands \(t_{\mathrm{hit}}\) after the target comes into range. Effect: a unit that is in range for less than \(t_{\mathrm{hit}}\) deals no damage, so a unit can cross the edge of an enemy's range unharmed.
- Recommendation: Option 1. A player who gives an attack order sees damage at once, and the advantage of range that §10.2 describes stays at least as large as in the tables.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. No option chosen; the owner rejected both in a note: every attack needs time before its hit lands, and the hit lands when the whip strikes, the blast hits and the arrow touches the target. The question is closed as replaced by `Q-GEN-041`. §10.2 is written for the recommended option of `Q-GEN-041`: a strike time of 0.5 s (provisional, `soldier.strike.time`). Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-019: Is a player with two time towers eliminated when an enemy builds on the ruins of one of them?

- Status: answered
- Asked: 2026-12-09, application of the approved GDD changes
- Rules: none yet
- GDD says: §5.8: "A player who builds a time tower on the ruins of an enemy's time tower eliminates that enemy." §15.7: a player can hold more than one time tower, because building on an enemy's ruins is allowed whatever time towers the player already has. §5.8, Victory: "Building there is possible once the ruins lie outside the enemy's zone: after the enemy has lost every city center and time tower, or while its ring is breached and the ruins lie more than 5 cells from its remaining city centers and time towers." This sentence allows building on the ruins while the enemy has other time towers. Until task `PP1-00d` the sentence before it eliminated the enemy without exception, so the GDD stated option 1; no section stated that this was meant for a player that still has another time tower. Since `PP1-00d`, §5.8 and §15.7 are written for option 2 ("if that enemy then has no time tower standing") and marked with this question.
- Options:
  1. The player is eliminated as soon as an enemy builds on the ruins of any one of its time towers. Effect: a second time tower is a second place to defend, and losing either loses the match.
  2. The player is eliminated only when it has no time tower left and an enemy builds on the ruins of one. This changes the sentence of §5.8 as it stood. Effect: a player who took a second time tower from an eliminated enemy survives the loss of its first; a match of several players lasts longer.
- Recommendation: Option 2. Option 1 turns the reward for eliminating an enemy into a weakness.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 2. The player is eliminated only when it has no time tower left. The text of §5.8 and §15.7 stays; the mark is removed. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-020: What becomes rubble where a destroyed structure stood on a surface that is not soil?

- Status: answered
- Asked: 2026-12-09, application of the approved GDD changes
- Rules: none yet
- GDD says: §6.3: "When a wall, tower or other structure is destroyed, the soil prism at the surface of each cell it stood on becomes rubble." A structure can stand on a cell whose surface prism is stone, ore or crystal, for example at the bottom of a quarry. No section states that case.
- Options:
  1. The record of stone and metal is kept on the surface prism whatever its material; the prism keeps its material and is drawn as rubble. Effect: no stone or metal is lost; recycling the record leaves the prism as it was.
  2. Only soil prisms hold a record; the share of the structure that stood on other prisms is lost. Effect: a structure built on bare stone returns nothing when destroyed.
- Recommendation: Option 1. §8.7 states that recycling returns 63% for every destroyed structure.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. The surface prism keeps its material, holds the record and is drawn as rubble (§6.3, §3.2, §6.2). Follow-up question `Q-GEN-042`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-021: Does a wall segment have one count of hit points for its whole length?

- Status: answered
- Asked: 2026-12-09, application of the approved GDD changes
- Rules: none yet
- Parameters: `structure.wall.level_hit_points`, `structure.attack.units_per_side`
- GDD says: until task `PP1-00d`, §5.7 stated: "A wall segment has 1,400 hit points per level"; "A destroyed wall segment leaves a breach: an opening one unit wide"; "The segment's cells become rubble (§6.3)"; "three Melee-magic-ranged brutes break a 4-level segment (5,600 hit points)". §5.1: "A segment has no greatest length." §5.7: at most 3 units attack one cell of a straight wall from each side. As written, a segment had 1,400 hit points per level whatever its length, its breach was one unit wide, and all its cells became rubble. For a long segment the statements "one unit wide" and "the segment's cells become rubble" do not fit each other; that contradiction is the question. Since `PP1-00d`, §5.7 is written for option 1 and marked with this question: hit points are counted for each cell, the breach is the cell whose hit points reached 0, and the destroyed cells become rubble. Until task `PP1-00f`, eight more sentences stated the rule for a segment: §5.4 "A destroyed tower does not weaken the segments joined to it: each keeps its hit points and its structural state"; §5.7 "three brutes attacking the same wall segment survive the fire of the two towers at its ends long enough to destroy the segment"; §5.7 "Three brutes breach a segment within that time if the segment's hit points are at most \(3\,D_b\,T_s\)"; §5.7 "so that a segment the attacker can climb is also one three brutes can breach"; §5.7 rule 1 "three Melee-magic-ranged brutes break a 4-level segment (5,600 hit points) in 62 s, and three 2 Melee · 2 Magic · 2 Ranged brutes break a 7-level segment (9,800 hit points) in 54 s"; §5.7 rule 3 "Defender workers rebuild a breached segment from the rubble on site"; §5.7 "attacking from both sides breaks the segment twice as fast"; §10.10 "A wall segment a mutant destroys leaves a breach that every unit passes at normal speed". Since `PP1-00f`, each of the eight is written for a cell of the wall and marked with this question; the numbers 5,600, 9,800, 62 s and 54 s did not change. An answer for option 2 changes these eight sentences too.
- Options:
  1. Hit points are counted for each cell of a wall: 1,400 per level in each cell, and a breach opens the cell that reaches 0. Effect: breaking through takes the same time anywhere on any wall; 3 brutes on one cell break a 4-level wall in 62 s, as §5.7 states; a wider breach needs more cells broken.
  2. Hit points are counted once for a whole segment, and the breach is one unit wide where the last hit landed; the other cells of the segment stay standing. Effect: attackers spread along a long segment add up their damage, so a long segment falls faster than a short one of the same height.
- Recommendation: Option 1. It makes the time to breach independent of how the defender divided the wall into segments.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. Hit points are counted for each cell of a wall. The text stays; the marks are removed. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-022: How do two players agree a trade deal?

- Status: answered
- Asked: 2026-12-09, application of the approved GDD changes
- Rules: none yet
- GDD says: §8.8: "When a deal is agreed, each market sends a trade carrier with its side's goods toward the other market". The GDD does not state how a deal is offered, how the other player accepts it, whether the goods are taken from storage when the deal is agreed or when the carrier leaves, nor whether a player can withdraw an offer.
- Options:
  1. A player opens its market, chooses another player's market, what it gives and what it asks for, and sends the offer; the other player sees it in its market and accepts or refuses; an offer ends after a fixed time. The goods of both sides leave storage when the offer is accepted. Effect: a deal needs two actions, one by each player, and neither side can spend the goods again after accepting.
  2. Each player posts standing offers at its market ("I give X for Y"), and any other player takes one with a single action. Effect: trade needs no waiting for the other player; a player must keep the offered goods in storage while the offer stands.
- Recommendation: Option 1. It has the fewest rules, and no goods are reserved for an offer that nobody takes.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. A deal is made by an offer that the other player accepts or refuses; an offer ends after 60 s (provisional, `trade.offer.time`, a number that the proposal chose). §8.8, new paragraph "Making a deal". Follow-up question `Q-GEN-043`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-023: Is the support of a wall counted for the whole segment or for each cell of the wall?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 2 of `docs/tasks/PP1-00a-review.md`)
- Rules: none yet
- Parameters: `undermining.support.ring_width`
- GDD says: §6.5: "A structure stands while at least one column of its support zone supports it." §5.1: "A segment has no greatest length." Until task `PP1-00d`, §6.5 stated: "A wall segment and a gate each have their own support zone." A segment 40 cells long then stood while one column anywhere under its 42 × 3 cells was unbroken. The owner's answer TD-01 speaks of a building and of towers and does not speak of walls. §1.2 and §6.5 name walls among the structures that undermining brings down. §6.5 is now written for option 2 and marked with this question. Until task `PP1-00f`, §5.4 stated: "Each wall segment stands or falls by its own support (§6.5)." Since `PP1-00f`, §5.4 states "Each cell of a wall stands or falls by its own support" and is marked with this question. An answer for option 1 changes this sentence too.
- Options:
  1. Support is counted once for a whole segment. Effect: undermining a wall needs a dug layer under its whole length, so a long wall is in practice safe from undermining, and a wall divided into short segments is weaker than one long segment.
  2. Support is counted for each cell of a wall; the support zone of a wall cell is that cell and the 8 cells around it. Effect: a dug layer under 3 × 3 cells, deeper than the wall is tall, brings down that one cell of wall and opens a breach there.
- Recommendation: Option 2. Option 1 makes the undermining of walls nearly impossible, and option 2 fits the recommended option of `Q-GEN-021`, which counts wall hit points for each cell.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 2. Support is counted for each cell of a wall. The text stays; the marks are removed. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-024: What are the ruins of a time tower, and what happens to them when their rubble is recycled, dug away or built on?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 4 of `docs/tasks/PP1-00a-review.md`)
- Rules: none yet
- GDD says: §6.3 (answer TD-04): a destroyed structure leaves no material of its own; the soil prism at the surface of each cell it stood on becomes rubble, and a rubble prism that is recycled or dug turns back into plain soil. §5.8: a player who builds a time tower on the ruins of an enemy's time tower eliminates that enemy. §15.7: "When a time tower is destroyed, its crystals stay in the ruins." Until task `PP1-00d` no section stated what the ruins are. §5.8 and §15.7 are now written for option 1 and marked with this question.
- Options:
  1. The ruins of a time tower are the cells it stood on. They stay its ruins whether or not their rubble has been recycled, dug away or built on, and the crystals are held by the cells, not by the record of the rubble. Effect: no player can remove the victory site or the crystals by recycling or digging; an enemy who wants to build there must first destroy a building that stands on the ruins.
  2. The ruins are the rubble prisms. Recycling or digging the rubble removes the ruins, and the crystals go to the player whose worker recycles it. Effect: a player whose time tower fell can prevent its own elimination by recycling or digging its rubble before the enemy builds, and an enemy can take the crystals without building a time tower.
- Recommendation: Option 1. Under option 2 the race that §5.8 describes ("the attacker to build on a time tower's ruins, the defender to rebuild") is decided by one worker with a dig order.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other, in the owner's words. The ruins of a time tower are its crystals on its footprint. They are mined, in the time that building a time tower takes, or captured by building a time tower on them while, in the owner's word, their crystals remain "above" its crystal cost, which `GDD.md` writes as "more than", and the footprint is flat; undermined, they fall onto the same footprint (§5.8, §15.7, §15.2). Follow-up questions `Q-GEN-044`, `Q-GEN-045`, `Q-GEN-046`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-025: Does a breached ring leave a zone of 5 cells around each city center and time tower in it, or no zone at all?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 9 of `docs/tasks/PP1-00a-review.md`)
- Rules: none yet
- Parameters: `zone.unwalled.radius`
- GDD says: §5.8, Closed rings: "A breach (§5.7) opens the ring: until it is repaired, the area is not enclosed, and each city center and time tower in it gives a zone of 5 cells around it only." The owner's answer WT-02: "a hole in the wall means there is no ZOC in the cells between there and the other therefore no ZOC". The sentence of §5.8 is the proposal's reading of that answer (`docs/decisions/2026-12-09-gdd-changes-applied.md`, section 2, item 8). The text stays and is marked with this question.
- Options:
  1. A breached ring leaves a zone of 5 cells around each city center and time tower in it. Effect: an attacker who breaches the wall can build inside the ring, but not within 5 cells of a city center or time tower; it can build a time tower on the ruins of the defender's time tower only if the ruins lie more than 5 cells from the defender's remaining city centers and time towers.
  2. A breached ring has no zone at all until the breach is repaired. Effect: the attacker can build directly beside the defender's city center, and on the ruins of the defender's time tower even beside a standing city center. Inside its own walls the defender's soldiers chase only to their sight radius (§10.11), its spies lose their double damage (§12.2), and its empty buildings see nothing (§10.6).
- Recommendation: Option 1. It is the rule that §5.8 has for a city center that no wall encloses; under option 2 a center inside a breached ring would have less zone than a center with no walls.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other, in the owner's words. A breach opens only the triangle between the city center and the two sides of the hole; inside it the 5 cells around the city center stay in the zone, and the rest of the ring stays in the zone (§5.8, Closed rings). Follow-up question `Q-GEN-047`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-026: In which order do workers without a job take jobs, and which workers can the switch order send?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 2 of `docs/tasks/PP1-00b-review.md`)
- Rules: none yet
- Parameters: `worker.switch.window_time`, `worker.idle.time`
- GDD says: until task `PP1-00d`, §9.4 stated three rules without an order between them: "Jobs are done in the order they were queued (§18.9)"; "An idle worker takes the nearest open job"; and a worker that finishes a construction job waits idle and then "takes work from the priority list". It did not define "idle". The switch order sends "an idle one if there is any, otherwise the worker that delivered the least in the last 60 s"; a worker that builds or digs delivers nothing and is therefore always the one that delivered the least. The owner's answer EC-04 names the switch order for "the least productive worker" and the idle time after construction and does not state the order of the rules. §9.4 is now written for option 1 and marked with this question.
- Options:
  1. Open jobs are given out in the order they were queued: the earliest queued open job goes to the nearest worker that has no job. A worker is idle when it has no job and is not walking to one. The switch order chooses, when no worker is idle, only among the workers that gather or farm. Effect: what the player queued first is done first, and a switch order never takes a worker off a building site or a dig.
  2. Each worker without a job takes the open job nearest to it, whatever its place in the queue, and the switch order chooses among all workers. Effect: walking distances are shorter, but a job queued first can wait behind later jobs, and a switch order usually takes a builder or a digger, because those deliver nothing.
- Recommendation: Option 1. It keeps the queue of §18.9 meaningful and sends the worker that the owner's answer names, the least productive one among those that produce.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other, in the owner's words: the owner asks for a designed assignment of workers. §9.4 is replaced by the automatic assignment of free workers by supply; assigned workers are never moved. Four provisional numbers that the proposal chose (`worker.assign.interval`, `worker.assign.job_share_percent`, `worker.assign.rebalance_amount`, `worker.assign.reach_distance`). Follow-up questions `Q-GEN-048` to `Q-GEN-052`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-027: Does a trade carrier move at unit speed, or does it have a speed of its own?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 3 of `docs/tasks/PP1-00b-review.md`, difference 12 of `docs/tasks/PP1-00c-review.md`)
- Rules: none yet
- Parameters: none with option 1; the entry `trade_carrier.move.speed` was removed and returns with option 2
- GDD says: §8.8: a carrier is "a wagon on land and a boat on water, moving at the speeds of §10.5 and §7.3", which is 2 cells per second on land and twice that on water. Until task `PP1-00d`, §21 and the row "Trade carrier hit points, speed and capacity" of §23 called the speed open. Both statements come from the approved proposal, and the owner's answer EC-05 does not mention the speed. §8.8, §21 and §23 are now written for option 1 and marked with this question.
- Options:
  1. A carrier moves at unit speed on land and at water speed on water. Effect: a carrier is exactly as fast as the soldiers that hunt it or escort it; the duration of a deal follows from the distance between the two markets.
  2. The speed of a carrier is a number of its own, open until testing. Effect: a balance round can make carriers slower than soldiers, so that they are easier to catch, or faster.
- Recommendation: Option 1. It needs no new number, and the sentence of §8.8 states it.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other, in the owner's words: slightly faster than all units except gliders. A carrier moves at 125% (provisional, `trade_carrier.move.speed_percent`, a number that the proposal chose) of the speed of a unit on the same ground (§8.8). Follow-up question `Q-GEN-053`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-028: Do soldiers without orders attack an enemy's trade carrier?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 4 of `docs/tasks/PP1-00b-review.md`)
- Rules: none yet
- GDD says: §8.8: "A carrier can be attacked" and "a carrier is not a unit (§10.1)". §10.11: a soldier unit that has no order "attacks enemy units in its range". Until task `PP1-00d`, the attack order of §18.10 named "a unit or a structure" as its targets, so no order and no behaviour fitted a carrier. §18.10 now names the trade carrier as a target of the attack order. §8.8 is written for option 1 and marked with this question.
- Options:
  1. A carrier is attacked only on an attack order. Effect: a deal is broken only by a player's decision; soldiers that stand beside a trade route do not break their own player's deals by themselves.
  2. Soldiers without orders attack enemy carriers in range like enemy units. Effect: every carrier that passes within range of idle enemy soldiers is destroyed, and the price factors of §8.8 follow without the player's decision.
- Recommendation: Option 1. The price factors of §8.8 are a cost for a deliberate act, which the owner calls a "defector strategy".
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. A carrier is attacked only on an attack order. The text stays; the mark is removed. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-029: Does a third player who destroys a trade carrier set the price factors?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 5 of `docs/tasks/PP1-00b-review.md`)
- Rules: none yet
- Parameters: `trade.broken_deal.attacker_price_factor`, `trade.broken_deal.victim_price_factor`, `trade.broken_deal.price_time`
- GDD says: §8.8: "A player who destroys the other side's carrier during an agreed trade pays the nonplayer market 1.5 times its shared prices when buying, and the player whose carrier was destroyed pays half". The owner's answer EC-05: the price falls "for the side who's wagon was attacked during agreed trade" and rises "for the one who killed the trade wagons". §8.8 names only a party to the deal. The text now states option 1 in a sentence of its own and marks it with this question.
- Options:
  1. Only a party to the deal sets the factors. Effect: a third player can raid the carriers of two other players at no cost in prices, and the raided players get no better prices.
  2. Whoever destroys a carrier pays 1.5 times, and the owner of the carrier pays half. Effect: raiding any carrier costs the raider 10 minutes of higher prices and gives the raided player 10 minutes of lower prices.
- Recommendation: Option 1. The owner calls the act a "defector strategy", and only a party to a deal can defect from it.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other, in the owner's words. Whoever destroys a trade carrier, a party to the deal or not, can be put under a trade embargo by the owner of the carrier: an increase of 1.5 times for the destroyer, a discount for the owner, and a player whose carrier was not destroyed stays neutral and gets its goods back. §8.8, paragraph "Trade embargo", which replaces "Breaking a deal"; the discount is limited to the loss, and a lock of 30 minutes forbids deals and alliances between the two. Follow-up questions `Q-GEN-054` to `Q-GEN-058`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-030: Do stone and metal outcroppings sit on an underground lode, as time crystal outcroppings do?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 7 of `docs/tasks/PP1-00b-review.md`)
- Rules: none yet
- GDD says: §15.5: "Every time crystal outcropping sits on top of an underground lode that runs downward and grows larger at each deeper level". §8.1 lists stone outcroppings and metal outcroppings as wild sources and states no lode for them. The owner's answer TR-01, to a question about time crystals: "all outcroppings are attached to underground lode that gets bigger with each deeper level but the total level of time crystals is fixed". §15.5 now states option 1 in a sentence of its own and marks it with this question.
- Options:
  1. Only time crystal outcroppings sit on a lode. Effect: a stone or metal outcropping tells a player nothing about the ground below it; deep stone and ore are found only by tunnels (§18.5).
  2. Every outcropping, of stone and metal too, sits on a lode of its material. Effect: each outcropping shows where to dig for a deep deposit of that material, and less scouting by tunnel is needed.
- Recommendation: Option 1. The question that the owner answered was about time crystals.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other, in the owner's words: option 2, and balanced random pockets fully underground. Every outcropping sits on a lode of its material, and the map holds pockets, equal in every player's share (§15.5, §8.5, §3.2). Follow-up question `Q-GEN-059`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-031: Can a player build in the zone of control of a teammate?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 8 of `docs/tasks/PP1-00b-review.md`)
- Rules: none yet
- GDD says: §5.8: "A player's zone of control is the ground where that player can build and no enemy can build." The owner's answer MS-01: teammates share sight, cannot harm each other, pass each other and win together; "each keeps its own zone, economy and crystals". Until task `PP1-00d` no section stated that a teammate is not an enemy, so the sentence of §5.8 did not say whether a teammate can build there. §5.8 now defines an enemy as every player who is not on the player's team, is written for option 1 and marked with this question.
- Options:
  1. A teammate cannot build in a teammate's zone. Effect: each player decides alone what stands inside its walls; teammates help each other with units and with trade.
  2. A teammate can build in a teammate's zone. Effect: one teammate can place towers and walls inside the other's base, to help it or by mistake in its way; the two bases can grow into one.
- Recommendation: Option 1. It follows "each keeps its own zone".
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other, in the owner's words: each player selects its level of cooperation, and a player can defect. §5.8, paragraphs "Teams and cooperation", "Building in a teammate's zone" and "Defection": the levels war, alliance and shared ground; building in a teammate's zone only with shared ground. Follow-up questions `Q-GEN-060` to `Q-GEN-063`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-032: Does the elimination countdown run from the start of a match?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 11 of `docs/tasks/PP1-00b-review.md`)
- Rules: none yet
- Parameters: `match.elimination.countdown_time`
- GDD says: §5.8, Countdown: "When a player has no city center and no time tower, a countdown of 5 minutes starts (provisional)." §5.8, Start: each player starts with 3 workers on a glider and no building. As written, the countdown therefore starts for every player at the start of the match. The owner's answer MS-03: "if the player destroys all their city centers it starts a countdown and after 5 minutes they don't have another city center built they are out of the game .that way if they just go hide with a few people underground or something they can't stalemate teh game." §5.8 is now written for option 3 and marked with this question.
- Options:
  1. The countdown runs from the start of the match. Effect: the flight of the starting glider and the building of the first city center must fit into 5 minutes of game time, or the player is eliminated.
  2. The countdown starts only when a player loses its last city center. Effect: a player may fly and search without limit; a player who never builds a city center is never eliminated by the countdown.
  3. The countdown starts when a player loses its last city center and, at the start of a match, when its starting glider has landed. Effect: the first flight has no time limit beyond the altitude of the glider; after landing, the player has 5 minutes to complete the first city center.
- Recommendation: Option 3. It keeps the purpose the owner states, that a player cannot stall the match, and puts no time limit on the first flight.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 3. The countdown starts at the loss of the last city center and, at the start of a match, at the landing of the starting glider. The text stays; the mark is removed. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-033: What does the victory condition Annihilation change?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 12 of `docs/tasks/PP1-00b-review.md`)
- Rules: none yet
- GDD says: §5.8, Victory conditions, until task `PP1-00d`: "**Standard** is the rule above. **Annihilation** eliminates a player whose every unit and building has been destroyed." §5.8, Players without a time tower (answer MS-03): under Standard, a player with no time tower is eliminated when every one of its units and buildings has been destroyed, or by the countdown. A player whose every building has been destroyed has no time tower, so Standard already contains the whole rule of Annihilation, and the text did not state what the choice changes. §5.8 is now written for option 1 and marked with this question.
- Options:
  1. Under Annihilation a player is eliminated only when every one of its units and buildings has been destroyed, or when it surrenders. A time tower built on ruins and the countdown do not eliminate. Effect: a match under Annihilation lasts until the last unit of each loser is found and killed; hiding units prolongs it.
  2. Annihilation is removed as a choice, because Standard contains it. Effect: every match uses the same rules.
- Recommendation: Option 1. It gives the second victory condition a meaning of its own; the owner chose in MS-03 to keep annihilation as a way to be eliminated.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 2, which was not the recommended option. Annihilation is removed as a choice; match setup offers no victory condition. The paragraph "Victory conditions" of §5.8 is removed. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-034: Can a player that still has a time tower rebuild a time tower on the ruins of its own?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 14 of `docs/tasks/PP1-00b-review.md`)
- Rules: none yet
- GDD says: §15.7: "A player may build a time tower on clear ground only while it has none." A player may hold two time towers (answer MS-04). "When a time tower is destroyed, its crystals stay in the ruins. The owner can recover them only to build a new time tower". No section stated whether a player with two time towers that loses one can rebuild on its own ruins or recover the crystals in them. §15.7 is now written for option 1 and marked with this question.
- Options:
  1. A player may rebuild a time tower on the ruins of its own time tower whatever time towers it has, and then recovers the crystals in the ruins. Effect: a player that lost one of two time towers can restore it and its crystals.
  2. A player that still has a time tower cannot rebuild on its own ruins. Effect: the crystals in those ruins stay out of reach of their owner until it has lost its other time tower too; an enemy can still build there and win them.
- Recommendation: Option 1. Under option 2 a player would have to lose its second time tower to recover what was in the first.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. A player may rebuild a time tower on the ruins of its own time tower whatever time towers it has. The rule stays; §15.7 words it anew with the answer to `Q-GEN-024`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-035: Does one converted city center or time tower of an eliminated player give the whole area its ring encloses?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 16 of `docs/tasks/PP1-00b-review.md`)
- Rules: none yet
- GDD says: §5.8, Eliminated players' buildings: "A player who converts a neutral city center or time tower gains, as zone of control, the area that the eliminated player's standing walls, towers and gates enclose around it (Closed rings, above), and takes every neutral building in that area". The owner's answer MS-05: "taking over the vanquished city centers and time tower then extends your ZOC between their old walls and towers if they still stand and takes the rest of the buildings within that ZOC". The text stays and is marked with this question.
- Options:
  1. One converted city center or time tower gives the whole enclosed area and every neutral building in it. Effect: the first player whose spy converts one of them takes the whole ring, the other neutral city centers in it included.
  2. The area is gained only when all the neutral city centers and the time tower in the ring are converted by one player. Effect: two players can each hold one of them in the same ring, and neither gains the area until one holds all.
- Recommendation: Option 1. It needs no rule for a ring in which two players each hold a city center.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. One converted city center or time tower gives the whole enclosed area. The text stays; the mark is removed. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-036: Does every generated map have a number from which the generator makes the same map again?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 17 of `docs/tasks/PP1-00b-review.md`)
- Rules: none yet
- GDD says: §3.2, Map generation: "Every generated map has a number, and the generator makes the same map again from that number." §20, Phase 1, names "the map number". The owner's answer MS-07 chose "Other" and does not mention a number; the sentence comes from the text of an option the owner did not choose (`docs/decisions/2026-12-09-gdd-changes-applied.md`, section 2, item 10). The sentence stays and is marked with this question.
- Options:
  1. A generated map has a number that the players see and can enter at match setup to play the same map again. Effect: players can repeat a map they liked, learn it, and agree on a map for a match.
  2. No map number is shown. Effect: every match is played on a map that no player has seen before. The generator still starts from a stored value, because tests and recordings need the same map again (§19.4).
- Recommendation: Option 1. The value exists in the program in both options, and showing it costs nothing.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. The players see the map number and can enter it at match setup (§3.2). Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-037: Does a rewind give a player its used pauses back?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 18 of `docs/tasks/PP1-00b-review.md`)
- Rules: F-STATE.005
- Parameters: `match.pause.player_count_max`
- GDD says: §5.8 (answer MS-09): "each player may pause the match 3 times, for up to 60 s each". §19.5 lists in the ledger what a rewind must not undo. Until task `PP1-00d` the number of pauses a player has used stood neither in that list nor in §15.2, so by §19.5 it was reversible state. §19.5 is now written for option 1 and marked with this question.
- Options:
  1. The pauses a player has used are kept in the ledger; a rewind does not restore them. Effect: each player has 3 pauses in a match, whatever is rewound.
  2. The pauses used are reversible state. Effect: a rewind of 10 minutes gives back every pause used in those 10 minutes, so a player with crystals can pause more than 3 times.
- Recommendation: Option 1. The rewind seconds used are kept in the ledger for the same reason (§15.4).
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. Used pauses are kept in the ledger; a rewind does not restore them. The text stays; the mark is removed. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-038: Does water that covers a tower, a wall or a gate completely damage it and stop it working?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 20 of `docs/tasks/PP1-00b-review.md`)
- Rules: none yet
- Parameters: `building.flood.damage_percent`
- GDD says: §6.6: "A building, underground or on the surface, that water covers completely loses 50% of its maximum hit points once per flooding (provisional) and stops working." §5.7 lists flooding among the six ways a structure is damaged. §16 lists the tower, the wall and the gate as building types; §3.3 and §6.3 separate "towers and walls" from "ordinary buildings". The owner's answer WA-01: "its a weapon that only shuts down buildings if it covers them completely". No section stated whether §6.6 holds for towers, walls and gates. §6.6 is now written for option 1 and marked with this question.
- Options:
  1. The rule holds for every building type, towers, walls and gates included. Effect: a tower, wall or gate that stands entirely under water, for example in a flooded pit or an underground wall in a flooded tunnel, loses 50% of its maximum hit points once; a covered tower does not fire and a covered gate does not open or close until drained and repaired.
  2. The rule holds for ordinary buildings only. Effect: water never damages fortifications; flooding is a weapon against the economy and against units only.
- Recommendation: Option 1. It is one rule for every structure, and the case is rare, because water must stand as deep as the tower or wall is tall.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other, in the owner's words. Water takes no hit points from walls and towers; each level of a tower below water gives no housing; a tower fires while its top is above water (§4.4 "Towers in water", §6.6, §5.7). The proposal treats a gate as a wall. Follow-up question `Q-GEN-064`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-039: Is the damage of a siege brute to structures "full damage", or 4 times the damage of ordinary units as a number of its own?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 9 of `docs/tasks/PP1-00c-review.md`)
- Rules: none yet
- Parameters: `structure.damage.brute_set_factor`, `structure.damage.ordinary_percent`
- GDD says: §5.7: every unit deals 25% of its normal damage to a structure; a siege brute "deals full damage to structures with the soldiers that form complete Melee-Magic-Ranged sets, 4 times what ordinary soldiers deal". §21 lists "ordinary damage to structures (25%)" and "siege brute damage (4×)" as two playtesting values. The entry of `params.toml` derives the factor 4 from the 25% and cites this question.
- Options:
  1. The rule is "full damage"; the 4 times is a result of the 25%. Effect: if testing changes the 25% to 50%, the soldiers of a complete set still deal 100% of their damage, which is then 2 times what ordinary soldiers deal.
  2. The rule is "4 times ordinary damage", a number of its own. Effect: if testing changes the 25% to 50%, the soldiers of a complete set deal 200% of their damage to structures.
- Recommendation: Option 1. §5.7 states "full damage" first and the 4 times as its comparison. §21 then lists one value, the 25%.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. The rule is "full damage"; the 4 times is a result of the 25%. The text stays; the mark is removed. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-040: Does a spy have a food cost and a recruiting time of its own?

- Status: answered
- Asked: 2026-12-09, task PP1-00d (difference 25 of `docs/tasks/PP1-00c-review.md`)
- Rules: none yet
- Parameters: `spy.production.food_cost`, `spy.production.time`
- GDD says: until task `PP1-00d`, §12.1 stated: "A spy costs and is recruited like one soldier: food (§11.1), plus one time crystal for each researched ability (§12.2)." §11.1 and §23 hold a food cost and a production time for each of the three soldier types, all open. The GDD did not state which type "one soldier" means if the three differ. §12.1, §21 and §23 are now written for option 1 and marked with this question.
- Options:
  1. A spy costs food only, and its food cost and recruiting time are two values of their own, open until testing. Effect: a balance round can make a spy cheaper or dearer than a soldier without changing a soldier.
  2. A spy costs the food and takes the time of one soldier, and the three soldier types have one food cost and one production time in common. Effect: no new number; a balance round cannot give the three types different costs.
- Recommendation: Option 1. It does not tie the three soldier types to one cost.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. A spy costs food only; its food cost and its recruiting time are two values of their own, open until testing. The text stays; the mark is removed. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-GEN-041: How does each attack land: with one strike time for the whip, the blast and the arrow, with the time between hits as the strike time, or with a flight time?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-01` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-018`)
- Rules: none yet
- Parameters: `soldier.strike.time`, `soldier.hit.interval`
- GDD says: This question replaces `Q-GEN-018`, whose two options the owner rejected: "Even gunfire requires time to aim and fire. The option you offer needs to make sense with the actual melee whip striking , the magic blast hitting and the arrow contacting the target". §10.2 now states: a strike takes the strike time \(t_{\mathrm{strike}}\) = 0.5 s (provisional), the same for every unit and every damage type; the first strike starts in the tick in which the unit has its target in range; the hit lands in the tick in which the strike ends; each further strike starts \(t_{\mathrm{hit}}\) = 1 s after the start of the strike before it. The owner's words state neither how long the time is nor whether it is the same for the three soldier types, for workers, for spies and for the weapon of a tower. In every option a hit lands when the drawn whip, blast or arrow reaches the target. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. One strike time of its own, 0.5 s, the same for the whip, the blast and the arrow and for every attack of the game, and no flight time. Effect: two singles that meet both land their first hit 0.5 s after they came into range, and the winner is the same as without a strike time. A unit that crosses the edge of an enemy's range for less than 0.5 s takes no hit. A player who gives an attack order sees the first damage after half a second. The rule that rotating the type names changes no fight result (§10.2, Symmetry) holds.
  2. The strike time equals the time between hits, 1 s, and no number is added. Effect: a hit lands at the end of each second of attacking. A unit that is in range for less than 1 s takes no hit. When testing changes \(t_{\mathrm{hit}}\), the wait before the first hit changes with it.
  3. A strike time and, after it, a flight time that grows with the distance to the target, at one speed for the whip, the blast and the arrow, for example 20 cells per second. Effect: a target at 5 cells is hit 0.75 s after it came into range, a target at 1 cell after 0.55 s. A larger unit, which strikes from farther away, lands its first hit later by the flight over the extra distance, so the range head start of §10.2 becomes smaller, and the fight tables depend on the distance at which a fight starts.
  4. A strike time for all, and a flight time only for the blast and the arrow; the whip has none. Effect: at 5 cells a Melee soldier lands each first hit 0.25 s before a Magic or Ranged soldier. The symmetry rule of §10.2 no longer holds, and the fight results differ by type; all 195 fights that a smaller unit wins are computed again for each type.
  5. As option 1, and workers, spies and the weapon of a tower each have a strike time of their own. Effect: a tower or a spy can be tuned to land its first hit sooner or later than a soldier.
- Recommendation: Option 1. Every attack takes time before it lands, as the owner requires, the moment of the hit is the moment at which the weapon is drawn reaching the target, and the three types stay equal, which §10.2 requires of every new rule.
- Decision: 2026-12-12, the owner: option 3: a strike time and then a flight time that grows with each cell of distance (`docs/decisions/2026-12-12-open-answers.md`).

### Q-GEN-042: Is the record of a rubble prism of stone, ore or crystal lost when the prism is mined?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-02` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-020`)
- Rules: none yet
- GDD says: §6.3, by the owner's answer to `Q-GEN-020`: the prism at the surface of each cell a destroyed structure stood on becomes rubble whatever its material, and keeps its material. A recycle order recovers 63% of the stone and metal that the prism records. A dig order moves a rubble prism of soil as plain soil, and its record is lost. A rubble prism of stone, metal ore or time crystal cannot be dug (§6.2). The answer does not say what happens to the record when such a prism is mined and not recycled. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. The record is lost, as it is for a rubble prism of soil that is dug. Effect: a player who wants the stone and metal of the destroyed structure gives a recycle order first; a mining order on the same prism gives only the resource of the prism.
  2. The mining worker recovers 63% of the record as well. Effect: one order gives both, and nothing is lost by a wrong order.
- Recommendation: Option 1, the same rule as for soil.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-043: Can a trade offer be withdrawn, how many offers can be open, and how large can a deal be?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-03` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-022`)
- Rules: none yet
- Parameters: `trade.offer.time`, `trade_carrier.load.amount_max`
- GDD says: §8.8, Making a deal, by the owner's answer to `Q-GEN-022`: a player sends an offer from one of its markets to a market of another player; the other player accepts or refuses; an offer ends after 60 s (provisional). The chosen option does not say whether the sender can take an offer back, how many offers one player can have open, or how many goods one deal can hold. The capacity of a trade carrier is open (§21). `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. The sender can withdraw an offer until it is accepted; one open offer to each other player; the goods of one side fit one carrier. Effect: a player who needs the offered goods for something else takes the offer back; no player can fill another player's market with offers; every deal travels in two carriers.
  2. An offer cannot be withdrawn and ends only by an answer or by time. Effect: for up to 60 s the sender must keep the goods or let the offer fail.
  3. As option 1, and a deal can be larger than one carrier: each side then sends several carriers. Effect: large deals are possible, and each carrier is a target of its own.
- Recommendation: Option 1. It has the fewest rules, and the load of one carrier limits what a raid can take.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-GEN-044: Which crystals do the ruins of a time tower hold, and who pays for a time tower built on them?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-04` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-024`)
- Rules: none yet
- Parameters: `time_tower.build.crystal_cost`
- GDD says: The owner's answer to `Q-GEN-024`: "As long as the ruins crystal quantity remains above the cost to build time tower it's buildiable presuming it's flat." The sentence presumes that the ruins hold at least the cost at first. §15.7 now states: the crystals that the tower stored, less those a mutant ate, and the crystals that its building cost lie in the ruins; a player who builds a time tower on the ruins pays its crystal cost out of them and stores the rest; a time tower can be built while the ruins hold more than the cost. The crystal cost of a time tower is open (§21). Task `PP1-21a` wrote "at least the cost" for option 1; task `PP1-21d` corrected it to "more than the cost" after difference 2 of `docs/tasks/PP1-21b-review.md`, because the owner wrote "above" and the owner's words come before the proposal (`docs/decisions/2026-12-09-gdd-changes-approved.md`, section 1, item 3). `GDD.md` is written for option 3 and marks the rule with this question.
- Options:
  1. The ruins hold the crystals that the tower stored and the crystals of its building cost; a time tower built on them is paid out of them; ruins that hold exactly the cost pay for one time tower. Effect: every fallen time tower leaves a site on which a time tower can be built, until mining lowers it below the cost. The builder needs no crystals of its own, so a player that lost its only time tower and all its stored crystals can rebuild on its own ruins.
  2. The ruins hold only the stored crystals; the builder pays the cost from its own crystals and captures the stored ones. Effect: a time tower that stored fewer crystals than a time tower costs leaves ruins on which nobody can build, so a player that spends its crystals before its tower falls cannot be eliminated by a tower on its ruins.
  3. As option 1, and the ruins must hold more than the cost. Effect: ruins that hold exactly the cost, which is the case when a time tower falls with no stored crystals, are no site for a time tower.
- Recommendation: Option 3. It is the owner's word "above". Its cost: a time tower that falls with no stored crystals leaves no site, so a player can remove the victory site by storing no crystals in its last time tower. Option 1 departs from "above" by one crystal and leaves a site in every case; with option 2 a player removes the site by spending its crystals.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-045: Who can mine the ruins of a time tower, and from what is the mining time counted?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-05` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-024`)
- Rules: none yet
- GDD says: The owner's answer to `Q-GEN-024`: "You can mine the crystals from where the time tower stood" and "Mining those crystals must take the same  amount of time as building time tower on it." §15.7 now states: workers of any player, the former owner included, mine the crystals out of the ruins; mining out all the crystals that the ruins held when the tower was destroyed takes one worker as long as building a time tower takes one worker; a part of the crystals takes the same part of that time, and the time divides by the number of workers. The time to build a time tower has no value yet (§21). A time tower can be built on the ruins while they hold more than its crystal cost C (§5.8, `Q-GEN-044`). Ruins of a tower that stored S crystals hold S + C, so mining ends the site after S crystals, which under option 1 takes S/(S + C) of the time of building a time tower: always less than that time, and no time when S is 0 (difference 3 and 19 of `docs/tasks/PP1-21b-review.md`). The owner's sentence "Mining those crystals must take the same amount of time as building time tower on it" can name all the crystals (option 1) or the race between the two acts (option 4). `GDD.md` is written for option 1 and marks the rule with this question; §5.8, Consequence, states the effect of option 1.
- Options:
  1. Workers of any player; mining all crystals that the ruins held at the destruction takes as long as building a time tower, whatever the amount. Effect: the defender and the attacker can both mine. Emptying rich ruins and emptying poor ruins take the same time, but the site ends as soon as the ruins hold the cost or less, after the stored crystals are mined; so with the same number of workers the defender always ends the site before the attacker finishes a time tower on it, and the ruins of a tower that stored few crystals end as a site almost at once.
  2. Workers of any player; each crystal takes a fixed time, such that as many crystals as a time tower costs take as long as building one. Effect: ruins that hold three times the cost take three times as long to empty, and they stop being a building site after two thirds of that time.
  3. Only workers of enemies of the former owner mine; the owner can only rebuild. Effect: the defender cannot end the danger of elimination by mining its own ruins.
  4. Workers of any player; mining the ruins until they hold the crystal cost of a time tower or less takes as long as building a time tower with the same number of workers, whatever the amount, and mining the crystals that are left then takes as long again. Effect: the defender who mines and the attacker who builds race for the same time, as the consequence in §5.8 described before task `PP1-21d`; ruins that hold one crystal more than the cost take as long to end as a site as ruins that hold many.
- Recommendation: Option 1. It is the plain reading of the owner's two sentences, "Mining those crystals must take the same amount of time as building time tower on it": all the crystals take the time of building. If the owner meant the race of the two acts, option 4 states it.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-046: Can a building other than a time tower stand on the ruins of a time tower?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-06` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-024`)
- Rules: none yet
- GDD says: The owner's answer to `Q-GEN-024` names two acts on the ruins: mining the crystals, and building a time tower on top. §15.7 now states: "No building other than a time tower can be placed on a footprint that holds ruins". §6.3 lets a building stand on rubble. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. No. Effect: the site stays open for a time tower and for mining; no player closes it with a cheap building.
  2. Yes; the crystals stay under the building and cannot be mined or built on until it is gone. Effect: the former owner, while the ruins lie in its zone, can cover them with a cheap building, and an enemy must destroy that building first.
- Recommendation: Option 1. The owner names two acts on the ruins, and option 2 lets the defender block both.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-047: Which triangles does a breach open in a ring with several city centers or time towers, and do inner walls stop a triangle?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-07` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-025`)
- Rules: none yet
- Parameters: `zone.unwalled.radius`
- GDD says: The owner's answer to `Q-GEN-025`: "imagine  one point of a triangle as the city center and the other two points as the left side of the hole in the wall and the right side of the hole in the wall , the entire area of the triangle would not be in ZOC except within the city centers natural minimum 5 squares ." The answer speaks of one city center. §5.8, Closed rings, now states: one open triangle for each city center and time tower of the ring at each breach; its corners are the centre of the city center or time tower and the centres of the two standing wall cells, towers or gates between which the wall is missing; a standing wall inside the ring does not end a triangle. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. One triangle for each city center and time tower of the ring at each breach; a cell is outside the zone if it lies in at least one of them; standing walls inside the ring do not stop a triangle. Effect: a ring with three city centers loses three triangles to one breach, so more ground opens the more city centers and time towers the ring has, and the 5 cells around each stay.
  2. One triangle at each breach, to the city center or time tower nearest to the breach. Effect: less ground opens; an attacker gets a path of open ground only toward the nearest one.
  3. As option 1, and a triangle ends at a standing wall inside the ring. Effect: inner walls keep the ground behind them in the zone, so a defender limits the loss of a breach by walls inside the ring.
- Recommendation: Option 1. The owner's sentence "Between hole and city center is not zoc" holds for every city center, and the rule needs no test of what lies between.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-048: Which workers does the automatic assignment leave alone, and how does a worker return to it?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-08` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-026`)
- Rules: none yet
- GDD says: The owner's answer to `Q-GEN-026` asks for an assignment that is "responsive to the actual players micromanagement without interfering in their strategic assignments of workers". §9.4 now states: a worker is assigned when the player gave it an order that names its work; the automatic assignment never moves an assigned worker; every other worker is free; a release order (§18.10) makes a worker free. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. Every worker that received an order naming its work is assigned and stays with that resource or structure until the work is complete or the player orders otherwise; a release order makes it free. Effect: what the player placed by hand stays for the whole match; the player gives workers back to the automatic assignment with one order.
  2. An order holds only for the named source or structure; when that source is empty or that structure is complete, the worker is free at once. Effect: fewer workers stay bound, and the automatic assignment has more workers to move; a player who wants ten workers on stone for the whole match must order them again at each new deposit.
  3. Every worker is free unless the player locks it with a lock order. Effect: the automatic assignment moves workers that the player placed by hand, unless the player took the extra step.
- Recommendation: Option 1. It is the reading of "without interfering in their strategic assignments of workers".
- Decision: 2026-12-12, the owner: answered by the owner's answer to Q-GEN-026, which leaves the design of the automatic assignment to the sessions: option 1 (`docs/decisions/2026-12-12-open-answers.md`).

### Q-GEN-049: How many free workers help to build?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-09` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-026`)
- Rules: none yet
- Parameters: `worker.assign.job_share_percent`
- GDD says: The owner's answer to `Q-GEN-026`: "If something needs to be built they help build". §9.4 now states: a free worker that has no work takes the first open job that has a free work place and whose resources are in storage, while fewer than 50% of the player's free workers (provisional) are on jobs. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. Free workers take open jobs until half of the player's free workers are on jobs. Effect: construction is manned without an order, and at least half of the free workers keep gathering, so a large building order does not stop the income that pays for it.
  2. Every free worker takes a job while a job with a free work place is open. Effect: construction is as fast as possible, and gathering by free workers stops while much is queued.
  3. One free worker for each job. Effect: every job advances, slowly; the player adds workers by hand where speed matters.
- Recommendation: Option 1.
- Decision: 2026-12-12, the owner: no idle workers: every free worker takes any open job, and no worker is taken off a job it is assigned to (`docs/decisions/2026-12-12-open-answers.md`).

### Q-GEN-050: Does the automatic assignment move free workers that it placed earlier?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-10` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-026`)
- Rules: none yet
- Parameters: `worker.assign.rebalance_amount`, `worker.assign.interval`
- GDD says: The owner's answer to `Q-GEN-026` names "new or idle workers" and asks for an economy "working at maximum efficiency". §9.4, Rebalancing, now states: at each count, every 2 s (provisional), if the highest supply is more than 20 loads (provisional) above the lowest, one free worker changes from the resource with the highest supply to the resource with the lowest. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. Yes, one worker at each count while two supplies differ by more than 20 loads. Effect: the economy follows a change of need within seconds, for example after the player queues ten soldiers that cost food.
  2. No; a free worker stays where it was sent until its source is empty. Effect: only new and idle workers react to a shortage, so a shortage can last for minutes.
- Recommendation: Option 1; the owner asks for the highest output.
- Decision: 2026-12-12, the owner: no: free workers fill only open work places of resources, by need (`docs/decisions/2026-12-12-open-answers.md`).

### Q-GEN-051: How far from the player's buildings does the automatic assignment send a worker?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-11` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-026`)
- Rules: none yet
- Parameters: `worker.assign.reach_distance`
- GDD says: The owner's answer to `Q-GEN-026` states no limit of distance. §9.4, Reach, now states: the automatic assignment sends a worker only to a source in the player's zone of control or within 30 cells (provisional) of a building of the player that stores the resource, and never to a source in an enemy's zone of control. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. To sources in the player's zone, or within 30 cells of a building that stores the resource, and never into an enemy's zone. Effect: free workers do not walk across the map into enemy fire by themselves; a far source needs an order or a storage building near it.
  2. To every source the player has seen. Effect: no source is left unused, and free workers can walk into ground that an enemy holds.
  3. Only to sources in the player's zone. Effect: a player with no walls has a zone of 5 cells around its city center and almost no automatic gathering.
- Recommendation: Option 1.
- Decision: 2026-12-13, option 1, decided by the session: the owner left the design of the automatic assignment to the sessions in the answer to `Q-GEN-026` (`docs/decisions/2026-12-12-open-answers.md`, section 4).

### Q-GEN-052: What does the priority list do, and are time crystals part of the automatic assignment?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-12` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-026`)
- Rules: none yet
- GDD says: The owner's example for `Q-GEN-026`: "if the player has an over-abundance of wood but shortage of food any new or idle workers get assigned automatically to farm". §9.4 now states: the supply of food, timber, stone, metal and time crystals decides which resource is needed most; the priority list decides between equal supplies and among the resources whose supply is below 0; the player can switch a kind of work off in the list. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. The supply decides. The list decides between equal supplies and among the resources that queued work waits for, and it has a switch for each kind of work. Time crystals are counted like the four ordinary resources. Effect: the player steers by queuing work and by the list, and can keep free workers off a kind of work, for example off crystal outcroppings outside its walls.
  2. The list decides before the supply: free workers fill the first kind of work until it has no free work place, then the second. Effect: the player has full control and must change the list whenever the need changes; the owner's example of timber and food then needs the player's action.
  3. As option 1, and the player sets a reserve of each resource that the demand counts in addition to queued work. Effect: one more setting for each resource; free workers gather for soldiers that the player has not ordered yet.
- Recommendation: Option 1.
- Decision: 2026-12-13, option 1, decided by the session: the owner left the design of the automatic assignment to the sessions in the answer to `Q-GEN-026`, and wrote in the answer to `Q-GEN-050` that idle workers take free capacity "based on whats needed most" (`docs/decisions/2026-12-12-open-answers.md`, section 4).

### Q-GEN-053: How fast is a trade carrier in water?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-13` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-027`)
- Rules: none yet
- Parameters: `trade_carrier.move.speed_percent`
- GDD says: The owner's answer to `Q-GEN-027`: "Slightly faster than all units except gliders . As speed that makes them pull away from troops but still vulnerable when in their range of attack". §8.8 now states 125% (provisional) of the speed of a unit on the same ground: 2.5 cells per second on flat land and 5 cells per second in water. A unit moves 4 cells per second in water (§7.3), and a glider flies 4 cells per second (§13.3). `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. 125% of a unit's speed on every ground: 5 cells per second in water. Effect: a carrier draws away from pursuers on land and in water alike; in water it is faster than a glider.
  2. 125% on land, and in water the speed of a unit, 4 cells per second. Effect: a boat never passes a glider; soldiers that swim after a boat keep up with it and destroy it, which the owner's words exclude for "all units".
- Recommendation: Option 1. "Except gliders" is read as: a glider need not be slower than a carrier.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-GEN-054: Does the raided player declare a trade embargo, or does it apply by itself?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-14` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-029`)
- Rules: none yet
- Parameters: `trade.embargo.right_time`
- GDD says: The owner's answer to `Q-GEN-029`: a raid "gives the other players opportunity to trade embargo". §8.8, Trade embargo, now states: the owner of a destroyed carrier gains the right to declare a trade embargo against the destroyer; the right lasts 60 s (provisional), and the player uses it by one order at one of its markets. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. The raided player declares it by one order within 60 s. Effect: the player chooses between the discount and the freedom to trade and ally with the destroyer for the next 30 minutes; a player who misses the 60 s gets nothing.
  2. It applies by itself in the tick of the destruction. Effect: no player misses it; a destroyer can force the lock on a player with whom that player wanted to ally.
- Recommendation: Option 1. The owner's word is "opportunity".
- Decision: 2026-12-14, the owner chose option 2 in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 2). The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-055: How do two increases on one destroyer add up?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-15` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-029`)
- Rules: none yet
- Parameters: `trade.broken_deal.attacker_price_factor`
- GDD says: The owner's answer to `Q-GEN-029`: "if player C got both trade transports then they A and B both get the discount and C gets two 50% increase in market price". §8.8 now states: embargoes of several players against one destroyer multiply; two embargoes give 2.25 times. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. They multiply: 2.25 times with two embargoes, 3.375 times with three. Effect: raiding several players at once makes the market very dear for the raider.
  2. They add: 2 times with two embargoes, 2.5 times with three. Effect: a milder rise.
  3. One increase of 1.5 times, and each further embargo starts its 10 minutes again. Effect: the cost of a second raid is time, not a higher price.
- Recommendation: Option 1. Each embargo is then one factor of its own.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-056: Is the discount of a raided player limited to its loss?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-16` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-029`)
- Rules: none yet
- Parameters: `trade.broken_deal.victim_price_factor`, `trade.broken_deal.price_time`
- GDD says: The owner's answer to `Q-GEN-029` asks to "consider ways this system could be gamed by cooperating players to rig the market". In the price formula of §8.8, goods bought for the value V at half price sell again for 2V, so a discount without a limit doubles a player's goods with every pair of trades for 10 minutes. §8.8 now states: the player who declared pays half the shared prices when buying, for 10 minutes of match clock, until what it has saved equals its loss; the loss is the value of the dropped load less what the player or its teammates pick up; a player has at most one discount. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. Yes: half price until the saving equals the loss, at most 10 minutes. Effect: the raided player is made good and gains nothing beyond it.
  2. No limit: half price for 10 minutes. Effect: one raid, also one that two cooperating players arrange with a load of one unit, can give a player goods without limit.
  3. Half price until the saving equals half the loss. Effect: a raided player always ends with a loss, and the gain that two cooperating players can take from the nonplayer market is halved.
- Recommendation: Option 1.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-057: Does a trade embargo forbid deals and alliances between the two players, and for how long?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-17` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-029`)
- Rules: none yet
- Parameters: `trade.embargo.lock_time`
- GDD says: The owner's answer to `Q-GEN-029` names the plan to prevent: "collaborators being unallied and then destroying caravans of the other team a bunch until they have extreme market price lows then allying and using that to their team advantage". §8.8 now states the lock: for 30 minutes of match clock (provisional) the two players can make no deal with each other and cannot raise the cooperation level between them, and a further destroyed carrier of the declaring player by the same destroyer gives no new right. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. Yes, for 30 minutes of match clock. Effect: the plan that the owner names is closed; a player who declares an embargo against a future ally must wait 30 minutes to ally with it.
  2. Yes, only for the 10 minutes of the price factors. Effect: a shorter wait; the two can ally directly after the discount has ended.
  3. No. Effect: the two can ally while the discount runs, which is the plan that the owner names.
- Recommendation: Option 1.
- Decision: 2026-12-14, the owner chose option 2 in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 2). The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-058: Do the teammates of the destroyer pay the increase?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-18` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-029`)
- Rules: none yet
- Parameters: `trade.broken_deal.attacker_price_factor`
- GDD says: The owner's answer to `Q-GEN-029` gives the increase to the player who destroyed the carrier: "C gets the 50% increase". §8.8 now states: "Only the destroyer pays the increase, not its teammates". `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. No, only the destroyer. Effect: a destroyer avoids the increase by letting a teammate buy at the nonplayer market and pass the goods on by a deal.
  2. Yes, every player who is a teammate of the destroyer at the moment of the declaration. Effect: the way around the increase is closed; a player pays for a raid that its teammate made.
- Recommendation: Option 1. The owner's words give the increase to the player who destroyed the carrier.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-059: Which materials have pockets, and how are pockets placed on a symmetric map?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-19` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-030`)
- Rules: none yet
- Parameters: `map.pocket.share_count`
- GDD says: The owner's answer to `Q-GEN-030`: "2 , but there are also balanced random pockets fully underground that can be found with tunnel exploration". §15.5 now states: a pocket is a deposit of stone, of metal ore or of time crystal that lies fully underground; the map generator places the pockets at random and gives every player's share the same number of pockets of each material at each level; on a symmetric map the pockets of every share lie at the same places of the share. The number of pockets is open (§21). `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. Stone, metal ore and time crystal; on a symmetric map the pockets of every share lie at the same places of the share, and on a balanced map at random places with the same numbers. Effect: digging tunnels can find any of the three; on a symmetric map a player who finds its own pocket knows where each enemy's lies.
  2. Stone and metal ore only. Effect: every time crystal lies under an outcropping that all players see, so no player gains crystals that the others could not have known of.
  3. As option 1, and on a symmetric map each share has its pockets at random places of its own. Effect: finding a pocket tells nothing about the enemy's; the map is then symmetric in everything but its pockets.
- Recommendation: Option 1. The owner's "2" speaks of all three materials, and a symmetric map is defined by equal shares (§3.2).
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-GEN-060: Which cooperation levels exist?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-20` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-031`)
- Rules: none yet
- GDD says: The owner's answer to `Q-GEN-031`: "Selectable by player what level of cooperation. It's risky because they can defect from alliance and have mixed bases at war". The answer does not name the levels. §5.8, Teams and cooperation, now states three: war, alliance and shared ground; the level in force between two players is the lower of the two levels that they chose toward each other. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. War, alliance, shared ground. Alliance gives shared sight, no harm to each other, passing and winning together; shared ground adds building in each other's zone. Effect: two decisions for a pair of players, to ally and to open their ground.
  2. As option 1, with a level truce between war and alliance: the two cannot attack each other and share nothing. Effect: neighbours can agree peace without showing each other their bases.
  3. As option 1, with a level above shared ground at which the two also draw on each other's storage. Effect: full sharing; a defecting teammate can first spend the other's resources.
- Recommendation: Option 1. The question was about building in a teammate's zone; these are the fewest levels that answer it.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-061: Does a lowering of the cooperation level come into force at once?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-21` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-031`)
- Rules: none yet
- GDD says: The owner's answer to `Q-GEN-031`: "It's risky because they can defect from alliance and have mixed bases at war". §5.8 now states: "A lowering comes into force at once, and both players see a notice of it"; a raise comes into force when the other player has chosen a level at least as high. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. At once, with a notice to both players. Effect: a player can attack a teammate without warning, with units that already stand inside the other's walls. This is the risk that the owner names.
  2. After a notice time, for example 60 s, in which both see the notice and the level still holds. Effect: both players can move their units and close their gates before the war starts; a surprise is not possible.
- Recommendation: Option 1.
- Decision: 2026-12-14, the owner chose option 2 in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 2). The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-062: How does a match end when alliances can be made during it?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-22` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-031`)
- Rules: none yet
- GDD says: §5.8 stated until 2026-12-10 that "the last player, or the last team with a player, not eliminated wins", with teams fixed at match setup. The owner's answers to `Q-GEN-031` and `Q-GEN-029` speak of players who defect and who ally during a match. §5.8, Victory, now states: the match ends when every player that is not eliminated is a teammate of every other player that is not eliminated, or when one player is left; a raise of the cooperation level is refused if it would leave no two players at war among the players that are not eliminated. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. The match ends when all players that are not eliminated are teammates of each other; a raise that would make them so is refused. Effect: an alliance can win together, but only after every player outside it is eliminated; players cannot end a match by all allying.
  2. Only the teams of match setup can win together. Alliances made during the match give sight and passage, and the match ends only when the players that are not eliminated were one team at match setup or one player is left. Effect: every alliance made in play must end in a defection.
  3. Match setup offers the match rule "fixed teams"; when it is on, no level changes during the match. Effect: a group can play with teams that cannot defect; with the rule off, option 1 holds.
- Recommendation: Option 1. Option 3 can be added later without a change of option 1.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-GEN-063: Which buildings can a teammate place on shared ground?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-23` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-031`)
- Rules: none yet
- GDD says: The owner's answer to `Q-GEN-031` speaks of "mixed bases". §5.8, Building in a teammate's zone, now states: with shared ground in force, each player can build in the other's zone every building type except a city center and a time tower; a building that stands in an enemy's zone after a defection keeps working and gives its owner no zone there. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. Every building type except a city center and a time tower. Effect: each ring holds the city centers and time towers of one player, so the zone rules of §5.8 need no rule for two players' centers in one ring.
  2. Every building type. Effect: a teammate can found a zone of its own inside the other's ring; after a defection the ring belongs to two players, and the rule of §5.8 for overlapping zones decides cell by cell.
- Recommendation: Option 1.
- Decision: 2026-12-14, the owner chose option 2 in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 2). The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-064: What happens to the units inside the flooded levels of a tower, and does a gate under water work?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-24` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-GEN-038`)
- Rules: none yet
- GDD says: The owner's answer to `Q-GEN-038`: "No , walls and towers don't lose hp from water but each level of a tower below water is no longer counting toward housing for population. A tower can still fire if it's top is above water". The answer names walls and towers; §6.6 treats a gate as it treats a wall, and a time tower as an ordinary building. §4.4, Towers in water, now states: the units inside stay and take no damage from the water, and no unit enters while the tower holds as many soldiers and workers as its lowered room or more. §6.6: "A gate under water opens and closes as on dry ground". §7.6 gives a flooded unit 7 s without damage and then 10 hit points of damage per second. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. The units inside stay and take no damage; no further unit enters while the tower holds more than its lowered room. A gate under water loses no hit points and opens and closes as on dry ground. Effect: flooding a tower takes housing from its owner, which stops recruiting above the new cap, and it kills nobody inside.
  2. The units in the levels below water are flooded units (§7.6): after 7 s they lose 10 hit points per second until they leave the tower. A gate under water does not move. Effect: flooding becomes a weapon against the garrison of a low tower and against a gate.
  3. As option 1, and a gate is an ordinary building in this rule: water that covers it completely takes 50% of its hit points and stops it. Effect: a ring of walls can be opened by flooding its gate.
- Recommendation: Option 1. The owner names one effect of water on a tower, the loss of housing.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-065: Which shapes can a charge have?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-25` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-F1-004`)
- Rules: none yet
- Parameters: `spy.charge.side_max`, `spy.charge.height_max`, `spy.explosive.volume`
- GDD says: The owner's answer to `Q-F1-004`: "There is no rounding. There is only precise shapes available. Like a 3x3x7 column shaped charge for example". §12.4, Charge shapes, now states: a charge is a box of whole prisms whose three sides the player chooses from 1 to 7 (provisional limit); it uses as many blast prisms as the box holds and destroys exactly those prisms. A spy has 343 blast prisms. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. Every box whose three sides are whole numbers from 1 to 7. Effect: 343 shapes; a spy can clear a column under one wall cell (1 × 1 × 7, 7 blast prisms) or a flat layer under a tower (4 × 4 × 1, 16 blast prisms); no charge reaches farther than the largest charge before the change.
  2. Every box of whole numbers with no limit of a side, up to 343 prisms. Effect: a line 1 cell wide, 1 level high and 343 cells long is one charge; one spy can open the ground under a whole wall at once.
  3. A fixed list of shapes that the interface offers, for example prisms of side 1 to 7 and columns 1 × 1 and 3 × 3 of every height. Effect: fewer choices to learn; a shape that is not on the list cannot be used.
- Recommendation: Option 1. It is "precise shapes" with the reach of the largest charge before the change.
- Decision: 2026-12-12, the owner: charges take the shapes of the digging tool of Q-GEN-079, in prisms (`docs/decisions/2026-12-12-open-answers.md`).

### Q-GEN-066: Where does the soil of a regular blast under ground land, and is the regular blast a research item?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-26` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-F1-004`)
- Rules: none yet
- GDD says: The owner's note on `Q-F1-004`: "I want to add two types of tech. First regular blasts which blow the soil out to land above ground on the surrounding tiles ." §12.4, Regular blast, now states: the material lands as soil above ground, on the surface of the cells around the footprint of the box, one prism on each cell of the ring next to the footprint, then on the next ring outward; "The regular blast needs no research". Before the change every spy could set charges without research. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. Always on the surface above, around the footprint of the box; the regular blast needs no research. Effect: every blast, also one deep under ground, leaves a ring of soil on the surface that shows where it was; soil that lands beside an ordinary building can cover it (§6.3).
  2. On the surface when the box reaches the surface; otherwise in the open space next to the box. Effect: a blast in a tunnel fills the tunnel beside it with soil and shows nothing on the surface.
  3. As option 1, and the regular blast is a research item that a player must research before its spies set charges. Effect: spies have no explosive use until the item is researched.
- Recommendation: Option 1. The owner's words are "land above ground on the surrounding tiles". They call both kinds "tech"; the regular blast is the ability that every spy had, so only the warp explosion is written as a new research item.
- Decision: 2026-12-12, the owner chose the recommended option in `docs/questions-form-open.html` (`docs/decisions/2026-12-12-open-answers.md`, section 1).

### Q-GEN-067: What arrives at the target of a warp explosion, and what can stand there?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-27` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-F1-004`)
- Rules: none yet
- Parameters: `spy.warp.crystal_cost`
- GDD says: The owner's note on `Q-F1-004`: "warp explosions which cost a time crystal and allow you to warp the entire selected blast area of soil to any position within your ZOC". §12.4, Warp explosion, now states: it is the fourth researched spy ability; it costs 1 time crystal; every prism of the box arrives as soil on a footprint of the same width and depth in the player's zone of control; if the target footprint does not lie wholly in the zone or holds a structure, the charge explodes as a regular blast and the crystal is not spent. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. Every prism arrives as soil; the target footprint must lie in the player's zone and hold no structure; units at the target stand on the new surface. Effect: a warp explosion brings a hill of soil into the player's own base in one moment, for a ramp or a dam, and it leaves no pile at the blast. It does not bring stone, ore or crystal home.
  2. Each prism arrives as its own material. Effect: one crystal moves up to 343 prisms of ore or of time crystal into the player's base without mining, which is worth far more than the crystal.
  3. As option 1, and the target may hold structures and units: the soil lands on them. Effect: a player can bury its own ordinary buildings, and units in its zone, an enemy's included, under up to 7 levels of soil.
- Recommendation: Option 1. The owner's words are "the entire selected blast area of soil".
- Decision: 2026-12-12, the owner: the player chooses where the soil falls, from a portal of the blast's footprint; it lands at its angle of repose around the chosen centre, only in the player's own zone of control; the blast itself can be anywhere (`docs/decisions/2026-12-12-open-answers.md`).

### Q-GEN-068: Does a trade carrier that is destroyed by water or by collapsing ground give the right to a trade embargo?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (item `Q-GEN-029`, point 6 under "Still unclear" of `docs/decisions/2026-12-10-gdd-change-proposal.md`)
- Rules: none yet
- GDD says: The owner's answer to `Q-GEN-029` speaks of a player who "destroys" a caravan. §8.8, Trade embargo, now states: the destroyer of a carrier is the player whose attack, charge or mutant dealt the damage that destroyed it, and "A carrier that no player's attack, charge or mutant destroyed, for example one that drowned or fell with collapsing ground, gives no right". A player can let water into the route of a carrier by a sluice (§7.8) and can dig away the ground under it (§6.5). `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. Nobody is the destroyer, and no right arises. Effect: a player can destroy carriers by flooding their route or by digging under it without an embargo; the raided player loses its load and gets no discount.
  2. The destroyer is the player who opened the sluice or dug the ground. Effect: such a raid costs the same as an attack. The game then has to record which player caused each flood and each collapse, which no other rule needs.
- Recommendation: Option 1. No other rule of the game records who caused a flood or a collapse.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-GEN-069: Is a time tower damaged by water that covers it completely?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (item `Q-GEN-038`, point 2 under "Still unclear" of `docs/decisions/2026-12-10-gdd-change-proposal.md`)
- Rules: none yet
- Parameters: `building.flood.damage_percent`
- GDD says: The owner's answer to `Q-GEN-038`: "walls and towers don't lose hp from water but each level of a tower below water is no longer counting toward housing for population. A tower can still fire if it's top is above water". The answer speaks of housing and firing, which a time tower does not have, and §16 lists the time tower as a building type of its own. §6.6 now states: "In this rule a time tower is an ordinary building", so water that covers it completely takes 50% of its maximum hit points once per flooding (provisional) and stops it working. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. A time tower is an ordinary building in this rule. Effect: an enemy who floods a time tower completely halves its hit points and stops it working until it is drained and repaired; a second flooding destroys it, and its crystals then lie in its ruins.
  2. A time tower is a tower in this rule and loses no hit points from water. Effect: a time tower cannot be shut down or destroyed by flooding.
- Recommendation: Option 1. The answer names the towers of §4, which house population and fire.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

### Q-GEN-070: Is the warp explosion researched only after stasis bombs, and does every new spy carry a crystal for it?

- Status: answered
- Asked: 2026-12-10, task PP1-21d (difference 10 of `docs/tasks/PP1-21b-review.md`)
- Rules: none yet
- Parameters: `spy.warp.crystal_cost`
- GDD says: The owner's note on `Q-F1-004`: "I want to add two types of tech. [...] And warp explosions which cost a time crystal and allow you to warp the entire selected blast area of soil to any position within your ZOC." §12.2, Crystal link: "The abilities are researched in order: cloaking, then phasing, then stasis bombs, then warp explosions. A spy holding 1 crystal can cloak, 2 can also phase, 3 can also set stasis bombs, and 4 can also set warp charges", and "Once an ability is researched, each new spy costs one time crystal on top of its other resources for each researched ability, and holds those crystals." §12.4: the warp explosion is "the fourth after stasis bombs", and each warp explosion costs 1 time crystal. The owner's words name the crystal of each explosion; they do not name the order of research or a crystal that every new spy carries for the ability. Task `PP1-21a` wrote the proposal's reading. `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. As written: the warp explosion is the fourth ability, researched after stasis bombs; once it is researched, every new spy costs and holds one more crystal, 4 in all, and each warp explosion costs 1 crystal more. Effect: a player reaches warp explosions only after three other spy researches, and each spy recruited after that costs 4 crystals; the crystal link of §12.2 stays one rule for all four abilities.
  2. The warp explosion is researched apart from the order of the other three, and a spy carries no crystal for it; only the crystal of each explosion is paid, through the crystal link of a spy that holds at least one crystal. Effect: a player can research warp explosions first; a spy that can warp costs 1 crystal, not 4, and a spy recruited before any ability is researched holds no crystal and cannot warp.
  3. As option 2, and the warp explosion needs no crystal link: the crystal of each explosion is paid from the player's time towers directly. Effect: every spy can warp once the item is researched, whatever crystals it holds; a player with no time tower cannot warp.
- Recommendation: Option 1. It changes no rule of §12.2: every crystal ability of a spy is reached through the same crystal link and the same order. The owner can choose option 2 or 3 if the warp explosion is meant as a research item of its own.
- Decision: 2026-12-12, the owner: a spy is made with 1 to 4 crystals, its permanent level; it draws on the crystals stored in the time tower; the research order stays as recommended for now; a dead spy's crystals can be recovered (`docs/decisions/2026-12-12-open-answers.md`).

### Q-GEN-071: On how many hexagonal cells does a tower stand?

- Status: answered
- Asked: 2026-12-12, task HX-04 (`docs/hex-switch-plan.md`, section 2)
- Rules: none yet
- Parameters: `tower.footprint.cells`, `undermining.support.ring_width`
- GDD says: §5.1: "A tower stands on 2 × 2 cells" (provisional). With hexagonal cells (`docs/decisions/2026-12-12-hex-switch.md`) no 2 × 2 square exists. A hexagonal cell holds 0.866 of the ground of a square cell of the same width. §6.5 sets the support zone as the footprint and a ring one cell wide around it.
- Options:
  1. 4 cells in a rhombus: two cells along a row and two along one of the slanted directions, turned in any of 3 directions. Effect: the same number of cells as today, 13 % less ground; support zone 14 cells instead of 16; a tower touches 10 cells from which units attack it.
  2. 3 cells in a triangle. Effect: 25 % fewer cells than option 1, support zone 12 cells; towers fit closer together and are easier to undermine.
  3. 7 cells: one cell and its 6 neighbours. Effect: 75 % more cells than option 1, support zone 19 cells; a tower needs more open ground and more digging to undermine.
- Recommendation: Option 1. It keeps the number of cells, so the costs and capacities tied to the footprint stay as they are.
- Decision: 2026-12-12, the owner chose the recommended option in `docs/questions-form-open.html` (`docs/decisions/2026-12-12-open-answers.md`, section 1).

### Q-GEN-072: How does the breach rule of §5.7 change when only 2 units attack a wall cell from each side?

- Status: answered
- Asked: 2026-12-12, task HX-04 (`docs/measurements/hex-switch-research.md`, section A4)
- Rules: none yet
- Parameters: `structure.attack.units_per_side`, the wall hit points per level
- GDD says: §5.7: a unit attacks a structure only from a cell that touches it, so at most 3 units attack one cell of a straight wall from each side, and "three brutes attacking the same cell of a wall survive the fire of the two towers at the ends of its segment long enough to destroy the cell". With hexagonal cells a wall cell shares a side with 6 cells, 2 of them wall cells, so at most 2 units attack it from each side of a straight wall (3 and 1 where the wall steps). The table of §5.7 recomputed for two brutes allows wall hit points of 13,000, 4,500, 2,200, 80,000, 27,000 and 13,000, rounded as the GDD rounds the table for three brutes; this is 2/3 of the values for three brutes (exact values in `docs/measurements/hex-switch-research.md`, section A4).
- Options:
  1. The wall hit points per level are set against the table for two brutes; the ladder line (224 s, 55 units over a 4-level wall) stays. Effect: walls have 2/3 of the hit points the three-brute table allows; a breach takes as long as today; climbing is unchanged.
  2. Tower protection t falls from 10 % to 6.7 %, so two brutes breach today's walls. Effect: towers fire less; a ladder also stands 1.5 times as long, 336 s, and 83 units climb a 4-level wall instead of 55.
- Recommendation: Option 1. It keeps both lines of §5.7, the breach and the ladder, as long as today.
- Decision: 2026-12-12, the owner chose option 1 in `docs/questions-form-hex.html` (`docs/decisions/2026-12-12-hex-answers.md`).

### Q-GEN-073: What does a radius in cells measure on hexagonal cells?

- Status: answered
- Asked: 2026-12-12, task HX-04 (`docs/hex-switch-plan.md`, section 2)
- Rules: W-TERRAIN.022, W-TERRAIN.023
- GDD says: §10.6 gives sight radii in cells; §4, §12.4 and §10 give ranges and radii in cells. A cell's width is the distance between the centres of two neighbouring cells, the same 2.27 m as today (`docs/decisions/2026-12-12-hex-gdd-change-proposal.md`, §3.2). A hexagonal cell of that width covers 0.866 of the ground of today's square cell, so a map of the same number of cells covers 13.4 % less ground. Rows lie 0.866 cell widths apart.
- Options:
  1. A radius is the straight distance between cell centres, in cell widths; every radius keeps its number. Effect: a radius of R cell widths covers the same ground in metres as today and about 1.155 times as many cells, because each cell is smaller. On a map of the same number of cells it covers 1.155 times the share of the map. Along a row it reaches R cells; across rows it reaches 1.155 R rows, and a unit crosses one row per step, so it reaches 1.155 R steps that way.
  2. A radius is the number of steps between neighbouring cells. Effect: the area is a hexagon; along its 6 corners it reaches as far as today, between them only 0.866 as far, and it covers 17 % less ground than option 1.
- Recommendation: Option 1. Ranges and sight look round on the screen and keep their distance in metres.
- Decision: 2026-12-12, the owner: option 1 of the wording card HX2-CELLS: every distance counts steps between neighbouring cells (`docs/decisions/2026-12-12-open-answers.md`).

### Q-GEN-074: Which method decides whether a unit sees a cell?

- Status: answered
- Asked: 2026-12-12, task HX-04 (`docs/measurements/hex-vs-square.md`, second measurement); restated 2026-12-12 after task HX-23 (`docs/measurements/hex-sight-exact.md`)
- Rules: none yet
- GDD says: §10.6: terrain blocks sight; a cell is seen when nothing higher stands between the eye and it. §19.4 requires the game to run 20 times as fast as real time. Timed for 2,000 observers on hexagonal cells: 40.7 ms by drawing the full line to every cell, 10.6 ms by the method of option 2, 8.6 ms by the method of option 1 (the last two in alternating runs on a shared machine).
- Options:
  1. Exact: every cell on the straight hex line from the eye is checked, computed through a stored tree of all lines from an observer, in which lines that share their first cells share the work. Effect: the same answer as checking each line in full, in every cell; slightly faster than option 2; 140 KB of stored tables.
  2. Each cell takes the highest slope seen so far from the cell before it on the line, and compares itself once. Effect: 5.0 % of the cells seen or hidden differ from the exact line, all at shadow edges; a unit just behind a ridge can be seen one cell earlier or later.
- Recommendation: Option 1. It is exact and costs no more than option 2.
- Decision: 2026-12-12, the owner chose option 1 in `docs/questions-form-hex.html` (`docs/decisions/2026-12-12-hex-answers.md`).

### Q-GEN-084: Do two units always see each other both ways?

- Status: answered
- Asked: 2026-12-12, task HX-23 (`docs/measurements/hex-sight-exact.md`, symmetry)
- Rules: none yet
- GDD says: §10.6: an observer sees a cell if the straight line between them is not blocked; the observer's height above the cell's ground adds to the radius. With the line from the eye (1 level above the observer's ground) to the target's ground, 178 of 2,523 enemy pairs in the measured scenario (7.1 %) see one way only because of the line: a unit is seen by an enemy it cannot see. A further 595 pairs see one way because §10.6 gives the higher observer a larger radius, which the rule intends.
- Options:
  1. Eye to eye for units. A unit sees another unit if the line from its eye to the other unit's eye is clear; the ground of a cell keeps the line from the eye to the ground. Effect: no unit sees another one way because of the line; one-sided sight remains only where the radius favours the higher unit; a unit standing behind a low ridge is seen although the ground it stands on is hidden. Cost: one more lookup per cell.
  2. Keep the line from the eye to the target's ground. Effect: 7.1 % of enemy pairs that see each other see one way only; a player is shot at by a unit that the player cannot see.
- Recommendation: Option 1. A player who is attacked by a unit that the player cannot see reads it as a fault of the game.
- Decision: 2026-12-12, the owner chose option 1 in `docs/questions-form-hex.html` (`docs/decisions/2026-12-12-hex-answers.md`).

### Q-GEN-075: May a route be longer than the shortest route?

- Status: answered
- Asked: 2026-12-12, task HX-04 (`docs/measurements/hex-vs-square.md`, second measurement)
- Rules: U-MOVE.016 to U-MOVE.020
- Parameters: `unit.route.node_max`, `unit.route.time`; the entry `unit.route.block_size` that option 1 needed was withdrawn by task HX-07
- GDD says: §10.5: units find a route around obstacles. `U2-movement.md` finds the shortest route by a search over single cells. On a map of 512 cells the second measurement timed 1,000 searches: 657 to 746 ms over single cells, 94.4 ms over blocks of 16 × 16 cells. One tick has room for about 8 searches.
- Options:
  1. The search runs over blocks of 16 × 16 cells and joins routes stored inside each block. Effect: about 7 times faster; routes are on average 6.4 % longer than the shortest route, in the worst measured case 32.7 % longer; units sometimes take a visibly longer way around a hill or wall.
  2. The search runs over single cells and always finds the shortest route. Effect: units always take the shortest way; with many commands in one tick, routes arrive several ticks late.
  3. The search runs over blocks as in option 1, and a refinement step then shortens each route. Effect: routes come closer to the shortest route; the cost of the step is not measured, so it is measured before the rule is written, and the speed of §19.4 may not hold.
- Recommendation: Option 1. Option 2 does not fit the speed of §19.4 when many units receive orders at once, and the cost of option 3 is not known.
- Decision: 2026-12-12, `docs/decisions/2026-12-12-hex-switch.md` section 6: the owner rejects routes longer than the fastest route ("unacceptable, make better pathfinding"). Routes are the fastest routes; task `HX-22` measures an exact method.

### Q-GEN-076: What is the volume of one cell at one level called?

- Status: answered
- Asked: 2026-12-12, task HX-04 (`docs/decisions/2026-12-12-hex-switch.md`, section 2)
- Rules: every rule that uses the term; the rules W-TERRAIN.007, W-WATER.001, F-SETUP.018, A-TELEM.001, A-TELEM.003, A-TELEM.009 and A-TELEM.017 carry the line `Question:`
- Parameters: `terrain.prism.volume`, `excavation.soil.prism_time`, `excavation.stone.prism_time`, `excavation.ore.prism_time`, `excavation.crystal.prism_time`, `worker.carry.prisms_max`
- GDD says: §3.2 called it a cube (the word is kept here only to record the question). With hexagonal cells it is a hexagonal prism. The interface shows it in labels such as "8 × 5 × 3 = 120 cubes" (§18.9).
- Options:
  1. prism. Effect: the exact name of the shape; the label reads "120 prisms".
  2. block. Effect: a word players know from building games; "block" then cannot also name the 16 × 16 groups of cells of the route search, which need another name.
  3. hex. Effect: short; "hex" then means both the cell on the map and one level of it.
- Recommendation: Option 1. It names one thing only and is the shape the owner described ("hexagonal-prism cells").
- Decision: 2026-12-12, the owner chose option 1 (left at the preselected answer) in `docs/questions-form-hex.html` (`docs/decisions/2026-12-12-hex-answers.md`).

### Q-GEN-077: How does match setup treat a map height that the chosen symmetry does not allow?

- Status: answered
- Asked: 2026-12-12, task HX-03 (correction of `docs/tasks/HX-03-review.md`, difference D9)
- Rules: F-SETUP.001, F-SETUP.005, F-SETUP.010, W-TERRAIN.004, V-MENU.077
- Parameters: `map.size.side_min`, `map.size.side_max`
- GDD says: §3.2: the map's width and height are set independently, in steps of one cell, at match setup; on a symmetric map every player's share has the same terrain, wild sources and water. With hexagonal cells (`docs/decisions/2026-12-12-hex-switch.md`) every second row is shifted half a cell. A half turn about the map's centre (2 players) maps the map onto itself only if the number of rows is even. A mirror across the middle row (2 players) needs an odd number of rows. A mirror across the middle column needs every odd row to be one cell shorter, and then the half turn and the row mirror also need an odd number of rows. A 4-player map with both mirrors therefore needs an odd number of rows: 511 rows, not 512.
- Options:
  1. Match setup offers only the heights that the chosen kind of map and number of players allow, and steps the height by 2 rows on a symmetric map. Effect: the player sees and gets exactly the map chosen; a symmetric 4-player map has at most 511 rows and at least 129; a balanced map keeps every height.
  2. Match setup accepts every height and makes the generated map one row shorter where the symmetry needs it. Effect: the setup screen stays as today; the map can have one row fewer than the player chose, which the screen states.
  3. Match setup accepts every height and fills the missing symmetry by a row of closed ground (stone at the map edge). Effect: the map has the chosen height; one edge row on one side is unusable, and the shares stay equal.
- Recommendation: Option 1. The player gets the map that the screen shows, and no row is lost or filled without the player seeing it.
- Decision: 2026-12-12, the owner chose option 1 in `docs/questions-form-hex.html` (`docs/decisions/2026-12-12-hex-answers.md`).

### Q-GEN-078: Is the map length that sets a glider's segment time measured in cell widths?

- Status: answered
- Asked: 2026-12-12, task HX-07 (`docs/tasks/HX-06-review.md`, difference D1)
- Rules: none yet
- Parameters: `glider.move.speed`
- GDD says: §13.2: the duration \(T\) of one altitude segment is exactly the time a glider takes to fly the map's longer side, from one edge to the opposite edge. §13.3: \(T=D_{\mathrm{map}}/4\), where \(D_{\mathrm{map}}\) was "the larger of the map's width and height", and a glider flies 4 cells per second, measured in cell widths. Since the switch to hexagonal cells (§3.2) the width counts cells along a row and the height counts rows, and rows lie 0.866 cell widths apart. A map 128 cells wide and 512 rows high is 443.4 cell widths high.
- Options:
  1. \(D_{\mathrm{map}}\) is the larger of the width and the height, both in cell widths: the width is the number of cells along a row, the height the number of rows times 0.866. Effect: a segment lasts exactly the edge-to-edge flight that §13.2 states; on the map of 128 cells by 512 rows a segment lasts 110.9 s; on a map with as many rows as cells along a row nothing changes, because the width is the larger.
  2. \(D_{\mathrm{map}}\) is the larger of the number of cells along a row and the number of rows. Effect: on a map with more rows than cells along a row, a segment lasts up to 15.5 % longer than the edge-to-edge flight, 128 s on the map of 128 cells by 512 rows, so gliders reach farther on tall maps than on wide maps of the same size in metres.
- Recommendation: Option 1. It keeps the calibration of §13.2: the first segment crosses the map's longer side and no more.
- Decision: 2026-12-12, the owner: the wording of card HX2-CELLS: map width and height in cells, a row counting one cell (`docs/decisions/2026-12-12-open-answers.md`).

### Q-GEN-079: How does the rectangle of the excavation tool select hexagonal cells?

- Status: answered
- Asked: 2026-12-12, task HX-07 (`docs/tasks/HX-06-review.md`, difference D2)
- Rules: none yet
- GDD says: §18.9: the player drags a rectangle on the cut level; "the volume holds every cell whose centre lies in the rectangle: \(x\) cells along each row and \(y\) rows", and the ghost is labelled, for example, "8 × 5 × 3 = 120 prisms". §12.4 places the box of a charge in the same way. Every odd row is shifted half a cell (§3.2), so a rectangle of free size holds a number of centres on the even rows that can differ by one from the number on the odd rows: a rectangle 7.5 cell widths wide can hold 8 centres on each even row and 7 on each odd row. The label \(x \times y \times z\) is then not the number of prisms.
- Options:
  1. The rectangle snaps as the player drags it: its top and bottom sides lie halfway between two rows and its width is a whole number \(x\) of cell widths; a cell belongs to the volume when its centre lies inside the rectangle or on its left side. Effect: every row holds exactly \(x\) cells, the label \(x \times y \times z\) is the number of prisms, and the selected cells form a block with a zig-zag left and right edge, as rows of hexagons do.
  2. The volume is a rhombus of \(x\) cells along a row and \(y\) cells along a slanted direction. Effect: the label is exact and the edges are straight lines of cells, but the shape leans at 60° on the screen and does not follow the dragged rectangle.
  3. The rectangle has a free size, and the label shows the counted number of prisms in place of \(x \times y \times z\). Effect: the tool follows the mouse exactly; the rows of one volume hold different numbers of cells, and a charge box can no longer be stated as \(a\,b\,c\).
- Recommendation: Option 1. The ghost follows the dragged rectangle, the label stays exact, and the charge shapes of §12.4 keep their count \(a\,b\,c\).
- Decision: 2026-12-12, the owner: hexagon selection, plus lines for tunnels, and vertical column templates for each building footprint, one of them leaving a centre column to detonate; heights of 1 to 15 levels (`docs/decisions/2026-12-12-open-answers.md`).

### Q-GEN-080: In how many orientations can a farm be placed?

- Status: answered
- Asked: 2026-12-12, task HX-07 (`docs/tasks/HX-06-review.md`, difference D5)
- Rules: none yet
- Parameters: `farm.field.cells`
- GDD says: §8.2 (since task HX-05): "A farm is a fixed field of 9 cells in the shape of a rhombus, three cells along a row and three along one of the slanted directions". A rhombus on hexagonal cells has its sides along two of the 3 directions of §3.2, so it has 3 orientations: the row and the first slanted direction, the row and the second, and the two slanted directions. The sentence allows the first two. `docs/hex-switch-plan.md`, section 2, row "Farm", states "3 by 3 along two axes", which allows all 3. §5.1 lets a tower stand in any of the 3 orientations (`Q-GEN-071`).
- Options:
  1. Any of the 3 orientations. Effect: a farm fits the same places as a tower of the same shape; the player turns it at placement as a tower.
  2. Only the 2 orientations with a side along a row. Effect: a farm always has two edges along the rows; a field between two slanted walls fits only if one of its sides runs along a row.
- Recommendation: Option 1. Farm and tower follow one rule, and no orientation of the rhombus is left out without a reason in play.
- Decision: 2026-12-12, the owner: the wording of card HX2-FARM (granary of 7 cells, a farm for every 7 cells, slider), with flat meaning a terrace: a cell is flat when a neighbouring cell lies at its own level (`docs/decisions/2026-12-12-open-answers.md`).

### Q-GEN-081: On a map whose odd rows are one cell shorter, which row does the map's width count?

- Status: answered
- Asked: 2026-12-12, task HX-07 (`docs/tasks/HX-06-review.md`, difference D6)
- Rules: F-SETUP.001, F-SETUP.005, F-JOBS.001, W-TERRAIN.004, W-TERRAIN.005, W-TERRAIN.019, W-TERRAIN.024
- GDD says: §3.2: the map's width is counted "in cells along a row"; for the mirror across the middle column every odd row has one cell fewer than the even rows. The width of such a map can then mean the number of cells of an even row or of an odd row. §13.3, the smallest map (128) and the largest map (512) use the width.
- Options:
  1. The width is the number of cells of an even row; each odd row has one cell fewer. Effect: a map set to 512 has even rows of 512 cells and odd rows of 511, so no row exceeds the largest map; the smallest map has rows of 128 and 127 cells.
  2. The width is the number of cells of an odd row; each even row has one cell more. Effect: a map set to 512 has even rows of 513 cells, one more than the largest map allows.
- Recommendation: Option 1. No row of a map is longer than the width that match setup shows, and the largest map stays at 512 cells along a row.
- Decision: 2026-12-12, the owner's answer "Whatever fixes it and players experience symmetry" (`docs/decisions/2026-12-12-hex-answers.md`): option 1.

### Q-GEN-082: Should soil piles be round rather than six-sided?

- Status: answered
- Asked: 2026-12-12, by the session of the hex switch (difference D7 of `docs/tasks/HX-06-review.md`)
- Rules: none yet
- Parameters: `soil.pile.slope_max`
- GDD says: §6.3: soil stands at most 1 level higher than each of its 6 neighbouring cells. A pile therefore falls by 1 level per cell along the 6 directions (31.7°) and has 6 flat faces between them, which rise at about 35.5°. The drawn ground smooths the edges of prisms (§18, `V2-terrain-water-drawing.md`).
- Options:
  1. Keep the limit against the 6 neighbours. Effect: a pile is a six-sided pyramid; one check of 6 cells per prism of soil; the drawing rounds its edges.
  2. Also limit the height against every cell within 3 cell widths by the straight distance (at most 1 level per cell width, rounded down). Effect: the outline has 12 faces and is closer to a circle; slopes between the 6 directions fall to about 28° to 32°; each check reads 36 cells instead of 6, and a pile spreads over about 10 % more ground.
- Recommendation: Option 1. Levels are whole numbers, so no limit makes a pile round; option 2 costs 6 times the checks for a shape the drawing already softens.
- Decision: 2026-12-12, the owner chose option 1 in `docs/questions-form-hex.html` (`docs/decisions/2026-12-12-hex-answers.md`).

### Q-GEN-083: When does a soldier unit choose its target again?

- Status: answered
- Asked: 2026-12-12, task HX-24 (`docs/measurements/hex-targets.md`)
- Rules: none yet (`U4-combat.md`, not yet written)
- GDD says: §10.11: a soldier unit without an order attacks enemy units in its range; it picks the one it beats one-on-one with the most hit points kept, among equals the closest; "When that enemy dies, it picks the next by the same rule." The section does not say whether the unit changes its target when an enemy that ranks higher comes into range before the target dies, nor what it does when the target stops being visible. §10.2: a strike is broken off, and its hit does not land, when the unit receives another target before the strike ends. Tasks HX-19 and HX-24 measured the nearest enemy chosen again in every tick, on the largest map (512 × 512 cells) with 2,400 units in 30 battles: the fastest method that gives the same targets costs 0.184 ms per tick, and the share of the tick for target finding is 0.15 ms.
- Options:
  1. The unit chooses again in every tick: it always attacks the enemy in range that the order of §10.11 ranks first, and changes target as soon as another enemy ranks higher. Effect: a unit always fights the best enemy within its range; in the measured battles the units changed target 21,818 times in 10 s of game time, and each change during a strike loses that strike's hit; the player sees units turn from one enemy to the next while the enemies move around them. Cost: no measured method fits 0.15 ms per tick (fastest 0.184 ms).
  2. The unit keeps its target until the target dies, stops being visible, or leaves the range (a unit that chases its target by §10.11 keeps it while it chases), and only then chooses by the order of §10.11. Effect: units finish one enemy before they turn to another, as in most strategy games; in the measured battles the units changed target 1,830 times in 10 s, 12 times fewer than under option 1, and in half of the cases in which a unit had a target it was another unit than under option 1; an enemy that walks up to a unit busy with another enemy is not attacked by that unit until the first target is gone. Cost: 2,400 searches per tick fall to 947; measured 0.237 ms per tick with the slower of the measured searches; with the fastest search not yet measured.
  3. The unit chooses again in every 4th tick (`sim.slow_update.interval`) and keeps its target in the ticks between. Effect: a unit changes target at most 5 times per second and reacts to a new enemy up to 0.2 s late; changes during a strike still lose hits. Cost: not measured; about a quarter of the searches of option 1.
- Recommendation: Option 2. It needs the fewest searches of the measured options, loses no hits to changes of target, and matches the sentence of §10.11 "When that enemy dies, it picks the next by the same rule". No option fits 0.15 ms per tick with the methods measured so far; option 2 with the fastest search (method C of `docs/measurements/hex-targets.md`) is the next one to measure.
- Decision: 2026-12-12, the owner: the wording of card HX2-TARGET, with two additions: the score uses the damage of each type against each type (§10.2), and a unit leaves out an enemy that strikes already under way will kill (overkill) (`docs/decisions/2026-12-12-open-answers.md`).

### Q-GEN-085: Does the route of a unit go around enemy units, or only around the terrain?

- Status: answered
- Asked: 2026-12-12, task HX-10 (step d, difference 7 of `docs/tasks/HX-10-review.md`)
- Rules: U-MOVE.024, U-MOVE.027, U-MOVE.032
- Parameters: `unit.detour.wait_time`, `unit.detour.distance_max`
- GDD says: §10.5: "A unit's route is a fastest route: no other route between the same two cells takes less time" and "enemy units block each other, as on wall tops (§5.1)". §19.4: the server computes one tick in at most 2.5 ms. The GDD does not say whether the fastest route counts the cells that enemy units hold. Version 2 of `U2-movement.md` counted them. Then the map over which a route is searched differs for every player whose enemies differ (8 maps in a match of 8 players without teams, 2 in a match of two teams) and changes in every tick: with 2,400 units, up to 240 units change cell per tick, which changes up to 480 held cells. The review counted, from the measured cost of 0.058 ms to rebuild one block of 8 × 8 cells of the fastest exact method, between 0.46 ms and 195 ms per tick for keeping those maps up to date, against a share of 0.35 ms for that work; no measured method keeps them within the tick.
- Options:
  1. The route counts the terrain, the structures and the water, and no unit. A unit whose next cell an enemy unit holds waits; after 1 s of waiting (provisional) it searches a short way around the enemy units within 5 cells of it (provisional, counted in steps between cells) that rejoins its route, and takes it; if there is none, it waits another second and tries again. Effect: units walk the fastest way over the terrain toward an enemy line and step around a blocking enemy when they meet it; a corridor that enemy units fill is found closed only on arrival, and a unit whose goal cell an enemy unit holds waits next to it until the enemy leaves or the player gives a new order. Cost: one map for all players, as measured; a search around enemies covers at most 91 cells.
  2. The route counts the cells that enemy units hold, as in version 2. Effect: a unit plans its way around enemy units from the start and changes its route whenever an enemy unit steps into it. Cost: no measured method fits the tick (0.46 ms to 195 ms per tick for the upkeep alone, by the review's count).
  3. The route counts no unit, and a unit whose next cell an enemy unit holds waits as long as the enemy holds it; it searches again only when the player gives a new order. Effect: two columns of enemies that meet in a corridor stand until one side dies or the player orders them around; the player has to steer every unit around a blocking enemy.
- Recommendation: Option 1. It keeps the fastest route over the terrain that the owner asked for (`docs/decisions/2026-12-12-hex-switch.md`, section 6), it is the only option whose cost fits the measured method, and a blocked unit does not stand still for ever as in option 3. U-MOVE.024, U-MOVE.027 and U-MOVE.032 are written for it.
- Decision: 2026-12-12, the owner chose option 1 in `docs/questions-form-hex.html` (`docs/decisions/2026-12-12-hex-answers.md`).

## F1-numbers-time-jobs.md

`Q-F1-001` to `Q-F1-003` were recorded by task `PP1-01a`, and `Q-F1-004` and `Q-F1-005` by task `PP1-01d` from the reviews of the file. The file `F1-numbers-time-jobs.md` is written for the recommended option of each (`docs/decisions/2026-12-09-pipeline.md`, item 3). The owner answered all five on 2026-12-10 (`docs/decisions/2026-12-10-form-answers.md`): `Q-F1-003` with option 3 and `Q-F1-004` with an answer of the owner's own, so F-TICK.029 and F-FIX.017 no longer stated the decided rule; task `PP1-22` corrected them. `Q-F1-006` and `Q-F1-007` were recorded by task `PP1-08`, which builds the tick loop: the code is built for the recommended option of each, and since task `HX-12` the rules F-TICK.024 and F-TICK.008 state it. `Q-F1-008` was handed on by the correction of task `PP1-11` (`docs/tasks/PP1-11.md`, section "Correction after review") and recorded by task `HX-12`, which writes F-JOBS.003 and F-JOBS.007 for its recommended option.

### Q-F1-001: When two players give commands in the same tick, whose command is applied first?

- Status: answered
- Asked: 2026-12-09, task PP1-01a
- Rules: F-TICK.008
- GDD says: §19.4: "The server applies each command at the start of its tick, in a fixed order by player and arrival, so simultaneous commands resolve the same way on replay." A tick lasts 0.05 s at the provisional 20 ticks per second. The GDD does not say which player comes first. The order matters only when two commands of one tick want the same thing: two players order a building onto the same free cell, or both buy the last units of a resource at the nonplayer market at the old price (§8.8). The command applied first succeeds or gets the better price. Simultaneous rewind requests are not affected: §15.4 resolves them by length and then at random.
- Options:
  1. The player with the lowest player number always comes first. Effect: in every such tie of a whole match the same player wins. In a match of 2 players, player 0 wins every tie against player 1.
  2. The first player changes with every tick: in tick n the player whose number is the remainder of n divided by the count of players comes first, and the others follow in ascending number. Effect: over a match each player wins the same share of such ties. No player can choose the tick in which a command arrives to within 0.05 s, so no player can use the order.
  3. The first player is drawn at random in every tick. Effect: over a long match each player wins the same share of such ties, as in option 2. Every tick uses one random number, and the order of a tie cannot be told from the tick number.
- Recommendation: Option 2. It is a fixed order by player and arrival, as §19.4 requires, it favours no player, and it needs no random number.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 2. The first player changes with every tick. F-TICK.008 stays; §19.4 states the order. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F1-002: How often do water flow and terrain settling update until the measurement fixes the interval?

- Status: answered
- Asked: 2026-12-09, task PP1-01a
- Rules: F-TICK.027, F-TICK.028, F-TICK.035
- Parameters: `sim.slow_update.interval`
- GDD says: §19.4: "Water flow and terrain settling may update every few ticks instead of every tick, on a fixed schedule, so they stay deterministic. The interval is set by measurement in Phase 4 (§20)." §23 lists the interval without a value. A tick lasts 0.05 s at the provisional 20 ticks per second. Task `PP2-01` measures the speed of the water rules. Until then the entry has no value, and no test that uses it can be computed from the parameter file.
- Options:
  1. Every 2 ticks, 10 updates per second. Effect: a water surface that rises or falls moves in steps of 0.1 s, which looks continuous. The water rules cost half of what they cost in every tick.
  2. Every 4 ticks, 5 updates per second. Effect: water moves in steps of 0.2 s. A player who watches a flooding tunnel can see the steps when the camera is close; the speed of the water in game time is the same. The water rules cost a quarter.
  3. Every 10 ticks, 2 updates per second. Effect: water moves in steps of 0.5 s, which every player sees as steps. The water rules cost a tenth.
- Recommendation: Option 2, as the provisional value until `PP2-01` has measured. It leaves the most room for large maps among the options whose steps a player hardly sees. The file states the schedule by the parameter, so the measured value changes no rule. The entry keeps `value_missing` until the owner answers or the measurement is recorded. Every test parameter file holds 4 ticks unless its case states another value (`F1-numbers-time-jobs.md`, section 9, introduction); every case that builds a program uses such a file, except the first start of case 79 and case 62, and cases 90 to 92 state another value. The cases and the script `spec/calc/F1.py` (`TEST_INTERVAL`) keep this number when the entry receives another value.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 2. Every 4 ticks, 5 updates per second (provisional, `sim.slow_update.interval`). §19.4, §21 and §23 state the value. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F1-003: How many soil slides does one tick process until the measurement fixes the number?

- Status: answered
- Asked: 2026-12-09, task PP1-01a
- Rules: F-TICK.029, F-TICK.035
- Parameters: `soil.slide.tick_count_max`
- GDD says: §19.4: "Soil sliding (§6.3) processes at most a fixed number of slides per tick, in a fixed order, so that a large slide costs the same time per tick as a small one. The number is set by measurement (§21); the owner's answer of 2026-12-09 suggests 500 to 1,000." §23 lists the number without a value. §19.4 also says that terrain settling may update every few ticks. The GDD does not say whether the limit then holds in every tick or only in the ticks in which terrain settling updates. The GDD does not define "terrain settling"; §12.4 writes that soil "settles by the pile rule (§6.3)", so the words can name the soil slides themselves. With options 1 and 2, soil slides are not terrain settling, and `W4-soil.md` states which other rule of the terrain, if any, waits for an update tick. One slide moves one prism of soil by one cell.
- Options:
  1. 500 slides in every tick. Effect: at 20 ticks per second, 10,000 prisms per second can slide. A collapse of 10,000 prisms of soil comes to rest within 1 s or a few seconds, depending on how far the soil slides.
  2. 1,000 slides in every tick. Effect: 20,000 prisms per second; the same collapse comes to rest in half the time, and one tick can cost twice as much computing time.
  3. 500 slides, and only in the ticks in which terrain settling updates (`Q-F1-002`). Effect: with an interval of 4 ticks, 2,500 prisms per second; a large collapse is seen sliding for several seconds.
- Recommendation: Option 1, as the provisional value until `PP2-01` has measured. It is the lower end of the range the owner suggested, so it is the safer value for the time of a tick, and it keeps "per tick" as §19.4 writes it. The entry keeps `value_missing` until the owner answers or the measurement is recorded. Every test parameter file holds 500 soil slides per tick unless its case states another value (`F1-numbers-time-jobs.md`, section 9, introduction); every case that builds a program uses such a file, except the first start of case 79 and case 62, and case 90 states another value. The cases and the script `spec/calc/F1.py` (`TEST_LIMIT`) keep this number when the entry receives another value. The reading of option 3 changes F-TICK.029 and cases 59 to 61.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 3, which was not the recommended option. 500 slides (provisional, `soil.slide.tick_count_max`), and only in the ticks in which terrain settling updates. §19.4, §6.3, §21 and §23 are changed. F-TICK.029 of `F1-numbers-time-jobs.md`, which is written for option 1, is corrected by task `PP1-22`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F1-004: How large is the block that a charge destroys when its count of blast prisms is not the prism of a whole number?

- Status: answered
- Asked: 2026-12-09, task PP1-01d
- Rules: F-FIX.017
- GDD says: §12.4: "A charge of \(v\) blast prisms destroys a block \(\sqrt[3]{v}\) cells wide, \(\sqrt[3]{v}\) cells deep and \(\sqrt[3]{v}\) levels high, centred on the charge." "A spy's full 343 prisms clear a block 7 cells wide, 7 cells deep, and 7 levels high." "A charge of 1 prism clears one prism." The spy "divides it into charges of any size it chooses". A block is made of whole prisms. The GDD gives no result for a charge such as 100 blast prisms, whose prism root is 4.64. §19.4 requires a fixed-point routine for each such function; the review `docs/tasks/PP1-01b-review.md`, difference 2, found that the file had none for the prism root.
- Options:
  1. The side of the block is the prism root rounded down. Effect: a charge of 100 prisms destroys a block 4 cells wide, 4 deep and 4 levels high, 64 prisms; the other 36 blast prisms are spent and destroy nothing. A charge never destroys more prisms than it holds. A spy gets the most from its 343 prisms with charges of 1, 8, 27, 64, 125, 216 or 343 prisms.
  2. The side of the block is the prism root rounded to the nearest whole number. Effect: a charge of 100 prisms destroys a block of side 5, 125 prisms, more than the charge holds; a charge of 91 prisms destroys 64. A charge of 43 prisms destroys as much as one of 64: a spy that divides its 343 prisms into seven charges of 43 and one of 42 destroys 475 prisms.
  3. The side of the block is the prism root rounded up. Effect: a charge of 2 prisms destroys 8 prisms, and one of 9 prisms destroys 27. A spy that divides its 343 prisms into 171 charges of 2 and one of 1 destroys 1,369 prisms, four times its volume of explosive.
  4. The interface offers only charges whose count is the prism of a whole number. Effect: the question does not arise in a match; a spy chooses among 1, 8, 27, 64, 125, 216 and 343 prisms.
- Recommendation: Option 1. It is the only rounding with which the total that a spy destroys never exceeds its 343 blast prisms, which is the limit that §12.4 states. Option 4 can be added to it later in the interface without a change of the rule. F-FIX.017 states the whole prism root rounded down; the espionage file states the block.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other, in the owner's words: no rounding, only precise shapes; and two kinds of explosion. A charge is a box of whole prisms and destroys exactly it; a regular blast throws the soil onto the surface around; a warp explosion costs 1 time crystal and moves the soil into the player's zone of control (§12.4, §12.2). F-FIX.017 of `F1-numbers-time-jobs.md` (the whole prism root) is withdrawn by task `PP1-22`. Follow-up questions `Q-GEN-065`, `Q-GEN-066`, `Q-GEN-067`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F1-005: Does a parallel job read the world as it was at the end of the previous tick, or as it is when its rule is evaluated in the present tick?

- Status: answered
- Asked: 2026-12-09, task PP1-01d
- Rules: F-JOBS.003
- GDD says: §19.4: "A job — for example the water flow of one map region — reads the state of the previous tick and writes only its own region. The results merge in a fixed order. The outcome is therefore the same with 1 thread or 16". A tick lasts 0.05 s at the provisional 20 ticks per second. A tick has twelve steps (F-TICK.009); the water rules are evaluated in the seventh, after commands, movement, work, combat and terrain. The GDD does not say whether "the state of the previous tick" means the state before the whole tick or the state before the jobs start. The review `docs/tasks/PP1-01b-review.md`, difference 19, found that version 1 of the file had taken the second reading as a choice of the specification.
- Options:
  1. A job reads the state as it was at the end of the previous tick. Effect: a parallel rule does not see what the earlier steps of the same tick did. Water starts to flow into a cell one tick, 0.05 s, later than in option 2 after a worker has dug it open. The server keeps a second copy of every value that a parallel rule reads, which costs memory and computing time on large maps. A rule that is not parallel reads the present state, so two rules of one step can read two different worlds.
  2. A job reads the state as it is at the moment at which the jobs of its rule start, with what the earlier steps of the same tick changed. No job reads what another job of the same rule writes. Effect: water starts to flow into a cell in the tick in which a worker dug it open. No second copy of the world is kept. The outcome is the same for every thread count, as §19.4 requires.
- Recommendation: Option 2. It keeps what the sentence of §19.4 is there to secure: no job reads a value that another job is writing, so the result does not depend on the thread count. It needs no second copy of the world, and every rule of a tick reads the same world. The difference to option 1 is at most one tick, 0.05 s. If the owner chooses option 2, the sentence of §19.4 is changed to "reads the state as it is when the jobs start" by the change procedure; until then F-JOBS.003 carries the mark of this question.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 2. A job reads the state as it is at the moment at which the jobs of its rule start. F-JOBS.003 stays; the sentence of §19.4 is changed. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F1-006: Does the build fail when a shift of the random generator in the parameter file is below 0?

- Status: open
- Asked: 2026-12-10, task PP1-08
- Rules: F-TICK.024
- GDD says: §19.3: "Randomness: a seeded random generator whose state is part of the world state, so a replay from a snapshot draws the same numbers." The GDD names no shift. F-TICK.024 divides each part by two to the power of a shift, rounded down, and states that every value of the parts is a number from 0 to M minus 1. A shift below 0 would multiply the part instead, and the part could then exceed M minus 1. F-TICK.024 states a failure of the build only for the offset and the two multipliers. `params.toml` holds the provisional shifts 30, 27 and 31 in the entries `sim.random.first_shift`, `sim.random.second_shift` and `sim.random.third_shift`, so the question concerns only a changed parameter file or a test parameter file; the answer changes none of the three values, and the question has no line `Parameters:`.
- Options:
  1. The build fails and produces no program if one of the three shifts is below 0, as it fails for an offset or a multiplier outside its range. Effect: no match runs with such a file, and the mistake shows at the build; the generator of `params.toml` does not change.
  2. A shift below 0 counts as 0. Effect: the generator runs, its numbers are mixed less well, and a mistake in the file goes unnoticed.
  3. The part is formed exactly and then replaced by the remainder of it divided by M. Effect: the generator runs with another mixing, and a mistake in the file goes unnoticed.
- Recommendation: Option 1. It treats the shifts like the offset and the multipliers of the same rule, keeps every part from 0 to M minus 1 as F-TICK.024 states, and shows a mistake in a parameter file at the build and not in a match. The code of task `PP1-08` (`crates/sim/src/tick/parameters.rs`) is built for this option.
- Decision:

### Q-F1-007: In which order are two commands of one player applied that have the same stamp and the same arrival number?

- Status: open
- Asked: 2026-12-10, task PP1-08
- Rules: F-TICK.008, F-TICK.007
- GDD says: §19.4: "The server applies each command at the start of its tick, in a fixed order by player and arrival, so simultaneous commands resolve the same way on replay." and "the commands of one player are applied in the order of their arrival." F-TICK.008 orders the commands of one player by ascending arrival number and states no order for two commands with the same number. A command from a client always receives a new arrival number (F-TICK.006), and F-TICK.007 changes neither the arrival number of a command of a match recording nor `command.arrival_count`. Two commands of one player with the same stamp and the same arrival number therefore reach the server only from a match recording that was changed by hand or by a tool, or after `command.arrival_count` has reached the largest whole number of F-FIX.001.
- Options:
  1. The two commands are applied in the order in which they stand in `command.stored`, which is the order in which the server received them. Effect: the order is fixed and the same on every replay; a changed recording plays as it is written.
  2. The server rejects the second command when it receives it, as it rejects a command whose player number is not a player number of the match. Effect: the order needs no rule, and a changed recording loses the commands that repeat an arrival number.
- Recommendation: Option 1. It keeps the order fixed, as §19.4 requires, follows the order of arrival that §19.4 names, and rejects no command that the rules accept today. The code of task `PP1-08` (`crates/sim/src/tick/command.rs`) is built for this option.
- Decision:

### Q-F1-008: May a parallel job write a value of another cell of its own region, or only a value of the cell that it is going through?

- Status: open
- Asked: 2026-12-11, task PP1-11 (correction after the review `docs/tasks/PP1-11-review.md`, difference 1); recorded on 2026-12-12 by task HX-12
- Rules: F-JOBS.003, F-JOBS.004, F-JOBS.007
- GDD says: §19.4: "Parallel jobs write separate data. A job — for example the water flow of one map region — reads the state as it is at the moment at which the jobs of its rule start, with what the earlier steps of the same tick changed, and writes only its own region. No job reads what another job of the same rule writes. The results merge in a fixed order. The outcome is therefore the same with 1 thread or 16". A job goes through the cells of its region one after another (F-JOBS.003). Version 17 of `F1-numbers-time-jobs.md` let a job write "only values of the cells of its own region" and called a change that a job cannot write, "because the changed value is not a value of a cell of its own region", a report, which names the cell that the job is going through (F-JOBS.007). Neither rule stated whether a job may write a value of a cell of its own region other than the cell that it is going through, for example the east neighbouring cell. The two ways have different effects: a written value becomes a state value at the merge, region by region (F-JOBS.004), and a report is applied after the merge, in the order of the cell that it names (F-JOBS.007). A region is a range of 32 columns and 32 rows (`sim.job.region_size`, provisional, set by measurement). On hexagonal cells (§3.2) the neighbouring cells of a cell in the first column of a region lie in the region to the left for a cell of an even row (the upper left and lower left neighbours) and not for a cell of an odd row; in the last column of a region the reverse holds. So which neighbours lie across a bound depends on the row.
- Options:
  1. A job writes only values of the cell that it is going through. Every change of another cell, in the region of the job or in another region, is a report. Effect: a change that a cell makes to a neighbour, for example water that flows into the next cell, takes effect after the merge in the same way whether the neighbour lies in the same region or across the bound of a region, on an even row as on an odd row. The outcome on the map is the same for every region size, so the measurement that sets `sim.job.region_size` changes nothing that a player sees. Every such change passes through the list of reports, which is sorted once in each evaluation of the rule; this costs computing time on large maps and changes nothing in play.
  2. A job writes values of every cell of its own region. A change of a cell of another region is a report. Effect: a change of a neighbour inside the region becomes a state value at the merge, before the reports, and the same change across the bound of a region is applied after the merge. If a cell writes the new value of its east neighbour and the neighbour then writes its own new value, the later value replaces the earlier one inside a region, while across a bound the report is applied on top of the value that the neighbour wrote. Water that flows into the next cell could then be lost inside a region and kept at the bound of a region, so the water of a map would behave differently along every 32nd column and row, and on hexagonal cells differently on even and odd rows of those columns; a change of the region size would move these lines. Each parallel rule would have to state its changes so that this cannot happen. Fewer reports are sorted, which saves computing time.
- Recommendation: Option 1. It keeps the outcome of a parallel rule independent of the bounds of the regions, which F-JOBS.003 and section 11 of the file state and on which the free choice of `sim.job.region_size` by measurement relies; its cost is computing time only. F-JOBS.003 states that a job writes only values of the cell that it is going through, and F-JOBS.007 that a report is a change of a value that is not a value of that cell. The code of task `PP1-11` (`crates/sim/src/jobs/parallel.rs`, `CellWork`) is built for this option.
- Decision:

## F2-state-snapshots.md

`Q-F2-001` and `Q-F2-002` were recorded by task `PP1-02a`, and `Q-F2-003` and `Q-F2-004` by task `PP1-02d`. The file `F2-state-snapshots.md` is written for the recommended option of each, and for the recommended option of `Q-GEN-037` (`docs/decisions/2026-12-09-pipeline.md`, item 3). The owner answered `Q-F2-001` to `Q-F2-004` on 2026-12-10 (`docs/decisions/2026-12-10-form-answers.md`): `Q-F2-004` with option 2, so F-SNAP.022 no longer states the decided rule; task `PP1-22` corrects it. `Q-F2-005` is the follow-up question `FQ-28` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, recorded by task `PP1-21a`.

### Q-F2-001: Does the server keep the commands that a rewind discards, so that a match recording can show the match with its rewinds?

- Status: answered
- Asked: 2026-12-09, task PP1-02a
- Rules: F-SNAP.017, F-SNAP.018, F-SNAP.019
- GDD says: §19.5: "The server keeps every command the players gave, stamped with its tick, for the whole match." and, three sentences later: "Commands after \(t\) are discarded, because the players act again from the restored world." §19.4: "a match recording replays exactly". The two sentences of §19.5 do not say whether a discarded command is deleted or only no longer applied. A match recording is made from the commands that the server keeps. Example: a player loses a battle at minute 12 and rewinds 60 s. The commands of those 60 s, and the rewind request itself, are commands after \(t\).
- Options:
  1. A discarded command is deleted. Effect: a match recording holds only the commands of the time that was never rewound. A viewer of the recording sees a match without any rewind: the lost battle of the example and the rewind that undid it do not appear. The server holds less data.
  2. A discarded command is no longer applied, and the server keeps it in a separate list together with a record of each rewind (the tick in which it was carried out and the tick to which it went). Effect: a match recording can show the match as the players lived it, with every rewind and with what each rewind undid; the rule file of recordings decides what a viewer is shown. The server holds a few more bytes for each discarded command. The match itself is the same as with option 1.
- Recommendation: Option 2. It keeps both sentences of §19.5: every command is kept for the whole match, and no discarded command is applied again. Rewinds are the events that a viewer of a recording of this game most wants to see, and option 1 removes them from every recording for good. F-SNAP.013 removes the commands from the stored commands, F-SNAP.019 adds them to `snapshot.discarded_commands`, and F-SNAP.018 records each rewind in `snapshot.rewinds`. If the owner chooses option 1, the two state values, F-SNAP.018 and F-SNAP.019 are removed, F-SNAP.017 no longer names the two values, and F-SNAP.013 stays as it is.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 2. The server keeps discarded commands in a separate list with a record of each rewind. The rules stay; §19.5 states it. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F2-002: After one player's rewind, can another player rewind further back than 10 minutes before the latest moment that the match had reached?

- Status: answered
- Asked: 2026-12-09, task PP1-02a
- Rules: F-SNAP.007
- Parameters: `snapshot.keep.window_time`
- GDD says: §19.5: the server "saves a snapshot of the reversible state every 10 s (provisional) and keeps those of the last 10 minutes of game time" and "One rewind goes back at most 10 minutes from the moment of its request, because that is a player's whole allowance (§15.4), so no rewind needs a snapshot older than 10 minutes of game time." §15.4: each player may rewind at most 600 s in total per match, and "a player answers an enemy's rewind only with a rewind of its own, out of its own allowance and crystals". The conclusion of §19.5 holds for one rewind. It does not hold for two rewinds one after the other: a rewind sets the game time back, and the second rewind is counted from the earlier game time. Example with 2 players: at minute 30 player A rewinds 8 minutes, to minute 22. Player B answers at once with a rewind of 5 minutes, to minute 17. Minute 17 lies 13 minutes before minute 30, and the server removed the snapshots older than minute 20 when the match reached minute 30. In a match of 8 players, rewinds one after another can go back up to 8 times 10 minutes.
- Options:
  1. The server keeps the snapshots of the last 10 minutes before the latest game time that the match reached, as §19.5 writes. A request that would go back further than the oldest kept snapshot cannot be made. Effect: in the example, player B can rewind at most 2 minutes, to minute 20, although it has allowance and crystals for 5. The player who rewinds first takes away part of what the others can still rewind, until the match has moved forward again.
  2. The server keeps the snapshots of 10 minutes for each player of the match: 20 minutes in a match of 2 players, 80 minutes in a match of 8. Effect: every request within the requester's allowance and crystals can be made at any moment, as §15.4 states; in the example, player B rewinds its 5 minutes. All players together cannot rewind further than this, because their allowances add up to exactly this time. The server holds up to 8 times as many snapshots; each snapshot stores only what changed, and task `PP2-03` measures the memory.
- Recommendation: Option 2. §15.4 names the allowance, the crystals and the time tower as the only limits of a request, and it names the rewind as the one answer to an enemy's rewind; with option 1 that answer fails exactly when a player needs it. F-SNAP.007 keeps the snapshots of `snapshot.keep.window_time` multiplied by the count of players. One rewind still goes back at most 10 minutes (F-SNAP.010). If the owner chooses option 1, F-SNAP.007 loses the count of players, and the rule file of rewind requests states the shorter limit.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 2. The server keeps the snapshots of 10 minutes for each player of the match. F-SNAP.007 stays; §19.5 and §23 state it. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F2-003: Is a command that a player gave before the player saw a rewind carried out in the restored world?

- Status: answered
- Asked: 2026-12-09, task PP1-02d (difference 8 of `docs/tasks/PP1-02b-review.md`, difference 13 of `docs/tasks/PP1-02c-review.md`)
- Rules: F-SNAP.021, N-SERVER.010
- GDD says: §19.5: "Commands after \(t\) are discarded, because the players act again from the restored world." §15.4: "the world stops only for the short time the server needs to restore it, at most about 0.5 s (§19.5), and every player sees a notice of the rewind and of who made it". The GDD speaks of the commands that the server had stored. It does not speak of a command that is on its way when the rewind is carried out: a command that reached the server during the last tick before the rewind (0.05 s), a command that reaches it during the at most 0.5 s of the rewind, and a command that a client sent before it learned of the rewind. The player gave each of them while looking at the world that the rewind removed. Example: at minute 30 a player orders its soldiers to attack a tower; in the same tick an enemy's rewind of 8 minutes is carried out. At minute 22 the soldiers stand in the player's own city, and the tower does not exist yet; the place of its identifier can belong to another thing that is created after the rewind.
- Options:
  1. Such a command is not carried out. The server rejects every command of a client that waited during the tick of the rewind or reached the server during the rewind. `N1-protocol-server-bridge.md` states how the server recognises a command that a client sent before it learned of the rewind, and rejects it too. Effect: after a rewind every player starts from the restored world with the orders that the units had at that moment; an order of the last moments before the rewind has to be given again. No command acts on a thing that the player did not mean.
  2. Such a command is carried out in the restored world, in the first tick after the rewind. Effect: in the example the soldiers of minute 22 receive an attack order whose target does not exist, or the order goes to another thing that received the identifier after the rewind. The player sees units act on an order that it gave for another situation, up to 10 minutes of game time later. No order is lost.
- Recommendation: Option 1. It is what the reason of §19.5 states: the players act again from the restored world. Version 1 of `F2-state-snapshots.md` was written for option 2 without a question. F-SNAP.021 rejects the waiting commands of clients after a rewind that was carried out. If the owner chooses option 2, part (a) of F-SNAP.021 receives these commands as part (b) does, and the rule file `N1-protocol-server-bridge.md` rejects no command for a rewind.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. Such a command is not carried out. The rules stay; §19.5 states it. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F2-004: After a rewind, do the players see and hear again the events of the game time that the server replays?

- Status: answered
- Asked: 2026-12-09, task PP1-02d (difference 11 of `docs/tasks/PP1-02b-review.md`, difference 15 of `docs/tasks/PP1-02c-review.md`)
- Rules: F-SNAP.022
- GDD says: §19.5: "To rewind to tick \(t\), the server restores the last snapshot at or before \(t\) and replays the recorded commands up to \(t\)" and "A rewind replays at most 10 s of game time, at most 0.5 s at the required speed". §15.4: "every player sees a notice of the rewind and of who made it". §15.2: "Every player must see the same restored world." The replay computes up to 10 s of game time a second time, and the rules of that time report their events a second time: a unit died, a tower fell, an attack alert. The GDD does not say whether these reports reach the players. Example: a rewind goes to a moment 7 s after a snapshot; in those 7 s a tower of the player fell and three units died.
- Options:
  1. The events of the replayed ticks are not shown: no view receives them. Events between the systems of the simulation are reported in a replayed tick as in every other tick, because the world would otherwise not be the world that the tick had. Effect: at the moment of a rewind a player sees the notice of the rewind and the restored world, and nothing else. In the example no sound and no message of the fallen tower appears.
  2. The events of the replayed ticks are shown again. Effect: at the moment of a rewind every player hears and sees, within at most 0.5 s, all sounds and messages of up to 10 s of game time that already happened before. In the example the alert of the fallen tower and three death sounds play at once, for things that happened before the moment to which the world returned.
- Recommendation: Option 1. §15.4 names the notice of the rewind as what a player sees, and the replay is a means of the server (§15.6) and no part of the match. F-SNAP.022 is written for it. If the owner chooses option 2, F-SNAP.022 reports the events to the view in a replayed tick as in every other tick.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 2, which was not the recommended option, with the owner's notes here and under `Q-A1-001`: the events of the replayed ticks are shown again, and the replay is displayed to the players at the speed of play before their control starts again (§15.4 "shown replay", §19.4, §19.5). F-SNAP.022 of `F2-state-snapshots.md`, which is written for option 1, is corrected by task `PP1-22`. Follow-up question `Q-F2-005`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F2-005: How long is the shown replay after a rewind?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-28` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-F2-004`)
- Rules: F-SNAP.022, F-SNAP.009
- Parameters: `snapshot.save.interval`
- GDD says: The owner's note on `Q-F2-004`: "you rewind farther back that the time requested then replay ten seconds of the last to get up to the point the person rewound to then play starts again from there", and under `Q-A1-001`: "it can just display the ten seconds to the players before their control starts again". §15.4 now states: the server restores the last snapshot before the moment to which the rewind goes and shows every player the game time from that snapshot up to that moment, at most 10 s, at the speed of play. A snapshot is saved every 10 s (§19.5). `GDD.md` is written for option 1 and marks the rule with this question; F-SNAP.022 of `F2-state-snapshots.md` is corrected by task `PP1-22`.
- Options:
  1. As long as the game time between the restored snapshot and the moment of the rewind: from 0 s to just under 10 s, by where the snapshot lies. Effect: after some rewinds play starts again at once, after others the players watch up to 10 s; on average 5 s. The server computes nothing that it does not need.
  2. Always the last 10 s before the moment of the rewind. The server restores an earlier snapshot where needed, computes forward without showing, and shows 10 s. Effect: every rewind has the same lead-in of 10 s, also a rewind of 5 s, so all players wait 10 s of real time at each rewind. Near the start of a match the lead-in is shorter.
  3. A fixed shorter time, for example the last 3 s. Effect: a short lead-in that is the same for every rewind; a snapshot interval of 10 s does not fit it, so the server computes up to 7 s without showing.
- Recommendation: Option 1. The owner's words name ten seconds twice, "replay ten seconds of the last" and "display the ten seconds to the players"; read word for word they state option 2, a replay of always 10 s. Option 1 reads the ten seconds as the most that one snapshot interval gives, which the words "you rewind farther back that the time requested" also describe: the server goes back to the last snapshot, up to 10 s before the moment of the rewind. Option 1 is recommended because no player waits for game time that the rewind did not need to compute again; if the owner meant a fixed lead-in, option 2 states it, and the rules that carry this question change.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

## A1-automated-build.md

The question of this group was raised by the corrections of `spec/A1-automated-build.md` in task `PP1-03d`. The rules that it names are written for the recommended option. The owner answered `Q-A1-001` on 2026-12-10 (`docs/decisions/2026-12-10-form-answers.md`). `Q-A1-002` is the follow-up question `FQ-29` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, recorded by task `PP1-21a`; the rules of the file are written for its recommended option.

### Q-A1-001: On which computer and with which match does the automated build measure that the server steps the simulation at least 20 times faster than real time?

- Status: answered
- Asked: 2026-12-09, task PP1-03d (difference 24 of `docs/tasks/PP1-03b-review.md`, difference 34 of `docs/tasks/PP1-03c-review.md`)
- Rules: A-CI.030, A-CI.042
- Parameters: `sim.server.speed_factor`
- GDD says: §19.4: "The server must step the simulation at least 20 times faster than real time with no rendering. A rewind replays up to 10 s of recorded game time from the nearest snapshot (§19.5), which then takes at most 0.5 s." §19.7, on the determinism test: "the same recorded match runs on Windows, macOS and Linux, and the state at every tick compares equal across all three." §19.7 states no length for this recorded match and names no match for the speed; the length of the build match, at least one snapshot interval in ticks, is a choice of A-CI.014 of `spec/A1-automated-build.md`. §3.2: "The largest size is open (§21): it is set by measured server speed and memory, since the server simulates every prism." §21 lists the population, "300 per player provisional, to be confirmed by measuring how many units a low-performance computer can simulate (§9.2)". The GDD names neither the computer nor the map, the count of players and the commands with which the requirement is measured. The speed of a match depends on all four.
- Options:
  1. The automated build measures the speed on its Linux machine with the same recorded match that the determinism test computes: a short match on a small map. Effect: the automated build passes also when a match on the largest map with the largest count of players runs slower than the requirement. In such a match a rewind stops the world for longer than 0.5 s, and the players learn this only in play.
  2. The automated build measures the speed on its Linux machine with a recorded match of its own, on the largest map and with the largest count of players that match setup allows. Effect: every change that makes the largest match slower than the requirement on that machine fails the automated build before it reaches a player, so that a rewind stops the world for at most 0.5 s on a server computer that is as fast as that machine. A player who runs a local match on a slower computer can wait longer than 0.5 s. While the largest map is open (§21), the match uses the largest map that the specification allows at that time.
  3. The requirement holds on the low-performance computer that §21 names, and the owner names that computer. The automated build measures on its Linux machine against a speed that is higher by the measured ratio of the two computers. Effect: a rewind stops the world for at most 0.5 s also in a local match on the low-performance computer. The largest map and the population become smaller than with option 2, because both are set by measured server speed (§3.2, §21). The ratio is measured once per computer and again when the machine of the automated build changes.
- Recommendation: Option 2. It tests the requirement in the match that costs the most time, and it needs no computer that the automated build does not have. A-CI.030 and A-CI.042 are written for it: the speed match names the largest width, height and count of players, and the check states the speed for the Linux machine of the automated build and for no other machine. If the owner chooses option 1, A-CI.042 names the build match. If the owner chooses option 3, A-CI.030 divides the allowed real time by a parameter that holds the ratio.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other: "2." followed by a text on the replay after a rewind. The "2." is read as option 2, the recommended option, so A-CI.030 and A-CI.042 stay; the text is applied to `Q-F2-004`. The doubt about this reading, and whether the requirement of 20 times real time stays now that a rewind no longer needs it, is the follow-up question `Q-A1-002`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-A1-002: Does the server still have to compute 20 times faster than real time, now that a rewind shows its replay at the speed of play?

- Status: open
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-29` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-A1-001`)
- Rules: A-CI.030, A-CI.042
- Parameters: `sim.server.speed_factor`
- GDD says: The owner's answer to `Q-A1-001`: "2. But It doesn't have to replay those ten seconds over 0.5s , it can just display the ten seconds to the players before their control starts again." The "2." is read as option 2 of `Q-A1-001`; it may have been meant for `Q-F2-004` alone. Both readings leave the rules of the automated build as they are written, so the doubt concerns only the requirement itself. §19.4 gave the replay of a rewind within 0.5 s as the reason for the requirement and now states: "A rewind does not need this speed, because its replay is shown at the speed of play (§19.5). The requirement stays as the measure by which the largest map and the population are set". §23 keeps the row "Server speed requirement | 20 times real time, with no rendering". `GDD.md` and `A1-automated-build.md` are written for option 1.
- Options:
  1. The requirement stays, measured as option 2 of `Q-A1-001` states. Effect: the largest map and the population are limited to what the server computes 20 times faster than real time. A match between computer players of 2 hours of game time is computed in at most 6 minutes, which the balance matches of `PLAN.md` use.
  2. The requirement is lowered to the speed that play needs, for example 2 times real time. Effect: larger maps and more units are possible on the same computer; balance matches between computer players take up to ten times as long to compute; a server that falls behind has less reserve to catch up.
- Recommendation: Option 1, until the measurements of `PP2` show what the requirement costs in map size. The owner's words say that the replay "doesn't have to" take 0.5 s; they do not remove the requirement.
- Decision:

## F3-parameters-match-setup.md

`Q-F3-001` to `Q-F3-009` were recorded by task `PP1-04a`, and `Q-F3-010` to `Q-F3-014` by task `PP1-04d` from the reviews `docs/tasks/PP1-04b-review.md` and `docs/tasks/PP1-04c-review.md`. The file `F3-parameters-match-setup.md` is written for the recommended option of each, and for the recommended option of `Q-GEN-037` (`docs/decisions/2026-12-09-pipeline.md`, item 3). The owner answered `Q-F3-001` to `Q-F3-014` on 2026-12-10 (`docs/decisions/2026-12-10-form-answers.md`). The answers to `Q-F3-004`, `Q-F3-006`, `Q-F3-007`, `Q-F3-008`, `Q-F3-009` and `Q-F3-011` differ from the option for which the file is written, and the notes on `Q-F3-012` and `Q-F3-013` add rules; task `PP1-22` corrected the file. `Q-F3-015` to `Q-F3-019` are the follow-up questions `FQ-30` to `FQ-34` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, and `Q-F3-020` and `Q-F3-021` are two further points that the proposal decided by a recommended reading without a follow-up question; task `PP1-21a` recorded them. `GDD.md` and the rule file are written for the recommended option of each. `Q-F3-022` was recorded by task `PP1-22`, and `Q-F3-023` by task `PP1-21d` from difference 12 of `docs/tasks/PP1-21b-review.md`; the rule file and `GDD.md` are written for the recommended option of each.

### Q-F3-001: How many cells can the longer side of a map have until the server speed has been measured?

- Status: answered
- Asked: 2026-12-09, task PP1-04a
- Rules: F-SETUP.005
- Parameters: `map.size.side_max`
- GDD says: §3.2: "The smallest map is 128 cells on each side (provisional). The largest size is open (§21): it is set by measured server speed and memory, since the server simulates every prism." §23 has the row "Largest map" with the value "—" and the status "open". `spec/params.toml` holds the entry `map.size.side_max` without a value. Match setup needs an upper limit: without one a setup can name a map that no server can hold, and the speed check of the automated build (A-CI.042) reads the largest width and height that this file allows. The measurement that §21 names can be made only when the simulation of terrain and water exists.
- Options:
  1. 256 cells on each side until the measurement. Effect: the largest map is four times the area of the smallest. A unit crosses it in 128 s at 2 cells per second. Matches of 8 players have 8,192 cells for each player, an eighth of the area.
  2. 512 cells on each side until the measurement. Effect: the largest map is sixteen times the area of the smallest. A unit crosses it in 256 s. Matches of 8 players have 32,768 cells for each player, twice the area that each of 2 players has on the smallest map. The server holds 512 × 512 × 15 prisms, which are 3,932,160.
  3. 1024 cells on each side until the measurement. Effect: a unit crosses the map in 512 s, more than 8 minutes. The server holds 15,728,640 prisms; whether it computes a tick of such a map in time is not known.
- Recommendation: Option 2, as a provisional value that the measurement of §21 replaces. It gives 8 players room, and it is the middle of the three loads. Until the owner decides, `map.size.side_max` has no value, F-SETUP.005 cites the entry, and the tests of `F3-parameters-match-setup.md` use a test parameter file with 256 cells, a number that states nothing about the game. If the owner chooses an option, one commit gives the entry and the row of §23 that value with the status "provisional".
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 2. 512 cells on each side until the measurement (provisional, `map.size.side_max`). §3.2, §21 and §23 state the value. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-002: Which divisions of the players into teams does match setup allow?

- Status: answered
- Asked: 2026-12-09, task PP1-04a
- Rules: F-SETUP.004
- GDD says: §5.8: "A match has 2 to 8 players. Match setup can put players in teams. An enemy of a player is every player who is not on its team; a teammate is not an enemy." and "Teammates ... win together." The GDD does not say how many teams a match has, whether teams have equal counts of players, or whether all players can be in one team. In a match in which all players are teammates, no player has an enemy, and no player can be eliminated by another.
- Options:
  1. Every division with at least two teams. Effect: 3 players against 1, 2 against 2 against 1, and every player alone are all possible. Players can set a handicap match. A match always has at least two sides.
  2. Only divisions in which every team has the same count of players. Effect: 2 against 2, 4 against 4, 2 against 2 against 2 and every player alone are possible; 3 against 1 and every match of 3, 5 or 7 players with teams are not.
  3. Every division, also all players in one team. Effect: as option 1, and a group can play one match together against no enemy; such a match ends only when the players surrender or leave.
- Recommendation: Option 1. It allows every match that has two sides and refuses only the match that nobody can win. F-SETUP.004 is written for it. If the owner chooses option 2, part (e) of F-SETUP.004 also rejects teams of unequal counts; with option 3, part (e) is removed.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. Every division with at least two teams (§5.8, Teams and cooperation). Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-003: Can a match in which a person plays use changed numbers?

- Status: answered
- Asked: 2026-12-09, task PP1-04a
- Rules: F-PARAM.008, N-BRIDGE.006
- GDD says: §23: "Status: **settled** means decided by design; **provisional** means decided but expected to change in playtesting; **open** means no value yet (§21)." The GDD does not say how a value is tried in playtesting. `PLAN.md` plans balance matches between computer players that compare values. F-PARAM.005 lets a setup carry a changed set: other values of provisional numbers that hold for one match. The setup screen that the GDD describes (§5.8) offers the count of players, the teams, the map, the match speed and the victory condition, and no changed numbers.
- Options:
  1. No. A match with at least one human player uses the numbers of the game as they are; only matches between computer players can use a changed set. Effect: every match that a person plays follows the same numbers. A player never meets a tower that costs half as much because of a setting that someone else chose. To try a number with people, the owner has a build made with the changed parameter file.
  2. Yes, in every match. Effect: a setup tool, or a later setup screen, can start a match with changed provisional numbers for people. Players of such a match play by other numbers than the GDD states, and each such match has to tell its players so.
- Recommendation: Option 1. The GDD names no setting of this kind for players, and a second set of numbers in matches of people makes results hard to compare. F-PARAM.008 is written for it. If the owner chooses option 2, F-PARAM.008 is withdrawn, and `V7-menus-setup-screen.md` states how the players of a match are told of the changed numbers.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. A match with at least one human player uses the numbers of the game as they are (§23, first paragraph). Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-004: Which timers and rates does the match speed scale?

- Status: answered
- Asked: 2026-12-09, task PP1-04a
- Rules: F-SETUP.018, F-SETUP.020
- GDD says: §5.8: "Match setup offers a match speed that scales every economic and construction timer together: farm fertility rates, tree growth, digging, mining, building, and production times. The default speed uses the timings in this document, which suit matches of 1.5 to 3 hours. Faster speeds divide those timers by a fixed factor. ... Combat, movement, and crystal costs are the same at every speed." The sentence says "every economic and construction timer" and then names six. The GDD has further durations that are neither named there nor combat, movement or a crystal cost: the research of an item, the building of a glider, forging and the merging and splitting in the field that take a multiple of a production time, healing, the repairing of a wall (§23, "Wall repair time": 2× the time to breach it, for one worker), the recycling of a structure (§8.7), the time between two timber bonuses of a permaculture farm, the yield of a farm, the drying of mud, the closing of a gate, the elimination countdown, the times of the market, the waiting times of a worker, and the conversion by a spy. A program has to know for each whether the speed factor divides it.
- Options:
  1. The six named kinds and no other. Effect: at the speed 2.5×, soldiers are produced in 40% of the time, and the research of an item, the building of a glider and forging take as long as at the default speed. The economy outruns research, so a fast match is decided with fewer researched items.
  2. The six named kinds and every other duration of producing, building and growing: research, glider building, forging with the merging and splitting that take a multiple of a production time, the repairing of a structure by workers, the recycling of a structure, the timber bonus of a permaculture farm and the yield of a farm. Not scaled: mud, water, gates, the elimination countdown, the market, the waiting times of a worker, time worms, healing and the conversion by a spy. Effect: at a faster speed the whole economy, research included, runs faster in the same proportion, and a match keeps its order of events in less time. At the speed 2.5× a wall is built and repaired in 40% of the time. What an army does in the field takes the same time at every speed; a wounded unit heals in the same time at every speed, although its healing time is 90% of a production time that is scaled.
  3. As option 2, and also the elimination countdown, the drying of mud and the times of the market. Effect: a player who has lost every city center has 2 minutes in place of 5 at the speed 2.5× to build a new one.
- Recommendation: Option 2. It is the reading of "every economic and construction timer", and it keeps research in step with the economy that pays for it. F-SETUP.018 and F-SETUP.020 are written for it. Healing is not scaled, because §5.8 keeps combat the same at every speed and healing decides how long a fight lasts. Repairing and recycling are scaled, because both are work of workers on structures, which §5.8 calls construction, and a wall that is built in 40% of the time and repaired in 100% would change what a breach is worth. The rule files of the single systems cite F-SETUP.019 or F-SETUP.021 for the durations and rates that are scaled. Task `PP1-04d` added repairing, recycling and the sentence on the healing time to this question (differences 11 and 12 of `docs/tasks/PP1-04b-review.md`).
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 3, which was not the recommended option. The match speed also scales the elimination countdown, the drying of mud and the times of the market (§5.8, Match speed). F-SETUP.018 of `F3-parameters-match-setup.md`, which is written for option 2, is corrected by task `PP1-22`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-005: Is the pause limited in a match with exactly one human player?

- Status: answered
- Asked: 2026-12-09, task PP1-04a
- Rules: F-SETUP.024, F-SETUP.026, F-SETUP.029
- GDD says: §5.8: "In a match with more than one human player, each player may pause the match 3 times, for up to 60 s each (provisional), and any player can resume it." The sentence states the limits for a match with more than one human player. It does not say whether a person who plays alone against computer players can pause, how often, and for how long.
- Options:
  1. One human player can pause as often and as long as the player likes; only that player's resume ends the pause. Effect: a person who plays against the computer can leave the game and come back. No other person waits.
  2. The same limits hold in every match: 3 pauses of up to 60 s. Effect: a person who plays alone and is called away for 10 minutes finds the match running, and can have lost it.
  3. One human player cannot pause at all. Effect: a match against the computer runs without a stop from its start to its end, up to 3 hours.
- Recommendation: Option 1. The limits protect other people from waiting, and in such a match there is no other person. F-SETUP.024, F-SETUP.026 and F-SETUP.029 are written for it: with exactly one human player the count of pauses is not limited and not counted, and no pause ends by time. A match without a human player cannot be paused.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. One human player pauses as often and as long as the player likes (§5.8, Pauses). Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-006: Can a player pause while the match is paused, or directly after a pause has ended?

- Status: answered
- Asked: 2026-12-09, task PP1-04a
- Rules: F-SETUP.024
- GDD says: §5.8: "each player may pause the match 3 times, for up to 60 s each (provisional), and any player can resume it." The GDD does not say what a pause command does while the match is paused, and it states no time that has to pass between two pauses. With 8 human players and 3 pauses of 60 s each, pauses that follow each other directly stop a match for 24 minutes.
- Options:
  1. A pause command during a pause is refused and uses none of the player's pauses. After a pause has ended, any player can pause again at once. Effect: a player cannot lengthen a running pause. A group that wants to wait for a player can pause again as soon as the match runs; the match then runs for one tick, 0.05 s, between two pauses.
  2. A pause command during a pause starts a new 60 s when the running pause ends, and uses one of the player's pauses. Effect: pauses can be queued, and the match stays stopped without a break.
  3. As option 1, and after a pause has ended no player can pause for a fixed time, such as 60 s. Effect: every pause is followed by at least that time of play. A player who needs a second minute cannot have it.
- Recommendation: Option 1. It needs no further number, and the count of 3 pauses for each player already limits the total. F-SETUP.024 is written for it. If the owner chooses option 3, the time is a new number of §23.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 2, which was not the recommended option. A pause ordered during a pause is queued, uses one of the player's pauses and starts when the running pause ends (§5.8, Pause queue). F-SETUP.024, F-SETUP.026 and F-SETUP.029, which are written for option 1, are corrected by task `PP1-22`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-007: Can a player give orders while the match is paused?

- Status: answered
- Asked: 2026-12-09, task PP1-04a
- Rules: F-SETUP.030
- GDD says: §5.8 states who can pause and resume. It does not say what a player can do during a pause. §15.8: "The match clock does not run while the match is paused (§5.8)." During a pause the world stands still. If the server accepted commands in that time, they would all be carried out in the first tick after the pause.
- Options:
  1. No. The server refuses every command during a pause, in every match; a player can look at the map, send messages and resume. Effect: a pause is no time to act. In a match of several people nobody gains from a pause by giving 60 s of orders that all take effect at once.
  2. Yes. Every command given during a pause is carried out in the first tick after it. Effect: a player can plan a whole attack during a pause, and the player who pauses chooses the moment at which all players get this time.
  3. Only in a match with exactly one human player. Effect: a person who plays against the computer can stop the match to think and to give orders, as in many strategy games for one player; in a match of several people option 1 holds.
- Recommendation: Option 1. It is the same rule in every match, and it keeps the pause what §5.8 treats it as: a stop that any player can end. F-SETUP.030 is written for it. If the owner chooses option 3, F-SETUP.030 holds only when the count of human players is above 1.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other, in the owner's words: option 1, with option 2 as an option in the match rules. The server refuses every order during a pause; match setup offers the match rule "orders during a pause" (§5.8). F-SETUP.001 and F-SETUP.030 are corrected by task `PP1-22`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-008: What happens when a pause and a rewind are ordered at the same moment?

- Status: answered
- Asked: 2026-12-09, task PP1-04a
- Rules: F-SETUP.027, F-SETUP.028
- GDD says: §5.8 states the pause, §15.4 and §19.5 state the rewind. Neither says what happens when one player's pause and another player's rewind are carried out in the same tick, which lasts 0.05 s. `Q-GEN-037` (recommended option) keeps the count of used pauses outside the world that a rewind restores.
- Options:
  1. The rewind is carried out first, and then the match stands paused at the restored moment. The pause counts as used. Effect: the players see the notice of the rewind and the restored world, and the match waits there until a player resumes or the 60 s have passed. The player who paused gets the pause that was asked for.
  2. The rewind removes the pause: the match runs on from the restored moment, and the pause counts as used. Effect: the player who paused loses one of 3 pauses and gets no stop.
  3. The rewind removes the pause, and the pause does not count as used. Effect: as option 2, and the player keeps the pause. A count that a rewind lowers contradicts the recommended option of `Q-GEN-037`.
- Recommendation: Option 1. Both players get what they ordered. F-SETUP.027 and F-SETUP.028 are written for it: the two values that hold a pause are in the ledger, so a rewind does not change them, and the server reads the pause after the rewind has ended. For the same reason a pause that started before a rewind's target moment does not start a second time when the rewind is carried out.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other, in the owner's words: the pause happens first, then the rewind, and no pause follows the rewind (§5.8, A pause and a rewind). F-SETUP.028, which is written for option 1, is corrected by task `PP1-22`. Follow-up question `Q-F3-015`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-009: Does a match recording keep the text messages of the players?

- Status: answered
- Asked: 2026-12-09, task PP1-04a
- Rules: F-SETUP.038
- GDD says: §5.8: "Players can send text messages to all players or to their teammates." The GDD says nothing more about messages. A match recording (§19.4) holds the starting state and the commands, from which the match is computed again. A message changes nothing in the world, so a recording does not need it.
- Options:
  1. No. The server passes a message to its recipients and keeps nothing. Effect: a person who watches a recording sees the match without the messages. No text that a player wrote to teammates is stored or shown to anyone else later.
  2. Yes, all messages, each with its moment. Effect: a person who watches a recording reads what the players wrote, the messages to teammates included; a player's former enemy can read them.
  3. Yes, only the messages to all players. Effect: a recording shows what every player could read during the match and nothing that was written to a team.
- Recommendation: Option 1. It stores no text of a person, which needs no rule about who can read it later and no decision about the storing of personal texts. F-SETUP.038 is written for it. If the owner chooses option 2 or 3, `A3-saving-recordings-spectators.md` states the stored form.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other, in the owner's words: a choice among the three options for each match. Match setup chooses whether a recording keeps no message, all messages, or only the messages to all players (§5.8, Messages). F-SETUP.001 and F-SETUP.038 are corrected by task `PP1-22`. Follow-up question `Q-F3-016`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-010: What does a player have to enter to play the same map again: the map number alone, or the number with the size, the kind and the count of players?

- Status: answered
- Asked: 2026-12-09, task PP1-04d (difference 10 of `docs/tasks/PP1-04b-review.md`)
- Rules: F-SETUP.010
- GDD says: §3.2: "The map's width and height in cells are set independently, in steps of one cell, at match setup or by the map generator." and "Every generated map has a number, and the generator makes the same map again from that number (`Q-GEN-036`)." §5.8: "The map sets one entry point per player on its edge." The GDD does not say whether the number alone fixes the size of the map, its kind (symmetric or balanced) and the count of players for which it has entry points, or whether the same number gives another map when one of these is changed. `Q-GEN-036` asks whether the players see the number at all; this question asks what the number stands for.
- Options:
  1. The map follows from the map number together with the kind, the width, the height and the count of players, which are chosen at match setup. Effect: a player who wants the same map again enters the number and the same four choices; the setup screen can show all five as one line to note. The same number with another size or another count of players gives another map. The size is always chosen at match setup and never by the generator.
  2. The map number alone fixes the map: the generator takes the kind, the width, the height and the count of players from the number, and match setup offers these choices only when no number is entered. Effect: a player notes one number. A group that enters a number cannot change the size or play the map with another count of players.
- Recommendation: Option 1. §3.2 lets the width and the height be set independently at match setup, and the two kinds of map and 2 to 8 players are choices of match setup too (§5.8); one number that overrides them would take these choices away. F-SETUP.010 is written for it: the rules of the map receive the five setup values, and the map does not depend on the seed of the random generator, so the draws of a match do not change the map. If the owner chooses option 2, `W7-map-generation.md` states how the number holds the other four values, and F-SETUP.001 lets a setup leave them out.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. The map follows from the map number together with the kind, the width, the height and the count of players (§3.2). Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-011: Can an eliminated player end a pause?

- Status: answered
- Asked: 2026-12-09, task PP1-04d (difference 14 of `docs/tasks/PP1-04b-review.md`)
- Rules: F-SETUP.033
- GDD says: §5.8: "each player may pause the match 3 times, for up to 60 s each (provisional), and any player can resume it." and "When a player is eliminated, that player's units stay on the map". The GDD does not say whether "any player" includes a player who has been eliminated. An eliminated player cannot pause: its commands are refused.
- Options:
  1. Yes. Every player of the match can end a pause, an eliminated player included. Effect: a player who was eliminated and still watches can end the pause of the players who still play, at once. A pause is never held by fewer people than started the match.
  2. No. Only a player who is not eliminated can end a pause. Effect: the players who still play decide about their pauses alone. In a match in which the only human player is eliminated and a computer player pauses, no person can end the pause.
- Recommendation: Option 1. It is the wording of §5.8, "any player", and ending a pause only shortens a wait of at most 60 s. F-SETUP.033 is written for it. If the owner chooses option 2, F-SETUP.037 rejects the `resume` of an eliminated player.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Other, in the owner's words. Only the player who paused ends its pause, unless it quits or disconnects or everyone agrees; eliminated players cannot pause; the timer ends every pause after 60 s in a match with more than one human player (§5.8, Pauses); whether it also does in a match with exactly one human player is `Q-F3-023`. F-SETUP.033, F-SETUP.024 and F-SETUP.029, which are written for option 1, are corrected by task `PP1-22`. Follow-up question `Q-F3-017`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-012: Can an eliminated player send and receive text messages?

- Status: answered
- Asked: 2026-12-09, task PP1-04d (difference 16 of `docs/tasks/PP1-04b-review.md`)
- Rules: F-SETUP.034
- GDD says: §5.8: "Players can send text messages to all players or to their teammates." and "Teammates ... win together." The GDD does not say whether a player who has been eliminated can still write to all players and to its team, or whether messages still reach it.
- Options:
  1. Yes, both. An eliminated player sends messages to all players and to its team, and receives the messages to all players and those of its team. Effect: an eliminated teammate can go on advising its team, which still can win for it. An eliminated enemy can go on writing to all players.
  2. An eliminated player receives messages and sends none. Effect: it can follow what is written and cannot advise its team or write to its former enemies.
  3. An eliminated player sends and receives messages only to and from its team. Effect: the team keeps its adviser, and the messages to all players come only from players who still play.
- Recommendation: Option 1. §5.8 gives messages to "players", and an eliminated player stays a player of the match whose team can still win. F-SETUP.034 is written for it. If the owner chooses option 2 or 3, F-SETUP.037 rejects the messages that the option excludes.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1, with the owner's note: players can block messages. Eliminated players send and receive messages; a player can block another player's messages (§5.8, Messages). F-SETUP.032, F-SETUP.034 and F-SETUP.037 are corrected by task `PP1-22`. Follow-up question `Q-F3-018`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-013: Does a rewind undo a surrender?

- Status: answered
- Asked: 2026-12-09, task PP1-04d (difference 23 of `docs/tasks/PP1-04b-review.md`)
- Rules: F-SETUP.023
- GDD says: §5.8: "A player may surrender; surrender counts as elimination." §15.2 lists what a rewind restores, the elimination countdowns among it; it does not name a surrender. §19.5 lists what a rewind never undoes: the crystals spent, the rewind seconds used, the pauses used, the match clock and the time-worm window. A surrender is in neither list.
- Options:
  1. Yes. A rewind to a moment before the surrender restores a player who has not surrendered, with its units and buildings as they were. Effect: a player who surrendered and left is in the match again, and nobody plays it until it surrenders again or is eliminated in another way. A player can surrender and be brought back by the rewind of a teammate or of an enemy.
  2. No. A surrender is final: after a rewind to a moment before it, the player is eliminated again at once. Effect: a player who has surrendered stays out, whatever is rewound. The units and buildings that the rewind restored for that player become neutral again in the first moment after the rewind.
- Recommendation: Option 1. A rewind restores the whole world as it was at the earlier moment (§15.2), and a surrender is a command like every other command after that moment, which a rewind discards (§19.5). F-SETUP.023 is written for it: `match.surrendered` is a value of the reversible state. If the owner chooses option 2, `match.surrendered` becomes a value of the ledger, and `S5-zone-victory.md` states the elimination that follows a rewind.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1, with the owner's note: the things of a player who surrendered and left the server are neutral, or are taken over by a computer player, as an option of match setup. A rewind undoes a surrender; match setup chooses between "neutral" and "computer" (§5.8, Surrender). F-SETUP.001 and F-SETUP.023 are corrected by task `PP1-22`. Follow-up question `Q-F3-019`. Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-014: Who chooses the seed of the random generator, and can a player know it during the match?

- Status: answered
- Asked: 2026-12-09, task PP1-04d (difference 22 of `docs/tasks/PP1-04b-review.md`)
- Rules: F-SETUP.011, N-SERVER.007, N-SERVER.019
- GDD says: §19.3: "Randomness: a seeded random generator whose state is part of the world state, so a replay from a snapshot draws the same numbers." §15.8: "A unit that touches a portal teleports to a random other portal." The GDD does not say who chooses the seed. A player who knows the seed and the rules can compute every draw of the match beforehand, such as the portal to which a unit teleports.
- Options:
  1. The server forms the seed by chance when a match with at least one human player is set up, and no player learns it before the match has ended. Effect: no player can compute a draw beforehand. A recording holds the seed, so the match can be computed again afterwards. Matches between computer players and tests name their seed.
  2. A player can enter the seed at match setup, like the map number, and all players see it. Effect: a group can repeat a match with the same draws. A player who computes the draws beforehand knows where each portal leads.
- Recommendation: Option 1. It keeps every draw unknown to all players alike. F-SETUP.011 is written for it; `N1-protocol-server-bridge.md` states how the server program forms the seed and that no client receives it during the match.
- Decision: 2026-12-10, `docs/decisions/2026-12-10-form-answers.md`. Option 1. The server forms the seed by chance, and no player learns it before the match has ended (§19.3). Applied: `docs/decisions/2026-12-10-gdd-changes-applied.md`.

### Q-F3-015: Can a player pause during the shown replay of a rewind, and do the players learn during a pause that a rewind waits?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-30` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-F3-008`)
- Rules: F-SETUP.028, F-SNAP.009
- GDD says: The owner's answer to `Q-F3-008`: "Pause happens first then the rewind", because "someone who needs to pause may not be able to wait for a rewind sequence to take place". By the answer to `Q-F2-004` a rewind ends with a shown replay of up to 10 s (§15.4). §5.8, A pause and a rewind, now states: the rewind is carried out when the pause and every queued pause have ended; during a pause that stands before a rewind, every player sees a notice that a rewind follows; a pause is the one order that a player can give during the shown replay. `GDD.md` is written for option 1 and marks the rule with this question; the rules of `F3-parameters-match-setup.md` are corrected by task `PP1-22`.
- Options:
  1. A pause is the one command that the server accepts during the shown replay: the replay stops between two replayed ticks and goes on when the pause ends. During a pause that stands before a rewind, every player sees a notice that a rewind follows. Effect: a person who must leave is never made to wait for a rewind to finish, which is the owner's reason; nobody is surprised by the rewind after the pause. With full pause queues of 8 players a rewind can wait up to 24 minutes.
  2. A pause given during the shown replay is refused, and the player pauses when play has started again. No notice of a waiting rewind is shown. Effect: a person waits up to 10 s before the pause can be ordered.
- Recommendation: Option 1.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-F3-016: Which messages does a match recording keep when nobody changes the setting, and do the players see the setting?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-31` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-F3-009`)
- Rules: F-SETUP.001, F-SETUP.038
- GDD says: The owner's answer to `Q-F3-009`: "Toggleable choice of 1 and 2 and 3 per match". The answer does not say which of the three holds when nobody chooses. §5.8, Messages, now states: "unless it is changed, no message is kept, and every player sees the setting". `GDD.md` is written for option 1 and marks the rule with this question; the rules of `F3-parameters-match-setup.md` are corrected by task `PP1-22`.
- Options:
  1. No message is kept unless the setting is changed, and the setup screen and the match show every player the setting. Effect: a text that a player wrote to its team is stored only in a match whose players could see that it would be.
  2. The messages to all players are kept unless the setting is changed. Effect: recordings show the public talk of a match by default; messages to a team are never stored by default.
- Recommendation: Option 1. It stores a person's text only by a choice that the players see.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-F3-017: Who has to agree to end another player's pause, and how?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-32` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-F3-011`)
- Rules: F-SETUP.033, F-SETUP.029
- GDD says: The owner's answer to `Q-F3-011`: "Only the player who paused can end their own pause unless they quit or disconnect or everyone agrees to end the pause." The answer does not say who "everyone" is nor how a player agrees. §5.8, Pauses, now states: a pause ends when "every other human player that is connected and not eliminated has agreed to end the pause, each by its own resume order". `GDD.md` is written for option 1 and marks the rule with this question; the rules of `F3-parameters-match-setup.md` are corrected by task `PP1-22`.
- Options:
  1. Every other human player that is connected and not eliminated; each agrees by the same resume order, and each player sees who has agreed. Effect: in a match of 4 people, the 3 who wait can end a pause together, and one of them alone cannot; eliminated players who watch have no say.
  2. Every human player of the match, eliminated ones included. Effect: a person who was eliminated and went away without leaving the match makes the agreement impossible, and every pause then lasts its full 60 s.
  3. A majority of the other human players. Effect: 2 of 3 waiting players end a pause against the wish of the third.
- Recommendation: Option 1. "Everyone" is read as everyone whom the pause makes wait.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-F3-018: Is a blocked player told, and whom can a player block?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-33` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-F3-012`)
- Rules: F-SETUP.032, F-SETUP.034, F-SETUP.037
- GDD says: The owner's note on `Q-F3-012`: "Players should be able to block messages if they want so trolls can't blow it up after losing". §5.8, Messages, now states: a player can block another player; from then on it receives no message of that player until it removes the block; the blocked player is not told. `GDD.md` is written for option 1 and marks the rule with this question; the rules of `F3-parameters-match-setup.md` are corrected by task `PP1-22`.
- Options:
  1. Every player can block every other player at any time; the blocked player is not told. Effect: a person who is harassed stops seeing the messages, and the sender cannot tell whether its messages arrive.
  2. As option 1, and the blocked player sees a notice. Effect: the sender knows and can stop writing; a notice can itself provoke.
  3. Only eliminated players can be blocked. Effect: the block covers the case that the owner names and no other; a teammate that is still in the match cannot be blocked.
- Recommendation: Option 1. The owner's words are "Players should be able to block messages if they want".
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-F3-019: When does the computer player take over a surrendered player?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (follow-up question `FQ-34` of `docs/decisions/2026-12-10-gdd-change-proposal.md`, item `Q-F3-013`)
- Rules: F-SETUP.001, F-SETUP.023
- GDD says: The owner's note on `Q-F3-013`: "If they surrendered and left the server their stuff is neutral and up for grabs or taken over by computer player as initial game setup option". The note speaks of a player who surrendered and left the server; it does not say what holds while the person stays to watch. §5.8, Surrender, now states: with the choice "neutral", which holds unless it is changed, surrender counts as elimination; with the choice "computer", a computer player takes over the player's units, buildings and stocks from the moment of the surrender, and the player is not eliminated. A player who leaves the server without surrendering is the subject of `Q-N1-003`. `GDD.md` is written for option 1 and marks the rule with this question; the rules of `F3-parameters-match-setup.md` are corrected by task `PP1-22`.
- Options:
  1. With the choice "computer", at the surrender itself, whether or not the person leaves the server. Effect: a surrender never turns a base into neutral buildings; the enemies must still defeat it, now played by the computer; teammates keep a partner.
  2. With the choice "computer", the surrender eliminates as with "neutral", and the computer player takes the neutral units and buildings over when the person leaves the server. Effect: for as long as the person stays to watch, the things are neutral and can be converted or recycled by anyone; when the person leaves, what is left becomes a player again.
  3. The choice holds only after a rewind: a restored player whose person has left is neutral or computer-played; a surrender itself always eliminates. Effect: the setting matters only in matches in which a rewind goes back before a surrender.
- Recommendation: Option 1. It is one rule for the surrender and for the rewind, and it leaves no state in which things change from neutral back to a player.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-F3-020: Which times of the market does the match speed scale?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (item `Q-F3-004`, point 1 under "Still unclear" of `docs/decisions/2026-12-10-gdd-change-proposal.md`)
- Rules: F-SETUP.018
- Parameters: `trade.offer.time`, `trade.broken_deal.price_time`, `trade.embargo.right_time`, `trade.embargo.lock_time`
- GDD says: The owner chose option 3 of `Q-F3-004`: the match speed also scales "the elimination countdown, the drying of mud and the times of the market". When the question was asked, §8.8 held one time, the 10 minutes of the price factors. §8.8 now holds four: the time after which a trade offer ends (60 s), the 10 minutes of the price factors, the time of the right to declare a trade embargo (60 s) and the lock (30 minutes). §5.8, Match speed, now names "the time after which a trade offer ends and the times of a trade embargo". The travelling time of a trade carrier is movement and is not scaled in either option. `GDD.md` is written for option 1 and marks the rule with this question; F-SETUP.018 of `F3-parameters-match-setup.md` is corrected by task `PP1-22`.
- Options:
  1. Every duration of §8.8. Effect: at the speed 2.5× an offer ends after 24 s, the right to declare an embargo after 24 s, the price factors after 4 minutes and the lock after 12 minutes.
  2. Only the 10 minutes of the price factors. Effect: an offer and the right to declare last 60 s and the lock 30 minutes at every speed; at 2.5× the lock then outlasts the price factors by 26 minutes.
- Recommendation: Option 1. The four times then keep their proportion to each other and to the rest of the economy at every speed.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-F3-021: Can one player queue several pauses of its own?

- Status: answered
- Asked: 2026-12-10, task PP1-21a (item `Q-F3-006`, point 1 under "Still unclear" of `docs/decisions/2026-12-10-gdd-change-proposal.md`)
- Rules: F-SETUP.024, F-SETUP.026
- Parameters: `match.pause.player_count_max`
- GDD says: The owner chose option 2 of `Q-F3-006`: "A pause command during a pause starts a new 60 s when the running pause ends, and uses one of the player's pauses", with the note "Pause queue is good for human bathroom breaks". The option sets no limit on the pauses of one player in the queue. §5.8, Pause queue, now states that a pause ordered during a pause is queued and uses one of that player's pauses; each player has 3 pauses of up to 60 s. `GDD.md` is written for option 1 and marks the rule with this question; the rules of `F3-parameters-match-setup.md` are corrected by task `PP1-22`.
- Options:
  1. Yes, up to the 3 pauses that the player has. Effect: one player can stop a match for 3 minutes in a row; the other players end it earlier only by agreeing together.
  2. No; a player can have one pause in the queue or running at a time. Effect: one player stops the match for at most 60 s in a row unless another player queues a pause in between.
- Recommendation: Option 1. The chosen option says "uses one of the player's pauses" and sets no other limit, and the owner's note names a break that can take longer than 60 s.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-F3-022: Does a pause end at once when no other human player is connected to agree?

- Status: answered
- Asked: 2026-12-10, task PP1-22
- Rules: F-SETUP.033
- Parameters: `match.pause.time_max`
- GDD says: §5.8, Pauses: a pause ends at the first of four moments, and the third is that "every other human player that is connected and not eliminated has agreed to end the pause, each by its own resume order (`Q-F3-017`)". The GDD does not say what holds when no such player exists: in a match of two human players in which the connection of the other player has ended, and in a match of several human players in which every other player is eliminated or has left. Read by its words alone, the condition "every other player has agreed" is then met at the start of the pause, and the pause would end at once. Since task `PP1-21d` (difference 20 of `docs/tasks/PP1-21b-review.md`), §5.8 states option 1, "When no such other player exists, the pause ends only at one of the other moments", and marks it with this question.
- Options:
  1. No. A pause with no other human player that is connected and not eliminated lasts until the player who paused resumes, leaves or loses its connection, or until 60 s have passed. Effect: a player whose last human enemy or teammate has lost its connection can still pause for up to 60 s, 3 times; the match then continues against the units of that player or against the computer players.
  2. Yes. Such a pause ends at the moment at which it starts, and it is counted as used. Effect: the player can no longer stop the match once every other person has left, and loses one of its 3 pauses with each attempt.
  3. Such a pause lasts as long as the player likes, as in a match with exactly one human player, and is not counted. Effect: the last connected person of a match of several human players can stop the match for any length of time; a person who comes back to the match (`Q-N1-003`) finds it paused.
- Recommendation: Option 1. The pause is given for a break of the person, and the person needs the break whether or not another person is still connected. The limit of 60 s and of 3 pauses keeps the match from standing still.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

### Q-F3-023: Does the limit of 60 s hold for a pause in a match with exactly one human player?

- Status: answered
- Asked: 2026-12-10, task PP1-21d (difference 12 of `docs/tasks/PP1-21b-review.md`)
- Rules: F-SETUP.029
- Parameters: `match.pause.time_max`
- GDD says: The owner chose option 1 of `Q-F3-005`: "One human player can pause as often and as long as the player likes; only that player's resume ends the pause." The owner's answer to `Q-F3-011`: "Only the player who paused can end their own pause unless they quit or disconnect or everyone agrees to end the pause. Dead players can't pause . The timer ends any pauses in 60s". The two answers disagree for a match with exactly one human player. `Q-F3-011` was asked about matches of several people, in which a player that was eliminated could end a pause. §5.8, Pauses: "In a match with exactly one human player, that player can pause as often and as long as it likes, and only its resume ends the pause." `GDD.md` is written for option 1 and marks the rule with this question.
- Options:
  1. No. In a match with exactly one human player a pause ends only by that player's resume; the 60 s and the count of 3 pauses hold in matches with more than one human player. Effect: a person who plays against the computer can leave the game for any length of time and find it where it stood.
  2. Yes. Every pause ends after 60 s, also in a match with exactly one human player, which still has no limit of the count of pauses. Effect: a person who plays alone and is away longer than a minute finds the match running, and pauses again when it comes back.
- Recommendation: Option 1. It is the option that the owner chose for this match, and the answer to `Q-F3-011` was given to a question about matches of several people.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

## N1-protocol-server-bridge.md

`Q-N1-001` and `Q-N1-002` were recorded by task `PP1-05a`, and `Q-N1-003` and `Q-N1-004` by task `PP1-05d`. The file `N1-protocol-server-bridge.md` is written for the recommended option of each, and for the recommended options of `Q-F2-003`, `Q-F3-003` and `Q-F3-014` (`docs/decisions/2026-12-09-pipeline.md`, item 3). The form of 2026-12-10 did not show `Q-N1-001` to `Q-N1-004`; they are open.

### Q-N1-001: How long can one text message be?

- Status: answered
- Asked: 2026-12-10, task PP1-05a
- Rules: N-PROTO.007
- Parameters: `message.text.character_count_max`
- GDD says: §5.8: "Players can send text messages to all players or to their teammates." The GDD states no length. The server has to refuse a text above some length, because a client could otherwise send texts of any size to every player. A player who types more than the limit cannot send the text in one message.
- Options:
  1. At most 200 characters, and at least 1. Effect: a message holds two or three sentences. A longer text has to be sent as several messages. A message fits into two or three lines of a message panel.
  2. At most 500 characters, and at least 1. Effect: a message holds a short paragraph. One message can cover a large part of the screen in a match of 8 players.
  3. At most 80 characters, and at least 1. Effect: a message holds one short sentence, and it always fits into one line. A plan for the team often needs several messages.
- Recommendation: Option 1. It is long enough for a plan in two sentences and short enough that one message cannot cover the screen. N-PROTO.007 and the entry `message.text.character_count_max` are written for it. Another option changes the value of the entry and no rule.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-N1-002: Who sets the options of a match that several people play?

- Status: answered
- Asked: 2026-12-10, task PP1-05a
- Rules: N-SERVER.005
- GDD says: §5.8 lists what match setup offers: the map, the count of players, the teams, the four match speeds, the match rule "orders during a pause", which messages a match recording keeps, and what a surrender does. (Until 2026-12-10 it also offered a victory condition; the owner's answer to `Q-GEN-033` removed it.) §19.6: "Single-player and local matches run the same server inside the game process, through `godot-bridge`, so there is one code path for every kind of match." The GDD does not say which person chooses these options when several people play one match, and the screens of the lobby are a later file (`V7-menus-setup-screen.md`). The server has to know from whom it accepts the options. With 4 people in a match there are 4 games that could each send a different choice.
- Options:
  1. One person sets the options: the person whose game connected to the server first among the games that are still connected. In a match that one game hosts this is the person who hosts it. The other players see the options and cannot change them. Effect: one person decides the map, the teams, the speed and the other options and starts the match; a player who disagrees can only leave.
  2. Every player can change every option until the match starts, and the last change holds. Effect: no player is above the others, and two players who disagree can change an option back and forth without end.
  3. The options are fixed before the players meet: the person or the service that opens the match names them, and no player changes them afterwards. Effect: a player joins a match whose map, teams and speed are already known. This needs the online services of §21, which are not chosen yet.
- Recommendation: Option 1. It works in a match of one person, in a match that one game hosts and on a server without a player, and it needs no rule for two players who disagree. N-SERVER.005 is written for it: the server accepts the setup only from the setup connection, which is the connection with the smallest connection number among the connections that are welcomed at that moment. This is the first connection while it lasts, and the next one after it has ended. If the owner chooses option 2, the rule accepts the setup from every welcomed connection, and `V7-menus-setup-screen.md` states how the players see each other's changes.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-N1-003: Can a player whose connection ended during a match come back?

- Status: answered
- Asked: 2026-12-10, task PP1-05d
- Rules: N-SERVER.003, N-SERVER.021
- GDD says: §19.6: "The server is the only authority (§19.1). Each client sends commands and receives a view: the part of the world that its player sees, with fogged cells as last seen and black cells empty (§10.6)." The GDD has no rule for a game that loses its connection to the server during a match. `PLAN.md` lists the point as the gaps `GW-05` (a disconnected player returning to a running match) and `GO-09` (how long the match waits, and whether a computer player takes over). The server needs a rule now for the tick in which a connection ends: without one, a programmer has to choose between ending the match, eliminating the player and going on. In a match of 4 players, 1 lost connection concerns 3 other people. The owner's note of 2026-12-10 on `Q-F3-013` speaks of a neighbouring case: "If they surrendered and left the server their stuff is neutral and up for grabs or taken over by computer player as initial game setup option". It is applied to a player who surrendered (§5.8, Surrender; `Q-F3-019`) and not to a player who only lost its connection, which stays the subject of this question.
- Options:
  1. The player stays in the match and can come back. The server keeps the seat; the units and buildings of the player keep their orders and stay in the world, and the match goes on at the same speed. A later file (`A3-saving-recordings-spectators.md`) states how the person comes back and whether a computer player gives orders in between. Effect: a player whose network fails for 30 seconds loses 30 seconds of orders and not the match. The other players go on playing against things that receive no new order until the person is back.
  2. The player is eliminated at the moment the connection ends. Effect: a network failure of 1 second loses the match for that player. The other players go on at once, with one opponent or teammate fewer.
  3. The match pauses for every player until the person is back or a waiting time has passed. Effect: no player gains from the failure of another. Every player waits, and one person can hold up a match of 8 by leaving.
- Recommendation: Option 1. It takes no decision away from the later file: the seat is kept, so both a return and a computer player in between stay possible, and no player loses a match through a short network failure. N-SERVER.021 is written for it. If the owner chooses option 2, the rule eliminates the player through the rules of `S5-zone-victory.md`; if the owner chooses option 3, the rule pauses the match as F-SETUP.028 does.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-N1-004: After a match has ended, do the players keep the world on screen?

- Status: answered
- Asked: 2026-12-10, task PP1-05d
- Rules: N-SERVER.024
- GDD says: §5.8 states how a match is won, and §19.6: "The server is the only authority (§19.1). Each client sends commands and receives a view: the part of the world that its player sees, with fogged cells as last seen and black cells empty (§10.6)." The GDD does not say what the server does with a match after a victory has ended it. The server has to do one of two things after the last tick: keep the match and go on sending views, or remove it. The screens after a match are a later file (`V7-menus-setup-screen.md`).
- Options:
  1. The server sends each player the views of the last tick, with the events of that tick, and then removes the match. Each game keeps the last picture that it received and can show a result over it. Effect: a player sees the moment of the victory and the result. The player cannot move the camera to parts of the map that the team did not see, and nothing moves any more. To watch the match again, the player uses a recording (`A3-saving-recordings-spectators.md`).
  2. The server keeps the ended match and goes on computing ticks until every player has left. Effect: the players can go on looking at a world that still moves, and units go on fighting after the result is fixed. The server stays occupied for as long as one person stays.
  3. The server keeps the ended match without computing ticks and sends every player a view of the whole map. Effect: every player can look at the whole map after the end, also at what the opponents had hidden. The server stays occupied for as long as one person stays.
- Recommendation: Option 1. The server is free for the next match at once, no rule is needed for orders after the end, and what a player may see of the opponents after the end stays a decision of the file about recordings. N-SERVER.024 is written for it. If the owner chooses option 2 or 3, the rule keeps the match until the last connection has ended, and `N2-player-views.md` states the view after the end.
- Decision: 2026-12-14, the owner chose option 3 in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 2). The GDD wording goes to the owner for approval in task `HX-31`.

## A6-statistics-crash-reports.md

`Q-A6-001` and `Q-A6-002` were recorded by task `PP4-02a`, and `Q-A6-003` and `Q-A6-004` by task `PP4-02d` from the differences 2 and 10 of `docs/tasks/PP4-02b-review.md`; task `PP4-02d` also added to `Q-A6-001` the effect of a rewind on the numbers and the texts of the screen (differences 3 and 11). The file `A6-statistics-crash-reports.md` is written for the recommended option of each. The GDD states nothing about statistics, an end screen or crash reports (`PLAN.md` Part 4, row of `PP4-02`); the defaults for tools and services stand in `docs/decisions/2026-12-10-statistics-crash-reports.md`.

### Q-A6-001: What does the end screen show, and whose numbers?

- Status: answered
- Asked: 2026-12-10, task PP4-02a
- Rules: A-TELEM.004, A-TELEM.008, A-TELEM.009, A-TELEM.017
- GDD says: nothing. `PLAN.md` gap `GW-10` asks what a player sees when a match ends, and task `AL4-08` builds an end screen with match statistics. The game counts six numbers for each player: the prisms of soil that the player's workers dug, the enemy structures that the player brought down by undermining (`Q-A6-003`), and the time that the player's workers waited for a free place at the dig face, carried dug soil, stood idle while a job was open, and worked in all (task `PP5-44`, `PLAN.md` Part 6.1). The numbers are part of the world that a rewind restores (§15.6), so they count only the play that no rewind undid: prisms dug before a rewind to an earlier moment are not counted, and the prisms dug again after it are. Counting all play would put the numbers into the ledger, which §19.5 lists, and so change the GDD. After the last tick each player keeps the last picture of the match on screen (`Q-N1-004`, recommended option 1). Who won belongs to `S5-zone-victory.md`, and the rewinds of each player to `T1-crystals-rewind.md`; each of them adds its lines.
- Options:
  1. After a match that a victory ended, every player sees one end screen. At the top it shows "Match length" and the length of the match in minutes and seconds (`Q-A6-004`), written as "1:02" for 62 seconds. Below it stand the headings "Player", "Prisms dug", "Structures collapsed", "Waiting to dig (s)", "Carrying soil (s)", "Idle (s)" and "Worker time (s)", and one row for each player, in the order of the player numbers, with the six numbers; the four times are shown in whole seconds of worker time, rounded down. The own row is marked "You", and every other row "Player" with the number of its row: "Player 2" for the second row. The screen stays until the player presses its button "Continue". Effect: a player learns after the match how much the others dug, brought down and carried, and can compare the own way of play with theirs. Nothing of this is shown during the match, so no hidden plan is revealed while it can still be used: the numbers reach the games only in the last tick of the match, and `S5-zone-victory.md` asks for them only when no rewind is pending in that tick.
  2. The same screen, but each player sees only the own row. Effect: a player can compare the own match with earlier own matches, but learns nothing about how the others played. The developer still records all six numbers of every player in the statistics file of each player.
  3. No end screen in this file: the numbers go only into the statistics file, and the screens after a match are left to `S5-zone-victory.md` and `V7-menus-setup-screen.md`. Effect: a player sees no numbers after a match; the files for balance work are the same.
- Recommendation: Option 1. Once the match has ended, nothing in the numbers can be used any more, and they show each player how the others played. A-TELEM.004 reports the numbers of all players to every view, and A-TELEM.008, A-TELEM.009 and A-TELEM.017 show them. If the owner chooses option 2, A-TELEM.004 reports each player's row to that player's view only, and A-TELEM.017 shows one row; with option 3, A-TELEM.008, A-TELEM.009 and A-TELEM.017 are withdrawn.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-A6-002: Does the game tell the player at its next start that it wrote a crash report?

- Status: answered
- Asked: 2026-12-10, task PP4-02a
- Rules: A-TELEM.013, A-TELEM.014
- GDD says: nothing. `PLAN.md` gap `GO-06` asks for crash reports and the player's consent. By the default of `docs/decisions/2026-12-10-statistics-crash-reports.md` the game sends nothing: when its Rust code fails, it writes a short text file (version, build, operating system, place and message of the failure) into a folder of the player's computer and ends, and the player can send it to the developer by hand.
- Options:
  1. At its next start the game shows a notice with the count of new crash reports and the path of their folder, with one button. When the player presses it, the reports move into a sub-folder and the notice does not come back for them. Effect: a player whose game failed learns that a report exists and where it is, and can send it. A player who does not care presses the button once.
  2. No notice. The folder is named in the help text of the game. Effect: nothing interrupts the start of the game, and the developer receives a report only from a player who looks for it.
  3. A notice at every start for as long as a report is in the folder, until the player deletes it. Effect: the player is reminded until the report is dealt with, also when the player does not want to send it.
- Recommendation: Option 1. It costs the player one press after a failure, and it is the only way a report reaches the developer when no service collects it. A-TELEM.013 and A-TELEM.014 are written for it. With option 2 both rules are withdrawn; with option 3 A-TELEM.014 is withdrawn.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-A6-003: For which player does a structure that collapsed by undermining count?

- Status: answered
- Asked: 2026-12-11, task PP4-02d
- Rules: none yet
- GDD says: §6.5: a structure stands while at least one column of its support zone supports it; when the last supporting column breaks, the structure collapses. Undermining is excavation beneath the support zone of a structure. The GDD names no statistics. `PLAN.md` Part 6.1, question 1, asks how many structures collapsed by undermining "and whether the winner used them", and task `PP5-44` counts "structures collapsed by undermining". The end screen shows the number in the row of a player (`Q-A6-001`), and the statistics file holds it. The last column can be broken by a worker of the owner of the structure, of a teammate or of an enemy. A structure that a charge brings down (collapse by explosives, §6.5) is not brought down by the excavation of a worker and counts in no option.
- Options:
  1. It counts for the player whose worker's excavation broke the last support column, if the owner of the structure is an enemy of that player at that moment. Effect: the number tells how many enemy structures a player brought down by undermining, which answers question 1 of Part 6.1. A player who brings down an own structure or one of a teammate by digging counts nothing for it.
  2. It counts for the player whose worker's excavation broke the last support column, whoever owns the structure. Effect: the number also holds the own structures that a player brought down by careless digging, so a high number does not tell whether the player attacked with undermining.
  3. It counts for the owner of the structure that collapsed. Effect: the number tells how many structures each player lost by undermining; it does not tell who undermined them.
- Recommendation: Option 1. It measures undermining as a way to attack, which is what question 1 of Part 6.1 asks about. The state value `statistics.structures_collapsed` of `A6-statistics-crash-reports.md` is described for it, and `W6-structural-support.md` reports the event `statistic_counted` for that player. With option 2 the description drops the condition on the owner; with option 3 it names the owner of the structure.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-A6-004: Which length of the match does the end screen show?

- Status: answered
- Asked: 2026-12-11, task PP4-02d
- Rules: A-TELEM.009, A-TELEM.017
- GDD says: nothing about an end screen. The game time counts the ticks of the match, and a rewind sets it back (§19.4, §19.5). The match clock counts the time played and only moves forward; it does not run while the match is paused or during the shown replay of a rewind (§15.8). The two differ by the play that rewinds undid: a match of 40 minutes of play in which rewinds undid 10 minutes has a game time of 30 minutes and a match clock of 40 minutes. The six numbers of the end screen count only the play that no rewind undid (`Q-A6-001`). `PLAN.md` risk `RD-05` records the length of each match because test matches cost testers hours.
- Options:
  1. The game time that the match reached: the play that no rewind undid, the same play that the six numbers count. Effect: in the example the screen shows 30:00. The times of the workers and the length of the match describe the same play and can be compared. The time spent on play that rewinds undid is not shown.
  2. The match clock: all play, also the play that rewinds undid, without pauses and without the shown replays. Effect: in the example the screen shows 40:00, which is how long the players played. The six numbers then count less play than the length shows.
  3. Both, one below the other. Effect: the player sees how long the match took and how much of it rewinds undid; the screen holds one more line.
- Recommendation: Option 1. All numbers of the end screen then describe the same play. A-TELEM.009 is written for it. With option 2 or 3, A-TELEM.004 adds the value `match.clock` of `F3-parameters-match-setup.md` to the event `match_statistics` and A-TELEM.009 shows it; that needs a row of section 8 in both files, which `STATUS.md` records under "Defects outside tasks", and the statistics file then holds the time played for `RD-05` as well.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

## W1-terrain.md

`Q-W1-001` to `Q-W1-004` were recorded by task `PP3-01a`, `Q-W1-005` by task `PP3-01d` from difference 6 of `docs/tasks/PP3-01b-review.md`, `Q-W1-006` by task `HX-08a` for hexagonal cells, and `Q-W1-007` by task `HX-08d` from difference 2 of `docs/tasks/HX-08-review.md`. The file `W1-terrain.md` is written for the recommended option of each (`docs/decisions/2026-12-09-pipeline.md`, item 3). Task `HX-08a` wrote "prism" for "prism" in this section (`docs/decisions/2026-12-12-hex-switch.md`, section 2).

### Q-W1-001: What is the depth of a deposit at level 0 or above level 0?

- Status: answered
- Asked: 2026-12-10, task PP3-01a
- Rules: W-TERRAIN.003, W-TERRAIN.017
- Parameters: `deposit.size.surface_amount`, `deposit.size.depth_factor`
- GDD says: §8.5: "Deposits are small at the surface and grow geometrically with depth: a deposit at level \(-d\) is \(S_0\,2^{d}\) prisms, so one at −7 has 128 times as many prisms as a surface deposit". \(S_0\) is 10 prisms. §3.1: the levels run from −7 to +7, and level 0 is the nominal ground surface. The formula names levels at and below 0. The GDD does not state the size of a deposit at a level above 0, where an outcropping on a hill lies (§15.5: every stone and metal outcropping sits on a lode), and it does not say whether the depth is counted from level 0 or from the terrain surface of the cell.
- Options:
  1. The depth of a level below 0 is the count of levels from it up to level 0, and the depth of level 0 and of every level above 0 is 0. Effect: a deposit at level 0 or on a hill holds 10 prisms; a lode grows only below level 0, to 1,280 prisms at −7; a deposit is as large under a hill as under flat ground at the same level.
  2. The formula holds for every level, so that a deposit at level +z holds \(S_0\) divided by \(2^{z}\) prisms, rounded down. Effect: a deposit holds 5 prisms at +1, 2 at +2, 1 at +3 and none from +4 up; an outcropping on a high hill holds almost nothing.
  3. The depth is counted from the terrain elevation of the cell at the start of the match, not from level 0. Effect: a lode under a hill of +5 holds at −7 a deposit of \(10 \cdot 2^{12}\) = 40,960 prisms, 32 times the 1,280 prisms of §8.5; the size of a deposit depends on the hill above it.
- Recommendation: Option 1. It keeps every number of §8.5 (10 prisms at the surface, 1,280 at −7, the ratio 128), and "a surface deposit" reads as the deposit at level 0. W-TERRAIN.003 and W-TERRAIN.017 are written for it. Option 2 changes W-TERRAIN.003 for the levels above 0, and option 3 makes the depth a value of each cell.
- Decision: 2026-12-14, the owner answered in its own words in `docs/questions-form-rest.html`; the words and their reading are in `docs/decisions/2026-12-14-rest-answers.md`, section 2. The GDD wording goes to the owner for approval in task `HX-31`.

### Q-W1-002: What happens to the fertility, the timber stock and the surface condition of a cell when its terrain surface rises or falls?

- Status: answered
- Asked: 2026-12-10, task PP3-01a
- Rules: W-TERRAIN.016
- GDD says: §3.2: "Each surface cell also holds its fertility (§8.2), timber stock (§8.4), and surface condition: ordinary, farmland, or mud (§7.5)." The three values belong to the cell, not to one of its prisms. §6.2: workers dig ordinary ground, farmland and rubble of soil. §7.5: "A worker dries a mud cell at once by laying soil on it." §8.2: "Land does not recover fertility on its own. An unfarmed cell keeps the fertility it was left at until permaculture or slash and burn (§8.4) restores it." The GDD does not say what happens to the trees and the timber stock of a cell, to its farmland and to its fertility when the top prism of the cell is dug away, when soil is laid on it, or when soil slides onto it or away from it.
- Options:
  1. When the terrain elevation of a cell changes, its timber stock becomes 0 and its surface condition becomes ordinary; its fertility keeps its value. A prism removed or added below the surface changes none of the three. Effect: digging the top of a forest cell or covering it with soil destroys its trees and their timber; a farm cell that is dug down or covered is no longer farmland; laying soil on mud dries it at once, as §7.5 states; depleted land stays depleted when it is dug down or covered, so earthwork does not restore land.
  2. The three values keep their values whatever happens to the prisms. Effect: trees, farmland and mud move up and down with the surface; laying soil on mud does not dry it, which contradicts §7.5.
  3. When the terrain elevation of a cell changes, its timber stock becomes 0, its surface condition becomes ordinary and its fertility becomes 1, the value of fresh land. Effect: a player restores depleted land by digging one prism and filling it again, which contradicts §8.2, by which only permaculture and slash and burn restore land.
- Recommendation: Option 1. It agrees with §7.5 and with §8.2. W-TERRAIN.016 is written for it.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-W1-003: Does a rubble prism keep its record when it slides or drops?

- Status: answered
- Asked: 2026-12-10, task PP3-01a
- Rules: W-TERRAIN.014
- GDD says: §6.3: "A rubble prism is a prism that is drawn as rubble and records the stone and metal of the structure that stood there; it keeps its material." "A building placed on rubble keeps the record under it, to be recycled once the building is gone." "A dig order moves a rubble prism of soil as plain soil, and its record is lost." Soil at the top of every column under open sky slides by the pile rule (§6.3). In a collapse "the solid prisms above the open prisms drop into them, so the column keeps all its material [...] Nothing disappears" (§6.5). The GDD does not say whether a rubble prism that slides by the pile rule or drops in a collapse keeps its record.
- Options:
  1. The record moves with its prism: the prism at its new place is a rubble prism with the same record, and its old place holds no record. Effect: rubble that slides down a slope or drops in a collapse can still be recycled where it lands; a slide or a collapse loses no stone and no metal.
  2. A prism that slides or drops loses its record. Effect: a collapse under rubble, or a slide of rubble of soil, destroys the stone and metal that the rubble records; a player who wants them recycles the rubble before undermining it.
- Recommendation: Option 1. §6.5 says that nothing disappears in a collapse, and §6.3 names only the dig order as a way to lose the record of a prism of soil. W-TERRAIN.014 is written for it.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-W1-004: Can the last prism of ground of a cell, at level −7, be removed, and what is the terrain elevation of the cell then?

- Status: answered
- Asked: 2026-12-10, task PP3-01a
- Rules: W-TERRAIN.009, W-TERRAIN.012
- GDD says: §3.1: "Terrain elevation is bounded to −7 through +7." §6.2: "Excavation means digging and mining together: removing any prism of ground, soil or not." §8.5: a deposit at −7 is 1,280 prisms and "lasts 128 times as long" as a surface deposit. §5.3 and §6.5 count down to level −7. The terrain elevation of a cell is the level of its highest prism of ground (W-TERRAIN.009). A cell whose prisms are all removed, the prism at −7 included, has no prism of ground, and its terrain elevation would lie below −7. The GDD does not say whether such a cell can exist.
- Options:
  1. Every prism of ground can be removed. Below level −7 lies the bottom of the world, which is no prism and never changes. A cell without a prism of ground has the terrain elevation −8, and units and water rest on the bottom of the world there. Effect: every prism of a deposit at −7 can be mined, from a tunnel or from an open pit; the lowest terrain elevation is −8, one level below the bound of §3.1, which would then say "−8 through +7" for a cell without ground.
  2. The prism at level −7 of a cell cannot be removed while every other prism of that cell is open space; every other prism of ground can be removed. Effect: the terrain elevation stays within −7 to +7; the prisms of a deposit at −7 under an open pit cannot be mined, and a deposit at −7 is mined in full only from a tunnel under a roof of ground.
  3. No prism at level −7 can be removed: level −7 is the solid bottom of the world. Effect: the terrain elevation stays within −7 to +7; no prism at −7 can be mined, so the deepest deposit that pays out lies at −6, with 640 prisms, and the 1,280 prisms of §8.5 cannot be reached.
- Recommendation: Option 1. Every deposit of §8.5 can be mined in full, and a removal needs no exception. W-TERRAIN.009 and W-TERRAIN.012 are written for it. Option 2 or 3 adds an exception to W-TERRAIN.012 and leaves W-TERRAIN.009 without a cell that has no prism of ground.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-W1-005: Does a rubble prism keep its record when soil comes to lie on top of it?

- Status: answered
- Asked: 2026-12-10, task PP3-01d
- Rules: W-TERRAIN.010, W-TERRAIN.013, W-TERRAIN.014
- GDD says: §6.3: "When a wall, tower or other structure is destroyed, the prism at the surface of each cell it stood on becomes rubble", and "A rubble prism can be built on like the plain prism of its material; a building placed on rubble keeps the record under it, to be recycled once the building is gone." §18.4 lists "Rubble: a surface prism of any material that records stone and metal". Soil comes to lie on top of a prism when a worker lays dug soil there (§6.2, §6.3), when soil slides onto it by the pile rule (§6.3), and when prisms drop in a collapse (§6.5: "Nothing disappears"). The GDD does not say whether a rubble prism that soil covers keeps the stone and metal it records.
- Options:
  1. A covered rubble prism keeps its record. Effect: rubble under a pile of dug soil, under soil that slid onto it or under the ground that dropped in a collapse still holds its stone and metal; once a player digs away the soil above it, a worker can recycle it. Burying rubble hides it and destroys nothing, as a building placed on rubble does.
  2. A rubble prism loses its record when a prism of ground comes to lie directly on top of it. Effect: one prism of soil laid on rubble destroys the stone and metal it records, and so does a slide of soil onto rubble; a player denies an enemy the recycling of rubble by covering it. Soil and a building on rubble then differ: under a building the record stays.
  3. Soil cannot be laid on a rubble prism, and soil does not slide onto one. Effect: rubble stays at the surface until it is recycled or dug; a pile site and a slide have to avoid rubble, which changes the shape of piles beside destroyed structures and needs an exception in the pile rule.
- Recommendation: Option 1. It treats soil on rubble as §6.3 treats a building on rubble, it agrees with "Nothing disappears" of §6.5, and no rule needs an exception. W-TERRAIN.010, W-TERRAIN.013 and W-TERRAIN.014 are written for it. Option 2 adds to W-TERRAIN.013 and W-TERRAIN.014 the removal of the record of the prism below; option 3 makes the pile rule and the pile sites of other rule files avoid rubble. With option 1 the glossary entry "rubble" ("A prism at the surface") is corrected to say that a covered rubble prism stays one.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-W1-006: Which symmetric maps have odd rows one cell shorter?

- Status: answered
- Asked: 2026-12-12, task HX-08a; options 2 to 4 and the effects for counts of players other than 2 and 4 corrected by task HX-08d (difference 3 of `docs/tasks/HX-08-review.md`)
- Rules: W-TERRAIN.005, W-TERRAIN.024, F-SETUP.005, V-MENU.077
- GDD says: §3.2: "The shares are made equal by a half turn about the map's centre (2 players), or by mirroring across the middle row and the middle column (2 or 4 players). For the mirror across the middle column, every odd row has one cell fewer than the even rows". "A map for 4 players needs both mirrors and therefore has an odd number of rows, for example 511." The section does not say which of its ways a symmetric map for 2 players takes: the half turn, one mirror (across the middle row or across the middle column), or both mirrors. The terrain makes its cells in match setup (`W1-terrain.md`, W-TERRAIN.005) before the map generator places anything, so it must know from the setup values alone whether the odd rows are one cell shorter. Match setup offers only the heights that the symmetry allows (`Q-GEN-077`): with full rows a half turn needs an even number of rows and a mirror across the middle row an odd number; the mirror across the middle column allows every number; with shorter odd rows the half turn and the mirror across the middle row need an odd number. The smallest map has 128 rows and the largest 512 (§3.2). Symmetric maps for 3 and for 5 to 8 players are the subject of `Q-W1-007`.
- Options:
  1. A symmetric map for 2 players is made by the half turn and keeps full rows; a symmetric map for 4 players is made by both mirrors and has shorter odd rows; a balanced map keeps full rows. Effect: a symmetric 2-player map has 128 to 512 rows in steps of 2, every row holds the full width, and the two players' shares are copies of each other turned by half a turn, so a 2-player map can be 512 by 512 cells. A symmetric map for 4 players has 129 to 511 rows and odd rows of 1 cell fewer. The map shape follows from the kind of map and the count of players, which the setup screen shows.
  2. A symmetric map for 2 players is made by one mirror across the middle row and keeps full rows. Effect: a symmetric 2-player map has an odd number of rows, 129 to 511, and every row holds the full width; the two shares are mirror images, one above the other; a 2-player map cannot be 512 rows high. A map for 4 players as in option 1.
  3. A symmetric map for 2 players is made by one mirror across the middle column and has shorter odd rows. Effect: a symmetric 2-player map can have every number of rows from 128 to 512, so match setup needs no limit of the height for it; every odd row holds 1 cell fewer; the two shares are mirror images side by side. A map for 4 players as in option 1.
  4. Every symmetric map is made by both mirrors and has shorter odd rows. Effect: one shape for every symmetric map; a symmetric 2-player map has an odd number of rows, at most 511, its two shares are mirror images, and the half turn of §3.2 is never used.
  5. The map number chooses between the half turn and the mirrors for a symmetric 2-player map. Effect: two maps of the same size and count of players can differ in shape and in the heights they allow; match setup cannot offer the heights before the number is known, and the cells can only be made after the generator has chosen.
- Recommendation: Option 1. It uses for 2 players the symmetry that the sentence names with "(2 players)", keeps every row of a 2-player map full and its largest height at 512, and lets match setup know the shape from the kind of map and the count of players alone, as `Q-GEN-077` requires. W-TERRAIN.005 and W-TERRAIN.024 are written for it.
- Decision: 2026-12-12, the owner chose option 1 in `docs/questions-form-hex.html` (`docs/decisions/2026-12-12-hex-answers.md`).

### Q-W1-007: Does match setup offer a symmetric map for 3, 5, 6, 7 or 8 players?

- Status: answered
- Asked: 2026-12-12, task HX-08d (difference 2 of `docs/tasks/HX-08-review.md`)
- Rules: W-TERRAIN.024, F-SETUP.005, V-MENU.077, V-MENU.078, V-MENU.079
- GDD says: §5.8: "A match has 2 to 8 players." §3.2: "On a symmetric map, every player's share of the map has the same terrain, wild sources and water. The shares are made equal by a half turn about the map's centre (2 players), or by mirroring across the middle row and the middle column (2 or 4 players)." A half turn or one mirror divides a rectangular map into 2 equal shares and both mirrors into 4; a rectangle has no symmetry that makes 3, 5, 6, 7 or 8 equal shares (`docs/hex-switch-plan.md`, section 2, row "Map symmetry": turns by a third or a sixth do not keep a rectangle). The section names no symmetric map for these counts. `F3-parameters-match-setup.md` as it stands (F-SETUP.001, F-SETUP.004) accepts a symmetric map for every count of players from 2 to 8.
- Options:
  1. Match setup offers and accepts a symmetric map for 2 and for 4 players only; with 3 or with 5 to 8 players it offers only the balanced map. Effect: every symmetric map gives each player a share with the same terrain, as §3.2 states; a match of 3 or of 5 to 8 players is always played on a balanced map, whose shares differ in shape but hold identical amounts of every resource and identical water; the setup screen does not offer the symmetric kind for these counts.
  2. A symmetric map for 3 or for 5 to 8 players is made by both mirrors into 4 equal quarters with shorter odd rows, and the generator places the players' entry points among the quarters. Effect: with 8 players two players share each quarter and each share is half a quarter, which the mirrors do not make equal; with 3, 5, 6 or 7 players some quarters hold more players than others; the players' shares are then not equal, against §3.2, and a player with a quarter to itself has more land than a player who shares one.
- Recommendation: Option 1. It is the only option in which every share of a symmetric map is equal, as §3.2 requires, and the balanced map already serves every count of players. W-TERRAIN.024 is written for it; the rejection of the other setups is a rule of `F3-parameters-match-setup.md`, which `STATUS.md` records as a defect line for task `HX-13`.
- Decision: 2026-12-12, the owner: shares of any shape, the same for every player up to turning and flipping; the session researches the shapes (`docs/decisions/2026-12-12-open-answers.md`).

## W2-water.md

`Q-W2-001` to `Q-W2-004` were recorded by task `PP3-03a`. The file `W2-water.md` is written for the recommended option of each (`docs/decisions/2026-12-09-pipeline.md`, item 3). Task `HX-09` step a rewrote the file for hexagonal cells (`docs/decisions/2026-12-12-hex-switch.md`); the questions name the volume of one cell at one level a prism (`Q-GEN-076`) and hold for hexagonal cells as written, a prism touching the prisms of its 6 neighbouring cells, the prism above and the prism below. The measurement `docs/measurements/PP2-01.md` that they cite was made on square cells; `Q-W2-001` also gives the times measured for rule C on hexagonal cells (task `HX-09` step d).

### Q-W2-001: Which cell-to-cell rule moves water?

- Status: answered
- Asked: 2026-12-11, task PP3-03a
- Rules: W-WATER.009, W-WATER.010, W-WATER.011, W-WATER.012, W-WATER.013, W-WATER.014
- GDD says: §7.1: "The simulation is discrete: water moves between neighbouring cells toward lower hydraulic head, collects in depressions, and fills connected underground spaces. The exact cell-to-cell flow rule is open (§21) and is chosen by measured speed in Phase 4 (§20)." The measurement `docs/measurements/PP2-01.md` compared three rules that move whole prisms, on 5 updates per second (`Q-F1-002`). Rule A (a prism falls into a dry prism below it or moves to the side over an edge) left water standing in steps and failed all four scenario tests. Rule B (the moves of A, and a search through the connected water for a lower dry prism) passed the four tests and took 2.56 ms per tick on a map of 256 × 256 cells, above the limit of 1.0 ms. Rule C, "connected body", passed the four tests and took 0.083 ms per tick, and 0.51 ms on a map of 512 × 512 cells: each update it finds every body of connected water, takes prisms from the tops of its columns that are open to the air, highest first, and moves each to the lowest dry prism that touches the body, while that prism lies lower. In B and C the edge of the water advances one cell per update, 5 cells per second. On hexagonal cells, where a prism touches 8 others, rule C as measured took 0.154 ms per tick on a map of 512 × 512 cells in the recorded set of runs of `docs/measurements/hex-vs-square.md`, 1.23 to 1.65 times its time on square cells across 9 sets of 5 runs, about 0.19 ms per tick on average (`docs/decisions/2026-12-12-hex-switch.md`, section 5), against the limit of 2.5 ms per tick for water, routes and sight together. Forming again only the bodies of water near a change took 0.022 ms per tick against 2.068 ms for forming every body, on a map of 512 × 512 cells with four still lakes (`docs/measurements/hex-speed-gaps.md`, scenario 3); that run paired donors and receivers in the order of its search and formed each body from the water of the moment, and gave other water than forming every body. While writing the rules for C, task `PP3-03a` found three cases in which C as measured leaves water where a player expects it to flow, and which the four scenarios did not contain: (i) C takes water only from a column open to the air, so a tunnel flooded under a roof of ground never drains, even when a lower outlet is dug at its end; (ii) a prism moves only to a dry prism at a lower level, so a layer of water one level deep stands at the brink of a deeper pit or a cliff without running over; (iii) of the prisms at one level, C takes them in the order in which its search finds them, so a flat channel one level deep loses the prism next to its outlet, is then cut off from the outlet, and keeps the rest of its water.
- Options:
  1. Rule C with three changes. Every prism of a body can give water, the highest first, so water drains from under a roof as well. A dry prism with a dry open prism directly below it counts as one level lower, so water runs over an edge. Of the prisms at one level, the prism farthest from the lowest receiving prism gives first, so the body stays joined to its outlet. As in C, each body is found once in each update, and its receiving prisms and the order of its giving prisms are fixed before its first move. Effect: water falls 5 levels per second and spreads 5 cells per second, and a body at rest has surfaces that differ by at most 1 level; a flooded tunnel or a flat channel with a lower outlet drains completely, from its far end toward the outlet, by one prism per update for each free prism at the outlet; water runs over the edge of a pit or a cliff. Each update forms only the bodies of water near a place where the terrain or the water changed, each from the water as it stood when the update began, and the water ends as if every body were formed. The changes were not measured: they add one count of distances inside each body and one reading of the prism below each receiving prism, work of the same size as the search of C, so the time per tick is expected to stay below the limit (unverified until the measurement of Phase 4). The time on hexagonal cells of rule C with the three changes, with donors and receivers in the fixed order of the file and with only the bodies near a change formed, was not measured either.
  2. Rule C as measured. Effect: as option 1, except that a tunnel flooded under a roof stays full apart from the column below an opening; a layer one level deep does not run over an edge into a pit; a flat channel one level deep keeps its water except in the cell beside its outlet. Draining a tunnel or a channel then needs a pump, or a bed that falls one level per cell toward the outlet.
  3. Rule B. Effect: water runs over edges and drains tunnels; the time per tick on a map of 256 × 256 cells is 2.56 ms, more than twice the limit, so the largest map would have to shrink.
- Recommendation: Option 1. It keeps the measured rule C, the only one within both limits, and adds what makes flooded tunnels and drained channels behave as §7.5, §7.6 and §7.7 describe ("Draining a channel can create a muddy movement obstacle"). W-WATER.009 to W-WATER.014 are written for it. The measurement of Phase 4 (§20) checks its speed on the largest map.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-W2-002: Does water leave the map at its edge?

- Status: answered
- Asked: 2026-12-11, task PP3-03a
- Rules: W-WATER.004
- GDD says: §3.2: the map is a rectangle of cells whose width and height match setup chooses. §7.1: "Water must have finite volume." "Water never rises above the water level of its source by flowing: a spring, stream, pond or reservoir fills the cells connected to it only up to its own level." "Springs and streams add water at a fixed inflow per second that the map sets." The GDD does not say what lies beyond the edge of the map for water, and it names no place where water leaves the map. A line of task `PP3-01d` in `STATUS.md` asks this file to state it.
- Options:
  1. The edge of the map is closed: water does not pass it, as if ground stood beyond it at every level. Effect: every spring and stream fills the cells connected to it up to its own level and then stops; a stream that enters at one edge fills the low land connected to it up to its own level and does not flow out at another edge; the water of a map grows until every source stands at its own level, and the map generator places the sources with this in view.
  2. The edge of the map is open: a prism of water that moves across the edge leaves the map. Effect: water that reaches the edge at any level drains away; a valley open to the edge holds no lake; a stream flows across the map for as long as its source adds water; the generator surrounds every lake with ground to keep it.
  3. The map generator marks outlets, cells at the edge through which water leaves the map, and the rest of the edge is closed. Effect: a stream flows from its source to its outlet and keeps flowing; diverting it toward its outlet or away from it is a matter of earthworks; the generator has one more feature to place and to balance between the shares of the players (§3.2).
- Recommendation: Option 1. It follows the sentence that a source fills the cells connected to it only up to its own level, and it needs no rule for water that leaves the map. W-WATER.004 is written for it. Option 3 could follow later as a change of this file and of `W7-map-generation.md`.
- Decision: 2026-12-14, the owner answered with a design order in `docs/questions-form-rest.html`: natural water enters only at level −1, higher water comes only from pumps, and stored water is limited only by the room a player finds, digs, dams or builds, so no source floods the map (`docs/decisions/2026-12-14-rest-answers.md`, section 3). Task `HX-33` writes the water design, including what happens at the map edge, as GDD wording for the owner's approval.

### Q-W2-003: Where does the water of a full prism go when soil fills the prism?

- Status: answered
- Asked: 2026-12-11, task PP3-03a
- Rules: W-WATER.005
- GDD says: §7.7: "Earthworks and water must share the same terrain model." "Soil deposited into a channel can block it." §7.1: "Water must have finite volume." "Water never rises above the water level of its source by flowing [...] Only a pump lifts water higher (§7.9)." §23, row "Water depth": "never above the level of its source unless a pump lifts it". A worker lays soil into an open prism (§6.2, §6.3), soil slides (§6.3), and prisms drop in a collapse (§6.5); each of them can fill a prism that is full of water. The GDD does not say where that water goes. The rules of `W1-terrain.md` change the material of a prism and not its water. Question 2 of `docs/tasks/PP2-01.md` handed this point to the specification.
- Options:
  1. In the same tick the water goes to the lowest dry open prism that touches the body of water of the filled prism and lies no higher than the filled prism; where there is no such prism, the water leaves the map. Effect: soil dumped into a pond or a channel that is full to its brim removes the water that it displaces, so filling a moat with soil removes its water prism by prism; soil dumped into water beside a dry hollow pushes the water into the hollow; water never stands higher than before.
  2. In the same tick the water goes to the lowest dry open prism that touches its body, at any level, and leaves the map only where the body touches no dry open prism. Effect: the volume of water never shrinks; soil dumped into a lake raises the lake one prism above its level at a time, and a player can flood a base beside a lake by dumping soil into the lake, which contradicts "never above the level of its source unless a pump lifts it".
  3. The water of a filled prism always leaves the map. Effect: soil removes all the water that it displaces, also where a dry hollow lies beside it.
  4. The water moves up to the lowest dry open prism above it in the same cell; where there is none, the soil does not move (the proposal of `PP2-01`). Effect: as option 2 in an open channel; in a tunnel under a roof, soil cannot fill a flooded prism, which needs an exception in the rules of soil, digging and collapse of other files.
- Recommendation: Option 1. It keeps the rule that water never rises above its source, it lets soil deposited into a channel block it, and it needs no change of another file. W-WATER.005 is written for it.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1). The owner added a note, recorded in `docs/decisions/2026-12-14-rest-answers.md`, section 2.

### Q-W2-004: What does a spring or a stream do while its water cannot move?

- Status: answered
- Asked: 2026-12-11, task PP3-03a
- Rules: W-WATER.007, W-WATER.008, W-WATER.013, W-WATER.014
- GDD says: §7.1: "Springs and streams add water at a fixed inflow per second that the map sets." "An inflow or a sluice flow that is a fraction of a prism per second is counted up until a whole prism has built up, and that prism then moves." "a spring, stream, pond or reservoir fills the cells connected to it only up to its own level." §7.7: "Soil deposited into a channel can block it." The water of a spring or a stream cannot move in two cases: soil fills the prism of the source, or the water connected to it stands at the level of the source. The GDD does not say what the source does then.
- Options:
  1. The source adds no water while its water cannot move, and it keeps at most one prism of counted inflow. A buried source adds water again once its prism is dug open. Effect: a player can cut an enemy's water by burying its spring and restore it by digging; a source whose water drains away refills it at its fixed inflow, at most one prism faster in the first update.
  2. The source keeps counting its whole inflow while its water cannot move, and releases the counted water as soon as it can move. Effect: a spring of 10 prisms per second that is buried for one minute releases 600 prisms at once when it is dug open, one prism on each free prism of its body in each update; a spring pond that a pump empties refills at once with everything counted since it was full.
  3. The prism of a source cannot be filled with soil, and the source keeps at most one prism while the water connected to it stands at its level. Effect: no player can block a source, only the channels that lead from it; the rules of soil, digging and collapse of other files need an exception for the prism of a source.
- Recommendation: Option 1. It keeps the inflow fixed, as §7.1 says, gives earthworks the effect of §7.7 on sources as on channels, and needs no rule in another file. W-WATER.007, W-WATER.008, W-WATER.013 and W-WATER.014 are written for it.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1). The owner added a note, recorded in `docs/decisions/2026-12-14-rest-answers.md`, section 2.

## V7-menus-setup-screen.md

`Q-V7-001` to `Q-V7-007` were recorded by task `PP4-01a`. Task `PP4-01d` recorded `Q-V7-008`, rewrote the options of `Q-V7-005` and the texts of `Q-V7-004` and `Q-V7-006`, and brought the lines "Rules:" up to date, after the review `docs/tasks/PP4-01b-review.md`. The file `V7-menus-setup-screen.md` is written for the recommended option of each, and for the recommended options of `Q-N1-002`, `Q-N1-004`, `Q-F3-016`, `Q-F3-023`, `Q-A6-001` and `Q-A6-002` (`docs/decisions/2026-12-10-specification-model.md`). No form has shown them; they are open.

### Q-V7-001: Which entries do the main menu and the in-match menu hold, and what does the game show when it starts?

- Status: answered
- Asked: 2026-12-10, task PP4-01a
- Rules: V-MENU.001, V-MENU.003, V-MENU.004, V-MENU.005, V-MENU.006, V-MENU.007, V-MENU.032, V-MENU.033, V-MENU.037, V-MENU.038, V-MENU.039, V-MENU.059, V-MENU.061, V-MENU.063
- GDD says: §19.6: "Single-player and local matches run the same server inside the game process, through `godot-bridge`, so there is one code path for every kind of match." §5.8 lists what match setup offers, and §18.5 states that every key is rebindable. The GDD names no menu, no screen before a match and no way to leave a match. `PLAN.md` Part 1.1 gives the system `V-MENU` the main menu, match setup, the lobby, the settings and the key rebinding.
- Options:
  1. The game starts on the main menu with five entries, in this order: "Play against the computer", "Host a match", "Join a match", "Settings", "Quit". During a match, Escape opens an in-match menu with three entries: "Back to the match", "Settings" and "Leave the match"; leaving asks once more ("Leave" or "Stay"). Effect: every kind of match is one choice away from the start of the game; a key pressed by mistake does not end a match.
  2. As option 1, with a title screen before the main menu that waits for a key. Effect: one more key press at every start of the game; the title screen can show the name of the game in full size.
  3. The game starts directly on the setup screen for a match against the computer, and an entry of that screen leads to hosting, joining and the settings. Effect: a person who plays alone starts a match with one choice; a person who plays over a network looks for the entry on the setup screen.
- Recommendation: Option 1. It is the order that strategy games on PC use, and it treats the three kinds of match alike, as §19.6 treats them alike.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-V7-002: Which choices does the setup screen show when it opens?

- Status: answered
- Asked: 2026-12-10, task PP4-01a
- Rules: V-MENU.026
- GDD says: §5.8: "A match has 2 to 8 players." "Match setup can put players in teams." Match setup offers four speeds, and the default speed uses the timings of the GDD; the surrender choice "neutral" "holds unless it is changed"; the match rule "orders during a pause" "is off unless it is chosen"; a match recording keeps no message "unless it is changed". §3.2: the smallest map is 128 cells on each side, and the players see the map number and can enter it at match setup. The GDD states no starting count of players, no starting teams, no starting map kind and no starting size of the map.
- Options:
  1. Fixed starting choices at each opening: the smallest count of players (2), the person plus computer players, each player in a team of its own, a symmetric map of the smallest size (128 by 128 cells), a newly drawn map number, the first speed, orders during a pause refused, no message kept, and surrender "neutral". Effect: the shortest match is one choice away; a person who wants another match changes the choices each time.
  2. The choices of the last match that the person started from this screen, kept in the settings file, with a new map number; the choices of option 1 at the first start of the game. Effect: a person who plays the same kind of match again starts it at once; a person who returns after weeks finds the choices of the last match, not the shortest one.
  3. As option 1, with the largest map (512 by 512 cells) and the largest count of players (8). Effect: the first match shows the whole game at once; it lasts longest and needs the most memory and speed.
- Recommendation: Option 1. The match speed, the orders during a pause, the recorded messages and the surrender start at the values that the GDD names as the values that hold unless changed, and the other choices start at the smallest values that the GDD allows.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-V7-003: From which numbers does the setup screen draw a map number, and which map numbers can a person enter?

- Status: answered
- Asked: 2026-12-10, task PP4-01a
- Rules: V-MENU.020, V-MENU.021
- Parameters: `map.number.offered_max`
- GDD says: §3.2: "Every generated map has a number. The players see it and can enter it at match setup. The generator makes the same map again from that number together with the kind of map, the width, the height and the count of players". The GDD states no largest map number. `F3-parameters-match-setup.md` accepts every map number from 0 to the largest whole number, a number of 19 digits (F-SETUP.005).
- Options:
  1. The screen draws a number from 0 to 999 999 when it opens and at each choice of "New number", each number with the same chance, and it accepts a typed number from 0 to 999 999. Effect: a map number has at most six digits and is easy to read to a friend; one million maps exist for each kind, size and count of players.
  2. The screen draws and accepts every number from 0 to the largest whole number. Effect: a map number has up to 19 digits; two drawn numbers are practically never equal; numbers are hard to read aloud and to type without a mistake.
  3. As option 1, from 0 to 9 999. Effect: a map number has at most four digits; ten thousand maps exist for each kind, size and count of players, and two drawn numbers are equal in one of ten thousand pairs of matches.
- Recommendation: Option 1. Six digits are easy to share, and one million maps are more than a group of players plays.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-V7-004: What happens when a person gives an action the key of another action?

- Status: answered
- Asked: 2026-12-10, task PP4-01a
- Rules: V-MENU.046, V-MENU.047, V-MENU.049, V-MENU.070
- GDD says: §18.5: "Every key is rebindable. The number keys are taken by level views, so F1 to F8 select control groups 1 to 8, and Ctrl with F1 to F8 assigns the selected units to them (provisional)." §18.9: "Escape cancels" a drawing tool, while the in-match menu opens with Escape (`Q-V7-001`), so two actions of two parts of the game can have the same first key. The GDD does not say what happens when two actions have the same key.
- Options:
  1. An action that takes a key which other actions have gives each of them its own former key, and the change is saved at once; giving an action the key it already has changes nothing. An entry "Default keys" gives every action its first key again. When two actions have the same key, a press of that key acts as the action that stands first in the list of actions among those that do something at that moment; for example, Escape cancels a drawing tool while one is in use and opens the menu at every other moment. Effect: no action is ever left without a key; after a person gives a key to one action, no other action shares it; two actions share a key only where their first keys are the same.
  2. The other actions lose their key and have none until the person gives them one. Effect: the key layout can hold actions without a key; a person who forgets one cannot use that action in a match until the person returns to the key screen.
  3. The screen refuses the key and shows which action has it. Effect: to exchange two keys, a person first moves one of them to a third key; no action is ever without a key.
- Recommendation: Option 1. It keeps every action usable in every match, and it needs one choice where option 3 needs three.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-V7-005: Does opening the in-match menu pause a match against the computer?

- Status: answered
- Asked: 2026-12-10, task PP4-01a
- Rules: V-MENU.034, V-MENU.035, V-MENU.036, V-MENU.068
- GDD says: §5.8, Pauses: "In a match with exactly one human player, that player can pause as often and as long as it likes, and only its resume ends the pause (`Q-F3-023`)." "During a pause the server refuses every order. The players can look at the map, send messages, block and unblock the messages of a player". §18.10 lists the orders "pause, resume, agree to end a pause", which `V5-orders-drawing-tools.md` states for every match. The GDD does not say whether the in-match menu pauses a match.
- Options:
  1. Yes, with a pause of the menu. In a match that the person started against the computer, the game orders a pause when the in-match menu opens while the match is not paused, and it ends that pause when the person chooses "Back to the match". A pause that the person orders with the order "pause" lasts until the person orders a resume, also when the person opens and closes the menu meanwhile; during it the person looks at the map and sends messages. When the server refuses the pause of the menu (the person has surrendered, a computer player plays for the person, or a pause is already ordered), the menu stays open and the match runs on under it until the person closes the menu. In a hosted or joined match the menu orders nothing. Effect: a person who plays alone stops the match with Escape and continues with Escape; to look at the map during a pause the person uses the order "pause"; in a match of several people the menu never uses one of the three pauses of a player. If the person orders a pause and opens the menu before the match on screen shows that pause, closing the menu ends that pause too.
  2. No. The in-match menu orders nothing; the orders pause and resume work in every match. Effect: a person who plays alone and opens the menu to change a key loses game time meanwhile; one way of pausing works the same in every match.
  3. Yes, and while the menu is closed the game ends every pause of a match against the computer. Effect: a pause lasts only while the menu stands over the match; the person cannot look at the map or send messages during a pause, and a pause ordered with the order "pause" ends at once.
- Recommendation: Option 1. It is how games for one player behave, and it keeps the pause of §5.8 in which the player looks at the map and sends messages.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-V7-006: In a hosted match, which player does a person who joins play?

- Status: answered
- Asked: 2026-12-10, task PP4-01a
- Rules: V-MENU.051, V-MENU.052, V-MENU.064, V-MENU.065, V-MENU.066, V-MENU.067, V-MENU.073
- GDD says: §5.8: "A match has 2 to 8 players." "Match setup can put players in teams." The answer to `Q-N1-002` that the specification is written for: one person sets the options, and the other players see them and cannot change them. The GDD does not say how a person who joins a match gets a player of that match.
- Options:
  1. The host marks rows of the setup screen as "Person" or "Computer". A person who joins takes the free "Person" row with the smallest player number, and a person who leaves frees it. A person who finds no free row waits; the waiting persons take free rows in the order in which they joined. When the host turns a held row into a "Computer" row or into the host's own row, or removes it, its person waits again, at the place that the moment of joining gives. Each "Person" row shows the name of its person or "Free", and the setup screen shows how many persons wait. When the host starts the match, a person who still waits sees "The match started without you." Effect: the host decides the teams of the people by placing the "Person" rows; the people decide nothing before the match; a person who joined early keeps the first claim on a row.
  2. As option 1, and the host can move a joined person to another free "Person" row. Effect: the host can place friends in one team after they have joined; one more entry on each row.
  3. A person who joins chooses a free "Person" row on the lobby screen. Effect: the people choose their own teams; two people who want the same row decide it among themselves.
- Recommendation: Option 1. It follows the answer to `Q-N1-002`, in which one person sets the options, and it needs no rule for two people who choose the same row.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-V7-007: Does a key of the key layout mean a place on the keyboard or a printed letter?

- Status: answered
- Asked: 2026-12-10, task PP4-01a
- Rules: V-MENU.043, V-MENU.044
- GDD says: §18.5 names keys by their printed letters and digits: "1 to 7", "Holding U with 1 to 7", "0", "F1 to F8", "Ctrl with F1 to F8". It does not say what holds on a keyboard whose letters are placed differently, such as a French keyboard on which the digits need Shift.
- Options:
  1. A place on the keyboard. The first keys are the places that carry the named letters on a US keyboard; the key screen shows the letter that the person's keyboard prints at that place. Effect: on every keyboard the level views lie on the row of digits without Shift; a French person sees "&" for the level view −1 until the person changes the key.
  2. A printed letter. Effect: the key screen shows the letters of the GDD on every keyboard; on a French keyboard, the level views need Shift with the row of digits, and "Holding U with 1 to 7" needs three keys at once.
- Recommendation: Option 1. Strategy games bind keys by place, so that groups of keys stay together on every keyboard.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-V7-008: How do the rows, the fields, the notices and the key screen behave in the details that the GDD does not name?

- Status: answered
- Asked: 2026-12-11, task PP4-01d; the map kind selector for 3 and for 5 to 8 players added by task HX-13d
- Rules: V-MENU.002, V-MENU.010, V-MENU.011, V-MENU.012, V-MENU.013, V-MENU.014, V-MENU.017, V-MENU.019, V-MENU.020, V-MENU.029, V-MENU.030, V-MENU.031, V-MENU.041, V-MENU.044, V-MENU.045, V-MENU.048, V-MENU.050, V-MENU.055, V-MENU.067, V-MENU.069, V-MENU.071, V-MENU.072, V-MENU.073, V-MENU.074, V-MENU.075, V-MENU.076, V-MENU.077, V-MENU.078, V-MENU.079
- GDD says: §5.8: "A match has 2 to 8 players." "Match setup can put players in teams. It accepts every division of the players into at least two teams". §3.2: "The map's width in cells along a row and its height in rows are set independently, in steps of one cell and one row", from 128 to 512 cells along a row and from 128 to 512 rows, and the players see the map number "and can enter it at match setup". §18.5: "Every key is rebindable." The GDD names no row, no field, no entry, no notice and no text of the screens, and it does not say what the screens do while a match starts or when a connection ends.
- Options:
  1. The details that `V7-menus-setup-screen.md` states. Each player row shows its kind: "You" on the person's own row, and on each computer row the entry "Play this player", which makes it the person's row without a change of team. A new row is a computer row in a team of its own; when the count of players falls, the rows above it go away, the person's row moves to the first row if it went away, and a row whose team no longer exists goes back to the team of its own number. The count, width and height fields take a typed text only if it is digits with at most one "+" or "-" before them, and they replace a number outside the limits by the nearest limit; on a symmetric map, where the height must be an even number of rows for 2 players and an odd number for 4 players (§3.2, `Q-GEN-077`, `Q-W1-006`), the height field steps by 2 rows and turns a typed number of the other kind into the next number above it; for every other count of players the entry "Symmetric" of the map kind selector is disabled (`Q-W1-007`), a change of the count to such a count while "Symmetric" is shown shows "Balanced" and keeps the height, and a change back to 2 or 4 players keeps "Balanced" until the person chooses "Symmetric"; the map number field puts back its former number for every other text. While a match starts, every choice other than "Back" is locked, and the screen shows "Starting the match". The notices read "All players are in one team. Put a player in another team to start.", "The match could not start with these choices.", "The keys could not be saved.", "The match could not be hosted.", "No match was found at this address.", "The connection to the host has ended.", "The match has ended.", "You wait for a free row." and "The match started without you."; a notice of the main menu stays until the person chooses an entry there. The settings screen holds "Keys" first, then the settings of the other parts of the game, then "Back", and it opens from the main menu and from the in-match menu. The key screen holds one row for each action, "Default keys" and "Back". While it waits for a key, a mouse click ends the wait without a change and chooses nothing, and Escape is taken like every other key. When the keys cannot be saved, the new keys hold until the game ends. When the connection to the host ends, the game shows the main menu with a notice. A host who leaves a hosted match ends it for every player, because its server runs in the game of the host. Effect: every field shows a value that match setup accepts; a person who clicks away from a waiting key keeps the old key; a person can give Escape to another action, and "Open the menu" then takes that action's former key.
  2. As option 1, with two differences: a new player row joins the first or the second team in turn, and Escape always cancels the wait for a key and cannot be given to an action. Effect: a match of two teams needs no team choice; Escape opens the menu in every match, and "Open the menu" is the one action whose key cannot change, which departs from §18.5 "Every key is rebindable."
  3. As option 1, with other texts of the notices and entries, which the owner names. Effect: only the words on screen change.
- Recommendation: Option 1. Each detail is the plain behaviour of a menu that no sentence of the GDD rules out, every key stays rebindable as §18.5 states, and no field shows a value that match setup would refuse.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

## V2-terrain-water-drawing.md

`Q-V2-001` to `Q-V2-007` were recorded by task `PP4-03a`, `Q-V2-008` by task `HX-11a`, and `Q-V2-009` and `Q-V2-010` by step d of task `HX-11`. Task `HX-11a` also rewrote `Q-V2-001` for hexagonal cells and wrote "prism" for "prism" in the others. The file `V2-terrain-water-drawing.md` is written for the recommended option of each (`docs/decisions/2026-12-10-specification-model.md`). No form has shown them; they are open.

### Q-V2-001: How does Godot smooth the ground that it draws from the prisms?

- Status: answered
- Asked: 2026-12-11, task PP4-03a; rewritten for hexagonal cells on 2026-12-12, task HX-11a (`docs/decisions/2026-12-12-hex-switch.md`)
- Rules: V-TERRAIN.005, V-TERRAIN.006, V-TERRAIN.008, V-TERRAIN.009, V-TERRAIN.026
- Parameters: `terrain.chunk.side`
- GDD says: §3.2: "Godot draws the terrain smoothed. The simulation stays discrete and deterministic (§19.4)." §3.2 also: the cells are hexagonal columns, "A prism touches 8 others across a face", and "A slope of 1 level per cell, which piles and ramps have (§6.3), therefore rises at \(\arctan(1/\varphi)\approx31.7°\) along a row or a slanted direction". The GDD does not say how the smoothing works, how the ground ends at the edge of the map, or how much of the drawn ground is built again when a prism changes. The prototype of task `PP2-04` (`docs/measurements/PP2-04.md`) drew square cells smoothed in pieces of 32 by 32 cells and built a piece again in a fraction of a frame; no prototype has drawn hexagonal cells.
- Options:
  1. One point of the drawn surface for each corner of a hexagon at each level, where six prisms meet (three cells, two levels), at the mean of the midpoints between their solid and their open prisms. Between a solid prism and an open prism of one cell, the face joins the six points of the corners of the cell; between two neighbouring cells, it joins the four points of the two corners that the cells share, at two levels. Outside the map is open air, so the map ends in a visible cliff down to the level below the lowest level. The ground is built in pieces of 32 columns by 32 rows, and a change builds again only the pieces of the changed cell and of its six neighbouring cells. Effect: a slope of 1 level per cell is drawn as a straight slope at 31.7 degrees along a row and along a slanted line alike; a single dug prism is a rounded hexagonal hole; a tunnel one prism high is a rounded tube; a step of 2 or more levels between two neighbouring cells is drawn as a steep face; the edge of the map reads as a cliff; a change shows in the next frames without a pause, and builds again at most four pieces.
  2. Each cell is drawn as a hexagonal column whose top is tilted toward the tops of its neighbouring cells, as a height field. Effect: open ground looks smoother than in option 1; a tunnel, a chamber and an overhang cannot be drawn in a height field, so underground space needs a second method.
  3. No smoothing: each prism is drawn as a hexagonal box. Effect: every level is a step of one prism; slopes read as stairs; this contradicts "Godot draws the terrain smoothed" of §3.2.
- Recommendation: Option 1. It is the method that `PP2-04` measured, carried over to hexagonal prisms; it gives every prism one place in the drawn ground, draws tunnels and the surface with one method, and gives the slope of 31.7 degrees that §3.2 names. The art test of gap `GP-01` measures the time of a build of a piece of hexagonal cells.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-V2-002: Which greys does the ground have, and how does light fall on it?

- Status: answered
- Asked: 2026-12-11, task PP4-03a
- Rules: V-TERRAIN.010, V-TERRAIN.011, V-TERRAIN.016, V-TERRAIN.017
- Parameters: `terrain.grey.lowest_fraction`, `terrain.grey.step_fraction`, `terrain.pattern.amplitude_fraction`, `terrain.sun.elevation_angle`, `terrain.sun.azimuth_angle`, `terrain.light.band_angle`, `terrain.light.shade_factor`
- GDD says: §18.4: "darkest grey at the lowest level, \(Z=-7\), and lightest grey at the highest, \(Z=+7\), in 15 even steps (§3.1). Neither end is pure black or white." "Within that grey, terrain uses a stylized material system with clearly distinguishable states, shown by surface pattern rather than hue". §18.1 asks for "restrained cel shading". The GDD gives no grey as a number, no strength of a pattern and no direction of light.
- Options:
  1. The lowest level is the grey 0.15 and each level 0.05 lighter, so the highest level is 0.85 (0 is black, 1 white). A pattern darkens or lightens the grey of its level by at most 0.06, less than the step between two levels. The sun stands 60 degrees above the horizon; a face that turns at most 45 degrees away from the sun has full light, and every other face has 0.8 of it, in two bands without a gradient. Effect: two neighbouring levels never share a grey, so the level of a cell reads from its grey under every pattern; slopes and the walls of pits read by their shade; the picture has the look of cel shading.
  2. As option 1, with three bands of light (full, 0.8 and 0.6). Effect: steep walls and overhangs read darker than slopes; a wall in the third band of a high level can match the grey of a lower level in full light.
  3. As option 1, with no light: each face has the grey of its level and its pattern. Effect: the level reads exactly from the grey; slopes and the walls of a pit have the same grey as the flat ground of their level, so shapes read only from their outline.
- Recommendation: Option 1. It keeps each of the 15 levels apart by its grey, as §18.4 requires, and gives the restrained cel shading of §18.1. The owner judges the look in the art test of gap `GP-01`, and the values are provisional.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1). The owner added a note, recorded in `docs/decisions/2026-12-14-rest-answers.md`, section 2.

### Q-V2-003: Where is "excavated ground" drawn, and which pattern does a face show when several apply?

- Status: answered
- Asked: 2026-12-11, task PP4-03a
- Rules: V-TERRAIN.014, V-TERRAIN.015, V-TERRAIN.016
- GDD says: §18.4 lists "Excavated ground" as one of ten states shown by surface pattern, beside soil, stone, metal ore and time crystal, rubble, the two farmland states and mud. §3.2 stores no record of which prism was dug: a dug prism is open space (W-TERRAIN.008), and its neighbours are soil, stone, metal ore or time crystal. The GDD does not say which faces show excavated ground, nor which of two states a face shows when both apply, such as a rubble prism under farmland.
- Options:
  1. Every face of the ground that borders an underground open prism (a tunnel, a chamber, a shaft under the surface) carries a hatch of excavated ground over the pattern of its material, so a tunnel wall of stone shows stone and the hatch. On the surface, farmland and mud show their own pattern; else a rubble prism shows rubble; else a face shows its material. Effect: a player tells dug spaces from the surface at a glance and still reads the material of every tunnel wall; a pit open to the sky shows its material without the hatch.
  2. As option 1, and the simulation stores for each prism whether a worker dug it, so that only faces of dug prisms show the hatch. Effect: the same look in nearly every case; `W1-terrain.md` and the state registry hold one more value for each prism, and the state grows by one bit for each prism of the map.
  3. Faces that border an underground open prism show excavated ground in place of their material. Effect: dug spaces read at once; a player cannot tell a tunnel in stone from one in soil until a level view (§18.5) shows the material.
- Recommendation: Option 1. It needs no new state value, and it keeps the material of tunnel walls readable, which a player needs to plan digging (§18.5, "Geology is discovered by digging").
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-V2-004: §18.6 names four looks of a channel; §7.5 names three channel states. Which looks are drawn?

- Status: answered
- Asked: 2026-12-11, task PP4-03a
- Rules: V-TERRAIN.014
- GDD says: §18.6: "Each channel state has its own look: Filled with water. Drained. Muddy. Recovered." §7.5 lists three channel states: "Filled with water", "Drained and muddy" and "Dry and recovered", and says "Every surface cell that was full of water and drains becomes mud". The glossary entry "channel state" names the three states of §7.5. A cell that drains is mud at once, so no cell is drained and not muddy.
- Options:
  1. Three looks, one for each state of §7.5: filled with water is the water (V-TERRAIN.019 to V-TERRAIN.022); drained and muddy is the pattern of mud; dry and recovered is the pattern of the material of the cell, as ordinary land. Effect: each state that changes movement (§7.5) has its own look; "Drained" and "Muddy" of §18.6 are one look, because no cell is in one of them without the other.
  2. Four looks: a drained cell shows the pattern of mud and, for a fixed time after it drained, a pattern of wet ground over it. Effect: a player sees how recently a channel was drained; the simulation stores for each mud cell when it drained, which §3.2 does not list, and the extra pattern has no effect in play.
- Recommendation: Option 1. It draws every state that the simulation holds and stores nothing new. With option 1, §18.6 is read as naming the two words of the state "Drained and muddy" of §7.5 on two lines.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-V2-005: How is water drawn, on the surface and in flooded tunnels?

- Status: answered
- Asked: 2026-12-11, task PP4-03a
- Rules: V-TERRAIN.011, V-TERRAIN.019, V-TERRAIN.020, V-TERRAIN.021, V-TERRAIN.022
- Parameters: `terrain.water.opacity_fraction`, `terrain.water.overlay_fraction`, `terrain.water.flow_speed`
- GDD says: §18.4: "Water is crystal clear, like spring water over limestone or sea over a white sand beach: the grey ground beneath shows through, and the water itself shows by surface shine, ripples, and flow (§18.6)." §18.6: "Water flow direction is visible." "Flooding is clearly visible, in tunnels and underground buildings as well as on the surface." The GDD gives no strength of the water look and no speed of the visible flow.
- Options:
  1. The surface of water is drawn as flat faces on the sides of each full prism that face an open dry prism; each face adds a grey water pattern at 0.25 strength, through which the ground shows at 0.75. The light streaks of the water pattern are the shine and the ripples of §18.4. Every face of the ground under or beside water shows the water pattern at 0.3 strength over its own grey, also in a flooded tunnel, where the water fills the whole tube. The water pattern moves at 0.5 cells per second in the flow direction of its prism. Effect: a pond shows its floor and its level; a flooded tunnel reads by the water pattern on its walls, even in the surface view through see-through ground; the direction of every stream and of every flood front is visible.
  2. As option 1, with the water surface smoothed like the ground. Effect: shores look rounder; the level of the water between two cells is drawn at a slant that the simulation does not have.
  3. As option 1, with no water pattern on the ground under water. Effect: a flooded tunnel without a water surface (every prism of it full) shows nothing of its water; flooding underground is not visible, which contradicts §18.6.
- Recommendation: Option 1. It shows the ground through the water as §18.4 asks, it makes flooding visible in tunnels as §18.6 asks, and the water surface stands at the level where the simulation holds it.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1). The owner added a note, recorded in `docs/decisions/2026-12-14-rest-answers.md`, section 2.

### Q-V2-006: How is ground drawn that the player has never seen?

- Status: answered
- Asked: 2026-12-11, task PP4-03a
- Rules: V-TERRAIN.005, V-TERRAIN.011, V-TERRAIN.018
- Parameters: `terrain.black.grey_fraction`
- GDD says: §10.6: a black cell shows "Nothing, not even terrain". §18.5, for the cut level: "Black: a plain dark fill, the same for every material." §18.4: the darkest ground is not "pure black". The GDD does not say at which height the surface view draws a black surface cell, nor how prisms that the player has never seen are drawn under a surface that the player has seen.
- Options:
  1. A black surface cell is drawn as flat ground at the level 0 with the plain dark fill, the grey 0.04, darker than the darkest ground (0.072: the lowest level with its darkest pattern, on a face in shade). A black prism under a surface that the player has seen counts as solid ground, so an unknown tunnel leaves no hole; where a known open prism borders a black prism, the face between them has the dark fill. Effect: unexplored land reads as one dark plain that tells nothing of its shape; the shape of the known ground is not broken by the unknown below it; the edge of what the player knows is a dark face.
  2. A black surface cell is not drawn at all. Effect: the unexplored map is a hole through which the background shows; the player sees the outline of the explored area sharply, and no ground is drawn where units could later appear.
  3. A black surface cell is drawn at the height of the nearest cell that the player has seen. Effect: the map looks continuous; the drawn height suggests a shape of land that the player does not know, and two players see different shapes at the same place.
- Recommendation: Option 1. It follows "a plain dark fill, the same for every material" of §18.5 and "Nothing, not even terrain" of §10.6, and it keeps the fill apart from every grey of the ground.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-V2-007: How are tunnels drawn taller than their prisms?

- Status: answered
- Asked: 2026-12-11, task PP4-03a
- Rules: V-TERRAIN.007
- GDD says: §18.2: an opening of rated height \(G\) is drawn \(D(G)=0.6+0.8\,G\) levels tall, and "The rule applies to tunnels too, with tunnel height in place of \(G\)." §3.2: "Godot draws the terrain smoothed." The question `PP2-04-Q1` of task `PP2-04` (`docs/tasks/PP2-04.md`) asked the same point and recommended raising the ceiling.
- Options:
  1. A vertical run of open underground prisms in one cell with ground below and above it is a tunnel of the height G, its count of prisms. Where the drawn height D(G) is above G, the points of the drawn ceiling above the run move up by D(G) minus G levels. Effect: a tunnel of height 1 is drawn 1.4 levels tall and one of height 2 is drawn 2.2 levels tall, so every unit that passes at normal speed fits under the ceiling, as §18.2 requires; a tunnel of height 3 or more is drawn at its prism height, since D(G) is not above G; the ground above a low tunnel is drawn thinner than it is.
  2. Tunnels are drawn at their prism height. Effect: a 1-soldier figure (1.28 levels) reaches through the ceiling of a tunnel of height 1, which §18.2 names as a failure.
- Recommendation: Option 1. It applies §18.2 to tunnels as the GDD states, and it changes only the drawn ceiling, not the prisms of the simulation.
- Decision: 2026-12-14, the owner chose the recommended option in `docs/questions-form-rest.html` (`docs/decisions/2026-12-14-rest-answers.md`, section 1).

### Q-V2-008: How are the grid lines of a level view drawn?

- Status: answered
- Asked: 2026-12-12, task HX-11a
- Rules: V-TERRAIN.011, V-TERRAIN.029, V-TERRAIN.030
- Parameters: `terrain.grid.line_width`, `terrain.grid.grey_fraction`, `terrain.grid.opacity_fraction`
- GDD says: §18.5: "The cut level is drawn sharp, with the grid of hexagonal cells shown in lines thinner than the outlines of the unit symbols (§18.2) and in a colour that differs from theirs." §18.4: the ground is greyscale by elevation, from a dark grey at the lowest level to a light grey at the highest, and "Hue is left to the unit symbols". The GDD gives no width, no grey and no strength of the grid lines; the width of the outlines of the unit symbols is set by `V3-units-buildings-look.md`, which is not written yet.
- Options:
  1. Thin light lines along the sides of the hexagons, 0.03 cell widths wide, drawn white at half strength over the ground: a line over the ground of the level 0 (grey 0.5) shows the grey 0.75, and over the dark fill (grey 0.04) the grey 0.52. The lines are lighter than any ground (at most 0.91) and carry no hue. Effect: every hexagon of the cut level reads at once on every level and on unknown ground; the grey of a level still reads between the lines, which cover about 6 of each 100 parts of a hexagon; the lines carry no hue, so their colour differs from every player colour of the unit symbols, and their width stays below that of the symbol outlines if `V3-units-buildings-look.md` makes those wider than 0.03 cell widths.
  2. Thin dark lines, the grey 0 at half strength. Effect: the lines read well on high, light levels and poorly on low, dark levels and on the dark fill, where the cells of unknown ground cannot be told apart.
  3. Lines in one hue, for example a pale blue. Effect: the lines read on every level; a hue on the ground contradicts "Hue is left to the unit symbols" of §18.4, and a player can confuse the lines with a player colour.
- Recommendation: Option 1. It shows the grid on every level and on unknown ground, keeps the ground free of hue as §18.4 requires, and leaves the grey of each level readable. The values are provisional; the owner judges the look in the art test of gap `GP-01`.
- Decision: 2026-12-12, the owner chose option 1; the owner's note "ZOC makes hue color of player" is followed up as card HX2-ZOC of `docs/questions-form-hex-2.html` in `docs/questions-form-hex.html` (`docs/decisions/2026-12-12-hex-answers.md`).

### Q-V2-009: In which level views are grid lines drawn, and at which level?

- Status: answered
- Asked: 2026-12-12, task HX-11 step d, from difference 6 of `docs/tasks/HX-11-review.md`
- Rules: V-TERRAIN.029, V-TERRAIN.031
- GDD says: §18.5: "A level view cuts the world horizontally at one elevation and removes everything above the cut. The cut level is drawn sharp, with the grid of hexagonal cells shown in lines thinner than the outlines of the unit symbols (§18.2)". §18.5 also has a view of several levels at once: "holding 2, 3 and 4 shows levels −2, −3 and −4. Every other level is hidden entirely; the levels shown keep their greyscale by elevation (§18.4)", and the style "All levels": "Every open underground cell at once, with no cut." The GDD ties the grid to "the cut level" and does not say which level of a view of several levels is the cut level, nor whether the style "All levels" has one. The level under the grid is also the level whose cell is under the pointer, so the answer decides to which level a digging order given in such a view applies.
- Options:
  1. A view of several levels at once draws one grid, at the top of the highest level that it shows (level −2 when the player holds 2, 3 and 4; level +4 when the player holds U with 2, 3 and 4), and the pointer picks the cells of that level. The style "All levels" draws no grid, because it has no cut, and the surface view draws none. Effect: one set of lines on the screen in every view; in a view of several levels, the lines lie on the level nearest to the camera, and the deeper levels show through between them; in the style "All levels" the player reads the depths from the ground colour alone, as §18.5 says, and gives orders in a single-level view.
  2. A view of several levels at once draws a grid at the top of each level that it shows; the style "All levels" draws none. Effect: every level shown carries its own grid; with a camera that does not look straight down the grids of the levels lie beside each other and the hexagons of three levels cross each other on the screen; the pointer still needs one level, which this option does not name.
  3. As option 1, and the style "All levels" draws a grid at the top of the highest open underground cell under each point. Effect: the grid follows the tunnels in the style "All levels"; where tunnels at different depths overlap, the grid jumps from level to level along their edges.
- Recommendation: Option 1. It keeps one grid on the screen, which §18.5 describes as the grid of the cut level, it names one level for the cells under the pointer, and it follows "with no cut" for the style "All levels".
- Decision: 2026-12-12, the owner's answer "A plus all underground levels where there is activity in los" (`docs/decisions/2026-12-12-hex-answers.md`), and the owner approved the wording of card `HX2-GRID` (`docs/decisions/2026-12-12-open-answers.md`, section 1): option 1, and every other underground level shown, also in the style "All levels", draws the grid in the cells where the player sees activity and in the cells up to 2 cells around them. The rules change after task `HX-31`.

### Q-V2-010: Are the grid lines drawn over the unit symbols and buildings, or under them?

- Status: answered
- Asked: 2026-12-12, task HX-11 step d, from difference 7 of `docs/tasks/HX-11-review.md`
- Rules: V-TERRAIN.029
- GDD says: §18.5: the grid of the cut level is "shown in lines thinner than the outlines of the unit symbols (§18.2) and in a colour that differs from theirs". The grid lies at the top of the cut level, and the units, buildings, walls and foundations of the cut level stand below that plane, so a picture that draws the grid in front of everything below the cut draws the lines across the units. The GDD does not say whether a grid line passes over a unit symbol or under it.
- Options:
  1. The grid lines are drawn over the ground and the water, and under every figure: unit symbols, buildings, walls and foundations cover the lines. Effect: a unit symbol and its outline read whole in every level view; between the figures the lines show every hexagon of the cut level; where a building covers several cells, the lines of those cells are hidden under it.
  2. The grid lines are drawn over everything, figures included. Effect: every hexagon reads on the whole screen, also under a building; each unit symbol has thin light lines across it, which cross its outline and its player colour.
- Recommendation: Option 1. It keeps the unit symbols readable, which is why §18.5 makes the lines thinner than their outlines and of another colour, and the hexagons stay visible wherever no figure stands.
- Decision: 2026-12-12, the owner chose option 1 in `docs/questions-form-hex.html` (`docs/decisions/2026-12-12-hex-answers.md`).

## E1-resources.md

`Q-E1-001` to `Q-E1-010` were recorded by task `PP3-05a`. The file `E1-resources.md` is written for the recommended option of each (`docs/decisions/2026-12-09-pipeline.md`, item 3). No form has shown them; they are open.

### Q-E1-001: How much does each resource building store, and how much does a city center store of each ordinary resource?

- Status: answered
- Asked: 2026-12-11, task PP3-05a
- Rules: E-RES.006
- Parameters: `storage.granary.amount_max`, `storage.lumber_mill.amount_max`, `storage.quarry.amount_max`, `storage.mine.amount_max`, `storage.city_center.amount_min`
- GDD says: §8.1: "Every resource building has a storage maximum, and a player's storage for a resource is the sum of the maxima of the buildings that hold it." "City centers also store every resource, but only a bare minimum of each, enough to start a settlement before it has resource buildings." §5.8: a city center stores "a bare minimum of each, far less than the resource buildings". Both values are open (§21; row "Storage maximum of each resource building; city center minimum" of §23). A worker carries one load per trip, and the size of a load in resource units is open too (§6.2). The GDD does not say whether the four resource buildings have one maximum, or whether the bare minimum is the same for food, timber, stone and metal. `PLAN.md` Part 7.4, item P16, corrects the values in the playtest of the first playable version.
- Options:
  1. Every resource building stores 200 loads of its resource, and a city center stores 20 loads of each of the four ordinary resources. Effect: one resource building holds as much as ten city centers. A player with one city center and no resource building holds at most 20 loads of each resource, so the costs of the first research and of the first resource buildings have to fit into 20 loads of each resource, and a large tower (§4.2) needs resource buildings first. The entries of `params.toml` receive 200 and 20 times the size of a load.
  2. As option 1, with 100 loads and 10 loads. Effect: a player builds resource buildings earlier and more of them; the first costs of a settlement must fit into 10 loads of each resource.
  3. As option 1, with 400 loads and 40 loads. Effect: a player needs fewer resource buildings and saves more before it builds the first one; a destroyed building loses more stock (`Q-E1-009`).
- Recommendation: Option 1. It makes the "far less" of §5.8 a factor of ten, and it leaves room for the first costs, which `S1-buildings.md` and `P2-research.md` set and which have to fit into the bare minimum. E-RES.006 is written for one value of each of the five entries, whichever numbers the owner chooses: the four resources of a city center share the one entry `storage.city_center.amount_min`.
- Decision: 2026-12-12, the owner: a city center stores what the player needs to build the buildings of the start, worked out from the costs of all buildings and the order of research (`docs/decisions/2026-12-12-open-answers.md`).

### Q-E1-002: What is a foraging source, and how much does each wild source hold?

- Status: answered
- Asked: 2026-12-11, task PP3-05a
- Rules: E-RES.016, E-RES.017, E-RES.020
- Parameters: `wild_source.foraging.amount`, `wild_source.wild_forest.amount`, `wild_source.stone_outcropping.amount`, `wild_source.metal_outcropping.amount`, `wild_source.crystal_outcropping.amount`
- GDD says: §8.1 names five wild sources: foraging (food), wild forest (timber), stone outcroppings, metal outcroppings and time crystal outcroppings, and says: "How much each wild source holds is open (§21)". §8.4: wild forest follows the growth curve with \(G=1\), "so old wild forest holds close to \(B_{\max}\)" on each cell, and \(B_{\max}\) is open. §6.2: "A mined prism yields one load." §15.5: every outcropping sits on top of a lode of its material, which grows by the deposit rule of §8.5 (10 prisms at the surface). §3.2: each cell holds its timber stock. The GDD says nothing more about foraging: not what a foraging source is, where it lies, how many loads it holds, or what happens to it when the ground under it is dug away or covered.
- Options:
  1. A foraging source is one cell of the map that holds food. Map generation places it with 10 loads of food; a worker takes one load at a time; the cell is no foraging source once its food is gone; when its ground is dug away or covered with soil, its food is lost, as the timber stock of the cell is (W-TERRAIN.016). A wild forest holds the timber stock of its cells, which §8.4 gives; an outcropping holds its prisms, one load each. Effect: only the food of a foraging source is a new number; the amounts of wild forest and of outcroppings follow from \(B_{\max}\) and from the deposit rule, and the four entries for them are not used; digging up a foraging cell destroys its food.
  2. Each wild source is a place with an amount of its resource from the parameter file, apart from the prisms of an outcropping and the timber stock of a cell. Effect: an outcropping can hold more or less than the prisms that a worker mines there; gathering from an outcropping and mining its prisms are two activities with two amounts.
  3. Foraging takes food from the land itself: every cell of fresh land gives food, and each load lowers the fertility of the cell (§8.2). Effect: food can be gathered everywhere at the start of a match; foraging uses up the fertility that farms need later, and §8.2 has no rule for it.
- Recommendation: Option 1. Every wild source then holds one amount that a player can see, the numbers of §8.4 and §8.5 stay as they are, and foraging food behaves as the timber stock of a cell does. E-RES.016, E-RES.017 and E-RES.020 are written for it. The proposed value of `wild_source.foraging.amount` is 10 loads, the number of loads of a surface deposit of 10 prisms.
- Decision: 2026-12-12, the owner chose the recommended option in `docs/questions-form-open.html` (`docs/decisions/2026-12-12-open-answers.md`, section 1).

### Q-E1-003: Does any wild source other than time crystal regrow?

- Status: answered
- Asked: 2026-12-11, task PP3-05a
- Rules: none; the recommended option needs no rule
- GDD says: §8.1: "How much each wild source holds is open (§21), and so is whether any wild source other than time crystal (§15.5) regrows." §15.5: no crystal source regrows. §8.4: "Timber is renewable through planting", and planting is a research item (§8.1, §11.3). §8.1: "Until a player researches them, the player depends on wild sources."
- Options:
  1. No wild source regrows. A foraging source that workers have emptied stays empty; a cell of wild forest that has been cut grows trees again only when a worker plants it (§8.4); an outcropping is mined prism by prism. Effect: the wild sources of a map are a fixed amount; a player that does not research managed production runs out of food and timber.
  2. Foraging sources regrow: a foraging source gains food at a fixed rate, up to its starting amount. Effect: a player has a slow food income without research, and foraging stays worth doing for the whole match.
  3. Foraging sources and wild forest regrow. Effect: as option 2, and wild forest replaces itself without planting, which lowers the worth of the forestry research of §8.4.
- Recommendation: Option 1. It agrees with the aim of §8.1, that managed production is researched, and with §8.4, by which timber is renewable through planting. No rule of `E1-resources.md` is needed for it.
- Decision: 2026-12-12, the owner chose the recommended option in `docs/questions-form-open.html` (`docs/decisions/2026-12-12-open-answers.md`, section 1).

### Q-E1-004: How long does a worker take to gather one load of food from a foraging source and one load of timber from wild forest?

- Status: answered
- Asked: 2026-12-11, task PP3-05a
- Rules: E-RES.018, E-RES.019
- Parameters: `wild_source.foraging.load_time`, `wild_source.wild_forest.load_time`
- GDD says: §8.1: workers gather from wild sources "with no building and no research, and carry what they gather to a city center". §6.2: a worker carries one load per trip; the time to dig a prism of soil and to mine a prism of stone, ore and crystal is open (§21). The GDD states no time for gathering food or timber (`PLAN.md` Part 1.2.1, gap GD-09), and §23 has no row for it. A unit walks 2 cells per second (§10.5).
- Options:
  1. 20 s for a load of food and 30 s for a load of timber. Effect: a worker that gathers 10 cells from its city center walks 5 s each way, so it brings a load of food every 30 s and a load of timber every 40 s; the 3 workers of the start bring 6 loads of food a minute and fill a bare minimum of 20 loads (`Q-E1-001`) in less than 4 minutes.
  2. 10 s for a load of food and 15 s for a load of timber. Effect: at the same distance a worker brings a load of food every 20 s; the 3 workers of the start bring 9 loads of food a minute, and walking takes half of each trip.
  3. Both take the time to mine a prism of stone (§6.2), which is open. Effect: every wild source takes the same time per load; the two times wait for the owner's value of the mining time.
- Recommendation: Option 1. Timber takes longer than food because a tree is felled and cut. The values are provisional; `PLAN.md` Part 7.4 corrects them in the playtest. `params.toml` holds them as values written for this option.
- Decision: 2026-12-12, the owner: option 3: both take the time to mine one prism of stone (`docs/decisions/2026-12-12-open-answers.md`).

### Q-E1-005: Does the match speed shorten the gathering of food and timber?

- Status: answered
- Asked: 2026-12-11, task PP3-05a
- Rules: E-RES.018, E-RES.019
- Parameters: `wild_source.foraging.load_time`, `wild_source.wild_forest.load_time`
- GDD says: §5.8: "Match setup offers a match speed that scales every economic and construction timer together: farm fertility rates and farm yield, tree growth, digging, mining, building, [...]". The same paragraph names the timers that are the same at every speed, among them movement and "the waiting times of a worker". The list names digging and mining and no gathering from foraging sources or wild forest; the GDD states no gathering time (`Q-E1-004`). F-SETUP.018 of `F3-parameters-match-setup.md` lists the scaled durations from the list of §5.8 and holds the gathering times as no scaled duration.
- Options:
  1. Yes: the gathering times are divided by the speed factor, as digging and mining are. Effect: at the speed 2× a worker gathers a load in half the time; the walking time stays the same, so at a faster speed a far wild source loses a little against a near one, as a far deposit does. §5.8 receives the words "gathering from foraging sources and wild forest", and F-SETUP.018 the two entries.
  2. No: the gathering times are the same at every speed. Effect: at a faster speed foraging and wild forest yield less against farms, research and building, whose times shrink; players at a faster speed leave the wild sources earlier.
- Recommendation: Option 1. §5.8 scales "every economic and construction timer together", and gathering is economic work as mining is. E-RES.018 and E-RES.019 are written for it. The owner approves the added words of §5.8.
- Decision: 2026-12-12, the owner chose the recommended option in `docs/questions-form-open.html` (`docs/decisions/2026-12-12-open-answers.md`, section 1).

### Q-E1-006: How is the nearest building measured when a worker carries a load?

- Status: answered
- Asked: 2026-12-11, task PP3-05a
- Rules: E-RES.011
- GDD says: §8.1: "A worker carries what it gathers to the nearest building that stores that resource" and "If that building is full, the worker goes on to the next nearest, and so on." §8.3 says the same of farm workers and the nearest granary. The GDD does not say whether "nearest" is measured along the ground that the worker walks or in a straight line, and what happens with a building that the worker cannot reach, behind water, a wall or a cliff of 2 levels or more (§10.5).
- Options:
  1. By the time of the route that the worker walks, which is a fastest route (§10.5), as `U2-movement.md` states routes; a building that the worker cannot reach is left out. Effect: a worker never walks toward a building that it cannot reach; a building behind a long detour counts as far, even if it lies near in a straight line.
  2. By the straight distance between the worker and the building. Effect: a worker can choose a building across a river or behind a wall and walk a long way round to it, or never reach it.
  3. By the straight distance, leaving out the buildings that the worker cannot reach. Effect: as option 2, without the buildings that it cannot reach; a building behind a long detour still counts as near.
- Recommendation: Option 1. Each load then goes to the building that the worker reaches first. E-RES.011 is written for it.
- Decision: 2026-12-12, the owner chose the recommended option in `docs/questions-form-open.html` (`docs/decisions/2026-12-12-open-answers.md`, section 1).

### Q-E1-007: What does a worker do when its load is larger than the room left in the building?

- Status: answered
- Asked: 2026-12-11, task PP3-05a
- Rules: E-RES.012
- GDD says: §8.1: "If that building is full, the worker goes on to the next nearest, and so on." A load is a fixed amount (§6.2), and a building stores up to its storage maximum (§8.1). §9.4 leaves a resource out of the count of the automatic assignment "while its storage is full". The GDD does not say what happens when a building has room for a part of a load.
- Options:
  1. The worker stores what fits and carries the rest to the next nearest building that has room. Effect: every building fills up to its storage maximum; one trip can end at two buildings.
  2. A building whose room is less than one load counts as full, and the worker carries the whole load on. Effect: up to almost one load of room stays empty in each building; the storage of a player never becomes full, so §9.4 never leaves a resource out for a full storage.
  3. The building takes the whole load, and its stock exceeds its storage maximum by less than one load. Effect: no trip ends at two buildings; a storage maximum is exceeded by a little.
- Recommendation: Option 1. Every storage maximum stays exact, and a storage can become full, which §9.4 reads. E-RES.012 is written for it.
- Decision: 2026-12-12, the owner: storage is one pool per resource: its room is the sum of the room of the player's buildings, and a load goes to the nearest building whatever its fill (`docs/decisions/2026-12-12-open-answers.md`).

### Q-E1-008: From which buildings does a player pay a cost?

- Status: answered
- Asked: 2026-12-11, task PP3-05a
- Rules: E-RES.013
- GDD says: §8.1: a player's storage for a resource is the sum of the maxima of the buildings that hold it. §9.4: "Stock is the amount of the resource in the player's storage", and demand is "the cost in that resource of everything that the player has queued and not yet paid". §5.8: "Stored resources and gliders stay inside a building and pass to the player who converts it." The GDD does not say from which of several buildings that hold a resource a cost is taken.
- Options:
  1. From the buildings in the order in which they were placed, the oldest first, each until it is empty. Effect: the first city center empties first and has room again for the loads that arrive there; the stock of a player lies in its newer buildings.
  2. From city centers first, then from resource buildings. Effect: city centers, which hold little, empty first; the large stocks of the resource buildings stay.
  3. From every building in proportion to its stock. Effect: every building keeps the same share of its stock; a destroyed or converted building takes its share of each resource with it.
- Recommendation: Option 1. It is the simplest order that a player can follow, and it frees room at the first city center, where the first loads arrive. E-RES.013 is written for it.
- Decision: 2026-12-12, the owner: option 3: from every building in proportion to its stock (`docs/decisions/2026-12-12-open-answers.md`).

### Q-E1-009: What happens to the resources stored in a building that is destroyed?

- Status: answered
- Asked: 2026-12-11, task PP3-05a
- Rules: E-RES.014
- GDD says: §5.8: the buildings of an eliminated player stay standing, and "Stored resources and gliders stay inside a building and pass to the player who converts it." §15.7: the crystals of a destroyed time tower lie in its ruins, and a player captures them or mines them. §6.3: rubble records only the stone and metal of the structure. The GDD does not say what happens to the food, timber, stone and metal that a destroyed city center or resource building held.
- Options:
  1. They are lost. Effect: destroying a granary destroys its food; a player spreads its stock over several buildings and protects them; a raid harms the enemy and gains the raider nothing.
  2. They lie in the ruins, and workers of any player carry them away, as the crystals of a time tower (§15.7). Effect: a raid pays the raider; a defender recovers its stock after a fight; workers have more work after every fight, and the ruins of every building hold resources.
  3. They go to the other storing buildings of the player, up to their room, and the rest is lost. Effect: a destroyed building costs only what the other buildings cannot hold.
- Recommendation: Option 1. It needs no new kind of ruins and no new work for workers, and it gives the protection of storing buildings a purpose. E-RES.014 is written for it.
- Decision: 2026-12-12, the owner: option 2, with 33 % of the timber and food of the building lost; the building keeps the share it held when it was destroyed and receives nothing after (`docs/decisions/2026-12-12-open-answers.md`).

### Q-E1-010: Does a building store resources before its construction is complete?

- Status: answered
- Asked: 2026-12-11, task PP3-05a
- Rules: E-RES.004, E-RES.010
- GDD says: §8.1 gives a storage maximum to "every resource building" and a bare minimum to city centers. §15.7: "A player with no time tower stores crystals in city centers until there are enough to build one." §9.1: workers construct buildings; §9.4: building is a job of workers. The GDD does not say whether a building that is not yet complete stores resources, receives loads and counts toward the storage of its player, or whether a player whose only time tower is not complete "has" a time tower.
- Options:
  1. No: a storing building stores, receives loads and pays costs only once its construction is complete, and a time tower receives time crystals only then. Effect: workers carry to the existing buildings until a new granary is complete; placing a building adds no storage; while the first time tower of a player is being built, its workers carry time crystals to its city centers.
  2. Yes, from the moment the building is placed. Effect: a player gains storage by placing a building that is not built; workers carry loads to a place where nothing stands yet, and from the moment a time tower is placed no time crystal goes to a city center.
- Recommendation: Option 1. A building that is not complete does not yet do what it is built for. E-RES.004 and E-RES.010 are written for it.
- Decision: 2026-12-12, the owner chose the recommended option in `docs/questions-form-open.html` (`docs/decisions/2026-12-12-open-answers.md`, section 1).

## U2-movement.md

`Q-U2-001` to `Q-U2-009` were recorded by task `PP3-04a`. Five of them carry questions of the prototype of task `PP2-02` (`docs/tasks/PP2-02.md`, `PP2-02-Q1`, `PP2-02-Q3`, `PP2-02-Q8`, `PP2-02-Q9`) and the gap `GD-03` of `PLAN.md` Part 1.2. The file `U2-movement.md` is written for the recommended option of each (`docs/decisions/2026-12-09-pipeline.md`, item 3). `Q-U2-001` and `Q-U2-004` are answered by `docs/decisions/2026-12-12-hex-switch.md`; the others are open. `Q-U2-010` was recorded by task `HX-10` step a, `Q-U2-011` and `Q-U2-012` by step d.

### Q-U2-001: Do units step diagonally, and which diagonal steps can they walk?

- Status: answered
- Asked: 2026-12-11, task PP3-04a
- Rules: U-MOVE.003, U-MOVE.004, U-MOVE.006
- GDD says: §10.5: "A step to a neighbouring cell 1 level higher or lower can be walked; a difference of 2 levels or more is a cliff, which no path crosses." §6.3 lets a soil pile stand 2 levels above a diagonal neighbour. §5.1 draws a diagonal wall as every cell its line touches, "so a diagonal wall has no gaps at its corners". The GDD does not say whether the neighbouring cells of a cell include the 4 cells that touch it at a corner. This is `PP2-02-Q1`.
- Options:
  1. Four neighbouring cells, along the rows and the columns only. Effect: a route across open ground is a staircase; a unit needs 2 steps for each diagonal cell it crosses, so it is 41% slower on a diagonal than with option 2.
  2. Eight neighbouring cells. A diagonal step is the square root of 2 cells long, its level limit is 1 level as for any step, and a unit steps diagonally only if it could step into both cells that touch the two cells at their sides (no cutting of corners). Effect: units walk straight lines across open ground; a unit cannot slip between two wall cells that touch at a corner, nor past the corner of a cliff.
  3. Eight neighbouring cells, with a level limit of 2 levels for a diagonal step, to match the slope of a pile of §6.3. Effect: a unit climbs a pile diagonally where it cannot climb it along a row, and a cliff of 2 levels can be crossed diagonally, against "no path crosses" of §10.5.
- Recommendation: Option 2. It keeps the cliff rule of §10.5 in every direction and the closed corners of §5.1. The prototype of `PP2-02` used it. U-MOVE.003, U-MOVE.004 and U-MOVE.006 are written for it.
- Decision: 2026-12-12, `docs/decisions/2026-12-12-hex-switch.md`, section 1, item 2: the world has hexagonal cells; the approved wording of §10.5 says "Every step goes to one of the 6 neighbouring cells and is one cell width long." No step is diagonal, so the options of this question no longer apply. U-MOVE.003, U-MOVE.004 and U-MOVE.006 are written for it (version 2 of `U2-movement.md`).

### Q-U2-002: Do units larger than a given size take more than one cell?

- Status: answered
- Asked: 2026-12-11, task PP3-04a
- Rules: U-MOVE.001
- GDD says: §10.5: "Each unit stands on one cell, whatever its size, and a cell holds at most one standing unit." and "Whether units larger than a given size take more than one cell and block by size is open (§21)." §21 lists the same point. `PLAN.md` Part 1.2 records it as gap `GD-03`. The prototype of `PP2-02` gave every unit one cell and did not measure larger units.
- Options:
  1. Every unit takes one cell, whatever its size, as §10.5 states. Effect: a unit of 6 soldiers walks every route that a single walks, except through openings that are too low for it (§5.5); a gate, a breach or a tunnel one cell wide passes every unit that is not too tall.
  2. A unit of more than a given count of soldiers takes a square of 2 by 2 cells and blocks the cells it covers. Effect: large units need passages 2 cells wide, so a gate, a breach or a tunnel one cell wide stops them however tall it is; the route search runs once more for each size of square; the speed of this search was not measured.
- Recommendation: Option 1. It is the rule that §10.5 states, the speed of the route search was measured for it, and the passing rule of §5.5 already limits large units by height. U-MOVE.001 is written for it.
- Decision: 2026-12-12, the owner chose the recommended option in `docs/questions-form-open.html` (`docs/decisions/2026-12-12-open-answers.md`, section 1).

### Q-U2-003: Do the hill speed factors stay at 61.8% uphill and 161.8% downhill?

- Status: answered
- Asked: 2026-12-11, task PP3-04a
- Rules: U-MOVE.011
- Parameters: `unit.move.uphill_percent`, `unit.move.downhill_percent`
- GDD says: §10.5: "Going uphill a unit moves at \(1/\varphi\approx61.8\%\) of its flat speed, 1.236 cells per second, and going downhill at \(\varphi\approx161.8\%\), 3.236 cells per second (provisional; \(\varphi\) as in §3.2). The two factors multiply to 1." §21 lists "the hill speed factors (§3.2, §10.5)" as open, together with the level height as a fraction of the cell width.
- Options:
  1. 61.8% uphill and 161.8% downhill, as §10.5 states, for every step of 1 level. Effect: a unit walks 1.236 cells per second uphill and 3.236 downhill; 10 cells up and 10 cells down take the time of 22.36 cells on flat ground, 11.8% more than 20 flat cells; a defender on a hill reaches the plain faster than an attacker climbs the hill.
  2. One factor below 100% for both directions, from the length of the slope: a step 1 level up or down is longer than a flat step by the level height. Effect: a hill slows a unit the same in both directions, and no unit runs faster than on flat ground; the value depends on the level height, which §21 also lists as open.
  3. 61.8% uphill and 100% downhill. Effect: a hill only slows; 10 cells up and 10 cells down take the time of 26.18 cells on flat ground, 30.9% more than 20 flat cells.
- Recommendation: Option 1. It keeps every number that §10.5 states (1.236, 3.236, the product 1, 89.4% and 1.789 cells per second) and needs no value of the level height. U-MOVE.011 is written for it. The two values stay provisional, so a balance change can tune them.
- Decision: 2026-12-12, the owner: downhill 119 % of the flat speed, uphill 119/180 (66.1 %), so that going up and down averages 85 % of the flat speed (`docs/decisions/2026-12-12-open-answers.md`).

### Q-U2-004: Does a unit always take the fastest route, and do the units of one command search their routes alone?

- Status: answered
- Asked: 2026-12-11, task PP3-04a
- Rules: U-MOVE.018, U-MOVE.026, U-MOVE.027
- Parameters: `unit.route.estimate_weight_percent`, `unit.route.node_max`, `unit.route.join_step_count`, `unit.route.join_node_max`
- GDD says: nothing on the choice of a route. §10.5 gives the speeds and says "Movement must account for terrain state." `PLAN.md` risk `RT-04` limits movement and route search at 2,400 units to 0.75 ms per tick. Task `PP2-02` measured route searches on a prototype (`docs/measurements/PP2-02.md`) and recorded the question `PP2-02-Q3`.
- Options:
  1. Every unit searches the fastest route alone. Effect: at 2,400 units the prototype needed 7.292 ms per tick, 10 times the limit of `RT-04`; with large armies the game cannot keep its tick rate on the machine of the measurement.
  2. A route close to the fastest: the search weights its estimate of the remaining time by 110% and closes at most 20,000 places; the first unit of a command searches to the goal, and every other unit of the command that is not taller than it searches only to the 8th place of that route and follows it from there. Effect: the prototype needed 0.440 ms per tick at 2,400 units and handled up to 3,600 units within the limit; a route takes on average 6.6% longer than the fastest and at most 51.7% longer (a route that misses a faster channel); a player sometimes sees a unit walk past a faster channel; units of one command walk one behind another along one route.
  3. The fastest route through a precomputed division of the map into regions. Effect: not built and not measured; every terrain change, of which a match has up to 100 per second, changes the regions.
- Recommendation: Option 2. It is the one option measured within the limit of `RT-04`. U-MOVE.018, U-MOVE.026 and U-MOVE.027 are written for it, with the four provisional parameters above. A balance search can lower the weight toward 100% where the measured time allows it.
- Decision: 2026-12-12, `docs/decisions/2026-12-12-hex-switch.md`, section 6: a route is a fastest route; a faster method is allowed only if it returns routes of the same time. U-MOVE.027 is written for it, and the estimate, the node limit and their parameters are withdrawn (version 2 of `U2-movement.md`). The decision does not name the units of one command; `Q-U2-010` asks that part again.

### Q-U2-005: What does a unit do when its route closes?

- Status: answered
- Asked: 2026-12-11, task PP3-04a
- Rules: U-MOVE.019, U-MOVE.022, U-MOVE.024, U-MOVE.028
- GDD says: §5.5: "A closed gate blocks every unit." §10.5: a difference of 2 levels or more "is a cliff, which no path crosses", and "Movement must account for terrain state." Digging and soil slides change the terrain while units walk. The GDD does not say whether a unit whose route closes waits or gives up, or what a unit does that cannot reach its goal. This is `PP2-02-Q9`.
- Options:
  1. The unit searches a new route in the next tick. If no route reaches the goal, it walks to the place nearest the goal that it can reach, and its order ends there. A unit that is in a step into a cell that closes (a new cliff, a new structure, an opening that became too low) goes back to the cell it left and searches again. Effect: the player sees the unit stop at the wall or at the cliff, as near the goal as it gets; in the prototype 0.26% of the ordered units did not arrive.
  2. The unit waits where its route is closed, as long as its order stands, and walks on when the route opens. Effect: the units of an attacker gather in front of a closed enemy gate and wait there under tower fire until the player gives a new order; a unit in front of a new cliff waits for ever.
- Recommendation: Option 1. A unit that waits without end in front of an enemy gate is worse for the player than one that stops where the player sees it. The prototype of `PP2-02` used it. U-MOVE.019, U-MOVE.022, U-MOVE.024 and U-MOVE.028 are written for it. A unit whose cell became a pit with cliffs on all sides cannot leave it until the terrain changes, which follows from §10.5 (`PP2-02-Q7`).
- Decision: 2026-12-12, the owner chose the recommended option in `docs/questions-form-open.html` (`docs/decisions/2026-12-12-open-answers.md`, section 1).

### Q-U2-006: Does the slope change the speed of a unit in water?

- Status: answered
- Asked: 2026-12-11, task PP3-04a
- Rules: U-MOVE.011
- GDD says: §7.3: every cell full of water "doubles movement speed". §10.5 gives the hill factors for a step 1 level up or down. A stream can step down 1 level between two cells of water. This is `PP2-02-Q8`.
- Options:
  1. In water the hill factor does not apply: a unit moves at 2 times its flat speed on every step in water, up or down. Effect: a channel is equally fast in both directions; a unit swims up a stream as fast as down it.
  2. The hill factor applies in water too. Effect: a step down a stream is 2 × 161.8% = 3.236 times flat speed, a step up it 1.236 times flat speed; a channel that runs downhill is a fast one-way road.
- Recommendation: Option 1, because a unit that floats does not climb. The prototype of `PP2-02` used it. U-MOVE.011 is written for it.
- Decision: 2026-12-12, the owner: the hill factors hold in water too (`docs/decisions/2026-12-12-open-answers.md`).

### Q-U2-007: What happens to a unit when the ground under it rises?

- Status: answered
- Asked: 2026-12-11, task PP3-04a
- Rules: U-MOVE.021
- GDD says: §10.5: "A unit whose ground is dug away, slides or caves in falls to the ground below it." Workers lay soil (§6.2), soil slides onto lower cells (§6.3) and prisms drop in a collapse (§6.5), so the ground of a cell on which a unit stands can rise. The GDD does not say what happens to that unit.
- Options:
  1. The unit rises with the ground to the new surface and takes no damage. Effect: soil that a worker lays or that slides onto a cell lifts the unit that stands there; no unit is buried; an enemy cannot kill units by dropping soil on them.
  2. A unit whose ground rises by 2 levels or more is buried and loses its hit points. Effect: a soil slide or a collapse on enemy units kills them; players can dig above an enemy army to bury it.
  3. A unit whose ground rises loses hit points as for a fall of the same count of levels. Effect: soil that slides onto units hurts them as much as a fall; burying becomes a weapon that is as strong as dropping units.
- Recommendation: Option 1. The GDD names damage only for falls and jumps (§10.5), and options 2 and 3 add a weapon that no section of the GDD states. U-MOVE.021 is written for it.
- Decision: 2026-12-12, the owner: ground never rises; soil is only deposited on top (`docs/decisions/2026-12-12-open-answers.md`).

### Q-U2-008: Where does a unit stop when another unit already stands on the cell where its route ends?

- Status: answered
- Asked: 2026-12-11, task PP3-04a
- Rules: U-MOVE.015, U-MOVE.020
- GDD says: §10.5: "Each unit stands on one cell, whatever its size, and a cell holds at most one standing unit. A player's own units and its teammates' units pass through each other's cells but do not stop there". The GDD does not say where a unit stops whose goal cell already holds a standing unit, for example when a player orders ten units to one cell.
- Options:
  1. The unit walks on to the nearest free place: the place that it reaches in the shortest walking time and that no other unit stands on or walks into. Effect: units ordered to one cell spread around it in the order of their arrival, the nearest cells first; the player does not choose the shape of the group.
  2. The unit stops on the last place of its route on which no unit stands. Effect: the units of a group line up one behind another along the route they came by; a group ordered to one cell forms a column, not a cluster.
  3. When the command is given, every unit of the command receives its own goal cell, in a fixed pattern around the goal. Effect: a group keeps a fixed formation; a unit of the pattern whose cell is a cliff or a wall needs another rule.
- Recommendation: Option 1. It needs no pattern and no second goal, and every unit stops as near the goal as the walking time allows. U-MOVE.015 and U-MOVE.020 are written for it.
- Decision: 2026-12-12, the owner: option 1, with formations the player chooses: line, triangle, circle, arc, U, double line, L, cross and others (`docs/decisions/2026-12-12-open-answers.md`).

### Q-U2-009: Which units wait at an opening while another unit is in it?

- Status: answered
- Asked: 2026-12-11, task PP3-04a
- Rules: U-MOVE.024
- GDD says: §5.5: "\(G=S(n)\) and interim size: the unit ducks and passes at reduced speed. Units queued behind it wait, so the flow of units through the gate drops." and "Interim-sized units clog narrow gates and slow every unit queued behind them." §5.7: "A player's own units and its teammates' units pass each other in a breach (§5.8)", and a unit too large for a breach "follows the gate ducking rule". §6.1 applies the passing rule to tunnels and says that workers pass each other in a tunnel of any width. §10.5: own and teammates' units pass through each other's cells. The GDD does not say whether units that pass an opening at normal speed also wait for each other.
- Options:
  1. Only a unit that ducks makes others wait: no unit starts a step into the cell of an opening while another unit that ducks in that opening is in that cell or steps into it; units at normal speed pass each other in an opening as on open ground. Effect: a gate built for the largest unit lets an army through at full speed; a unit of 2 soldiers that ducks in a gate of height 1 holds the units behind it for about 1.9 s, a unit of 5 soldiers in a gate of height 2 for about 4.2 s, against no wait for units that do not duck.
  2. One unit at a time: no unit starts a step into the cell of an opening while any other unit is in that cell or steps into it. Effect: every gate, breach and tunnel lets about one unit per second through, whatever the sizes, so an army of 40 units needs at least 40 s to pass one gate; this contradicts §5.7 for breaches and §6.1 for workers in tunnels.
  3. No unit waits: units of a player and its teammates pass each other in an opening always, and a unit that ducks slows only itself. Effect: "Units queued behind it wait" of §5.5 does not hold, and an interim-sized unit does not clog a gate.
- Recommendation: Option 1. It is the one option that agrees with §5.5, §5.7, §6.1 and §10.5 together. U-MOVE.024 is written for it.
- Decision: 2026-12-12, the owner chose the recommended option in `docs/questions-form-open.html` (`docs/decisions/2026-12-12-open-answers.md`, section 1).

### Q-U2-010: Do the units of one command each take their own fastest route, or do they follow the route of the first unit?

- Status: answered
- Asked: 2026-12-12, task HX-10
- Rules: U-MOVE.018, U-MOVE.027
- GDD says: §10.5: "A unit's route is a fastest route: no other route between the same two cells takes less time". The owner's decision of 2026-12-12 (`docs/decisions/2026-12-12-hex-switch.md`, section 6) answers `Q-U2-004` for the route of a unit. Version 1 of `U2-movement.md` let every unit of a command that is not taller than the first unit search only to the 8th place of the route of the first unit and follow that route from there (the join). Such a unit takes a route that can be slower than its own fastest route. The measurement of task `HX-22` (`docs/measurements/hex-routes-exact.md`, point 4) found that one search backward from the goal serves the 50 units of a command in 3.4 to 4.8 ms, the time of about 3 to 11 single searches.
- Options:
  1. Each unit of the command searches its own fastest route to the goal. Effect: every unit arrives as early as the terrain allows, as §10.5 states; units that start side by side walk side by side, and their routes meet near the goal (case 35 of `U2-movement.md`). A program can serve all units of one command that have the same size with one search backward from the goal; the route depends on the size of a unit through the passing rule and the ducking factor of §5.5 (case 38 of `U2-movement.md`).
  2. Each unit follows the route of the first unit where that costs it no time, and takes its own fastest route otherwise. Effect: units of one command walk one behind another where routes of the same time allow it; every unit still arrives as early as with option 1.
  3. The join of version 1 stays. Effect: units of one command walk one behind another along one route; a unit that starts away from the first unit can arrive later than on its own fastest route, against the sentence of §10.5 quoted above, so the GDD would have to change.
- Recommendation: Option 1. It is the one option stated by §10.5 without a new rule, and the measured method of `HX-22` serves it. U-MOVE.018 and U-MOVE.027 are written for it.
- Decision: 2026-12-12, the owner chose option 1 in `docs/questions-form-hex.html` (`docs/decisions/2026-12-12-hex-answers.md`).

### Q-U2-011: Does the goal of a command `move` name a cell only, or a cell and a level?

- Status: answered
- Asked: 2026-12-12, task HX-10 (step d, difference 6 of `docs/tasks/HX-10-review.md`)
- Rules: U-MOVE.016, U-MOVE.017, U-MOVE.027
- GDD says: §10.5: "Units can travel by land, through tunnels". §17.3: "Tunnels provide concealed movement and access routes." §18.5: "Selection and orders work in every view." and "A unit ordered to a cell on another level finds its own path through tunnel mouths and ramps." A level view cuts the world at one of the levels −7 to +7. Version 2 of `U2-movement.md` gave the command `move` a cell only and sent every unit to the ground place of that cell; a unit could pass through a tunnel but never stop in one by an order.
- Options:
  1. The goal is the place that the player selects: in the surface view the ground of a cell, in a level view the cell at the cut level. The unit walks to the walkable place of the goal cell at that level; if the cell has none at that level, to its ground place. Effect: a player can send units into a tunnel and keep them there hidden, below an enemy base or below a wall; an order given in the surface view works as before.
  2. The goal is a cell, and the unit walks to its ground place, as in version 2. Effect: units pass through tunnels but stop only on the surface; a tunnel cannot hold a hidden force, against §17.3.
  3. The goal is a cell, and the unit walks to the walkable place of that cell that it reaches soonest. Effect: a unit ordered to a cell above a tunnel sometimes stops in the tunnel and sometimes on the surface, and the player cannot choose which.
- Recommendation: Option 1. It is the reading of "a unit ordered to a cell on another level" of §18.5, and the player decides where the unit stops. U-MOVE.016, U-MOVE.017 and U-MOVE.027 are written for it.
- Decision: 2026-12-12, the owner chose option 1 in `docs/questions-form-hex.html` (`docs/decisions/2026-12-12-hex-answers.md`).

### Q-U2-012: Where does a unit go when it cannot reach its goal?

- Status: answered
- Asked: 2026-12-12, task HX-10 (step d, difference 13 of `docs/tasks/HX-10-review.md`)
- Rules: U-MOVE.028, U-MOVE.031
- GDD says: §10.5 states no goal that cannot be reached; "Movement must account for terrain state." Version 2 of `U2-movement.md` sent the unit to the place nearest the goal by hex distance among all places that this unit can reach, and among equally near places to the one it reaches soonest. Finding that place needs a search over every place the unit can reach: on the largest map, 512 × 512 cells, up to 262,144 places and more with tunnels, about 57 to 68 ms per search by the measured cost per place (an estimate, not measured), 23 to 27 times the whole tick of 2.5 ms (§19.4), once for every unit of the command. An order into an enemy's walled zone with closed gates is such an order.
- Options:
  1. The unit goes to the place of its own area nearest to the goal: the game looks at the cells around the goal in rings, the goal cell first, then the cells 1 step away, then 2 steps away, and so on; within one ring in the order of rows, then columns, and within one cell from the lowest level up; it takes the first place that lies in the area of the unit's start, the set of places joined to it by steps over the terrain that count no unit and no opening height. Effect: a unit ordered into a walled zone walks to the wall at the point nearest the goal and stops; of two equally near places it takes the one in the upper row, even if it would reach the other sooner; a unit too tall for the only low gate or tunnel that leads to the goal stops at once where it stands. Cost: one look-up per tested place, no search over the whole area.
  2. As in version 2: the place nearest the goal among the places that this unit can reach, and the one reached soonest among equally near places. Effect: a unit too tall for a low gate still walks to the nearest point it can reach; the cost (about 57 to 68 ms per search on the largest map) does not fit the tick.
  3. The unit does not move, and its order ends at once. Effect: a player who orders units into an enemy zone with closed gates sees them stand still and has to pick a reachable cell.
- Recommendation: Option 1. It moves the unit as close to the goal as the terrain allows, at a cost that fits the tick. U-MOVE.028 and U-MOVE.031 are written for it.
- Decision: 2026-12-12, the owner chose option 1 in `docs/questions-form-hex.html` (`docs/decisions/2026-12-12-hex-answers.md`).
