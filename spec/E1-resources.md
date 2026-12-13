# E1 Resources

## 1. Header

- Systems: `E-RES`
- GDD sections: §8.1
- Needs: F1-numbers-time-jobs.md, F2-state-snapshots.md, F3-parameters-match-setup.md, W1-terrain.md, U1-units.md
- Status: draft
- Version: 2

## 2. Function

Resources pay for everything a player builds, recruits and researches. This file names the resources and keeps the food, timber, stone and metal of each player in its storing buildings: a resource building holds a large amount of its own resource, and a city center a bare minimum of each. It states the building to which a worker carries a load: the nearest storing building of its player that stores the resource and still has room, and for time crystals a time tower, or a city center while the player has no time tower. It states how a cost is taken from the stock of several buildings. It also holds the foraging sources from which workers gather food, with no building and no research, from the start of a match, and the time a worker takes to gather a load of food or of timber.

## 3. Coverage of the GDD

| GDD section | Sentence | Stated by |
|---|---|---|
| §8.1 | Ordinary resources: | E-RES.001 |
| §8.1 | Food. | E-RES.001 |
| §8.1 | Timber. | E-RES.001 |
| §8.1 | Stone. | E-RES.001 |
| §8.1 | Metal. | E-RES.001 |
| §8.1 | Special resources: | E-RES.001 |
| §8.1 | Time Crystals. | E-RES.001 |
| §8.1 | Explosives, supplied to each spy when it is recruited | E-RES.001 |
| §8.1 | Players start with no resource stock and build | E-RES.005, E-RES.008 |
| §8.1 | Workers gather from wild sources on the map, | E-RES.002, E-RES.010, E-RES.011, E-RES.017 |
| §8.1 | Foraging \| Food | E-RES.015, E-RES.016, E-RES.017, E-RES.018, E-RES.020 |
| §8.1 | Wild forest \| Timber | E-RES.019 |
| §8.1 | Stone outcroppings \| Stone | Other file: `E4-mining-recycling.md` states the mining of a stone outcropping, a prism of which yields one load (§6.2), and `W7-map-generation.md` places the outcroppings |
| §8.1 | Metal outcroppings \| Metal | Other file: `E4-mining-recycling.md` states the mining of a metal outcropping and the smelting of its ore, and `W7-map-generation.md` places the outcroppings |
| §8.1 | Time crystal outcroppings \| Time crystals | Other file: `T1-crystals-rewind.md` states the time crystal outcroppings and the storage of the crystals gathered there (§15.5, §15.7) |
| §8.1 | Wild sources pay for a player's first research | E-RES.008, E-RES.013, E-RES.017 |
| §8.1 | How much each wild source holds is open | Question: Q-E1-002 (the amount of a foraging source, and that a wild forest holds the timber stock of its cells and an outcropping its prisms; E-RES.016 is written for the recommended option); Q-E1-003 holds the regrowth, and its recommended option needs no rule |
| §8.1 | Each ordinary resource has one building that extracts | E-RES.003, E-RES.014 |
| §8.1 | There are no separate processing or storage buildings. | E-RES.003 |
| §8.1 | Every resource building has a storage maximum, and | E-RES.004, E-RES.006, E-RES.008, E-RES.009 |
| §8.1 | Food \| Granary | E-RES.003, E-RES.006 |
| §8.1 | Metal \| Mine, which also smelts | E-RES.003, E-RES.006 |
| §8.1 | Stone \| Quarry, which also cuts and dresses | E-RES.003, E-RES.006 |
| §8.1 | Timber \| Lumber mill, which also cuts and stores | E-RES.003, E-RES.006 |
| §8.1 | City centers also store every resource, but only | E-RES.003, E-RES.006 |
| §8.1 | The storage maximum of each resource building and | E-RES.006, E-RES.021 |
| §8.1 | A worker carries what it gathers to the | E-RES.010, E-RES.011, E-RES.012 |
| §8.1 | Time crystals go to the nearest of the | E-RES.010, E-RES.011 |
| §8.1 | If that building is full, the worker goes | E-RES.007, E-RES.010, E-RES.011, E-RES.012 |
| §8.1 | Farming, tree planting, and the other managed ways | Other file: `P2-research.md` states the research items of managed production and the buildings and capabilities they unlock (§11.3) |
| §8.1 | Until a player researches them, the player depends | Explanation: a consequence of the research gate that `P2-research.md` states and of E-RES.017 and E-RES.019, which need no building and no research |

## 4. State

| Name | Type | Unit | Range | Start | Kind |
|---|---|---|---|---|---|
| `storage.stock` | ordered map (F-STATE.007) from an ordinary resource, held as its resource number (food 0, timber 1, stone 2, metal 3), to the amount of that resource, a fixed-point number (F-FIX.002); one for each storing building (E-RES.003) | resources | keys: the ordinary resources that the building stores (E-RES.003); each amount 0 to the storage maximum of the building for that resource (E-RES.006) | set by the rule that creates the building, as E-RES.005 states | reversible |
| `forage.food` | fixed-point number (F-FIX.002), one for each cell: the food of the foraging source on the cell | food | 0 or more | set by E-RES.015 | reversible |

## 5. Rules

### E-RES.001

The ordinary resources are food, timber, stone and metal. The special resources are time crystals and explosives. No `storage.stock` holds a special resource, and no payment (E-RES.013) takes one: `T1-crystals-rewind.md` states the storage of time crystals, and `Y2-crystal-powers-explosives.md` states the explosives that each spy receives when it is recruited.

Origin: GDD §8.1

### E-RES.002

An amount of a resource is a fixed-point number (F-FIX.002) of units of that resource, 0 or more. A load of a resource is the amount param:worker.load.resource_amount of that resource. Where a rule of this file reads a parameter as an amount, a parameter that the build reads as a whole number (F-FIX.021) is converted to a fixed-point number by F-FIX.020, and a parameter whose decimal text holds a decimal point is the fixed-point number that F-FIX.009 makes. Sums and differences of amounts are formed by F-FIX.003.

Origin: GDD §6.2, §8.1

### E-RES.003

A storing building is a building of one of the building types city center, granary, lumber mill, quarry and mine. A city center stores food, timber, stone and metal; a granary stores food; a lumber mill stores timber; a quarry stores stone; a mine stores metal. A building of any other building type stores no ordinary resource. `S1-buildings.md` states the building type of a building.

Origin: GDD §8.1

### E-RES.004

A building is a usable building of a player when it belongs to that player, its construction is complete and it is not destroyed. The usable storing buildings of a player are the storing buildings (E-RES.003) that are usable buildings of that player. No delivery (E-RES.012) and no payment (E-RES.013) changes `storage.stock` of a storing building that is a usable building of no player; E-RES.014 states the change of its `storage.stock` when it is destroyed. `S1-buildings.md` states to which player a building belongs and when its construction is complete, and `S4-structure-damage.md` states when a building is destroyed.

Origin: GDD §5.8, §8.1
Question: Q-E1-010

### E-RES.005

A rule that creates a storing building (F-STATE.010) gives it the state value `storage.stock` with one entry for each ordinary resource that the building stores (E-RES.003) and the amount 0 in each entry. A rule that creates a building of another building type gives it no `storage.stock`.

Origin: GDD §8.1

### E-RES.006

The storage maximum of a storing building for an ordinary resource that it stores is an amount of that resource (E-RES.002): for a granary and food, param:storage.granary.amount_max; for a lumber mill and timber, param:storage.lumber_mill.amount_max; for a quarry and stone, param:storage.quarry.amount_max; for a mine and metal, param:storage.mine.amount_max; for a city center and each of food, timber, stone and metal, the bare minimum param:storage.city_center.amount_min.

Origin: GDD §5.8, §8.1

### E-RES.007

The room of a storing building for an ordinary resource that it stores is its storage maximum for that resource (E-RES.006) minus the amount of that resource in its `storage.stock`; a room below 0 is replaced by 0. The building is full for that resource when its room for it is 0. `T1-crystals-rewind.md` states when a time tower and a city center are full for time crystals.

Origin: GDD §8.1

### E-RES.008

For an ordinary resource, the stock of a player is the sum of the amounts of that resource in `storage.stock` of the usable storing buildings of the player (E-RES.004) that store it, and the storage of the player is the sum of the storage maxima of these buildings for it (E-RES.006). Each sum is formed in ascending order of the identifiers of the buildings, by F-FIX.003. A player with no such building has the stock 0 and the storage 0 of that resource. The stock and the storage are computed when a rule reads them, and they are no state values.

Origin: GDD §8.1, §9.4

### E-RES.009

The storage of a player is full for an ordinary resource when each usable storing building of the player that stores that resource is full for it (E-RES.007), and also when the player has no such building. Whether the storage of a player is full is computed when a rule reads it, and it is no state value.

Origin: GDD §8.1, §9.4

### E-RES.010

The drop-off buildings of a worker for a resource are buildings of the player to whom the worker belongs (U-UNIT.002), and they are these. (a) For an ordinary resource: the usable storing buildings of that player (E-RES.004) that store the resource and are not full for it (E-RES.007). (b) For time crystals, while at least one time tower is a usable building of that player: those of its usable time towers that are not full for time crystals. (c) For time crystals, while no time tower is a usable building of that player: those of its usable city centers that are not full for time crystals.

Origin: GDD §8.1, §15.7
Question: Q-E1-010

### E-RES.011

The drop-off time from a worker to a building is the time of the fastest route on which the worker can walk from its position to the building, as `U2-movement.md` states routes and the time of a route: no other route between the same two places takes less time (§10.5). A building to which the worker has no route has no drop-off time. The drop-off target of a worker for a resource is, among its drop-off buildings for that resource (E-RES.010) that have a drop-off time from it, the one with the smallest drop-off time, and of several with the same drop-off time the one with the smallest identifier. A worker that has a route to none of its drop-off buildings for the resource has no drop-off target for it. The drop-off target is computed when a rule reads it, and it is no state value; `U3-workers-unit-behaviour.md` states when a worker reads it and how the worker carries its load there.

Origin: GDD §8.1
Question: Q-E1-006

### E-RES.012

A delivery of the amount a of an ordinary resource by a worker at a building stores the lesser of a and the room of the building for that resource (E-RES.007) if the building is a drop-off building of the worker for that resource (E-RES.010), and the amount 0 if it is not. The amount of that resource in `storage.stock` of the building rises by the stored amount, and the delivery gives a minus the stored amount, as the amount that the worker still carries, back to the rule that applies the delivery. A delivery is evaluated as a part of the rule that applies it, in the step of the tick of that rule; `U3-workers-unit-behaviour.md` states when a worker delivers, and `T1-crystals-rewind.md` states the delivery of time crystals.

Origin: GDD §8.1

### E-RES.013

A payment of a player is a list of amounts of ordinary resources, with at most one amount for each ordinary resource. The payment is covered when, for each resource of the list, the stock of the player for that resource (E-RES.008) is at least its amount. A covered payment takes each amount of the list in the order food, timber, stone, metal: it lowers the amounts of that resource in `storage.stock` of the usable storing buildings of the player in ascending order of their identifiers, each by the lesser of its amount in the building and the part of the amount of the list that is not yet taken, until the whole amount of the list is taken. A payment that is not covered changes no state value. A payment is evaluated as a part of the rule that applies it, in the step of the tick of that rule, and that rule states what the payment pays for and what happens when the payment is not covered.

Origin: GDD §8.1, §9.4

### E-RES.014

When a rule destroys a storing building, the same rule sets the amount of each entry of `storage.stock` of that building to 0, in the same evaluation. `S4-structure-damage.md` states when a building is destroyed.

Origin: GDD §8.1

### E-RES.015

Match setup evaluates this rule in act (h) of F-SETUP.002, as a follower of W-TERRAIN.005 (F-TICK.023). For each cell that W-TERRAIN.005 creates, in the order of F-STATE.009, it adds the state entry of `forage.food` of that cell (F-SNAP.001) to the reversible state, with the value 0.

Origin: GDD §8.1

### E-RES.016

A foraging source is a cell whose `forage.food` is above 0; it is the wild source of food. A rule that places a foraging source on a cell sets `forage.food` of that cell to param:wild_source.foraging.amount, read as an amount of food (E-RES.002). `W7-map-generation.md` states the cells on which match setup places foraging sources.

Origin: GDD §8.1
Question: Q-E1-002

### E-RES.017

A gathering of food at a cell takes the lesser of a load of food (E-RES.002) and `forage.food` of that cell: `forage.food` of the cell falls by that amount, and the gathering gives that amount, as the food that the worker carries, back to the rule that applies the gathering. A gathering at a cell whose `forage.food` is 0, or at a cell outside the map (W-TERRAIN.019), takes the amount 0 and changes no state value. Neither the buildings of the player of the worker nor its research items change a gathering. A gathering is evaluated as a part of the rule that applies it, in the step of the tick of that rule; `U3-workers-unit-behaviour.md` states when a worker gathers.

Origin: GDD §8.1
Question: Q-E1-002

### E-RES.018

The gathering time of one load of food at a foraging source is param:wild_source.foraging.load_time. A rule that starts a timer from it divides it by the speed factor of the match (F-SETUP.014) and converts it to ticks by part (a) of F-SETUP.019, as for a scaled duration. `U3-workers-unit-behaviour.md` states the timer of a worker that gathers.

Origin: GDD §5.8, §8.1
Question: Q-E1-005

### E-RES.019

The gathering time of one load of timber at a cell of wild forest is param:wild_source.wild_forest.load_time. A rule that starts a timer from it divides it by the speed factor of the match (F-SETUP.014) and converts it to ticks by part (a) of F-SETUP.019, as for a scaled duration. `U3-workers-unit-behaviour.md` states the timer of a worker that gathers, and `E3-forestry.md` states the cells of wild forest from which a worker gathers timber and how a gathering changes their timber stock.

Origin: GDD §5.8, §8.1
Question: Q-E1-005

### E-RES.020

When a removal (W-TERRAIN.012), an addition of soil (W-TERRAIN.013) or a move (W-TERRAIN.014) changes the terrain elevation of a cell (W-TERRAIN.009), the same removal, addition of soil or move then sets `forage.food` of that cell to 0. The terrain elevation before and after the change is read as W-TERRAIN.016 reads it. A move that changes the terrain elevation of two cells does so for each of the two.

Origin: GDD §3.2, §8.1
Question: Q-E1-002

### E-RES.021

The build fails and produces no program if one of these holds. (a) param:worker.load.resource_amount, read as an amount (E-RES.002), is 0 or below 0. (b) One of param:storage.granary.amount_max, param:storage.lumber_mill.amount_max, param:storage.quarry.amount_max, param:storage.mine.amount_max, param:storage.city_center.amount_min and param:wild_source.foraging.amount, read as an amount (E-RES.002), is below 0. (c) The exact value of the decimal text of param:wild_source.foraging.load_time or of param:wild_source.wild_forest.load_time is below 0.

Origin: GDD §8.1

## 6. Parameters

- param:worker.load.resource_amount
- param:storage.granary.amount_max
- param:storage.lumber_mill.amount_max
- param:storage.quarry.amount_max
- param:storage.mine.amount_max
- param:storage.city_center.amount_min
- param:wild_source.foraging.amount
- param:wild_source.foraging.load_time
- param:wild_source.wild_forest.load_time

## 7. Commands and events

This file has no command and no event.

## 8. Interactions

This file has no interaction.

## 9. Tests

A probe, a test parameter file and "raw" in a name are those that section 9 of `F1-numbers-time-jobs.md` defines. A test build and the start of a case are those that section 9 of `F2-state-snapshots.md` defines. The setup test parameter file and the base setup are those that section 9 of `F3-parameters-match-setup.md` defines, and the terrain test parameter file, the terrain match and the operation probe of W1 are those that section 9 of `W1-terrain.md` defines.

**The resource test parameter file.** It is the terrain test parameter file in which seven entries that have no value in `params.toml` have these values: `worker.load.resource_amount` 10, `storage.granary.amount_max` 200, `storage.lumber_mill.amount_max` 150, `storage.quarry.amount_max` 120, `storage.mine.amount_max` 100, `storage.city_center.amount_min` 20 and `wild_source.foraging.amount` 25. These numbers are starting values of the cases and propose nothing; `Q-E1-001` and `Q-E1-002` hold the proposals. Every other entry that this file cites has the value of `params.toml`.

**The resource build.** A resource build is a test build that holds the rules of `F1-numbers-time-jobs.md`, `F2-state-snapshots.md`, `F3-parameters-match-setup.md`, `W1-terrain.md`, `U1-units.md` and this file, the probes of its case, and no rule of another rule file. It is built with the resource test parameter file, with the further values that the case states.

**The resource match.** It is the terrain match in a resource build: the base setup with the players 0 and 1, `map_width` 3 and `map_height` 2, unless the case states other setup values. Its server is started without clients (F-SETUP.036). No thing exists before the first probe of a case, so the things that the probes create receive the identifiers 1, 2, 3 and onward in the order of creation (F-STATE.010).

**The probes of this file.** The rules of other rule files that create buildings and state their building type, the player to whom they belong, their construction and their destruction, the routes of a worker, when a building is full for time crystals, and when a worker delivers, gathers or starts a timer do not exist yet (`S1-buildings.md`, `S4-structure-damage.md`, `U2-movement.md`, `U3-workers-unit-behaviour.md`, `T1-crystals-rewind.md`). The cases use probes in their place, and the test in code of a case that uses one of these probes is written when those files exist. (a) The building probe is evaluated in `step_work` of the tick 1. It creates the buildings that the case lists, one after another in the order of the case, each as a thing with the building type, the player and the state of construction that the case states: a building for which the case states no player belongs to the player 0, a building of "no player" belongs to no player, and a building for which the case states no state of construction is complete. For each storing building it applies E-RES.005, and it then sets the amounts of `storage.stock` that the case states. (b) The worker probe is evaluated in `step_work` of the tick 1 after the building probe. It creates the workers that the case lists, each as the creating probe (a) of section 9 of `U1-units.md` creates a worker, with the `unit.owner` that the case states, 0 where it states none, and with the maximum hit points of part (f) of that section. (c) The route probe gives, for each worker and each building that the case names together, the drop-off time in ticks that the case states, or no route, in place of the rules of `U2-movement.md`; a worker has no route to a building that the case does not name for it. (d) The crystal probe makes full for time crystals each time tower and each city center that the case states as full for time crystals, in place of `T1-crystals-rewind.md`; every other building is not full for time crystals. (e) The resource operation probe is evaluated in `step_work` of the tick 1 after the worker probe. It applies the deliveries (E-RES.012), the payments (E-RES.013), the gatherings of food (E-RES.017), the destructions and the readings of a drop-off target that the case lists, one after another in the order of the case. A destruction destroys the building as a rule of `S4-structure-damage.md` does, and the building stays a thing. A reading of a drop-off target reads the drop-off target (E-RES.011) of the worker for the resource that the case names, at that point of the list. (f) The reading probe is evaluated in `step_work` of the tick 1 after every other probe of the case and reads the values that the case names. (g) The foraging probe is evaluated in act (h) of F-SETUP.002 as a follower of E-RES.015 (F-TICK.023). It places a foraging source (E-RES.016) on each cell that the case names for it, and it then sets `forage.food` of each cell for which the case states an amount to that amount. (h) The timer probe is evaluated in `step_work` of the tick 1. It starts a timer from the gathering time that the case names (E-RES.018, E-RES.019), as a rule of `U3-workers-unit-behaviour.md` does, and reads the count of ticks of the timer.

**What a test reads.** A resource in a name is `food`, `timber`, `stone`, `metal` or `crystals`, and a number in a name is the identifier of a building or of a worker, or the number of a player, of a cell or of an operation of the case. `stock_r_n` is the amount of the resource r in `storage.stock` of the building n, and `stock_entries_n` is the count of entries of `storage.stock` of the building n, 0 for a building without it; `stores_r_n` is 1 if `storage.stock` of the building n has an entry for the resource r, and 0 otherwise. `max_r_n`, `room_r_n` and `full_r_n` are the storage maximum (E-RES.006), the room (E-RES.007) and the fullness (E-RES.007) of the building n for the resource r, the last 1 for full and 0 for not full. `stock_r_player_p`, `storage_r_player_p` and `storage_full_r_player_p` are the stock and the storage of the player p (E-RES.008) and the fullness of its storage (E-RES.009), the last 1 for full and 0 for not full. A name that starts with `target` holds the identifier of a drop-off target (E-RES.011), and 0 for no drop-off target: `target_r_worker_w` is read by the reading probe, and `target_r_reading_k` by the k-th reading of a drop-off target of the resource operation probe. `stored_k` and `given_back_k` are the stored amount and the amount given back of the k-th delivery of the case, `covered_k` is 1 if the k-th payment of the case is covered and 0 otherwise, and `taken_k` is the amount that the k-th gathering of the case takes. `forage_food_x_y` is `forage.food` of the cell (x, y), and `foraging_sources` the count of cells of the map whose `forage.food` is above 0. A name that starts with `ticks` is the count of ticks of the timer probe. A name that starts with `build_failures` is 1 if the build fails and produces no program, and 0 if it produces a program.

### Case 1: the stock of a new building

- Rules: E-RES.001, E-RES.003, E-RES.005
- Start: the resource match. The building probe creates 1 a city center, 2 a granary, 3 a lumber mill, 4 a quarry, 5 a mine and 6 a university, all of the player 0, and sets no amount
- Action: the tick 1 is computed, and the reading probe reads the buildings
- Expected: stock_entries_1 = 4; computed E1.py
- Expected: stock_entries_2 = 1; computed E1.py
- Expected: stock_entries_3 = 1; computed E1.py
- Expected: stock_entries_4 = 1; computed E1.py
- Expected: stock_entries_5 = 1; computed E1.py
- Expected: stock_entries_6 = 0; computed E1.py
- Expected: stores_food_2 = 1; computed E1.py
- Expected: stores_timber_3 = 1; computed E1.py
- Expected: stores_stone_4 = 1; computed E1.py
- Expected: stores_metal_5 = 1; computed E1.py
- Expected: stores_food_3 = 0; computed E1.py
- Expected: stock_food_1 = 0 food; computed E1.py
- Expected: stock_metal_1 = 0 metal; computed E1.py

### Case 2: the storage maximum of each storing building

- Rules: E-RES.006
- Start: the state of case 1
- Action: the tick 1 is computed, and the reading probe reads the storage maxima
- Expected: max_food_1 = 20 food; computed E1.py
- Expected: max_timber_1 = 20 timber; computed E1.py
- Expected: max_stone_1 = 20 stone; computed E1.py
- Expected: max_metal_1 = 20 metal; computed E1.py
- Expected: max_food_2 = 200 food; computed E1.py
- Expected: max_timber_3 = 150 timber; computed E1.py
- Expected: max_stone_4 = 120 stone; computed E1.py
- Expected: max_metal_5 = 100 metal; computed E1.py

### Case 3: the stock and the storage of a player

- Rules: E-RES.008
- Start: the resource match. The building probe creates 1 a city center with 12 food and 3 timber, 2 a granary with 150 food, 3 a granary with 40 food and 4 a lumber mill with 60 timber, all of the player 0, and 5 a city center of the player 1 with 7 food
- Action: the tick 1 is computed, and the reading probe reads the stock and the storage of both players
- Expected: stock_food_player_0 = 202 food; computed E1.py
- Expected: storage_food_player_0 = 420 food; computed E1.py
- Expected: stock_timber_player_0 = 63 timber; computed E1.py
- Expected: storage_timber_player_0 = 170 timber; computed E1.py
- Expected: stock_stone_player_0 = 0 stone; computed E1.py
- Expected: storage_stone_player_0 = 20 stone; computed E1.py
- Expected: storage_metal_player_0 = 20 metal; computed E1.py
- Expected: stock_food_player_1 = 7 food; computed E1.py
- Expected: storage_food_player_1 = 20 food; computed E1.py

### Case 4: a player starts with no stock

- Rules: E-RES.008, E-RES.009
- Start: the resource match; no probe creates a building
- Action: the tick 1 is computed, and the reading probe reads the stock and the storage of both players
- Expected: stock_food_player_0 = 0 food; GDD §8.1
- Expected: stock_stone_player_1 = 0 stone; computed E1.py
- Expected: storage_food_player_0 = 0 food; computed E1.py
- Expected: storage_full_food_player_0 = 1; computed E1.py

### Case 5: the room of a building at its storage maximum

- Rules: E-RES.007
- Start: the resource match. The building probe creates three granaries of the player 0: 1 with 200 food, 2 with the raw value 858993459199 of food, which is 200 food minus one smallest unit, and 3 with the raw value 858993459201 of food, which is 200 food plus one smallest unit
- Action: the tick 1 is computed, and the reading probe reads the room and the fullness of each granary for food
- Expected: room_food_1 = 0 food; computed E1.py
- Expected: full_food_1 = 1; computed E1.py
- Expected: room_food_2_raw = 1; computed E1.py
- Expected: full_food_2 = 0; computed E1.py
- Expected: room_food_3 = 0 food; computed E1.py
- Expected: full_food_3 = 1; computed E1.py

### Case 6: a full storage

- Rules: E-RES.009
- Start: the resource match. The building probe creates 1 a city center with 20 food and 4 timber, 2 a granary with 200 food and 3 a quarry with 120 stone, all of the player 0, and 4 a granary of the player 1 with 199 food
- Action: the tick 1 is computed, and the reading probe reads the fullness of the storage of both players
- Expected: storage_full_food_player_0 = 1; computed E1.py
- Expected: storage_full_timber_player_0 = 0; computed E1.py
- Expected: storage_full_stone_player_0 = 0; computed E1.py
- Expected: storage_full_metal_player_0 = 0; computed E1.py
- Expected: storage_full_food_player_1 = 0; computed E1.py
- Expected: storage_full_timber_player_1 = 1; computed E1.py

### Case 7: buildings that are no usable building

- Rules: E-RES.004, E-RES.008, E-RES.012
- Start: the resource match. The building probe creates 1 a city center of the player 0 with 5 food, 2 a granary of the player 0 whose construction is not complete, 3 a granary of no player with 50 food and 4 a granary of the player 1. The worker probe creates the worker 5 of the player 0
- Action: the tick 1 is computed. The resource operation probe applies four deliveries of 10 food by the worker 5, at the buildings 2, 3, 4 and 1 in this order, and the reading probe reads the stocks
- Expected: stored_1 = 0 food; computed E1.py
- Expected: given_back_1 = 10 food; computed E1.py
- Expected: stored_2 = 0 food; computed E1.py
- Expected: given_back_2 = 10 food; computed E1.py
- Expected: stored_3 = 0 food; computed E1.py
- Expected: given_back_3 = 10 food; computed E1.py
- Expected: stored_4 = 10 food; computed E1.py
- Expected: given_back_4 = 0 food; computed E1.py
- Expected: stock_food_1 = 15 food; computed E1.py
- Expected: stock_food_2 = 0 food; computed E1.py
- Expected: stock_food_3 = 50 food; computed E1.py
- Expected: stock_food_player_0 = 15 food; computed E1.py
- Expected: storage_food_player_0 = 20 food; computed E1.py

### Case 8: the nearest drop-off building

- Rules: E-RES.010, E-RES.011
- Start: the resource match. The building probe creates 1 a city center, 2 a granary and 3 a granary of the player 0, 4 a granary of the player 1, and 5 a lumber mill of the player 0 whose construction is not complete. The worker probe creates the worker 6 of the player 0. The route probe gives the worker 6 the drop-off times 12 ticks to 1, 8 ticks to 2, 8 ticks to 3, 2 ticks to 4 and 3 ticks to 5
- Action: the tick 1 is computed, and the reading probe reads the drop-off targets of the worker 6
- Expected: target_food_worker_6 = 2; computed E1.py
- Expected: target_timber_worker_6 = 1; computed E1.py
- Expected: target_stone_worker_6 = 1; computed E1.py

### Case 9: a full building is left out

- Rules: E-RES.010, E-RES.011
- Start: the resource match. The building probe creates 1 a city center with 20 food, 2 a granary with 200 food and 3 a granary with 100 food, all of the player 0. The worker probe creates the worker 4. The route probe gives the worker 4 the drop-off times 3 ticks to 1, 5 ticks to 2 and 9 ticks to 3
- Action: the tick 1 is computed, and the reading probe reads the drop-off targets of the worker 4
- Expected: target_food_worker_4 = 3; computed E1.py
- Expected: target_timber_worker_4 = 1; computed E1.py

### Case 10: a building without a route

- Rules: E-RES.011
- Start: the resource match. The building probe creates 1 a city center and 2 a granary of the player 0. The worker probe creates the worker 3 of the player 0 and the worker 4 of the player 1. The route probe gives the worker 3 no route to 1 and the drop-off time 40 ticks to 2, and gives the worker 4 no route
- Action: the tick 1 is computed, and the reading probe reads the drop-off targets of both workers
- Expected: target_food_worker_3 = 2; computed E1.py
- Expected: target_timber_worker_3 = 0; computed E1.py
- Expected: target_food_worker_4 = 0; computed E1.py

### Case 11: time crystals go to a time tower

- Rules: E-RES.010, E-RES.011
- Start: the resource match. The building probe creates 1 a city center of the player 0, 2 a time tower of the player 0, 3 a time tower of the player 0 whose construction is not complete, 4 a city center of the player 1 and 5 a time tower of the player 1 whose construction is not complete. The worker probe creates the worker 6 of the player 0 and the worker 7 of the player 1. The route probe gives the worker 6 the drop-off times 3 ticks to 1, 10 ticks to 2 and 6 ticks to 3, and the worker 7 the drop-off times 5 ticks to 4 and 2 ticks to 5
- Action: the tick 1 is computed, and the reading probe reads the drop-off targets of both workers for time crystals
- Expected: target_crystals_worker_6 = 2; computed E1.py
- Expected: target_crystals_worker_7 = 4; computed E1.py

### Case 12: a full time tower

- Rules: E-RES.010, E-RES.011
- Start: the resource match. The building probe creates 1 a city center and 2 a time tower of the player 0, and the crystal probe makes the time tower 2 full for time crystals. The worker probe creates the worker 3. The route probe gives the worker 3 the drop-off times 3 ticks to 1 and 10 ticks to 2
- Action: the tick 1 is computed, and the reading probe reads the drop-off targets of the worker 3
- Expected: target_crystals_worker_3 = 0; computed E1.py
- Expected: target_food_worker_3 = 1; computed E1.py

### Case 13: a delivery at the limit of the room

- Rules: E-RES.012
- Start: the resource match. The building probe creates three granaries of the player 0: 1 with 190 food, 2 with the raw value 816043786241 of food, which is 190 food plus one smallest unit, and 3 with the raw value 816043786239 of food, which is 190 food minus one smallest unit. The worker probe creates the worker 4
- Action: the tick 1 is computed. The resource operation probe applies three deliveries of one load of food by the worker 4, at the granaries 1, 2 and 3 in this order, and the reading probe reads the stocks
- Expected: stored_1 = 10 food; computed E1.py
- Expected: given_back_1 = 0 food; computed E1.py
- Expected: stock_food_1 = 200 food; computed E1.py
- Expected: stored_2_raw = 42949672959; computed E1.py
- Expected: given_back_2_raw = 1; computed E1.py
- Expected: stock_food_2 = 200 food; computed E1.py
- Expected: stored_3 = 10 food; computed E1.py
- Expected: given_back_3 = 0 food; computed E1.py
- Expected: stock_food_3_raw = 858993459199; computed E1.py

### Case 14: the rest of a load goes to the next nearest building

- Rules: E-RES.007, E-RES.010, E-RES.011, E-RES.012
- Start: the resource match. The building probe creates 1 a city center and 2 a granary with 196 food, both of the player 0. The worker probe creates the worker 3. The route probe gives the worker 3 the drop-off times 9 ticks to 1 and 4 ticks to 2
- Action: the tick 1 is computed. The resource operation probe applies, in this order: a reading of the drop-off target of the worker 3 for food; a delivery of 10 food by the worker 3 at the granary 2; a reading of the drop-off target of the worker 3 for food; a delivery of 6 food by the worker 3 at the city center 1. The reading probe reads the stocks
- Expected: target_food_reading_1 = 2; computed E1.py
- Expected: stored_1 = 4 food; computed E1.py
- Expected: given_back_1 = 6 food; computed E1.py
- Expected: target_food_reading_2 = 1; computed E1.py
- Expected: stored_2 = 6 food; computed E1.py
- Expected: given_back_2 = 0 food; computed E1.py
- Expected: stock_food_1 = 6 food; computed E1.py
- Expected: stock_food_2 = 200 food; computed E1.py

### Case 15: a payment takes from the oldest building first

- Rules: E-RES.004, E-RES.013
- Start: the resource match. The building probe creates 1 a city center with 15 food and 8 timber, 2 a granary with 100 food, 3 a granary with 40 food and 4 a granary whose construction is not complete with 30 food, all of the player 0
- Action: the tick 1 is computed. The resource operation probe applies two payments of the player 0: first 50 food, then 120 food and 8 timber. The reading probe reads the stocks
- Expected: covered_1 = 1; computed E1.py
- Expected: covered_2 = 0; computed E1.py
- Expected: stock_food_1 = 0 food; computed E1.py
- Expected: stock_food_2 = 65 food; computed E1.py
- Expected: stock_food_3 = 40 food; computed E1.py
- Expected: stock_food_4 = 30 food; computed E1.py
- Expected: stock_timber_1 = 8 timber; computed E1.py
- Expected: stock_food_player_0 = 105 food; computed E1.py

### Case 16: a payment at the limit of the stock

- Rules: E-RES.013
- Start: the resource match. The building probe creates 1 a granary of the player 0 with 60 food and 2 a granary of the player 1 with 60 food
- Action: the tick 1 is computed. The resource operation probe applies three payments: of the player 0, the raw value 257698037761 of food, which is 60 food plus one smallest unit; of the player 0, 60 food; of the player 1, the raw value 257698037759 of food, which is 60 food minus one smallest unit. The reading probe reads the stocks
- Expected: covered_1 = 0; computed E1.py
- Expected: covered_2 = 1; computed E1.py
- Expected: covered_3 = 1; computed E1.py
- Expected: stock_food_1 = 0 food; computed E1.py
- Expected: stock_food_2_raw = 1; computed E1.py

### Case 17: a payment of several resources

- Rules: E-RES.013
- Start: the resource match. The building probe creates 1 a city center of the player 0 with 20 food and 5 timber
- Action: the tick 1 is computed. The resource operation probe applies two payments of the player 0: first 10 food and 10 timber, then 10 food and 5 timber. The reading probe reads the stocks
- Expected: covered_1 = 0; computed E1.py
- Expected: covered_2 = 1; computed E1.py
- Expected: stock_food_1 = 10 food; computed E1.py
- Expected: stock_timber_1 = 0 timber; computed E1.py

### Case 18: a destroyed building loses its stock

- Rules: E-RES.004, E-RES.014
- Start: the resource match. The building probe creates 1 a granary with 120 food and 2 a granary with 30 food, both of the player 0. The worker probe creates the worker 3. The route probe gives the worker 3 the drop-off times 2 ticks to 1 and 8 ticks to 2
- Action: the tick 1 is computed. The resource operation probe applies a destruction of the granary 1, and the reading probe reads the stocks and the drop-off target of the worker 3
- Expected: stock_food_1 = 0 food; computed E1.py
- Expected: stock_food_player_0 = 30 food; computed E1.py
- Expected: storage_food_player_0 = 200 food; computed E1.py
- Expected: target_food_worker_3 = 2; computed E1.py

### Case 19: foraging sources at match setup

- Rules: E-RES.015, E-RES.016
- Start: the resource match. The foraging probe places a foraging source on the cell (1, 0)
- Action: match setup is evaluated, and the test reads `forage.food` of the cells after match setup
- Expected: forage_food_1_0 = 25 food; computed E1.py
- Expected: forage_food_0_0 = 0 food; computed E1.py
- Expected: forage_food_2_1 = 0 food; computed E1.py
- Expected: foraging_sources = 1; computed E1.py

### Case 20: gathering food with no building and no research

- Rules: E-RES.002, E-RES.017
- Start: the resource match. The foraging probe places a foraging source on the cell (1, 0). No probe creates a building; the player 0 has no building and no research item. The worker probe creates the worker 1 of the player 0
- Action: the tick 1 is computed. The resource operation probe applies five gatherings of food by the worker 1: four at the cell (1, 0) and the fifth at the cell (5, 5), which lies outside the map. The reading probe reads the cells
- Expected: taken_1 = 10 food; computed E1.py
- Expected: taken_2 = 10 food; computed E1.py
- Expected: taken_3 = 5 food; computed E1.py
- Expected: taken_4 = 0 food; computed E1.py
- Expected: taken_5 = 0 food; computed E1.py
- Expected: forage_food_1_0 = 0 food; computed E1.py
- Expected: stock_food_player_0 = 0 food; computed E1.py

### Case 21: a gathering at the limit of a load

- Rules: E-RES.017
- Start: the resource match. The foraging probe sets `forage.food` of the cell (0, 0) to 10 food, of the cell (1, 0) to the raw value 42949672961, which is 10 food plus one smallest unit, and of the cell (2, 0) to the raw value 42949672959, which is 10 food minus one smallest unit. The worker probe creates the worker 1
- Action: the tick 1 is computed. The resource operation probe applies three gatherings of food by the worker 1, at the cells (0, 0), (1, 0) and (2, 0) in this order, and the reading probe reads the cells
- Expected: taken_1 = 10 food; computed E1.py
- Expected: forage_food_0_0 = 0 food; computed E1.py
- Expected: taken_2 = 10 food; computed E1.py
- Expected: forage_food_1_0_raw = 1; computed E1.py
- Expected: taken_3_raw = 42949672959; computed E1.py
- Expected: forage_food_2_0 = 0 food; computed E1.py

### Case 22: the gathering times at three match speeds

- Rules: E-RES.018, E-RES.019
- Start: three resource matches, with the setup values `match_speed` first, second and fourth
- Action: in each match, the tick 1 is computed, and the timer probe starts one timer from the gathering time of food and one from the gathering time of timber
- Expected: ticks_food_first = 400 ticks; computed E1.py
- Expected: ticks_timber_first = 600 ticks; computed E1.py
- Expected: ticks_food_second = 267 ticks; computed E1.py
- Expected: ticks_timber_second = 400 ticks; computed E1.py
- Expected: ticks_food_fourth = 160 ticks; computed E1.py
- Expected: ticks_timber_fourth = 240 ticks; computed E1.py

### Case 23: foraging sources whose ground changes

- Rules: E-RES.020
- Start: the resource match. The foraging probe sets `forage.food` of each of the six cells of the map to 25 food. Every cell holds the column of W-TERRAIN.006, whose surface prism lies at level 0
- Action: the operation probe of W1 applies in `step_terrain` of the tick 1, in this order: a removal of the prism of the cell (0, 0) at level 0; a removal of the prism of the cell (1, 0) at level −3; an addition of soil to the prism of the cell (2, 0) at level +1; a move of the prism of the cell (0, 1) at level 0 to the prism of the cell (1, 1) at level +1. The test reads the cells after the tick 1
- Expected: forage_food_0_0 = 0 food; computed E1.py
- Expected: forage_food_1_0 = 25 food; computed E1.py
- Expected: forage_food_2_0 = 0 food; computed E1.py
- Expected: forage_food_0_1 = 0 food; computed E1.py
- Expected: forage_food_1_1 = 0 food; computed E1.py
- Expected: forage_food_2_1 = 25 food; computed E1.py

### Case 24: the values that stop the build

- Rules: E-RES.021
- Start: one resource build with the resource test parameter file, and one resource build for each line below whose parameter file differs from the resource test parameter file in the one entry that the name of the line names, which has one of three values: -0.00000000023283064365386962890625 (one smallest unit below 0, "below_0" in the name), 0 ("0") and 0.00000000023283064365386962890625 (one smallest unit above 0, "above_0"). The entries are `worker.load.resource_amount` ("load"), `storage.granary.amount_max` ("granary_max"), `storage.lumber_mill.amount_max` ("lumber_mill_max"), `storage.quarry.amount_max` ("quarry_max"), `storage.mine.amount_max` ("mine_max"), `storage.city_center.amount_min` ("city_center_min"), `wild_source.foraging.amount` ("foraging_amount"), `wild_source.foraging.load_time` ("foraging_load_time") and `wild_source.wild_forest.load_time` ("wild_forest_load_time")
- Action: each build is made
- Expected: build_failures = 0; computed E1.py
- Expected: build_failures_with_load_below_0 = 1; computed E1.py
- Expected: build_failures_with_load_0 = 1; computed E1.py
- Expected: build_failures_with_load_above_0 = 0; computed E1.py
- Expected: build_failures_with_granary_max_below_0 = 1; computed E1.py
- Expected: build_failures_with_granary_max_0 = 0; computed E1.py
- Expected: build_failures_with_granary_max_above_0 = 0; computed E1.py
- Expected: build_failures_with_lumber_mill_max_below_0 = 1; computed E1.py
- Expected: build_failures_with_lumber_mill_max_0 = 0; computed E1.py
- Expected: build_failures_with_lumber_mill_max_above_0 = 0; computed E1.py
- Expected: build_failures_with_quarry_max_below_0 = 1; computed E1.py
- Expected: build_failures_with_quarry_max_0 = 0; computed E1.py
- Expected: build_failures_with_quarry_max_above_0 = 0; computed E1.py
- Expected: build_failures_with_mine_max_below_0 = 1; computed E1.py
- Expected: build_failures_with_mine_max_0 = 0; computed E1.py
- Expected: build_failures_with_mine_max_above_0 = 0; computed E1.py
- Expected: build_failures_with_city_center_min_below_0 = 1; computed E1.py
- Expected: build_failures_with_city_center_min_0 = 0; computed E1.py
- Expected: build_failures_with_city_center_min_above_0 = 0; computed E1.py
- Expected: build_failures_with_foraging_amount_below_0 = 1; computed E1.py
- Expected: build_failures_with_foraging_amount_0 = 0; computed E1.py
- Expected: build_failures_with_foraging_amount_above_0 = 0; computed E1.py
- Expected: build_failures_with_foraging_load_time_below_0 = 1; computed E1.py
- Expected: build_failures_with_foraging_load_time_0 = 0; computed E1.py
- Expected: build_failures_with_foraging_load_time_above_0 = 0; computed E1.py
- Expected: build_failures_with_wild_forest_load_time_below_0 = 1; computed E1.py
- Expected: build_failures_with_wild_forest_load_time_0 = 0; computed E1.py
- Expected: build_failures_with_wild_forest_load_time_above_0 = 0; computed E1.py

## 10. Questions for the owner

- Q-E1-001
- Q-E1-002 (written for the recommended option)
- Q-E1-003 (written for the recommended option)
- Q-E1-004
- Q-E1-005 (written for the recommended option)
- Q-E1-006 (written for the recommended option)
- Q-E1-007
- Q-E1-008
- Q-E1-009
- Q-E1-010 (written for the recommended option)

## 11. Choices of the specification

| Choice | Rule | Why a player cannot see or use the difference |
|---|---|---|
| Of several drop-off buildings with the same drop-off time, the one with the smallest identifier is the drop-off target | E-RES.011 | The fastest routes to the two buildings take the same time, so the trip of the worker takes the same time and the load enters the stock of the same player either way; a player cannot order which of two equal buildings a worker prefers |
| A payment takes the resources of its list in the order food, timber, stone, metal | E-RES.013 | Each resource is taken from the entries of that resource only, and the payment is covered before any amount is taken, so the order changes no amount |
| The stock and the storage of a player, the fullness of its storage and the drop-off target are computed each time a rule reads them and are not stored | E-RES.008, E-RES.009, E-RES.011 | A stored value would hold the same number as the computed one, because each follows from `storage.stock`, the buildings and the routes alone |
| A room below 0 is replaced by 0 | E-RES.007 | A delivery never raises an amount above the storage maximum (E-RES.012), so no rule of a match makes a room below 0; such a stock exists only in a state that a probe of a test or a restored byte sequence (N-FFI.009) sets, and the rule keeps two programs equal there |
| A gathering at a cell without food or outside the map takes the amount 0 and changes nothing | E-RES.017 | The rules of `U3-workers-unit-behaviour.md` send a worker to gather at a foraging source, a cell of the map whose food is above 0; the rule only keeps two programs equal when a rule names another cell |
| Match setup gives every cell the food 0 before the rules of map generation place the foraging sources | E-RES.015 | In every match the rules of `W7-map-generation.md` follow in act (h) of F-SETUP.002 and place the foraging sources; a player sees only the generated map |
| The build stops for a load of 0 or below 0, for a storage maximum, a bare minimum or an amount of a foraging source below 0, and for a gathering time below 0 | E-RES.021 | A failed build never reaches a player. A value of a changed set reaches only a match without a human player (F-PARAM.008), and match setup rejects such a setup (F-PARAM.007) |

## 12. Change history

- Version 1, 2026-12-11: first version, task `PP3-05a`.
- Version 2, 2026-12-12: step a of task `HX-13`, for the decision that a route is a fastest route (`docs/decisions/2026-12-12-hex-switch.md`, section 6) and for the term prism (section 2 of the same decision). E-RES.011 states the drop-off time, the time of the fastest route, in place of the drop-off distance, the length of the shortest route; the route probe of section 9 gives drop-off times in ticks; the row of section 11 for E-RES.011 follows. Two coverage rows of §8.1 and case 23 say prism in place of cube. No expected number changed.
