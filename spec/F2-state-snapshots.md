# F2 World state, snapshots and replay

## 1. Header

- Systems: `F-STATE`, `F-SNAP`
- GDD sections: §15.2, §15.3, §15.6, §19.4, §19.5
- Needs: F1-numbers-time-jobs.md
- Status: reviewed
- Version: 12

## 2. Function

The server holds the whole world of a match as one world state with two parts. The reversible state is everything that a rewind sets back: terrain, water, buildings, units, resources, what each player has seen, and the state of the random generator. The ledger is what a rewind does not set back, such as the crystals that were spent and the rewind seconds that each player has used. During a match the server saves a snapshot of the reversible state at fixed intervals and keeps every command of the players. When a player rewinds, the server restores the last snapshot before the chosen moment and applies the kept commands again up to that moment, so that every player sees the world exactly as it was then. A player sees none of the storing: the player sees that the world after a rewind is the earlier world, and that what was paid for the rewind stays paid.

## 3. Coverage of the GDD

| GDD section | Sentence | Stated by |
|---|---|---|
| §15.2 | Rewind affects the shared world, not only the player initiating it. | F-SNAP.011, F-SNAP.016 |
| §15.2 | Reversible world state includes: | Explanation: introduces the list of 24 items that follows; F-STATE.004 states the list |
| §15.2 | Tower construction and destruction. | F-STATE.004 |
| §15.2 | Wall construction and destruction. | F-STATE.004 |
| §15.2 | Excavation. | F-STATE.004 |
| §15.2 | Soil deposition and rubble records. | F-STATE.004 |
| §15.2 | Building damage. | F-STATE.004 |
| §15.2 | Structural collapse. | F-STATE.004 |
| §15.2 | Unit positions. | F-STATE.004 |
| §15.2 | Unit hit points. | F-STATE.004 |
| §15.2 | Worker assignments, and the amounts delivered that the automatic assignment counts | F-STATE.004 |
| §15.2 | Ordinary resource inventories. | F-STATE.004 |
| §15.2 | Spy identities and conversions. | F-STATE.004 |
| §15.2 | Water movement and flooding. | F-STATE.004 |
| §15.2 | Channel states. | F-STATE.004 |
| §15.2 | Sluice gate states and held water. | F-STATE.004 |
| §15.2 | Gate open or closed states. | F-STATE.004 |
| §15.2 | Ladder positions and stacks, climbing units, and structure hit points. | F-STATE.004 |
| §15.2 | Units in the middle of merging, and mutants with their path | F-STATE.004 |
| §15.2 | City centers, time towers and the crystals in their ruins, zones | F-STATE.004 |
| §15.2 | The cooperation levels that the players chose, and surrenders (§5.8). | F-STATE.004 |
| §15.2 | Trade carriers, their loads, trade offers, and the rights, price | F-STATE.004 |
| §15.2 | Building conversion. | F-STATE.004 |
| §15.2 | Glider positions and flight states. | F-STATE.004 |
| §15.2 | Glider building. | F-STATE.004 |
| §15.2 | Other reversible simulation changes. | F-STATE.004 |
| §15.2 | Each player's map state (the black, fog, and visible states | F-STATE.004, F-SNAP.016 |
| §15.2 | Players keep only what they remember themselves. | Explanation: follows from F-STATE.004 and F-SNAP.011; no state value holds what a person remembers |
| §15.2 | Every player must see the same restored world. | F-SNAP.011, F-SNAP.016 |
| §15.3 | Time Crystal expenditure is recorded outside the reversible world state, | F-STATE.001, F-STATE.005 |
| §15.3 | Otherwise, rewinding could restore the crystals used to initiate the | Explanation: gives the reason for F-STATE.005 and F-SNAP.017 |
| §15.3 | The crystal expenditure ledger must persist across rewinds within the | F-SNAP.015, F-SNAP.017 |
| §15.3 | Crystals a mutant eats (§10.10) count as spent, except that | Other file: `T1-crystals-rewind.md` states what a rewind does to the crystals that a mutant ate |
| §15.6 | The server resolves every rewind by restoring a snapshot and | F-SNAP.009, F-SNAP.011, F-SNAP.014 |
| §15.6 | Clients never restore their own world state. | Other file: `N2-player-views.md` states that a client holds views and no world state |
| §15.6 | Every system's state must be part of the reversible state | F-STATE.002, F-STATE.003, F-STATE.015, F-STATE.018 |
| §19.4 | The simulation advances in fixed steps called ticks, 20 per second | Other file: `F1-numbers-time-jobs.md` states the ticks as F-TICK.001, F-TICK.002 and F-TICK.035 |
| §19.4 | Every timer, speed and rate in this document converts to whole | Other file: `F1-numbers-time-jobs.md` states the conversions as F-TICK.003, F-TICK.004 and F-TICK.032 |
| §19.4 | Godot draws at the display's frame rate and places each object | Other file: `V3-units-buildings-look.md` states how a unit is drawn between two ticks |
| §19.4 | The same starting state and the same commands always produce the | Other file: `F1-numbers-time-jobs.md` states determinism as F-TICK.031 |
| §19.4 | Determinism is required for three things: a rewind restores a snapshot | Explanation: gives the reason for F-TICK.031; F-SNAP.016 states what a rewind needs from it |
| §19.4 | The simulation achieves determinism with four rules: | Explanation: introduces the list of four items that follows |
| §19.4 | No floating-point numbers in the rules. | Other file: `F1-numbers-time-jobs.md` states it as F-FIX.001 |
| §19.4 | Floating-point results can differ between processors and compiler settings. | Explanation: gives the reason for F-FIX.001 |
| §19.4 | The simulation uses fixed-point numbers: integers that count fixed fractions | Other file: `F1-numbers-time-jobs.md` states the fixed-point numbers as F-FIX.001 to F-FIX.010 and F-FIX.018 to F-FIX.022 |
| §19.4 | Functions such as the exponentials in tower cost (§4.2), market prices | Other file: `F1-numbers-time-jobs.md` states the routines as F-FIX.011 to F-FIX.016 |
| §19.4 | Godot converts positions to floating point only for drawing, and applies | Other file: `V2-terrain-water-drawing.md` states the ratio of level height to cell width in drawing |
| §19.4 | Ordered collections only. | F-STATE.007, F-STATE.008 |
| §19.4 | The rules iterate over lists and ordered maps, never over hash | F-STATE.007, F-STATE.008, F-STATE.009, F-STATE.010, F-STATE.011, F-STATE.012, F-STATE.013, F-STATE.014, F-STATE.016 |
| §19.4 | Commands are stamped with a tick. | Other file: `F1-numbers-time-jobs.md` states the stamp as F-TICK.005, F-TICK.007 and F-TICK.033 |
| §19.4 | The server applies each command at the start of its tick, | Other file: `F1-numbers-time-jobs.md` states the order as F-TICK.008 and F-TICK.010 |
| §19.4 | The first player changes with every tick: in tick \(n\) | Other file: `F1-numbers-time-jobs.md` states the first player of a tick as F-TICK.008 |
| §19.4 | Simultaneous rewind requests (§15.4) follow from this rule. | Other file: `T1-crystals-rewind.md` states how rewind requests of one tick resolve |
| §19.4 | Parallel jobs write separate data. | Other file: `F1-numbers-time-jobs.md` states it as F-JOBS.003 |
| §19.4 | A job — for example the water flow of one map region | Other file: `F1-numbers-time-jobs.md` states the jobs as F-JOBS.001, F-JOBS.002, F-JOBS.003, F-JOBS.006 and F-JOBS.007 |
| §19.4 | No job reads what another job of the same rule writes. | Other file: `F1-numbers-time-jobs.md` states it as F-JOBS.003 |
| §19.4 | The results merge in a fixed order. | Other file: `F1-numbers-time-jobs.md` states the merge as F-JOBS.004 |
| §19.4 | The outcome is therefore the same with 1 thread or 16, | Other file: `F1-numbers-time-jobs.md` states it as F-JOBS.005 |
| §19.4 | The server must step the simulation at least 20 times faster | Other file: `F1-numbers-time-jobs.md` states the speed requirement as F-TICK.030 |
| §19.4 | A rewind does not need this speed, because its replay is | Other file: `N1-protocol-server-bridge.md` states the real time in which the server computes a replayed tick |
| §19.4 | The requirement stays as the measure by which the largest map | Other file: `F1-numbers-time-jobs.md` states the requirement as F-TICK.030, for the recommended option of Q-A1-002 |
| §19.4 | Water flow and terrain settling may update every few ticks instead | Other file: `F1-numbers-time-jobs.md` states the update ticks as F-TICK.027 and F-TICK.028 |
| §19.4 | The interval is 4 ticks, which gives 5 updates per second | Other file: `F1-numbers-time-jobs.md` states the update ticks as F-TICK.027 |
| §19.4 | Soil sliding (§6.3) is terrain settling: slides are processed only in | Other file: `F1-numbers-time-jobs.md` states the soil slides of an update tick as F-TICK.029 |
| §19.4 | The number is 500 (provisional), which is 2,500 slides per second | Other file: `F1-numbers-time-jobs.md` states the limit as F-TICK.029 |
| §19.5 | The world state is split into two parts: | F-STATE.001 |
| §19.5 | Reversible state: everything §15.2 lists, including each player's map state | F-STATE.004 |
| §19.5 | Ledger: what a rewind must not undo — the crystal expenditure | F-STATE.005, F-STATE.017 |
| §19.5 | The ledger is stored apart from the reversible state and only | F-STATE.001, F-STATE.005, F-SNAP.015, F-SNAP.017 |
| §19.5 | The server keeps every command the players gave, stamped with its | F-SNAP.013, F-SNAP.019 |
| §19.5 | It saves a snapshot of the reversible state every 10 s | F-SNAP.001, F-SNAP.004, F-SNAP.005, F-SNAP.006, F-SNAP.007, F-SNAP.008 |
| §19.5 | Each snapshot stores only what changed since the previous one. | F-SNAP.002, F-SNAP.003, F-SNAP.023, F-SNAP.024 |
| §19.5 | To rewind to tick \(t\), the server restores the last snapshot | F-SNAP.009, F-SNAP.010, F-SNAP.011, F-SNAP.014, F-SNAP.016, F-SNAP.018, F-SNAP.020 |
| §19.5 | Commands after \(t\) are discarded, because the players act again | F-SNAP.012, F-SNAP.013, F-SNAP.019, F-SNAP.021 |
| §19.5 | A discarded command is never applied again. | F-SNAP.013, F-SNAP.019 |
| §19.5 | The server keeps it in a separate list, together with a | F-SNAP.018, F-SNAP.019 |
| §19.5 | A match recording can therefore show the match with its rewinds. | Other file: `A3-saving-recordings-spectators.md` states what a match recording holds |
| §19.5 | A command that a player gave before its game showed the | F-SNAP.020, F-SNAP.021 |
| §19.5 | One rewind goes back at most 10 minutes from the moment | F-SNAP.007, F-SNAP.008, F-SNAP.010 |
| §19.5 | Rewinds of several players that follow each other go back at | F-SNAP.007, F-SNAP.010 |
| §19.5 | A rewind replays at most 10 s of game time. | F-SNAP.004, F-SNAP.011, F-SNAP.014 |
| §19.5 | The server computes the replayed ticks at the speed of play, | F-SNAP.014, F-SNAP.022 |
| §19.5 | During the shown replay the server rejects every command of a | F-SNAP.020, F-SNAP.021 |
| §19.5 | A server that runs without clients, in a test or in | Other file: `N1-protocol-server-bridge.md` states the server that is started without clients |
| §19.5 | Consequence: rewind needs no separate undo code in each system. | Explanation: follows from F-SNAP.011 and F-SNAP.014, which restore and replay without a rule of another file |
| §19.5 | Every system is rewindable as long as its state is part | F-STATE.002, F-STATE.003, F-STATE.006, F-STATE.015, F-STATE.018, F-SNAP.016 |

## 4. State

| Name | Type | Unit | Range | Start | Kind |
|---|---|---|---|---|---|
| `state.next_identifier` | whole number (F-FIX.001), one for the match | none | 1 to the largest whole number | 1 | reversible |
| `snapshot.stored` | list of snapshots in ascending order of their tick numbers; the first is a full snapshot (F-SNAP.001) and every other a difference snapshot (F-SNAP.002) | none | 1 snapshot or more | the list with the one full snapshot of the tick number 0, set by F-SNAP.005 | ledger |
| `snapshot.rewind_pending` | true or false: true from the moment at which a rule orders a rewind, in `step_commands`, to the moment at which F-SNAP.009 reads it. The rule that orders a rewind is a rule of `T1-crystals-rewind.md`; no rule of this file sets the value to true | none | true or false | false | ledger |
| `snapshot.rewind_target` | whole number (F-FIX.001): the tick number to which the pending rewind goes. The rule that orders a rewind sets it | ticks | the smallest whole number to the largest whole number | 0 | ledger |
| `snapshot.replaying` | true or false | none | true or false | false | ledger |
| `snapshot.rewinds` | list of pairs of whole numbers, in the order in which the rewinds were carried out: the value of `sim.tick` before the rewind, and the tick number to which the rewind went (F-SNAP.018) | ticks | 0 pairs or more | the empty list | ledger |
| `snapshot.discarded_commands` | list of commands, each with its stamp, its player number, its arrival number and a rewind number, in the order in which F-SNAP.019 added them | none | 0 commands or more | the empty list | ledger |

## 5. Rules

### F-STATE.001

Every state value belongs to exactly one of two parts of the world state. The mark that the value has in the section "State" of the rule file that lists it decides the part, and nothing else decides it: the reversible state holds every state value that has the mark "reversible", and the ledger holds every state value that has the mark "ledger". The server stores the two parts apart: a snapshot holds no value of the ledger (F-SNAP.001, F-SNAP.002), and the restoring of a snapshot changes no value of the ledger (F-SNAP.011).

Origin: GDD §19.5

### F-STATE.002

The program holds a state registry: one entry for each value that the simulation keeps from one tick to the next, with the name of the value, its part, which is the reversible state or the ledger, and the kind of its owner (F-SNAP.001). The build reads the table of the section "State" of every rule file in the directory `spec` of the repository, and from each row of these tables the cell "Name" and the cell "Kind". The build fails and produces no program if an entry of the state registry has a name that no row holds, or a part that differs from the mark of the row of that name. A row whose name has no entry in the state registry does not stop the build: the program then keeps no value of that name.

Origin: GDD §15.6

### F-STATE.003

The simulation keeps a value from one tick to the next only as a state value that has an entry in the state registry (F-STATE.002); the ticks of this sentence are the ticks that are not replayed ticks (F-SNAP.014). A changeable value that is no state value lives only within one span. A span starts at the moment at which `step_commands` of a tick that is not a replayed tick starts. It ends after `step_snapshot` of that tick and after the reading of F-SNAP.009, at the moment at which the server has received or rejected the last command that waited (F-TICK.034, F-SNAP.021), or at once if no command waited; a rewind that F-SNAP.009 carries out after that tick, with its replayed ticks, lies within the span. The program creates such a value within the span and holds none when the span ends. A rule receives, when it is evaluated, the state values that its declaration names (F-STATE.015), the parameters, and the values of this kind that its statement names: the events of the event list of the tick (F-STATE.018) for a rule that receives events, and for a rule of a rewind the values that the rules of a rewind state (F-SNAP.009 to F-SNAP.021). A rule receives nothing else that outlives its evaluation. The build fails and produces no program if the source text of the simulation declares, outside the world state, a changeable value that lives as long as the program: a changeable value that is declared outside every function.

Origin: GDD §15.6

### F-STATE.018

An event that a rule reports to another system is held in the event list of the tick. The event list of the tick is a list (F-STATE.007) that is no state value: no section "State" lists it, the state registry has no entry for it, and no snapshot holds it. It is empty at the moment at which `step_commands` of a tick starts. A rule that reports an event to another system adds the event to the end of the list. A rule whose statement says that it receives an event receives, when it is evaluated, every event of that name that the list holds and that was reported to the system of the rule, in the order of the list; the receiving removes no event from the list. At the moment at which `step_snapshot` of the tick has ended, the program removes every event from the list: no event is kept from one tick to the next, and an event that no rule received in the tick of its report is received by no rule. This holds in a replayed tick as in every other tick (F-SNAP.022).

Origin: GDD §15.6

### F-STATE.004

The mark decides the part of a state value (F-STATE.001). The state values of the kinds (a) to (y) carry the mark "reversible", so that the reversible state holds them and a rewind restores them. (a) Tower construction and destruction. (b) Wall construction and destruction. (c) Excavation. (d) Soil deposition and rubble records. (e) Building damage. (f) Structural collapse. (g) Unit positions. (h) Unit hit points. (i) Worker assignments, and the amounts delivered that the automatic assignment counts. (j) Ordinary resource inventories. (k) Spy identities and conversions. (l) Water movement and flooding. (m) Channel states. (n) Sluice gate states and held water. (o) Gate open or closed states. (p) Ladder positions and stacks, climbing units and structure hit points. (q) Units in the middle of merging, and mutants with their path state. (r) City centers, time towers and the crystals in their ruins, zones of control and elimination countdowns. (s) The cooperation levels that the players chose, and surrenders. (t) Trade carriers, their loads, trade offers, and the rights, price factors, saved amounts and locks of trade embargoes. (u) Building conversion. (v) Glider positions and flight states. (w) Glider building. (x) The map state of each player and the intelligence count of each player. (y) `sim.tick`, `random.state` and `state.next_identifier`. The reversible state also holds (z): every other state value that carries the mark "reversible". The build fails and produces no program if the state registry places `sim.tick`, `random.state` or `state.next_identifier` in the ledger. This check reads the state registry and no row: the build fails also where the row of that name (F-STATE.002) carries the mark "ledger" and the entry agrees with it.

Origin: GDD §15.2

### F-STATE.005

The mark decides the part of a state value (F-STATE.001). The state values of the kinds (a) to (g) carry the mark "ledger", so that the ledger holds them. (a) The crystal expenditure ledger. (b) The rewind seconds that each player has used. (c) The pauses that each player has used, the running pause with its player, the pause queue, and for each player the value `match.departed` of F-SETUP.045, which tells that the connection of the client of a player who had surrendered has ended. (d) The match clock. (e) The time-worm window. (f) `command.stored` and `command.arrival_count`. (g) `snapshot.stored`, `snapshot.rewind_pending`, `snapshot.rewind_target` and `snapshot.replaying`. The values of the kinds (f) and (g) are the bookkeeping with which the server carries out a rewind: no snapshot holds them, no rewind restores one of them from a snapshot, and F-SNAP.017 lists those that a rewind changes. The sentence of §19.5 that the ledger only moves forward holds for the kinds (a) to (e): a rewind changes no value of these kinds (F-SNAP.015, F-SNAP.017). The build fails and produces no program if the state registry places `command.stored`, `command.arrival_count` or a value of the kind (g) in the reversible state. This check reads the state registry and no row: the build fails also where the row of that name (F-STATE.002) carries the mark "reversible" and the entry agrees with it.

Origin: GDD §19.5

### F-STATE.006

A rule that is evaluated in a step of a tick and that changes a value of the reversible state reads no value of the ledger. One reading is excepted: F-TICK.008 and the rules of a command (F-TICK.010) read `command.stored`, and they read in it only the commands whose stamp equals the tick number of the tick. A rule that changes values of the ledger only is allowed to read values of both parts. The build fails and produces no program if the declaration (F-STATE.015) of a rule that is evaluated in a step of a tick names a value of the reversible state for changing and a value of the ledger for reading; `command.stored` in the declaration of F-TICK.008 and of a rule of a command is the one value of the ledger for which the build does not fail. This rule does not hold for a rule that is evaluated outside a step: F-SNAP.005 and the rules of a rewind (F-SNAP.009) are such rules, and each of them states which values of the two parts it reads and changes.

Origin: GDD §19.5

### F-STATE.015

Each rule that the program holds carries a declaration: the names of the state values that the rule reads, and the names of the state values that it changes. When a rule is evaluated, the program gives it the values that its declaration names for reading, and it accepts from it changes of the values that its declaration names for changing. A rule has no other way to reach a state value. The build fails and produces no program if a rule reads a state value that its declaration does not name for reading, or changes a state value that its declaration does not name for changing.

Origin: GDD §19.5

### F-STATE.007

The world state holds every collection as a list or as an ordered map. A list keeps its entries in the order in which they were added, and a rule that walks a list goes from its first entry to its last. An ordered map holds one entry for each key, and a rule that walks an ordered map goes through the entries in ascending order of their keys. A key is a whole number, or a row of whole numbers of one fixed length; two rows are compared by their first numbers, and where these are equal by the next numbers in turn. Whole numbers are compared as signed numbers: a number below 0 stands before 0 and before every number above 0.

Origin: GDD §19.4

### F-STATE.016

A walk of a list, of an ordered map, of the cells (F-STATE.009), of things (F-STATE.011) or of players (F-STATE.014) goes through the entries that the collection holds at the moment at which the walk starts, in the order that the rule of that collection states. An entry that is removed during the walk, before the walk has reached it, is left out. An entry that is added during the walk is not reached by that walk.

Origin: GDD §19.4

### F-STATE.008

The simulation holds no hash map, and no other collection in which the order of walking depends on anything but the entries and the order in which they were added. The build fails and produces no program if the source text of the simulation names a type of the list of rejected collection types, for a value of the world state or for any other value of the simulation. `A1-automated-build.md` states that list and the check of the build.

Origin: GDD §19.4

### F-STATE.009

A cell is identified by its column number and its row number, the whole numbers that F-JOBS.002 states. A state value that exists once for each cell is held in ascending row number and, within one row, in ascending column number. A rule that acts on several cells in one evaluation and whose statement states no other order acts on them in this order. For the jobs of a parallel rule, F-JOBS.003 and F-JOBS.004 state the order.

Origin: GDD §19.4

### F-STATE.010

When a rule creates a thing, in a step of a tick or in match setup, the thing receives the value of `state.next_identifier` as its identifier, the state entries (F-SNAP.001) whose owner is the thing are added to the reversible state with the values that the rule states, and `state.next_identifier` then rises by 1. Every thing has at least one state entry of the reversible state, and the thing exists from this moment until a rule removes it (F-STATE.012). A rule that creates several things in one evaluation creates them one after another, in the order that its statement states. If `state.next_identifier` equals the largest whole number, the thing is not created: the creating adds no state entry and changes no state value, and every other part of the rule that creates is evaluated. A job of a parallel rule creates no thing (F-JOBS.003); a parallel rule creates a thing only when it applies a report (F-JOBS.007).

Origin: GDD §19.4

### F-STATE.011

The things of one kind are held in an ordered map whose key is the identifier (F-STATE.007). A rule that acts on several things in one evaluation and whose statement states no other order acts on them in ascending order of their identifiers. This holds also where a list or another collection names the things: the rule acts on the named things in ascending order of their identifiers and not in the order of that collection, unless its statement says that it acts in the order of the collection.

Origin: GDD §19.4

### F-STATE.014

A rule that acts on several players in one evaluation and whose statement states no other order acts on them in ascending order of their player numbers, also where a list or another collection names the players. F-TICK.008 states another order for the commands of one tick, and that order holds for them.

Origin: GDD §19.4

### F-STATE.012

When a rule removes a thing, every state entry (F-SNAP.001) whose owner is the thing leaves the reversible state, the thing no longer exists, and `state.next_identifier` does not change. A state value of another owner that holds the identifier of the removed thing keeps its value. The removal changes no value of the ledger, because no value of the ledger has a thing as its owner (F-STATE.017).

Origin: GDD §19.4

### F-STATE.013

A rule that reads an identifier, in a state value of the reversible state, in a value of the ledger or in an argument of a command, finds the thing that has this identifier at the moment at which the rule is evaluated, if the reversible state holds a state entry whose owner is that thing. If the reversible state holds no such state entry, the rule finds no thing. After a rewind, an identifier that was read from a value of the ledger or from a command can belong to a thing that was created after the rewind (F-STATE.010); the rule finds that thing.

Origin: GDD §19.4

### F-STATE.017

The owner (F-SNAP.001) of a state value of the ledger is the match, one player or one cell, and never a thing. The build fails and produces no program if the state registry holds an entry whose part is the ledger and whose owner is a thing.

Origin: GDD §19.5

### F-SNAP.001

A state entry is one state value of one owner. The owner is what the value exists once for: the match, one player, one cell or one thing. A state value that is a collection is one state entry as a whole. A full snapshot holds a tick number and every state entry of the reversible state, each with its name, its owner and its value, as they are at the moment at which the snapshot is saved, in the order of F-SNAP.023. A full snapshot holds no value of the ledger.

Origin: GDD §19.5

### F-SNAP.023

The key of a state entry is a row of whole numbers of one fixed length (F-STATE.007). Its first number is the position of the name of the state entry among the names of the state registry in ascending order, counted from 0; two names are compared character by character by character code, and a name that is the start of a longer name stands before it. Two numbers of the owner follow: for the match, 0 and 0; for a player, the player number and 0; for a cell, the row number and the column number; for a thing, the identifier and 0. A snapshot holds its state entries, and the entries of each of its lists, in ascending order of their keys.

Origin: GDD §19.5

### F-SNAP.024

Two values of one state entry are compared in this way. Two values that are no collections are equal if they are the same in every bit. Two lists are equal if they hold the same count of entries and if, walked as F-STATE.007 states, the entry at each position of one is the same in every bit as the entry at that position of the other. Two ordered maps are equal if they hold the same count of entries and if, walked as F-STATE.007 states, the entry at each position of one has the same key and is the same in every bit as the entry at that position of the other. The order in which the entries of an ordered map were added does not enter the comparison. In every other case the two values are not equal.

Origin: GDD §19.5

### F-SNAP.002

A difference snapshot holds a tick number and two lists. Both are formed at the moment at which the snapshot is saved, by comparing the reversible state with the state (F-SNAP.003) of the snapshot that stands last in `snapshot.stored` at that moment. (a) The first list holds every state entry of the reversible state that the compared state lacks, and every state entry of the reversible state whose value is not equal (F-SNAP.024) to its value in the compared state, each with its name, its owner and its value. (b) The second list holds the name and the owner of every state entry of the compared state that the reversible state lacks. Each list stands in the order of F-SNAP.023. A state entry that has equal values (F-SNAP.024) in both states stands in neither list, also when a rule changed it between the two moments. A difference snapshot holds no value of the ledger.

Origin: GDD §19.5

### F-SNAP.003

The state of a snapshot of `snapshot.stored` is an ordered map of state entries whose key is the key of F-SNAP.023. The state of a full snapshot is the state entries that it holds. The state of a difference snapshot is the state of the snapshot directly before it in the list, changed in two ways: each state entry of its list (a) (F-SNAP.002) replaces the state entry of the same name and owner, or is added where the state has none; and each state entry that its list (b) names is removed.

Origin: GDD §19.5

### F-SNAP.004

The snapshot interval in ticks is param:snapshot.save.interval, converted to ticks by part (a) of F-TICK.003. The tick with the tick number n is a snapshot tick if the remainder of n divided by the snapshot interval in ticks is 0 (F-FIX.008).

Origin: GDD §19.5

### F-SNAP.005

As the last act of match setup, which `F3-parameters-match-setup.md` states, and before the first tick is computed, the server sets `snapshot.stored` to the list that holds one full snapshot (F-SNAP.001) with the tick number 0.

Origin: GDD §19.5

### F-SNAP.006

In `step_snapshot` of a snapshot tick (F-SNAP.004), the server adds a difference snapshot (F-SNAP.002) to the end of `snapshot.stored`. Its tick number is `sim.tick`, which in `step_snapshot` equals the tick number of the tick (F-TICK.001). In `step_snapshot` of every other tick, this rule changes no state value. `snapshot.stored` is a value of the ledger, so F-SNAP.015 leaves out the adding in a replayed tick.

Origin: GDD §19.5

### F-SNAP.007

This rule follows F-SNAP.006 in `step_snapshot`. When F-SNAP.006 has added a snapshot, the server removes from `snapshot.stored` every snapshot for which the snapshot directly after it in the list has a tick number that is not above `sim.tick` minus the kept ticks. The kept ticks are param:snapshot.keep.window_time, converted to ticks by part (a) of F-TICK.003, multiplied by the count of players that F-TICK.008 states; the product and the difference are limited as F-FIX.018 states. Before the removal, the first snapshot that stays becomes a full snapshot that holds its state (F-SNAP.003), so that the state of every snapshot that stays is the same before and after the removal. In a tick in which F-SNAP.006 adds no snapshot, this rule changes no state value.

Origin: GDD §19.5

### F-SNAP.008

The build fails and produces no program in each of two cases. (a) The snapshot interval in ticks (F-SNAP.004) is below 1. (b) param:snapshot.keep.window_time, converted to ticks by part (a) of F-TICK.003, is below param:rewind.player.allowance_time, converted to ticks in the same way.

Origin: GDD §19.5

### F-SNAP.009

After `step_snapshot` of a tick that is not a replayed tick has ended, the server first makes the reading of the pause that F-SETUP.028 states. When that reading has found no pause, or when the pause that it found and every queued pause have ended (F-SETUP.029, F-SETUP.049), the server reads `snapshot.rewind_pending`, outside a step (F-TICK.022) and before it receives a waiting command (F-TICK.034). No tick is computed between `step_snapshot` and this reading. If it is false, no state value changes. If it is true, the server sets it to false and carries out the rewind to the tick number t, where t is the value of `snapshot.rewind_target`: it evaluates F-SNAP.010, F-SNAP.018, F-SNAP.011, F-SNAP.012, F-SNAP.013, F-SNAP.019 and F-SNAP.014 in this order, each completely before the next.

Origin: GDD §15.6

### F-SNAP.010

A rewind to the tick number t is carried out only if all of these conditions hold. (a) t is not below 0. (b) t is not above `sim.tick`. (c) `sim.tick` minus t is not above param:snapshot.keep.window_time, converted to ticks by part (a) of F-TICK.003. (d) `snapshot.stored` holds a snapshot whose tick number is not above t. If one of the conditions does not hold, the rewind is not carried out and ends at once: F-SNAP.018, F-SNAP.011, F-SNAP.012, F-SNAP.013, F-SNAP.019 and F-SNAP.014 are not evaluated, and no state value changes other than `snapshot.rewind_pending`, which F-SNAP.009 has set to false.

Origin: GDD §19.5

### F-SNAP.018

When the conditions of F-SNAP.010 hold, the server adds one pair to the end of `snapshot.rewinds`: the value that `sim.tick` has before the restoring, and t. The rewind number of the rewind is the count of pairs that `snapshot.rewinds` holds after the adding.

Origin: GDD §19.5

### F-SNAP.011

The server sets the reversible state to the state (F-SNAP.003) of the last snapshot of `snapshot.stored` whose tick number is not above t: every state entry of that state receives its value, and every state entry of the reversible state that the state lacks is removed. `sim.tick` then equals the tick number of that snapshot. The rule reads `snapshot.stored` and t, and it changes no value of the ledger.

Origin: GDD §19.5

### F-SNAP.012

After F-SNAP.011, the server removes from `snapshot.stored` every snapshot whose tick number is above t. A snapshot whose tick number equals t stays.

Origin: GDD §19.5

### F-SNAP.013

After F-SNAP.012, the server removes from `command.stored` every command whose stamp is above t. The commands whose stamp is not above t stay in `command.stored` in their order. `command.arrival_count` does not change.

Origin: GDD §19.5

### F-SNAP.019

Directly after F-SNAP.013, the server adds each command that F-SNAP.013 removed, with its content, its stamp, its player number, its arrival number and the rewind number of the rewind (F-SNAP.018), to the end of `snapshot.discarded_commands`, in the order that the removed commands had in `command.stored`. No rule applies a command of `snapshot.discarded_commands`.

Origin: GDD §19.5

### F-SNAP.014

After F-SNAP.019, the server sets `snapshot.replaying` to true and computes, one after another, the ticks with the tick numbers from `sim.tick` plus 1 to t, each with the steps of F-TICK.009; each of these ticks is a replayed tick. In `step_commands` of a replayed tick, F-TICK.008 applies the commands of `command.stored` whose stamp equals the tick number. When `sim.tick` equals t, the server sets `snapshot.replaying` to false, and the rewind has ended. If `sim.tick` equals t directly after F-SNAP.011, no tick is replayed. The shown replay of a rewind is the time from the start of its first replayed tick to the end of its last replayed tick; a rewind without a replayed tick has no shown replay.

Origin: GDD §19.5
Question: Q-F2-005

### F-SNAP.020

From the moment at which F-SNAP.009 reads `snapshot.rewind_pending` as true to the moment at which the rewind has ended (F-SNAP.010, F-SNAP.014), the server receives no command: not while a replayed tick is computed, not between two replayed ticks, and not while F-SNAP.010 to F-SNAP.013 and F-SNAP.019 are evaluated. A command that reaches the server in this time, from the client of a player or from a match recording, waits behind the commands that reached the server while the tick before the rewind was computed (F-TICK.034), in the order in which the commands reached the server. For this time, this rule holds in place of the sentence of F-TICK.034 that the server receives a command between two ticks. One command does not wait: a command `pause` that reaches the server from the client of a player during the shown replay (F-SNAP.014) is handled as F-SETUP.047 states.

Origin: GDD §19.5
Question: Q-F3-015

### F-SNAP.021

When a rewind has ended, the server takes the waiting commands (F-TICK.034, F-SNAP.020) one after another, in the order in which they reached the server. (a) If the rewind was carried out (F-SNAP.010), the server rejects each waiting command of the client of a player: it does not add the command to `command.stored`, `command.arrival_count` does not change, the simulation does not apply the command, and no state value changes. (b) If the rewind was not carried out, the server receives each waiting command of the client of a player as F-TICK.033, F-TICK.006 and F-TICK.005 state. (c) In both cases the server receives each waiting command of a match recording as F-TICK.007 states, with the value that `sim.tick` has after the rewind has ended.

Origin: GDD §19.5

### F-SNAP.015

In a replayed tick, which is a tick that is computed while `snapshot.replaying` is true, no value of the ledger changes: the program leaves out every change that a rule makes to a value of the ledger, and every other part of the rule is evaluated. The rule whose change is left out does not read `snapshot.replaying`; the program leaves the change out when it accepts the changes of the rule (F-STATE.015).

Origin: GDD §15.3

### F-SNAP.022

In a replayed tick, an event that a rule reports to another system is reported, held and received as in every other tick (F-STATE.018), and an event that a rule reports to the view is reported as in every other tick: the view of each player that the rule names receives it. `N1-protocol-server-bridge.md` states when the server sends the views and the events of a replayed tick to the clients, and the real time in which it computes a replayed tick.

Origin: GDD §19.5
Question: Q-F2-005

### F-SNAP.016

When a rewind to the tick number t has been carried out, `sim.tick` equals t, and the reversible state holds exactly the state entries that it held directly after `step_snapshot` of the tick with the tick number t had ended, the last time that this tick was computed before the rewind, each with the same value in every bit. For t equal to 0, this is the reversible state at the end of match setup.

Origin: GDD §19.5

### F-SNAP.017

A rewind changes these values of the ledger and no other: `snapshot.rewind_pending` (F-SNAP.009), `snapshot.rewinds` (F-SNAP.018), `snapshot.stored` (F-SNAP.012), `command.stored` (F-SNAP.013), `snapshot.discarded_commands` (F-SNAP.019), and `snapshot.replaying`, which is false before the rewind and after it (F-SNAP.014). Every other value of the ledger has, at the moment at which the rewind has ended, the value that it had before the rewind.

Origin: GDD §15.3

## 6. Parameters

- param:snapshot.save.interval
- param:snapshot.keep.window_time
- param:rewind.player.allowance_time

## 7. Commands and events

This file has no command and no event.

## 8. Interactions

| Rule | Kind | Other rule | State value |
|---|---|---|---|
| F-SNAP.006 | reads | F-TICK.001 | `sim.tick` |
| F-SNAP.007 | reads | F-TICK.001 | `sim.tick` |
| F-SNAP.010 | reads | F-TICK.001 | `sim.tick` |
| F-SNAP.018 | reads | F-TICK.001 | `sim.tick` |
| F-SNAP.014 | reads | F-TICK.001 | `sim.tick` |
| F-SNAP.011 | changes | F-TICK.001 | `sim.tick` |
| F-SNAP.011 | changes | F-TICK.024 | `random.state` |
| F-SNAP.013 | changes | F-TICK.005 | `command.stored` |
| F-SNAP.019 | reads | F-TICK.005 | `command.stored` |
| F-STATE.010 | is read by | A-CI.017 | `state.next_identifier` |
| F-SNAP.006 | is read by | A-CI.017 | `snapshot.stored` |
| F-SNAP.009 | is read by | A-CI.017 | `snapshot.rewind_pending` |
| F-SNAP.009 | is read by | A-CI.017 | `snapshot.rewind_target` |
| F-SNAP.014 | is read by | A-CI.017 | `snapshot.replaying` |
| F-SNAP.018 | is read by | A-CI.017 | `snapshot.rewinds` |
| F-SNAP.019 | is read by | A-CI.017 | `snapshot.discarded_commands` |
| F-SNAP.007 | reads | F-SETUP.006 | `setup.player_count` |
| F-STATE.010 | is changed by | F-SETUP.035 | `state.next_identifier` |
| F-SNAP.009 | is changed by | F-SETUP.035 | `snapshot.rewind_pending` |
| F-SNAP.009 | is changed by | F-SETUP.035 | `snapshot.rewind_target` |
| F-SNAP.014 | is changed by | F-SETUP.035 | `snapshot.replaying` |
| F-SNAP.018 | is changed by | F-SETUP.035 | `snapshot.rewinds` |
| F-SNAP.019 | is changed by | F-SETUP.035 | `snapshot.discarded_commands` |
| F-SNAP.018 | is read by | N-SERVER.010 | `snapshot.rewinds` |
| F-SNAP.018 | is read by | N-SERVER.014 | `snapshot.rewinds` |
| F-STATE.010 | is read by | N-FFI.007 | `state.next_identifier` |
| F-STATE.010 | is changed by | N-FFI.009 | `state.next_identifier` |
| F-SNAP.006 | is changed by | N-FFI.009 | `snapshot.stored` |
| F-SNAP.009 | is changed by | N-FFI.009 | `snapshot.rewind_pending` |

## 9. Tests

A probe and a test parameter file are those that section 9 of `F1-numbers-time-jobs.md` defines. A case that names no parameter file builds the program with the test parameter file in which the case names no entry; the three entries that this file cites have the same values in it as in `params.toml`.

**The small test parameter file.** It is the test parameter file in which `snapshot.save.interval` is 0.5 s, `snapshot.keep.window_time` is 0.05 minutes and `rewind.player.allowance_time` is 0.05 minutes. The snapshot interval is then 10 ticks, and the window is 60 ticks.

**A test build.** A test build is a build of the program for one case: with the test parameter file of the case, with the probes of the case, and with the probe values that the case uses. In a test build the build reads, beside the tables that F-STATE.002 names, one row for each probe value that the case uses, with the name and the mark that this section states, and the state registry holds an entry for each of these names unless the case states another registry. A case can state, for a name that a table of a rule file holds, a row with another mark than the row of the rule file has; the test build then reads the row that the case states in place of the row of the rule file, and every other row as the rule files hold it.

**Probe values.** Probe values are state values that exist only in a test build. Three exist in every case. `probe.value` is a whole number of the reversible state that exists once for the match and starts at 0. `probe.ledger_value` is a whole number of the ledger that exists once for the match and starts at 0. A probe thing is a thing with one state value, `probe.thing_value`, a whole number of the reversible state. Four more are collections of the reversible state that exist once for the match and start empty; a test build holds one of them only if the case names it. `probe.list` is a list whose entries are whole numbers or rows of whole numbers. `probe.named` is a list of whole numbers that names things by their identifiers or players by their player numbers. `probe.map` and `probe.row_map` are ordered maps; the keys of `probe.map` are whole numbers, and the keys of `probe.row_map` are rows of two whole numbers. The entry of a key is the whole number that the case states, and 0 where the case states none.

**The walk of a probe.** Where a case says that a probe acts on cells, on things or on players and states no order, the probe has no order of its own: it receives the cells, the things or the players one after another from the walk that the program gives every rule for F-STATE.009, F-STATE.011, F-STATE.014 and F-STATE.016. The case tests that walk. Where a case says that a probe walks `probe.list` or `probe.map`, the probe receives the entries one after another from the walk that the program gives every rule for F-STATE.007 and F-STATE.016.

**Probe events.** A probe event is an event that exists only in a test build. A probe reports the event `probe_view_event` to the view, and the event `probe_system_event` to a second probe, which stands in the place of another system and can have several rules, each in the step that the case names. The content of a `probe_system_event` is one whole number, the number that the case states, and 0 where the case states none. The program holds a reported `probe_system_event` in the event list of the tick (F-STATE.018) and nowhere else: no probe value holds an event, and the second probe keeps no count of its own from one evaluation to the next. A rule of the second probe receives, when it is evaluated, the events of that list, and it writes what the case states into `probe.value` or `probe.list`. view_events is the count of probe events that the view has received; the test counts it outside the program.

**Probe commands.** A probe command is a command of one of three kinds, and its content is one whole number. A command of the kind `add` adds its content to `probe.value`. A command of the kind `create` creates one probe thing whose `probe.thing_value` is the content. A command of the kind `order` sets `snapshot.rewind_pending` to true and `snapshot.rewind_target` to its content; it stands in the place of the rule of `T1-crystals-rewind.md` that orders a rewind. A probe command reaches the server as a command of a match recording (F-TICK.007), with the stamp, the player number and the arrival number that the case states, or from a client where the case says so.

**The start of a case.** Unless a case states another value: the match has 2 players, `random.state` is 1234567, `state.next_identifier` is 1, the map has no cell, and no thing exists. The reversible state at the end of match setup then holds four state entries: `sim.tick`, `random.state`, `state.next_identifier` and `probe.value`. A case that names a probe collection has one more state entry for each.

**What a test counts.** A value that is true or false is written as 1 or 0. snapshots is the count of snapshots in `snapshot.stored`. commands_stored is the count of commands in `command.stored`, and commands_discarded the count in `snapshot.discarded_commands`. things is the count of probe things that exist. rewinds_carried_out is the count of rewinds for which F-SNAP.011 was evaluated, and it equals the count of pairs in `snapshot.rewinds`. replayed_ticks is the count of ticks that were computed while `snapshot.replaying` was true, summed over the case. commands_rejected is the count of commands of clients that the server has rejected by part (a) of F-SNAP.021. arrival_count_of_player_0 and arrival_count_of_player_1 are the values of `command.arrival_count` of these players. A saved copy of the tick n is a copy of every state entry of the reversible state that the test makes directly after `step_snapshot` of the tick with the tick number n has ended, each time that tick is computed outside a replay; a later copy of the same tick replaces the earlier one. The saved copy of the tick 0 is the copy that the test makes at the end of match setup. reversible_state_differences is the count of state entries that the saved copy or the reversible state holds and that the other lacks or holds with another value. state_entries is the count of state entries that the reversible state holds. In a case of the build, build_failures is 1 if the build fails and produces no program, and programs_built is the count of programs that the build produces.

**The base match.** Several cases start from this match. It is built with the small test parameter file. Two probes are evaluated in `step_work`, in this order: the first makes one draw below 1000 (F-TICK.025) in every tick and adds the number to `probe.value`; the second creates a probe thing with the `probe.thing_value` 30 in the tick 3 and one with 140 in the tick 14, removes the thing with the identifier 1 in the tick 18, and creates a probe thing with 220 in the tick 22. A third probe, in `step_control`, raises `probe.ledger_value` by 1 in every tick. Before the first tick, the server receives four probe commands of a match recording, in this order: stamp 25, player 0, arrival number 1, kind `add`, content 1000; stamp 12, player 1, arrival number 0, kind `add`, content 5; stamp 27, player 1, arrival number 1, kind `order`, content 17; stamp 17, player 0, arrival number 0, kind `add`, content 100. The rewind that the command of the tick 27 orders goes to the tick 17: it restores the snapshot of the tick 10 and replays the ticks 11 to 17.

### Case 1: the two parts and the state registry

- Rules: F-STATE.001, F-STATE.002
- Start: a test build whose rows (F-STATE.002) hold `probe.value` with the mark "reversible" and `probe.ledger_value` with the mark "ledger". First registry: both names with these parts. Second registry: `probe.value` in the reversible state, and `probe.other_value`, a name that no row holds, in the reversible state. Third registry: `probe.value` in the ledger and `probe.ledger_value` in the ledger. Fourth registry: `probe.value` in the reversible state and no entry for `probe.ledger_value`
- Action: the build builds the program with each registry. The program of the fourth registry is built: it keeps no value of the name `probe.ledger_value`
- Expected: build_failures = 0; computed F2.py
- Expected: build_failures_of_unlisted_name = 1; computed F2.py
- Expected: build_failures_of_other_part = 1; computed F2.py
- Expected: build_failures_of_row_without_entry = 0; computed F2.py

### Case 2: a value that is kept outside the state registry

- Rules: F-STATE.003
- Start: a probe in `step_work` whose source text declares a changeable variable outside the world state and outside every function, so that the variable lives as long as the program, and that counts its evaluations in this variable
- Action: the build builds the program with the probe
- Expected: programs_built = 0; computed F2.py

### Case 3: the kinds of the reversible state

- Rules: F-STATE.004, F-STATE.001
- Start: the base match. For each kind of F-STATE.004 of which a rule file lists a state value, one more probe changes one state value of that kind in the tick 20. Today these are the kinds (y) and (z), which the probes of the base match change: `sim.tick`, `random.state`, `state.next_identifier`, `probe.value` and `probe.thing_value`. The test in code receives one probe for each other kind when a rule file lists a state value of that kind. Second start, three test builds, one for each of the values `sim.tick`, `random.state` and `state.next_identifier`: the case states for the row of that value the mark "ledger" (section "A test build"), and the state registry places that value in the ledger and every other value in the part of its row. The registry of each of the three builds agrees with every row that the build reads, so that the check of F-STATE.002 does not fail
- Action: 27 ticks are computed, and the rewind to the tick 17 is carried out. reversible_state_differences compares the reversible state with the saved copy of the tick 17. named_values_in_reversible_state is the count of the values `sim.tick`, `random.state` and `state.next_identifier` whose entry in the state registry of the program names the reversible state. The build then builds a program for each of the three test builds of the second start; only the check of F-STATE.004 fails for them
- Expected: reversible_state_differences = 0; computed F2.py
- Expected: named_values_in_reversible_state = 3; computed F2.py
- Expected: build_failures_with_sim_tick_in_ledger = 1; computed F2.py
- Expected: build_failures_with_random_state_in_ledger = 1; computed F2.py
- Expected: build_failures_with_next_identifier_in_ledger = 1; computed F2.py

### Case 4: the kinds of the ledger

- Rules: F-STATE.005, F-STATE.001
- Start: the base match. For each of the kinds (a) to (e) of F-STATE.005 of which a rule file lists a state value, one more probe in `step_control` changes one state value of that kind in every tick. Today no rule file lists such a value, and the case holds `probe.ledger_value` and `command.arrival_count`. The test in code receives one probe for each kind when a rule file lists a state value of that kind. Second start, six test builds, one for each of the values `command.stored`, `command.arrival_count`, `snapshot.stored`, `snapshot.rewind_pending`, `snapshot.rewind_target` and `snapshot.replaying`: the case states for the row of that value the mark "reversible" (section "A test build"), and the state registry places that value in the reversible state and every other value in the part of its row. The registry of each of the six builds agrees with every row that the build reads, so that the check of F-STATE.002 does not fail
- Action: 27 ticks are computed, and the rewind to the tick 17 is carried out. ledger_differences is the count of these values of the ledger whose value directly after the rewind differs from the value directly before the rewind, which is the value after `step_snapshot` of the tick 27. named_values_in_ledger is the count of the six values of the kinds (f) and (g) of F-STATE.005 whose entry in the state registry of the program names the ledger. The build then builds a program for each of the six test builds of the second start; only the check of F-STATE.005 fails for them
- Expected: ledger_differences = 0; computed F2.py
- Expected: named_values_in_ledger = 6; computed F2.py
- Expected: build_failures_with_stored_commands_in_reversible_state = 1; computed F2.py
- Expected: build_failures_with_arrival_count_in_reversible_state = 1; computed F2.py
- Expected: build_failures_with_snapshot_stored_in_reversible_state = 1; computed F2.py
- Expected: build_failures_with_rewind_pending_in_reversible_state = 1; computed F2.py
- Expected: build_failures_with_rewind_target_in_reversible_state = 1; computed F2.py
- Expected: build_failures_with_replaying_in_reversible_state = 1; computed F2.py

### Case 5: a rule that reads the ledger and changes the reversible state

- Rules: F-STATE.006
- Start: three probes in `step_work`, each given to a build of its own, and each with the declaration (F-STATE.015) of what it reads and changes. The first reads `probe.ledger_value` and sets `probe.value` to the value read. The second reads `probe.value` and `probe.ledger_value` and changes `probe.ledger_value` only. The third reads `probe.value` and changes `probe.value` and `probe.ledger_value`
- Action: the build builds a program with each probe. programs_built belongs to the first probe, build_failures_of_ledger_rule to the second and build_failures_of_writing_rule to the third. Each program also holds F-SNAP.011, which is evaluated outside a step, reads `snapshot.stored` and changes the reversible state; the build of the second and of the third program does not fail for it
- Expected: programs_built = 0; computed F2.py
- Expected: build_failures_of_ledger_rule = 0; computed F2.py
- Expected: build_failures_of_writing_rule = 0; computed F2.py

### Case 6: the order of a list and of an ordered map

- Rules: F-STATE.007
- Start: a probe that adds the whole numbers 5, 2, 9 and −4, in this order, to `probe.list` and as keys to `probe.map`, and that adds the rows (2, 9), (10, 1), (2, 3) and (−1, 5), in this order, as keys to `probe.row_map`
- Action: the probe walks `probe.list`, then `probe.map`, then `probe.row_map`. Each position is the position at which the walk reaches the number or the row, counted from 1. In a name, "minus_4" stands for −4, and the two numbers of a row stand one after the other
- Expected: list_position_of_5 = 1; computed F2.py
- Expected: list_position_of_2 = 2; computed F2.py
- Expected: list_position_of_9 = 3; computed F2.py
- Expected: list_position_of_minus_4 = 4; computed F2.py
- Expected: map_position_of_minus_4 = 1; computed F2.py
- Expected: map_position_of_2 = 2; computed F2.py
- Expected: map_position_of_5 = 3; computed F2.py
- Expected: map_position_of_9 = 4; computed F2.py
- Expected: row_map_position_of_minus_1_5 = 1; computed F2.py
- Expected: row_map_position_of_2_3 = 2; computed F2.py
- Expected: row_map_position_of_2_9 = 3; computed F2.py
- Expected: row_map_position_of_10_1 = 4; computed F2.py

### Case 7: a hash map in the simulation

- Rules: F-STATE.008
- Start: a probe whose source text names, for a value of the world state, a type of the list of rejected collection types. Second probe: its source text names such a type for a value that lives during one evaluation of the probe only. `A1-automated-build.md` states the list; the test in code is written when that file exists
- Action: the build builds a program with each probe
- Expected: programs_built = 0; computed F2.py
- Expected: programs_built_with_hash_map_outside_world_state = 0; computed F2.py

### Case 8: the order of the cells

- Rules: F-STATE.009
- Start: a map of 3 cells and 2 rows, as section 9 of `F1-numbers-time-jobs.md` defines it: the test sets `terrain.map_width` to 3, `terrain.map_height` to 2 and `terrain.short_odd_rows` to false, the three values that `W1-terrain.md` lists (F-JOBS.001), so that each of the two rows holds 3 cells. A probe acts on every cell of the map in one evaluation, states no order, and adds for each cell one row to `probe.list`: the column number and the row number of the cell
- Action: one tick is computed. Each position is the position of the row of the cell in `probe.list`, counted from 1
- Expected: position_of_column_0_row_0 = 1; computed F2.py
- Expected: position_of_column_1_row_0 = 2; computed F2.py
- Expected: position_of_column_2_row_0 = 3; computed F2.py
- Expected: position_of_column_0_row_1 = 4; computed F2.py
- Expected: position_of_column_1_row_1 = 5; computed F2.py
- Expected: position_of_column_2_row_1 = 6; computed F2.py

### Case 9: identifiers in the order of creation

- Rules: F-STATE.010
- Start: two probes, given to the simulation in this order: a probe in `step_combat` that creates one probe thing with the `probe.thing_value` 1, and a probe in `step_movement` that creates two probe things in one evaluation, first one with the `probe.thing_value` 2 and then one with 3
- Action: one tick is computed
- Expected: identifier_of_thing_of_step_combat = 3; computed F2.py
- Expected: identifier_of_first_thing_of_step_movement = 1; computed F2.py
- Expected: identifier_of_second_thing_of_step_movement = 2; computed F2.py
- Expected: state.next_identifier = 4; computed F2.py

### Case 10: a thing is created one step below the largest identifier

- Rules: F-STATE.010
- Start: `state.next_identifier` = 9223372036854775806, the largest whole number minus 1. A probe in `step_work` raises `probe.value` by 5 and then creates one probe thing, in every tick
- Action: one tick is computed, and the first four numbers are read; then a second tick is computed, and things_after_second_tick is the count of probe things after it
- Expected: things = 1; computed F2.py
- Expected: state.next_identifier = 9223372036854775807; computed F2.py
- Expected: probe.value = 5; computed F2.py
- Expected: identifier_of_thing = 9223372036854775806; computed F2.py
- Expected: things_after_second_tick = 1; computed F2.py

### Case 11: no thing is created at the largest identifier

- Rules: F-STATE.010
- Start: the state of case 10 with `state.next_identifier` = 9223372036854775807, the largest whole number. No case one step above exists, because a whole number holds no higher value
- Action: one tick is computed. The probe creates no thing, and the other part of the probe is evaluated: `probe.value` rises by 5
- Expected: things = 0; computed F2.py
- Expected: state.next_identifier = 9223372036854775807; computed F2.py
- Expected: probe.value = 5; computed F2.py

### Case 12: the order in which a rule acts on things and on players

- Rules: F-STATE.011, F-STATE.014
- Start: a match of 3 players; three probe things with the identifiers 1, 2 and 3. First run: `probe.named` holds the identifiers 3, 1 and 2, in this order; a probe acts in one evaluation on the things that `probe.named` names, states no order, and adds the identifier of each thing to `probe.list`. Second run, from the same start: `probe.named` holds the player numbers 2, 0 and 1, in this order; a probe acts in one evaluation on the players that `probe.named` names, states no order, and adds the player number of each player to `probe.list`
- Action: one tick is computed in each run. Each position is the position of the identifier or of the player number in `probe.list`, counted from 1
- Expected: position_of_thing_1 = 1; computed F2.py
- Expected: position_of_thing_2 = 2; computed F2.py
- Expected: position_of_thing_3 = 3; computed F2.py
- Expected: position_of_player_0 = 1; computed F2.py
- Expected: position_of_player_1 = 2; computed F2.py
- Expected: position_of_player_2 = 3; computed F2.py

### Case 13: a removed thing and its identifier

- Rules: F-STATE.012, F-STATE.013
- Start: three probes in `step_work`. The first creates three probe things in the tick 1, with the `probe.thing_value` 10, 20 and 2; the value of the third thing is the identifier of the second thing. The second probe removes the thing with the identifier 2 in the tick 2. The third creates one probe thing in the tick 3. A fourth probe, in `step_combat`, looks up the identifiers 2 and 3 in every tick and counts the things that it finds
- Action: 2 ticks are computed; the first five numbers are read then. A third tick is computed; the last two numbers are read then
- Expected: things = 2; computed F2.py
- Expected: things_found_with_identifier_2 = 0; computed F2.py
- Expected: things_found_with_identifier_3 = 1; computed F2.py
- Expected: state.next_identifier = 4; computed F2.py
- Expected: thing_value_of_thing_3 = 2; computed F2.py
- Expected: identifier_of_new_thing = 4; computed F2.py
- Expected: things_found_with_identifier_2_after_new_thing = 0; computed F2.py

### Case 14: the full snapshot of the start of a match

- Rules: F-SNAP.001, F-SNAP.005
- Start: the small test parameter file; match setup has ended, and no tick is computed
- Action: the test reads `snapshot.stored`. entries_held is the count of state entries that the snapshot holds, and ledger_values_held the count of values of the ledger that it holds
- Expected: snapshots = 1; computed F2.py
- Expected: tick_number_of_snapshot = 0; computed F2.py
- Expected: entries_held = 4; computed F2.py
- Expected: ledger_values_held = 0; computed F2.py

### Case 15: a difference snapshot holds what differs

- Rules: F-SNAP.002, F-SNAP.006, F-SNAP.023
- Start: the small test parameter file. A probe in `step_work` does this: in the tick 2 it creates a probe thing with the `probe.thing_value` 5; in the tick 4 it sets `probe.value` to 9; in the tick 6 it sets `probe.value` to 0; in the tick 7 it creates a probe thing with 7; in the tick 9 it removes the thing with the identifier 2; in the tick 12 it removes the thing with the identifier 1; in the tick 15 it sets `probe.value` to 4. No rule makes a draw
- Action: 20 ticks are computed. The names with "snapshot_10" and "snapshot_20" belong to the difference snapshots with these tick numbers. entries_held counts the state entries of list (a), and entries_named_as_removed those of list (b). The snapshot of the tick 10 holds `sim.tick`, `state.next_identifier` and the `probe.thing_value` of the thing 1; it does not hold `probe.value`, which was changed and has its earlier value again, and it names no state entry of the thing 2, which the compared state lacks. The snapshot of the tick 20 holds `sim.tick` and `probe.value` and names the `probe.thing_value` of the thing 1 as removed. The three positions are the positions of the state entries in list (a) of the snapshot of the tick 10, counted from 1: in the order of F-SNAP.023 the name `probe.thing_value` stands before `sim.tick`, and `sim.tick` before `state.next_identifier`
- Expected: snapshots = 3; computed F2.py
- Expected: entries_held_by_snapshot_10 = 3; computed F2.py
- Expected: entries_named_as_removed_by_snapshot_10 = 0; computed F2.py
- Expected: probe_value_held_by_snapshot_10 = 0; computed F2.py
- Expected: entries_held_by_snapshot_20 = 2; computed F2.py
- Expected: entries_named_as_removed_by_snapshot_20 = 1; computed F2.py
- Expected: ledger_values_held = 0; computed F2.py
- Expected: position_of_thing_value_in_snapshot_10 = 1; computed F2.py
- Expected: position_of_sim_tick_in_snapshot_10 = 2; computed F2.py
- Expected: position_of_next_identifier_in_snapshot_10 = 3; computed F2.py

### Case 16: the state of a snapshot

- Rules: F-SNAP.003
- Start: `snapshot.stored` at the end of case 15
- Action: the test forms the state of each of the three snapshots. differences_to_saved_copy_of_tick_10 compares the state of the snapshot of the tick 10 with the saved copy of the tick 10
- Expected: entries_of_state_of_snapshot_0 = 4; computed F2.py
- Expected: entries_of_state_of_snapshot_10 = 5; computed F2.py
- Expected: entries_of_state_of_snapshot_20 = 4; computed F2.py
- Expected: probe_value_of_state_of_snapshot_10 = 0; computed F2.py
- Expected: probe_value_of_state_of_snapshot_20 = 4; computed F2.py
- Expected: next_identifier_of_state_of_snapshot_20 = 3; computed F2.py
- Expected: differences_to_saved_copy_of_tick_10 = 0; computed F2.py

### Case 17: the tick one step below a snapshot tick

- Rules: F-SNAP.004, F-SNAP.006
- Start: the entries `snapshot.save.interval` and `sim.tick.rate` as `params.toml` holds them; `sim.tick` = 198
- Action: one tick is computed, the tick with the tick number 199. ticks_of_interval is the snapshot interval in ticks
- Expected: ticks_of_interval = 200 ticks; computed F2.py
- Expected: snapshots_saved_in_tick = 0; computed F2.py
- Expected: snapshots = 1; computed F2.py

### Case 18: a snapshot tick

- Rules: F-SNAP.004, F-SNAP.006
- Start: the state of case 17 with `sim.tick` = 199
- Action: one tick is computed, the tick with the tick number 200
- Expected: snapshots_saved_in_tick = 1; computed F2.py
- Expected: snapshots = 2; computed F2.py

### Case 19: the tick one step above a snapshot tick, and two intervals

- Rules: F-SNAP.004, F-SNAP.006
- Start: the state of case 17 with `sim.tick` = 200 and the two snapshots of case 18. Second start: `sim.tick` = 0
- Action: one tick is computed, the tick with the tick number 201. From the second start, 401 ticks are computed
- Expected: snapshots_saved_in_tick = 0; computed F2.py
- Expected: snapshots = 2; computed F2.py
- Expected: snapshots_after_two_intervals = 3; computed F2.py
- Expected: tick_number_of_last_snapshot = 400; computed F2.py

### Case 20: the second snapshot lies one tick inside the limit of removal

- Rules: F-SNAP.007
- Start: a match of 1 player; the small test parameter file with `snapshot.keep.window_time` = 0.0491 minutes, which is 59 ticks, and `rewind.player.allowance_time` = 0.04 minutes. The first probe of the base match
- Action: 69 ticks are computed, and tick_number_of_oldest_snapshot_after_tick_69 is read: in `step_snapshot` of the tick 69, `sim.tick` minus the kept ticks is 10, the tick number of the second snapshot, and no snapshot is removed, because F-SNAP.006 adds no snapshot in that tick. One more tick is computed, and the other numbers are read. In `step_snapshot` of the tick 70, `sim.tick` minus the kept ticks is 11, and the snapshot of the tick 10 is not above it
- Expected: tick_number_of_oldest_snapshot_after_tick_69 = 0; computed F2.py
- Expected: ticks_of_window = 59 ticks; computed F2.py
- Expected: tick_number_of_oldest_snapshot = 10; computed F2.py
- Expected: snapshots = 7; computed F2.py

### Case 21: the second snapshot lies at the limit of removal

- Rules: F-SNAP.007, F-SNAP.003
- Start: a match of 1 player; the small test parameter file, in which the window is 60 ticks. The first probe of the base match
- Action: 70 ticks are computed. In `step_snapshot` of the tick 70, `sim.tick` minus the kept ticks is 10, the tick number of the second snapshot, so the snapshot of the tick 0 is removed. entries_held_by_oldest_snapshot is the count of state entries that the snapshot of the tick 10 holds after it became a full snapshot. The two counts of differences compare the states of the snapshots of the ticks 10 and 20 with the saved copies of these ticks. Then 9 more ticks are computed, to the tick 79, in which no snapshot is added and none is removed
- Expected: ticks_of_window = 60 ticks; computed F2.py
- Expected: tick_number_of_oldest_snapshot = 10; computed F2.py
- Expected: snapshots = 7; computed F2.py
- Expected: entries_held_by_oldest_snapshot = 4; computed F2.py
- Expected: differences_of_state_of_oldest_snapshot = 0; computed F2.py
- Expected: differences_of_state_of_second_snapshot = 0; computed F2.py
- Expected: tick_number_of_oldest_snapshot_before_next_snapshot_tick = 10; computed F2.py

### Case 22: the second snapshot lies one tick outside the limit of removal

- Rules: F-SNAP.007
- Start: a match of 1 player; the small test parameter file with `snapshot.keep.window_time` = 0.0508 minutes, which is 61 ticks. The first probe of the base match
- Action: 70 ticks are computed, and the first three numbers are read. In `step_snapshot` of the tick 70, `sim.tick` minus the kept ticks is 9, and the snapshot of the tick 10 is above it. One more tick is computed, the tick 71, and the last two numbers are read: `sim.tick` minus the kept ticks is then 10, and no snapshot is removed, because F-SNAP.006 adds no snapshot in that tick
- Expected: ticks_of_window = 61 ticks; computed F2.py
- Expected: tick_number_of_oldest_snapshot = 0; computed F2.py
- Expected: snapshots = 8; computed F2.py
- Expected: tick_number_of_oldest_snapshot_after_tick_71 = 0; computed F2.py
- Expected: snapshots_after_tick_71 = 8; computed F2.py

### Case 23: the snapshots that a match of 2 players keeps

- Rules: F-SNAP.007, F-SNAP.004
- Start: the entries `snapshot.save.interval`, `snapshot.keep.window_time` and `sim.tick.rate` as `params.toml` holds them; a match of 2 players, so that the kept ticks are 2 times the window. Second start: the same entries and a match of 8 players
- Action: 24000 ticks are computed; the two numbers with "after_two_windows" are read then. Then 200 more ticks are computed, to the tick 24200. ticks_of_window is `snapshot.keep.window_time` in ticks. kept_ticks is the count of kept ticks that F-SNAP.007 computes, and kept_game_time is that count divided by `sim.tick.rate`, in minutes; the two numbers that end with "of_8_players" are the same for the second start
- Expected: ticks_of_window = 12000 ticks; computed F2.py
- Expected: snapshots_after_two_windows = 121; computed F2.py
- Expected: tick_number_of_oldest_snapshot_after_two_windows = 0; computed F2.py
- Expected: snapshots = 121; computed F2.py
- Expected: tick_number_of_oldest_snapshot = 200; computed F2.py
- Expected: kept_ticks = 24000 ticks; computed F2.py
- Expected: kept_game_time = 20 minutes; GDD §19.5
- Expected: kept_ticks_of_8_players = 96000 ticks; computed F2.py
- Expected: kept_game_time_of_8_players = 80 minutes; GDD §19.5

### Case 24: a snapshot interval one step below 1 tick

- Rules: F-SNAP.008
- Start: the small test parameter file with `snapshot.save.interval` = 0 s
- Action: the build builds the program
- Expected: ticks_of_interval = 0 ticks; computed F2.py
- Expected: build_failures = 1; computed F2.py

### Case 25: a snapshot interval of 1 tick

- Rules: F-SNAP.008
- Start: the small test parameter file with `snapshot.save.interval` = 0.05 s
- Action: the build builds the program
- Expected: ticks_of_interval = 1 ticks; computed F2.py
- Expected: build_failures = 0; computed F2.py

### Case 26: a snapshot interval one step above 1 tick

- Rules: F-SNAP.008
- Start: the small test parameter file with `snapshot.save.interval` = 0.1 s
- Action: the build builds the program
- Expected: ticks_of_interval = 2 ticks; computed F2.py
- Expected: build_failures = 0; computed F2.py

### Case 27: a window one tick below the rewind allowance

- Rules: F-SNAP.008
- Start: the small test parameter file with `snapshot.keep.window_time` = 0.0491 minutes
- Action: the build builds the program
- Expected: ticks_of_window = 59 ticks; computed F2.py
- Expected: ticks_of_allowance = 60 ticks; computed F2.py
- Expected: build_failures = 1; computed F2.py

### Case 28: a window that equals the rewind allowance

- Rules: F-SNAP.008
- Start: the small test parameter file
- Action: the build builds the program
- Expected: ticks_of_window = 60 ticks; computed F2.py
- Expected: ticks_of_allowance = 60 ticks; computed F2.py
- Expected: build_failures = 0; computed F2.py

### Case 29: a window one tick above the rewind allowance

- Rules: F-SNAP.008
- Start: the small test parameter file with `snapshot.keep.window_time` = 0.0508 minutes. Second start: the three entries as `params.toml` holds them
- Action: the build builds the program of each start
- Expected: ticks_of_window = 61 ticks; computed F2.py
- Expected: ticks_of_allowance = 60 ticks; computed F2.py
- Expected: build_failures = 0; computed F2.py
- Expected: build_failures_of_params_toml = 0; computed F2.py

### Case 30: step, save a copy, step, rewind, compare

- Rules: F-SNAP.009, F-SNAP.010, F-SNAP.011, F-SNAP.012, F-SNAP.013, F-SNAP.014, F-SNAP.015, F-SNAP.016, F-SNAP.017, F-SNAP.018, F-SNAP.019
- Start: the base match
- Action: 17 ticks are computed, and probe_value_after_tick_17 is read. 9 more ticks are computed, to the tick 26, and the three numbers with "before" and "after_tick_26" are read. One more tick is computed, the tick 27, after which the rewind to the tick 17 is carried out; every other number is read then. reversible_state_differences compares the reversible state with the saved copy of the tick 17. things_found_with_identifier_1 is 1 if the thing that was removed in the tick 18 exists again. `probe.ledger_value` is 27: the third probe raised it in each of the 27 ticks, the rewind did not set it back to 17, and the 7 replayed ticks did not raise it to 34. The two discarded commands are those with the stamps 25 and 27
- Expected: probe_value_after_tick_17 = 7821; computed F2.py
- Expected: commands_stored_before = 4; computed F2.py
- Expected: snapshots_before = 3; computed F2.py
- Expected: probe_value_after_tick_26 = 12236; computed F2.py
- Expected: sim.tick = 17; computed F2.py
- Expected: reversible_state_differences = 0; computed F2.py
- Expected: probe.value = 7821; computed F2.py
- Expected: random.state = 9344711191400092652; computed F2.py
- Expected: state.next_identifier = 3; computed F2.py
- Expected: things = 2; computed F2.py
- Expected: things_found_with_identifier_1 = 1; computed F2.py
- Expected: probe.ledger_value = 27; computed F2.py
- Expected: commands_stored = 2; computed F2.py
- Expected: commands_discarded = 2; computed F2.py
- Expected: snapshots = 2; computed F2.py
- Expected: tick_number_of_last_snapshot = 10; computed F2.py
- Expected: replayed_ticks = 7 ticks; computed F2.py
- Expected: snapshot.rewind_pending = 0; computed F2.py
- Expected: snapshot.replaying = 0; computed F2.py
- Expected: rewinds_recorded = 1; computed F2.py
- Expected: tick_number_of_recorded_rewind = 27; computed F2.py
- Expected: target_of_recorded_rewind = 17; computed F2.py

### Case 31: the match after a rewind

- Rules: F-SNAP.012, F-SNAP.013, F-SNAP.019, F-SNAP.016, F-STATE.010
- Start: the state at the end of case 30. The server then receives a probe command of a match recording with the stamp 18, the player 0, the arrival number 2, the kind `create` and the content 180
- Action: 10 ticks are computed, to the tick 27; the numbers up to stamp_of_second_discarded_command are read then. No second rewind is carried out in the tick 27, because the command that ordered the first was discarded. The thing of the command receives the identifier 3, which the thing of the tick 22 had before the rewind, and the thing of the tick 22 now receives 4. The snapshot of the tick 20 is saved again. The server then receives a probe command with the stamp 28, the player 0, the arrival number 3, the kind `order` and the content 20, and one more tick is computed. The second rewind restores the snapshot of the tick 20 that was saved after the first rewind; differences_after_second_rewind compares the reversible state with the saved copy of the tick 20 that was made after the first rewind. The target of the second rewind is a snapshot tick, and its snapshot stays in `snapshot.stored`
- Expected: sim.tick = 27; computed F2.py
- Expected: rewinds_carried_out = 1; computed F2.py
- Expected: probe.value = 12023; computed F2.py
- Expected: probe.ledger_value = 37; computed F2.py
- Expected: identifier_of_thing_of_command = 3; computed F2.py
- Expected: identifier_of_thing_of_tick_22 = 4; computed F2.py
- Expected: things_found_with_identifier_1 = 0; computed F2.py
- Expected: snapshots = 3; computed F2.py
- Expected: commands_stored = 3; computed F2.py
- Expected: commands_discarded = 2; computed F2.py
- Expected: rewind_number_of_discarded_commands = 1; computed F2.py
- Expected: stamp_of_first_discarded_command = 25; computed F2.py
- Expected: stamp_of_second_discarded_command = 27; computed F2.py
- Expected: sim_tick_after_second_rewind = 20; computed F2.py
- Expected: differences_after_second_rewind = 0; computed F2.py
- Expected: replayed_ticks_of_second_rewind = 0 ticks; computed F2.py
- Expected: snapshots_after_second_rewind = 3; computed F2.py
- Expected: tick_number_of_last_snapshot_after_second_rewind = 20; computed F2.py

### Case 32: the moment of a rewind, and the commands that waited during its tick

- Rules: F-SNAP.009, F-SNAP.021
- Start: the base match, computed to the tick 26. While the tick 27 is computed, one probe command of the kind `add` with the content 7 reaches the server from the client of player 0, during `step_work`. Second start: the base match, computed to the tick 26, in which no rewind is ordered. Third start: the first start, in which the content of the command of the kind `order` is 28, a target above the present tick
- Action: the tick 27 is computed and the rewind is carried out; the first five numbers are read then. `probe.ledger_value` is 27, because `step_control` of the tick 27 was evaluated after the command of the kind `order` was applied. The waiting command is rejected after the rewind: it is neither stored nor discarded, and the arrival count of player 0 stays 0. One more tick is computed, the tick 18, and commands_applied_in_next_tick is the count of commands applied in it. From the second start, nothing more is computed. From the third start, the tick 27 is computed: the rewind is not carried out, and the waiting command is received with the stamp 28
- Expected: probe.ledger_value = 27; computed F2.py
- Expected: commands_stored = 2; computed F2.py
- Expected: commands_discarded = 2; computed F2.py
- Expected: commands_rejected = 1; computed F2.py
- Expected: arrival_count_of_player_0 = 0; computed F2.py
- Expected: commands_applied_in_next_tick = 0; computed F2.py
- Expected: rewinds_carried_out_without_order = 0; computed F2.py
- Expected: sim_tick_without_order = 26; computed F2.py
- Expected: rewinds_carried_out_with_target_28 = 0; computed F2.py
- Expected: stamp_of_waiting_command_with_target_28 = 28; computed F2.py
- Expected: commands_stored_with_target_28 = 5; computed F2.py
- Expected: arrival_count_of_player_0_with_target_28 = 1; computed F2.py

### Case 33: a rewind one tick shorter than the window

- Rules: F-SNAP.010
- Start: the small test parameter file; a probe command of the kind `order` with the stamp 75, the player 0, the arrival number 0 and the content 16
- Action: 75 ticks are computed. target is the content of the command
- Expected: target = 16; computed F2.py
- Expected: rewinds_carried_out = 1; computed F2.py
- Expected: sim.tick = 16; computed F2.py
- Expected: replayed_ticks = 6 ticks; computed F2.py
- Expected: snapshot.rewind_pending = 0; computed F2.py
- Expected: commands_stored = 0; computed F2.py

### Case 34: a rewind of the length of the window

- Rules: F-SNAP.010
- Start: the state of case 33 with the content 15
- Action: 75 ticks are computed
- Expected: target = 15; computed F2.py
- Expected: rewinds_carried_out = 1; computed F2.py
- Expected: sim.tick = 15; computed F2.py
- Expected: replayed_ticks = 5 ticks; computed F2.py
- Expected: snapshot.rewind_pending = 0; computed F2.py
- Expected: commands_stored = 0; computed F2.py

### Case 35: a rewind one tick longer than the window

- Rules: F-SNAP.010
- Start: the state of case 33 with the content 14
- Action: 75 ticks are computed. The rewind is not carried out, and the command stays in `command.stored`
- Expected: target = 14; computed F2.py
- Expected: rewinds_carried_out = 0; computed F2.py
- Expected: sim.tick = 75; computed F2.py
- Expected: replayed_ticks = 0 ticks; computed F2.py
- Expected: snapshot.rewind_pending = 0; computed F2.py
- Expected: commands_stored = 1; computed F2.py

### Case 36: a target one tick below the present tick

- Rules: F-SNAP.010, F-SNAP.014
- Start: the small test parameter file; a probe command of the kind `order` with the stamp 25, the player 0, the arrival number 0 and the content 24
- Action: 25 ticks are computed
- Expected: target = 24; computed F2.py
- Expected: rewinds_carried_out = 1; computed F2.py
- Expected: sim.tick = 24; computed F2.py
- Expected: replayed_ticks = 4 ticks; computed F2.py
- Expected: snapshot.rewind_pending = 0; computed F2.py
- Expected: commands_stored = 0; computed F2.py

### Case 37: a target at the present tick

- Rules: F-SNAP.010, F-SNAP.014
- Start: the state of case 36 with the content 25
- Action: 25 ticks are computed. The rewind restores the snapshot of the tick 20 and replays 5 ticks; the command, whose stamp is not above the target, stays in `command.stored`
- Expected: target = 25; computed F2.py
- Expected: rewinds_carried_out = 1; computed F2.py
- Expected: sim.tick = 25; computed F2.py
- Expected: replayed_ticks = 5 ticks; computed F2.py
- Expected: snapshot.rewind_pending = 0; computed F2.py
- Expected: commands_stored = 1; computed F2.py

### Case 38: a target one tick above the present tick

- Rules: F-SNAP.010
- Start: the state of case 36 with the content 26
- Action: 25 ticks are computed. The rewind is not carried out
- Expected: target = 26; computed F2.py
- Expected: rewinds_carried_out = 0; computed F2.py
- Expected: sim.tick = 25; computed F2.py
- Expected: replayed_ticks = 0 ticks; computed F2.py
- Expected: snapshot.rewind_pending = 0; computed F2.py
- Expected: commands_stored = 1; computed F2.py

### Case 39: a target one tick below the start of the match

- Rules: F-SNAP.010
- Start: the small test parameter file; a probe command of the kind `order` with the stamp 5, the player 0, the arrival number 0 and the content −1
- Action: 5 ticks are computed. The rewind is not carried out
- Expected: target = -1; computed F2.py
- Expected: rewinds_carried_out = 0; computed F2.py
- Expected: sim.tick = 5; computed F2.py
- Expected: replayed_ticks = 0 ticks; computed F2.py
- Expected: snapshot.rewind_pending = 0; computed F2.py
- Expected: commands_stored = 1; computed F2.py

### Case 40: a target at the start of the match

- Rules: F-SNAP.010, F-SNAP.012, F-SNAP.014, F-SNAP.016
- Start: the state of case 39 with the content 0, and the first two probes of the base match, which change `random.state`, `probe.value` and `state.next_identifier` and create a probe thing in the tick 3
- Action: 5 ticks are computed. The rewind restores the snapshot of the tick 0 and replays no tick. reversible_state_differences compares the reversible state with the saved copy of the tick 0. The snapshot of the tick 0, whose tick number equals the target, stays in `snapshot.stored`
- Expected: target = 0; computed F2.py
- Expected: rewinds_carried_out = 1; computed F2.py
- Expected: sim.tick = 0; computed F2.py
- Expected: replayed_ticks = 0 ticks; computed F2.py
- Expected: snapshot.rewind_pending = 0; computed F2.py
- Expected: commands_stored = 0; computed F2.py
- Expected: reversible_state_differences = 0; computed F2.py
- Expected: things = 0; computed F2.py
- Expected: snapshots = 1; computed F2.py
- Expected: tick_number_of_last_snapshot = 0; computed F2.py

### Case 41: a target one tick above the start of the match

- Rules: F-SNAP.010, F-SNAP.014
- Start: the state of case 39 with the content 1
- Action: 5 ticks are computed
- Expected: target = 1; computed F2.py
- Expected: rewinds_carried_out = 1; computed F2.py
- Expected: sim.tick = 1; computed F2.py
- Expected: replayed_ticks = 1 ticks; computed F2.py
- Expected: snapshot.rewind_pending = 0; computed F2.py
- Expected: commands_stored = 0; computed F2.py

### Case 42: rewinds one after another, and a target at the oldest snapshot

- Rules: F-SNAP.007, F-SNAP.010, F-SNAP.016
- Start: the small test parameter file and a match of 2 players, so that the kept ticks are 120; the first probe of the base match; a probe command of the kind `order` with the stamp 130, the player 0, the arrival number 0 and the content 70
- Action: 130 ticks are computed, and the first rewind goes to the tick 70; the snapshot of the tick 0 was removed in the tick 130. The server then receives a command of the kind `order` with the stamp 71, the player 1, the arrival number 0 and the content 11, and one tick is computed: the second rewind goes to the tick 11, and differences_after_second_rewind compares the reversible state with the saved copy of the tick 11. From this state three times: the server receives a command of the kind `order` with the stamp 12, the player 0 and the arrival number 1, whose content is 9, 10 or 11, and one tick is computed. The oldest snapshot has the tick number 10. For the content 9, condition (d) of F-SNAP.010 does not hold, and `sim.tick` stays 12
- Expected: sim_tick_after_first_rewind = 70; computed F2.py
- Expected: tick_number_of_oldest_snapshot = 10; computed F2.py
- Expected: sim_tick_after_second_rewind = 11; computed F2.py
- Expected: differences_after_second_rewind = 0; computed F2.py
- Expected: target_one_below_oldest_snapshot = 9; computed F2.py
- Expected: sim_tick_after_order_to_one_below_oldest_snapshot = 12; computed F2.py
- Expected: rewinds_carried_out_after_order_to_one_below_oldest_snapshot = 2; computed F2.py
- Expected: rewind_pending_after_order_to_one_below_oldest_snapshot = 0; computed F2.py
- Expected: target_oldest_snapshot = 10; computed F2.py
- Expected: sim_tick_after_order_to_oldest_snapshot = 10; computed F2.py
- Expected: rewinds_carried_out_after_order_to_oldest_snapshot = 3; computed F2.py
- Expected: rewind_pending_after_order_to_oldest_snapshot = 0; computed F2.py
- Expected: target_one_above_oldest_snapshot = 11; computed F2.py
- Expected: sim_tick_after_order_to_one_above_oldest_snapshot = 11; computed F2.py
- Expected: rewinds_carried_out_after_order_to_one_above_oldest_snapshot = 3; computed F2.py
- Expected: rewind_pending_after_order_to_one_above_oldest_snapshot = 0; computed F2.py

### Case 43: the longest replay

- Rules: F-SNAP.004, F-SNAP.014, F-SNAP.016
- Start: the entries `snapshot.save.interval`, `snapshot.keep.window_time` and `sim.tick.rate` as `params.toml` holds them; the first probe of the base match; a probe command of the kind `order` with the stamp 401, the player 0, the arrival number 0 and the content 399
- Action: 401 ticks are computed. The rewind restores the snapshot of the tick 200 and replays the ticks 201 to 399, one tick less than the snapshot interval; no target has a longer replay. replayed_game_time is replayed_ticks divided exactly by `sim.tick.rate` (F-TICK.002). game_time_of_snapshot_interval is the snapshot interval in ticks that the program holds (F-SNAP.004), divided exactly by `sim.tick.rate`; §19.5 states it as the game time that no replay exceeds. replay_shorter_than_snapshot_interval is 1 if replayed_game_time is below game_time_of_snapshot_interval
- Expected: sim.tick = 399; computed F2.py
- Expected: replayed_ticks = 199 ticks; computed F2.py
- Expected: reversible_state_differences = 0; computed F2.py
- Expected: replayed_game_time = 9.95 s; computed F2.py
- Expected: game_time_of_snapshot_interval = 10 s; GDD §19.5
- Expected: replay_shorter_than_snapshot_interval = 1; computed F2.py

### Case 44: a replayed tick applies a command that orders a rewind

- Rules: F-SNAP.015, F-SNAP.014
- Start: the small test parameter file; the third probe of the base match; a probe command of the kind `order` with the stamp 15, the player 0, the arrival number 0 and the content 15
- Action: 15 ticks are computed. The rewind to the tick 15 restores the snapshot of the tick 10 and replays the ticks 11 to 15. In the replayed tick 15 the command is applied again; it sets no `snapshot.rewind_pending`, and the third probe does not raise `probe.ledger_value`, which stays 15. Then 3 more ticks are computed
- Expected: rewinds_carried_out = 1; computed F2.py
- Expected: replayed_ticks = 5 ticks; computed F2.py
- Expected: snapshot.rewind_pending = 0; computed F2.py
- Expected: probe.ledger_value = 15; computed F2.py
- Expected: commands_stored = 1; computed F2.py
- Expected: snapshots = 2; computed F2.py
- Expected: sim_tick_after_three_more_ticks = 18; computed F2.py
- Expected: rewinds_carried_out_after_three_more_ticks = 1; computed F2.py

### Case 45: the ledger after a rewind

- Rules: F-SNAP.017, F-SNAP.013, F-SNAP.019, F-STATE.005
- Start: the base match, in which the server receives before the first tick a fifth probe command of a match recording: stamp 18, player 0, arrival number 7, kind `add`, content 3. The match is computed to the tick 20. The server then receives three probe commands of the kind `add` with the content 1 from clients: two from the client of player 0 and one from the client of player 1; F-TICK.033 stamps each with 21
- Action: 7 more ticks are computed, to the tick 27, and the rewind to the tick 17 is carried out. The six discarded commands stand in `snapshot.discarded_commands` in the order that they had in `command.stored`: those with the stamps 25, 27 and 18, and the three with the stamp 21. The command with the stamp 18 is the command one tick above the target; the command with the stamp 17 stays. `command.arrival_count` of each player, `probe.ledger_value` and `snapshot.rewind_target` have the values that they had before the rewind. The server then receives one more command from the client of player 0
- Expected: arrival_count_of_player_0 = 2; computed F2.py
- Expected: arrival_count_of_player_1 = 1; computed F2.py
- Expected: probe.ledger_value = 27; computed F2.py
- Expected: snapshot.rewind_target = 17; computed F2.py
- Expected: commands_stored = 2; computed F2.py
- Expected: commands_discarded = 6; computed F2.py
- Expected: stamp_of_third_discarded_command = 18; computed F2.py
- Expected: arrival_of_next_command_of_player_0 = 2; computed F2.py
- Expected: stamp_of_next_command_of_player_0 = 18; computed F2.py

### Case 46: the declaration of a rule

- Rules: F-STATE.015
- Start: three probes in `step_work`, each given to a build of its own. The declaration of the first names `probe.value` for reading and for changing, and the probe reads and changes `probe.value`. The declaration of the second names `probe.value` for reading only, and the probe reads and changes `probe.value`. The declaration of the third names `probe.value` for changing only, and the probe reads `probe.ledger_value` and changes `probe.value`
- Action: the build builds a program with each probe
- Expected: build_failures_of_declared_rule = 0; computed F2.py
- Expected: build_failures_of_undeclared_change = 1; computed F2.py
- Expected: build_failures_of_undeclared_reading = 1; computed F2.py

### Case 47: a walk during which things are created and removed

- Rules: F-STATE.016, F-STATE.011, F-STATE.007
- Start: the small test parameter file. First run: a probe in `step_work` creates three probe things in the tick 1. In the tick 2 it acts in one evaluation on all probe things and states no order: for each thing on which it acts, it raises `probe.value` by 1 and creates one probe thing; when it acts on the thing with the identifier 1, it also removes the thing with the identifier 2. Second run, a test build that holds `probe.list`: a probe in `step_work` adds the whole numbers 5, 2, 9 and −4, in this order, to `probe.list` in the tick 1. In the tick 2 it walks `probe.list` in one evaluation: for each entry that the walk reaches, it raises `probe.value` by 1 and adds one entry to `probe.list`, the entry reached plus 100; when the walk reaches the entry 5, it also removes the entry 2. Third run, a test build that holds `probe.map`: a probe in `step_work` adds the keys 5, 2 and 9, in this order, to `probe.map` in the tick 1. In the tick 2 it walks `probe.map` in one evaluation: for each entry that the walk reaches, it raises `probe.value` by 1 and adds one key to `probe.map`, the key reached plus 100; when the walk reaches the key 2, it also removes the key 5
- Action: 2 ticks are computed in each run. things_acted_on is the count of things on which the probe acted in the tick 2: the things 1 and 3. The thing 2 was removed before the walk reached it, and the walk does not reach the things 4 and 5, which were created during it. The first five numbers belong to the first run. list_entries_reached is `probe.value` after the second run: the walk reaches the entries 5, 9 and −4, leaves out the entry 2, and does not reach the entries 105, 109 and 96, which were added during it. list_entries is the count of entries of `probe.list` after the second run. map_entries_reached is `probe.value` after the third run: the walk reaches the keys 2 and 9, leaves out the key 5, and does not reach the keys 102 and 109. map_entries is the count of entries of `probe.map` after the third run
- Expected: things_acted_on = 2; computed F2.py
- Expected: probe.value = 2; computed F2.py
- Expected: things = 4; computed F2.py
- Expected: state.next_identifier = 6; computed F2.py
- Expected: things_found_with_identifier_2 = 0; computed F2.py
- Expected: list_entries_reached = 3; computed F2.py
- Expected: list_entries = 6; computed F2.py
- Expected: map_entries_reached = 2; computed F2.py
- Expected: map_entries = 4; computed F2.py

### Case 48: the ledger and things

- Rules: F-STATE.017, F-STATE.013
- Start: two state registries, each given to a build of its own. The first holds `probe.value` and `probe.thing_value` in the reversible state and `probe.ledger_value` in the ledger, with the match, a thing and the match as the kinds of their owners. The second holds `probe.thing_ledger_value`, a name that the rows of the test build hold with the mark "ledger", in the ledger with a thing as the kind of its owner. Third start, a match: the small test parameter file; a probe in `step_work` creates a probe thing with the `probe.thing_value` 120 in the tick 12; a probe in `step_control` sets `probe.ledger_value` to 1, the identifier of that thing, in the tick 12; a probe command of the kind `order` with the stamp 15, the player 0, the arrival number 0 and the content 11
- Action: the build builds a program with each registry. In the match, 15 ticks are computed, and the rewind to the tick 11 is carried out: the thing 1 no longer exists, and `probe.ledger_value` is still 1. The first two numbers of the match are read then. The server then receives a probe command of a match recording with the stamp 12, the player 1, the arrival number 0, the kind `create` and the content 7, and one tick is computed: the thing of the command receives the identifier 1, and the thing of the probe the identifier 2. A probe that reads the identifier in `probe.ledger_value` finds the thing of the command; thing_value_of_thing_found is the `probe.thing_value` of the thing found
- Expected: build_failures = 0; computed F2.py
- Expected: build_failures_of_ledger_value_of_a_thing = 1; computed F2.py
- Expected: probe.ledger_value = 1; computed F2.py
- Expected: things_found_with_identifier_of_ledger = 0; computed F2.py
- Expected: things_found_with_identifier_of_ledger_after_next_tick = 1; computed F2.py
- Expected: thing_value_of_thing_found = 7; computed F2.py
- Expected: things = 2; computed F2.py

### Case 49: targets one tick below a snapshot tick, at it and one tick above it

- Rules: F-SNAP.012, F-SNAP.011
- Start: the small test parameter file; the first probe of the base match; a probe command of the kind `order` with the stamp 27, the player 0 and the arrival number 0. Three runs: the content is 19, 20 and 21
- Action: 27 ticks are computed in each run. Before the rewind, `snapshot.stored` holds the snapshots of the ticks 0, 10 and 20. For the target 19, the snapshot of the tick 20 lies above the target and is removed. For the target 20, the snapshot of the tick 20 is restored and stays. For the target 21, it is restored and stays, and one tick is replayed
- Expected: target_one_below_snapshot_tick = 19; computed F2.py
- Expected: sim_tick_for_target_one_below_snapshot_tick = 19; computed F2.py
- Expected: snapshots_for_target_one_below_snapshot_tick = 2; computed F2.py
- Expected: tick_number_of_last_snapshot_for_target_one_below_snapshot_tick = 10; computed F2.py
- Expected: replayed_ticks_for_target_one_below_snapshot_tick = 9 ticks; computed F2.py
- Expected: target_snapshot_tick = 20; computed F2.py
- Expected: sim_tick_for_target_snapshot_tick = 20; computed F2.py
- Expected: snapshots_for_target_snapshot_tick = 3; computed F2.py
- Expected: tick_number_of_last_snapshot_for_target_snapshot_tick = 20; computed F2.py
- Expected: replayed_ticks_for_target_snapshot_tick = 0 ticks; computed F2.py
- Expected: target_one_above_snapshot_tick = 21; computed F2.py
- Expected: sim_tick_for_target_one_above_snapshot_tick = 21; computed F2.py
- Expected: snapshots_for_target_one_above_snapshot_tick = 3; computed F2.py
- Expected: tick_number_of_last_snapshot_for_target_one_above_snapshot_tick = 20; computed F2.py
- Expected: replayed_ticks_for_target_one_above_snapshot_tick = 1 ticks; computed F2.py

### Case 50: the longest rewind, with the entries of `params.toml`

- Rules: F-SNAP.010
- Start: the entries `snapshot.save.interval`, `snapshot.keep.window_time`, `rewind.player.allowance_time` and `sim.tick.rate` as `params.toml` holds them; a match of 2 players; a probe command of the kind `order` with the stamp 12001, the player 0 and the arrival number 0. Three runs: the content is 2, 1 and 0
- Action: 12001 ticks are computed in each run. The rewind to the tick 2 goes back 11999 ticks and the rewind to the tick 1 goes back 12000 ticks, the window; both are carried out. The rewind to the tick 0 would go back 12001 ticks and is not carried out. ticks_of_longest_rewind is the largest difference, over the three runs, between the two numbers of a pair of `snapshot.rewinds`. longest_rewind is ticks_of_longest_rewind divided exactly by `sim.tick.rate` and by 60, in minutes; §19.5 states it as the most that one rewind goes back
- Expected: ticks_of_window = 12000 ticks; computed F2.py
- Expected: target_of_rewind_one_tick_shorter = 2; computed F2.py
- Expected: rewinds_carried_out_for_rewind_one_tick_shorter = 1; computed F2.py
- Expected: sim_tick_for_rewind_one_tick_shorter = 2; computed F2.py
- Expected: target_of_rewind_of_the_window = 1; computed F2.py
- Expected: rewinds_carried_out_for_rewind_of_the_window = 1; computed F2.py
- Expected: sim_tick_for_rewind_of_the_window = 1; computed F2.py
- Expected: target_of_rewind_one_tick_longer = 0; computed F2.py
- Expected: rewinds_carried_out_for_rewind_one_tick_longer = 0; computed F2.py
- Expected: sim_tick_for_rewind_one_tick_longer = 12001; computed F2.py
- Expected: ticks_of_longest_rewind = 12000 ticks; computed F2.py
- Expected: longest_rewind = 10 minutes; GDD §19.5

### Case 51: commands that reach the server during a rewind

- Rules: F-SNAP.020, F-SNAP.021, F-SNAP.016
- Start: the base match, computed to the tick 26. Five commands reach the server, in this order. First: while the tick 27 is computed, a probe command of the kind `add` with the content 7 from the client of player 0. Second: after F-SNAP.019 was evaluated and before the first replayed tick is computed, while `sim.tick` is 10, a probe command of a match recording with the stamp 15, the player 0, the arrival number 5, the kind `add` and the content 50. Third: while the replayed tick 12 is computed, a probe command of a match recording with the stamp 18, the player 1, the arrival number 5, the kind `add` and the content 3. Fourth: while the replayed tick 14 is computed, a probe command of the kind `add` with the content 9 from the client of player 1. Fifth: after the rewind has ended and the server has taken the waiting commands, a probe command of the kind `add` with the content 1 from the client of player 0
- Action: the tick 27 is computed and the rewind to the tick 17 is carried out. All numbers up to arrival_count_of_player_1 are read before the fifth command reaches the server. The first and the fourth command are rejected by part (a) of F-SNAP.021. The second command waited until `sim.tick` was 17, and F-TICK.007 rejects it, because its stamp is not above 17; a server that received it while `sim.tick` was 10 would apply it in the replayed tick 15. The third command is received and stored with its stamp 18. The fifth command is received as F-TICK.033 and F-TICK.006 state. One more tick is computed, the tick 18, and commands_applied_in_next_tick is the count of commands applied in it. reversible_state_differences compares the reversible state with the saved copy of the tick 17
- Expected: sim.tick = 17; computed F2.py
- Expected: reversible_state_differences = 0; computed F2.py
- Expected: probe.value = 7821; computed F2.py
- Expected: commands_stored = 3; computed F2.py
- Expected: commands_rejected = 2; computed F2.py
- Expected: stamp_of_last_stored_command = 18; computed F2.py
- Expected: arrival_count_of_player_0 = 0; computed F2.py
- Expected: arrival_count_of_player_1 = 0; computed F2.py
- Expected: stamp_of_command_after_rewind = 18; computed F2.py
- Expected: arrival_of_command_after_rewind = 0; computed F2.py
- Expected: commands_applied_in_next_tick = 2; computed F2.py

### Case 52: events in a replayed tick

- Rules: F-SNAP.022, F-SNAP.016
- Start: the small test parameter file. A probe in `step_work` reports in every tick one event `probe_view_event` to the view and one event `probe_system_event` to a second probe. The second probe, in `step_combat`, raises `probe.value` by 1 for each event that it receives from the event list of the tick (F-STATE.018). A probe command of the kind `order` with the stamp 15, the player 0, the arrival number 0 and the content 15
- Action: 15 ticks are computed. The rewind to the tick 15 restores the snapshot of the tick 10 and replays the ticks 11 to 15. The view received one event in each of the 15 ticks and one more in each of the 5 replayed ticks. The second probe received its event in each replayed tick, so that `probe.value` is 15 again. reversible_state_differences compares the reversible state with the saved copy of the tick 15
- Expected: replayed_ticks = 5 ticks; computed F2.py
- Expected: view_events = 20; computed F2.py
- Expected: probe.value = 15; computed F2.py
- Expected: reversible_state_differences = 0; computed F2.py

### Case 53: the order of the state entries of a snapshot, and equal collections

- Rules: F-SNAP.023, F-SNAP.024, F-SNAP.002
- Start: the small test parameter file, in a test build that holds `probe.list`. A probe in `step_work` does this: in the tick 3 it creates three probe things with the `probe.thing_value` 30, 20 and 10 and adds the whole numbers 5 and 2, in this order, to `probe.list`; in the tick 12 it removes both entries of `probe.list` and adds 5 and 2 again, in this order; in the tick 22 it removes both entries and adds 2 and then 5
- Action: 30 ticks are computed. The positions are the positions of the state entries in list (a) of the difference snapshot of the tick 10, counted from 1: the name `probe.list` stands before `probe.thing_value`, the things stand in ascending order of their identifiers, and `sim.tick` and `state.next_identifier` follow. In the tick 20, `probe.list` holds the same entries in the same order as in the state of the snapshot of the tick 10, so the snapshot of the tick 20 does not hold it. In the tick 30 it holds the same entries in another order, so the snapshot of the tick 30 holds it
- Expected: entries_held_by_snapshot_10 = 6; computed F2.py
- Expected: position_of_probe_list = 1; computed F2.py
- Expected: position_of_thing_value_of_thing_1 = 2; computed F2.py
- Expected: position_of_thing_value_of_thing_2 = 3; computed F2.py
- Expected: position_of_thing_value_of_thing_3 = 4; computed F2.py
- Expected: position_of_sim_tick = 5; computed F2.py
- Expected: position_of_next_identifier = 6; computed F2.py
- Expected: probe_list_held_by_snapshot_20 = 0; computed F2.py
- Expected: probe_list_held_by_snapshot_30 = 1; computed F2.py

### Case 54: the event list of the tick

- Rules: F-STATE.018
- Start: the small test parameter file, in a test build that holds `probe.list`. A probe in `step_work` reports in every tick three events `probe_system_event` to a second probe, with the contents 5, 2 and 9, in this order. The second probe has three rules. The first, in `step_movement`, raises `probe.value` by 100 for each event that it receives. The second, in `step_combat`, adds the content of each event that it receives to `probe.list`, in the order in which it receives the events. The third, in `step_control`, raises `probe.value` by 1 for each event that it receives
- Action: one tick is computed, and the three positions are read: each is the position of the content in `probe.list`, counted from 1. A second tick is computed, and the other numbers are read. `probe.value` is 6: the third rule received three events in each of the two ticks, also after the second rule had received them, and the first rule received none, because in the tick 1 no event was reported before `step_movement` and the events of the tick 1 were not kept for the tick 2. list_entries is the count of entries of `probe.list`. state_entries is 5: `sim.tick`, `random.state`, `state.next_identifier`, `probe.value` and `probe.list`; no state entry holds an event
- Expected: list_position_of_5 = 1; computed F2.py
- Expected: list_position_of_2 = 2; computed F2.py
- Expected: list_position_of_9 = 3; computed F2.py
- Expected: probe.value = 6; computed F2.py
- Expected: list_entries = 6; computed F2.py
- Expected: state_entries = 5; computed F2.py

### Case 55: equal ordered maps

- Rules: F-SNAP.024, F-SNAP.002
- Start: the small test parameter file, in a test build that holds `probe.map`. A probe in `step_work` does this: in the tick 3 it adds to `probe.map` the key 5 with the entry 50 and then the key 2 with the entry 20; in the tick 12 it removes both keys and adds the key 2 with the entry 20 and then the key 5 with the entry 50; in the tick 22 it sets the entry of the key 5 to 51; in the tick 32 it removes the key 5 and adds the key 6 with the entry 51
- Action: 40 ticks are computed. In the tick 20, `probe.map` holds the same keys with the same entries as in the state of the snapshot of the tick 10, added in another order, so the snapshot of the tick 20 does not hold it. In the tick 30 one entry differs, and in the tick 40 one key differs while the count of entries and every entry are the same, so the snapshots of the ticks 30 and 40 hold it
- Expected: probe_map_held_by_snapshot_20 = 0; computed F2.py
- Expected: probe_map_held_by_snapshot_30 = 1; computed F2.py
- Expected: probe_map_held_by_snapshot_40 = 1; computed F2.py

## 10. Questions for the owner

- Q-GEN-037
- Q-F2-001
- Q-F2-002
- Q-F2-003
- Q-F2-004
- Q-F2-005 (written for the recommended option)
- Q-F3-015 (written for the recommended option)

## 11. Choices of the specification

| Choice | Rule | Why a player cannot see or use the difference |
|---|---|---|
| The program holds a state registry. The build compares it with the tables of the sections "State" of the rule files, stops for an entry that no table lists or that has another part, and stops for a changeable value that the source text declares outside the world state and outside every function, so that it lives as long as the program. A listed value without an entry does not stop the build | F-STATE.002, F-STATE.003 | A failed build never reaches a player. §15.6 requires that the state of every system is part of the reversible state from the start; the registry is the means by which the build checks it. A program that holds only a part of the rule files, such as the first playable version, keeps no value of the other files and needs no entry for them |
| The ledger also holds the stored commands, the arrival counts and the values with which the server carries out a rewind | F-STATE.005 | These values are the tools of the rewind itself. A player sees none of them; if a snapshot held them, a rewind would undo its own bookkeeping |
| A rule of a step that changes the reversible state reads no value of the ledger | F-STATE.006 | The reversible state after a tick then depends only on the reversible state before it and on the commands of the tick, so the replay of F-SNAP.014 gives the state that the tick had, whatever the ledger holds in the meantime. A player sees none of this. The choice leaves one thing open that a player does see: §15.8 lets a value of the ledger, the time-worm window, open time worms in the world, and no rule of this file or of `F1-numbers-time-jobs.md` states a path by which a value of the ledger changes the reversible state. The rule file of such an effect cannot state the effect until that path is a rule; `STATUS.md` records this under "Defects outside tasks" for the sessions of `T1-crystals-rewind.md` and `T2-time-worms.md` |
| A value that is no state value lives only within one span: one tick that is not a replayed tick, a rewind that follows it, and the taking of the commands that waited. An event to another system is held in a list of the tick that is empty when the tick starts and when it has ended; every rule of the receiving system that is evaluated after the report receives the event, and no rule of a later tick receives it | F-STATE.003, F-STATE.018 | §15.6 requires that the state of every system is part of the reversible state. A value that lived from one tick to the next outside the world state would be restored by no rewind. Within one tick the list is formed again from the same state and the same commands, in a replayed tick as in the first computing, so a rewind needs no copy of it. A rule file whose effect has to reach a later tick lists a state value for it, and the rule of that state value is what a player sees. The order of the rules of a step (F-TICK.023) is not changed by a report |
| The checks of the build for `sim.tick`, `random.state`, `state.next_identifier` and the named values of the ledger read the state registry and no row | F-STATE.004, F-STATE.005 | A failed build never reaches a player. A row with the wrong mark and an entry that agrees with it would pass the comparison of F-STATE.002; a snapshot would then lack the tick number, or a rewind would restore its own bookkeeping |
| Each rule declares the state values that it reads and that it changes, and the program gives it no other state value | F-STATE.015, F-STATE.003, F-STATE.006 | The declaration is the means by which the build checks F-STATE.006 and by which the program leaves out the changes of the ledger in a replayed tick. A failed build never reaches a player |
| A list is walked from its first entry to its last, an ordered map in ascending order of its keys, the cells row by row, things by their identifiers and players by their player numbers, wherever a rule states no other order; a collection that only names things or players does not set the order | F-STATE.007, F-STATE.009, F-STATE.011, F-STATE.014 | §19.4 requires a fixed order and names none. Where the order decides an outcome that a player sees, the rule of that outcome states its own order |
| A walk goes through the entries that existed when it started; it leaves out an entry removed before it was reached and does not reach an entry added during the walk | F-STATE.016 | Every fixed reading gives the same match on every machine. A rule whose outcome depends on entries that it adds during its own walk states its own order, and that rule is what a player sees |
| The build rejects the types of a list of collection types in the whole source text of the simulation | F-STATE.008 | A failed build never reaches a player |
| One counter gives every thing of every kind its identifier, in the order of creation, starting at 1; the counter is part of the reversible state | F-STATE.010 | A player never reads an identifier. The counter has to be reversible: the things that a replay creates again then receive the identifiers that they had, which F-SNAP.016 requires. A thing that is created after a rewind can receive an identifier that a thing of the discarded time had; no state value of the restored reversible state holds an identifier of that time |
| No thing is created when the counter has reached the largest whole number, and the rest of the rule that creates is evaluated | F-STATE.010 | The largest whole number is above 9 times 10 to the power 18. A match of 3 hours has 216,000 ticks, so no match reaches it |
| The identifier of a removed thing is not given to another thing; a stored identifier of a removed thing finds no thing | F-STATE.012, F-STATE.013 | The rule file that stores an identifier states what its rule does when it finds no thing, and that is what a player sees |
| No value of the ledger belongs to a thing. An identifier that is read from the ledger or from a command finds the thing that has the identifier at that moment, which after a rewind can be a thing created after the rewind | F-STATE.013, F-STATE.017 | A value of the ledger that belonged to a thing would stay when a rewind removes the thing. Today the only values of the ledger that hold identifiers are the stored and the discarded commands: a replay applies a stored command in the tick in which it was first applied, when the things are the same, and no rule applies a discarded command. A rule file that keeps an identifier in another value of the ledger states what its rule does after a rewind, and that is what a player sees |
| A snapshot is compared with the state of the snapshot before it, entry by entry; a state entry that was changed and has its earlier value again is not stored. The entries are ordered by name, then by owner. Two lists with the same entries in the same order are equal, and two ordered maps with the same keys and the same entries are equal, in whatever order the entries were added | F-SNAP.001, F-SNAP.002, F-SNAP.003, F-SNAP.023, F-SNAP.024 | Every form of storing gives the same restored world. The form decides only how much memory the snapshots take, and the fixed order makes `snapshot.stored` the same in every bit on every machine (F-TICK.031) |
| Snapshot ticks are the ticks whose number is a whole multiple of the snapshot interval, and the start of the match has a full snapshot | F-SNAP.004, F-SNAP.005, F-SNAP.006 | Another phase of the same interval restores the same worlds and changes the length of a replay by less than one interval |
| A snapshot interval below 1 tick and a window below the rewind allowance stop the build | F-SNAP.008 | A failed build never reaches a player |
| The oldest snapshot that is kept is the last one that is not younger than the kept ticks, so one snapshot is older than them; when older snapshots are removed, it becomes a full snapshot | F-SNAP.007 | Without it, a rewind of the full window from a tick that is no snapshot tick would find no snapshot at or before its target. The player sees only that the rewind is possible |
| The tick in which a rewind is ordered is computed to its end, and the rewind is carried out before the next commands are received and before a further tick is computed | F-SNAP.009 | The rest of that tick changes values of the reversible state, which the rewind replaces, and it lasts 0.05 s at the provisional tick rate. The result is the same as if the order had been applied at the very end of the tick |
| A rewind whose target lies before the start of the match, after the present tick, farther back than the window, or before the oldest snapshot is not carried out | F-SNAP.010 | The rule file of rewind requests lets a player request only what the rewind allowance permits, which lies inside these limits (F-SNAP.007, F-SNAP.008). The rule only keeps two programs equal if a later rule has a defect |
| The snapshots after the target are removed, and the replay saves no snapshot | F-SNAP.012, F-SNAP.015 | Those snapshots hold a world that no longer exists. Between the restored snapshot and the target lies no snapshot tick, so the replay has none to save |
| While a rewind is carried out, the server receives no command; the commands wait until the rewind has ended | F-SNAP.020 | A command that the server received during the replay could carry a stamp that is not above the target, and the replay would apply it; the world after the rewind would then differ from the world that the tick had. The wait lasts for the shown replay, which is at most one snapshot interval of game time at the speed of play. §19.5 states that the server rejects the waiting commands of the players afterwards, and that a pause is the one command that it takes during the shown replay |
| In a replayed tick every change of a value of the ledger is left out | F-SNAP.015 | §15.3 requires that a rewind does not change what was spent. The ledger already holds what the replayed ticks did when they were first computed; a second change would count it twice |
| `snapshot.replaying`, `snapshot.rewind_pending` and `snapshot.rewind_target` are stored values of the ledger | F-SNAP.009, F-SNAP.014 | They exist so that the order of a rewind survives from `step_commands` to the end of the tick and so that the program knows a replayed tick. A player sees none of them |

## 12. Change history

- Version 1, 2026-12-09: first version, task `PP1-02a`.
- Version 2, 2026-12-09: corrected after the reviews `docs/tasks/PP1-02b-review.md` and `docs/tasks/PP1-02c-review.md`, task `PP1-02d`. New rules F-STATE.014 to F-STATE.017 and F-SNAP.019 to F-SNAP.023; F-STATE.004 and F-STATE.005 name no rule file; F-SNAP.009 and F-SNAP.013 are split; new questions Q-F2-003 and Q-F2-004; cases 1 to 8, 10 to 13, 15, 20, 22, 30 to 32, 40, 43 and 45 changed; new cases 46 to 53; section 8 and section 11 corrected.
- Version 3, 2026-12-09: corrected after the closing review `docs/tasks/PP1-02e-review.md`, task `PP1-02f`. F-STATE.003 states the time within which a value that is no state value lives and the check of the build; new rule F-STATE.018, the event list of the tick; F-STATE.004 and F-STATE.005 state that their checks read the state registry and no row; F-SNAP.023 keeps the key and the order, and the new rule F-SNAP.024 states when two values are equal; F-SNAP.002 and F-SNAP.022 cite the new rules; cases 3, 4, 47, 52 and 53 changed; new cases 54 and 55; section 9 ("A test build", "Probe values", "The walk of a probe", "Probe events", "What a test counts"), the coverage table and section 11 corrected.
- Version 4, 2026-12-09: status "reviewed" after the second closing review `docs/tasks/PP1-02g-review.md`, task `PP1-02g`, which found no open difference. No rule and no case changed.
- Version 5, 2026-12-09: section 8 receives the seven rows of the interactions with `A1-automated-build.md` (`spec/README.md`, section 10.5), task `PP1-03a`: the record of a tick reads the seven state values of this file (A-CI.017). No rule, no case and no number changed.
- Version 6, 2026-12-09: section 8 receives the seven rows of the interactions with `F3-parameters-match-setup.md` (`spec/README.md`, section 10.5), task `PP1-04a`: match setup sets the starting values, the rules of this file read the count of players of the match. No rule, no case and no number changed.
- Version 7, 2026-12-09: 6 rows of section 8 corrected for version 2 of `F3-parameters-match-setup.md` (`spec/README.md`, section 10.5), task `PP1-04d`: the rule of match setup that gives the state values their starting values is F-SETUP.035, not F-SETUP.002. No rule, no case and no number changed.
- Version 8, 2026-12-10: section 8 receives the four rows of the interactions with `N1-protocol-server-bridge.md` (`spec/README.md`, section 10.5), task `PP1-05a`: the server reads `snapshot.rewinds` for the rewind count of a view and of a command, and the snapshot functions of the C interface read and change `state.next_identifier`. No rule, no case and no number changed.
- Version 9, 2026-12-10: section 8 receives two rows for version 2 of `N1-protocol-server-bridge.md` (`spec/README.md`, section 10.5), task `PP1-05d`: the function of the C interface that restores a snapshot changes `snapshot.stored` and `snapshot.rewind_pending` (N-FFI.009). No rule, no case and no number changed.
- Version 10, 2026-12-10: brought in line with the owner's answers of 2026-12-10 (`docs/decisions/2026-12-10-form-answers.md`, `docs/decisions/2026-12-10-gdd-changes-applied.md`) by the change procedure, task `PP1-22`. F-SNAP.022 reports an event to the view in a replayed tick as in every other tick (`Q-F2-004`, option 2); F-SNAP.009 names the reading of the pause of F-SETUP.028 as the act before its own reading (`Q-F3-008`); F-SNAP.014 defines the shown replay and carries, with F-SNAP.022, the line `Question:` of `Q-F2-005`; F-SNAP.020 excepts the command `pause` during the shown replay (`Q-F3-015`). F-STATE.004 and F-STATE.005 name the kinds that §15.2 and §19.5 now list; the kinds (s) to (y) of F-STATE.004 have new letters. Case 52 expects the events of the replayed ticks in the view. The coverage table follows the sentences of §15.2, §19.4 and §19.5 as they stand; two rows of section 11 changed. The status is "draft" until the closing review `PP1-21e`.
- Version 11, 2026-12-10: corrected after the reviews `docs/tasks/PP1-21b-review.md` and `docs/tasks/PP1-21c-review.md`, task `PP1-21d`, and set to "reviewed" (`docs/decisions/2026-12-10-faster-procedure.md`, section 2). Case 23 holds the kept game time of a match of 2 players, 20 minutes, and of a match of 8 players, 80 minutes, with the source "GDD §19.5", and the kept ticks of both (difference 4 of `PP1-21c`). No rule changed.
- Version 12, 2026-12-12: step d of task `HX-13`, after the review `docs/tasks/HX-13-review.md` (difference 8): case 8 starts on a map of 3 cells and 2 rows as section 9 of `F1-numbers-time-jobs.md` defines it, with full rows, since the height of a map counts rows (§3.2 as task `HX-05` wrote it). No rule and no expected number changed; the status stays "reviewed".
