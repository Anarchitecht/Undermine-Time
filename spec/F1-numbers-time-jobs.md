# F1 Numbers, time and parallel jobs

## 1. Header

- Systems: `F-FIX`, `F-TICK`, `F-JOBS`
- GDD sections: §19.3, §19.4
- Needs: F3-parameters-match-setup.md, W1-terrain.md
- Status: reviewed
- Version: 20

## 2. Function

The simulation computes every number of a match with whole numbers and fixed-point numbers, so that the same commands give the same match on every computer. It advances in ticks, applies the commands of the players at the start of the tick they are stamped with, and evaluates the rules of all systems in one fixed order of steps. It draws every random number from one generator whose state a rewind restores. It divides the work of a step among parallel jobs, one for each region of the map, a range of columns and a range of rows of hexagonal cells, in a way that gives the same result for every thread count. A player sees none of this directly: the player sees that a rewind and a match recording repeat the match exactly.

## 3. Coverage of the GDD

| GDD section | Sentence | Stated by |
|---|---|---|
| §19.3 | The repository holds one Rust workspace and one Godot project: | Other file: `A1-automated-build.md` states the parts of the repository that the automated build builds |
| §19.3 | `crates/sim` Rust library, no standard library | Other file: `A1-automated-build.md` states the build without the standard library |
| §19.3 | `crates/protocol` Rust library, no standard library | Other file: `N1-protocol-server-bridge.md` states the messages and their encoding |
| §19.3 | `crates/server` Rust program | Other file: `N1-protocol-server-bridge.md` states the match server |
| §19.3 | `crates/godot-bridge` Rust library loaded by Godot | Other file: `N1-protocol-server-bridge.md` states the bridge |
| §19.3 | `crates/sim-ffi` Rust library with a C interface | Other file: `N1-protocol-server-bridge.md` states the C interface |
| §19.3 | `godot/` Godot project | Other file: `N1-protocol-server-bridge.md` states what the bridge hands to the Godot project |
| §19.3 | The simulation needs no standard library. | Other file: `A1-automated-build.md` states the build without the standard library |
| §19.3 | Rust's standard library is the part of Rust that calls | Explanation: defines a term of the language Rust; no rule of the simulation follows from it |
| §19.3 | `crates/sim` is written without it. | Other file: `A1-automated-build.md` states the build without the standard library |
| §19.3 | Rust calls such code `no_std`: it uses only the core | Explanation: names the kind of code; the rule is the sentence before it |
| §19.3 | This costs little, because a deterministic simulation must not read | F-TICK.031 |
| §19.3 | The library gets each of the four things it would otherwise | Explanation: introduces the list of four items that follows |
| §19.3 | Memory: the program that embeds the library supplies the allocator. | Other file: `N1-protocol-server-bridge.md` states what the embedding program supplies |
| §19.3 | Time: the simulation counts ticks (§19.4) and never reads a clock. | F-TICK.001, F-TICK.002 |
| §19.3 | Randomness: a seeded random generator whose state is part of | F-TICK.024, F-TICK.025, F-TICK.026, F-TICK.036 |
| §19.3 | The server forms the seed by chance when a match with | Other file: `F3-parameters-match-setup.md` states who forms the seed and who learns it |
| §19.3 | A match between computer players and a test name their seed. | Other file: `F3-parameters-match-setup.md` states the seed that a setup names |
| §19.3 | Parallel work: the simulation splits a tick's work into independent jobs | F-JOBS.001, F-JOBS.005 |
| §19.3 | Consequence: `crates/sim` compiles for any processor that Rust's compiler supports | Explanation: follows from the build without the standard library, which `A1-automated-build.md` states |
| §19.3 | Godot scripts hold no rules. | Other file: `N2-player-views.md` states that a number reaches Godot only as part of a view |
| §19.3 | GDScript, Godot's own scripting language, is used for scene logic: | Explanation: describes what the scripts of the Godot project do; they hold no rule |
| §19.3 | Any number that decides an outcome — a range, a cost, | Other file: `N2-player-views.md` states that a number reaches Godot only as part of a view |
| §19.3 | Consequence: a balance change is a change to Rust code and | Explanation: follows from the sentence before it |
| §19.4 | The simulation advances in fixed steps called ticks, 20 per second | F-TICK.001, F-TICK.002, F-TICK.035 |
| §19.4 | Every timer, speed and rate in this document converts to whole | F-TICK.003, F-TICK.004, F-TICK.032 |
| §19.4 | Godot draws at the display's frame rate and places each object | Other file: `V3-units-buildings-look.md` states how a unit is drawn between two ticks |
| §19.4 | The same starting state and the same commands always produce the | F-TICK.009, F-TICK.011, F-TICK.012, F-TICK.013, F-TICK.014, F-TICK.015, F-TICK.016, F-TICK.017, F-TICK.018, F-TICK.019, F-TICK.020, F-TICK.021, F-TICK.022, F-TICK.023, F-TICK.031 |
| §19.4 | Determinism is required for three things: a rewind restores a snapshot | Explanation: gives the reason for F-TICK.031 |
| §19.4 | The simulation achieves determinism with four rules: | Explanation: introduces the list of four items that follows |
| §19.4 | No floating-point numbers in the rules. | F-FIX.001 |
| §19.4 | Floating-point results can differ between processors and compiler settings. | Explanation: gives the reason for F-FIX.001 |
| §19.4 | The simulation uses fixed-point numbers: integers that count fixed fractions | F-FIX.001, F-FIX.002, F-FIX.003, F-FIX.004, F-FIX.005, F-FIX.006, F-FIX.007, F-FIX.008, F-FIX.009, F-FIX.010, F-FIX.018, F-FIX.019, F-FIX.020, F-FIX.021, F-FIX.022 |
| §19.4 | Functions such as the exponentials in tower cost (§4.2), market prices | F-FIX.011, F-FIX.012, F-FIX.013, F-FIX.014, F-FIX.015, F-FIX.016 |
| §19.4 | Godot converts positions to floating point only for drawing, and applies | Other file: `V2-terrain-water-drawing.md` states the ratio of level height to cell width in drawing |
| §19.4 | Ordered collections only. | Other file: `F2-state-snapshots.md` states the ordered collections of the world state |
| §19.4 | The rules iterate over lists and ordered maps, never over hash | Other file: `F2-state-snapshots.md` states the ordered collections of the world state |
| §19.4 | Commands are stamped with a tick. | F-TICK.005, F-TICK.007, F-TICK.033 |
| §19.4 | The server applies each command at the start of its tick, | F-TICK.005, F-TICK.006, F-TICK.008, F-TICK.010, F-TICK.034 |
| §19.4 | The first player changes with every tick: in tick \(n\) | F-TICK.006, F-TICK.008 |
| §19.4 | Simultaneous rewind requests (§15.4) follow from this rule. | Other file: `T1-crystals-rewind.md` states how rewind requests of one tick resolve |
| §19.4 | Parallel jobs write separate data. | F-JOBS.003 |
| §19.4 | A job — for example the water flow of one map region | F-JOBS.001, F-JOBS.002, F-JOBS.003, F-JOBS.006, F-JOBS.007 |
| §19.4 | No job reads what another job of the same rule writes. | F-JOBS.003 |
| §19.4 | The results merge in a fixed order. | F-JOBS.004, F-JOBS.007 |
| §19.4 | The outcome is therefore the same with 1 thread or 16, | F-JOBS.005 |
| §19.4 | The server must step the simulation at least 20 times faster | F-TICK.030 |
| §19.4 | A rewind does not need this speed, because its replay is | Other file: `N1-protocol-server-bridge.md` states the real time in which the server computes a replayed tick |
| §19.4 | The requirement stays as the measure by which the largest map | Question: Q-A1-002 |
| §19.4 | Water flow and terrain settling may update every few ticks instead | F-TICK.027, F-TICK.028, F-TICK.035 |
| §19.4 | The interval is 4 ticks, which gives 5 updates per second | F-TICK.027, F-TICK.028 |
| §19.4 | Soil sliding (§6.3) is terrain settling: slides are processed only in | F-TICK.029, F-TICK.035 |
| §19.4 | The number is 500 (provisional), which is 2,500 slides per second | F-TICK.029 |

## 4. State

| Name | Type | Unit | Range | Start | Kind |
|---|---|---|---|---|---|
| `sim.tick` | whole number (F-FIX.001) | ticks | 0 to the largest whole number | 0 | reversible |
| `random.state` | number without sign, as F-TICK.024 states | none | 0 to two to the power param:sim.number.bit_count, minus 1 | the seed of the match, which match setup sets (`F3-parameters-match-setup.md`) | reversible |
| `command.arrival_count` | whole number (F-FIX.001), one for each player | none | 0 to the largest whole number | 0 | ledger |
| `command.stored` | list of commands, each with its stamp, its player number and its arrival number, in the order in which the server stored them (F-TICK.005) | none | 0 commands or more | the empty list | ledger |

## 5. Rules

### F-FIX.001

The simulation holds every quantity as a whole number or as a fixed-point number (F-FIX.002) and uses no floating-point number. A whole number is a signed integer of param:sim.number.bit_count bits. The largest whole number is two to the power (param:sim.number.bit_count minus 1), minus 1, and the smallest whole number is the negative of the largest.

Origin: GDD §19.4

### F-FIX.018

Each single sum, difference and product of whole numbers is formed exactly. A result above the largest whole number is then replaced by the largest whole number, and a result below the smallest whole number by the smallest whole number, before the next operation uses the result. This replacing is called limiting. A rule whose statement says that its values are exact forms them without limiting.

Origin: GDD §19.4

### F-FIX.002

A fixed-point number is a whole number, called its raw value, that counts smallest units. The smallest unit is 1 divided by two to the power param:sim.fixed.fraction_bit_count. The value of a fixed-point number is its raw value multiplied by the smallest unit. The largest and the smallest fixed-point number have the largest and the smallest whole number as raw values. Two fixed-point numbers are compared by their raw values. A whole number that is compared with a fixed-point number is first converted by F-FIX.020.

Origin: GDD §19.4

### F-FIX.003

The sum, the difference and the negative of fixed-point numbers are fixed-point numbers whose raw values are the sum, the difference and the negative of the raw values, limited as F-FIX.018 states. A whole number that is added to a fixed-point number or subtracted from one, or from which a fixed-point number is subtracted, is first converted by F-FIX.020.

Origin: GDD §19.4

### F-FIX.004

The default rounding turns an exact value into a whole number: the whole number with the smallest distance from the exact value, and, where two whole numbers have the same distance, the one of the two that is farther from 0.

Origin: GDD §19.4

### F-FIX.019

Rounding an exact value to a fixed-point number gives the raw value in this way: the exact value is divided exactly by the smallest unit, the quotient is rounded by the default rounding of F-FIX.004, and the result is limited as F-FIX.018 states.

Origin: GDD §19.4

### F-FIX.005

The product of two fixed-point numbers, or of a fixed-point number and a whole number, is the exact product of their values, rounded to a fixed-point number by F-FIX.019.

Origin: GDD §19.4

### F-FIX.006

The quotient of two numbers of which at least one is a fixed-point number, and the quotient of two whole numbers that a rule uses as a fixed-point number, is the exact quotient of their values, rounded to a fixed-point number by F-FIX.019. Where the divisor is 0, the quotient is the largest fixed-point number if the dividend is above 0, the smallest fixed-point number if the dividend is below 0, and 0 if the dividend is 0.

Origin: GDD §19.4

### F-FIX.007

A fixed-point number is converted to a whole number by one of four roundings of its value, and the rule that converts names the rounding: down, to the largest whole number that is not above the value; up, to the smallest whole number that is not below the value; toward 0, which is down for a value above 0 and up for a value below 0; or the default rounding of F-FIX.004. A rule that names no rounding uses the default rounding.

Origin: GDD §19.4

### F-FIX.020

A whole number is converted to the fixed-point number whose raw value is the exact product of the whole number and two to the power param:sim.fixed.fraction_bit_count, limited as F-FIX.018 states.

Origin: GDD §19.4

### F-FIX.008

The whole quotient of two whole numbers is their exact quotient rounded down (F-FIX.007), and the remainder is the dividend minus the product of the divisor and the whole quotient. Where the divisor is 0, the whole quotient is the largest whole number if the dividend is above 0, the smallest whole number if the dividend is below 0, and 0 if the dividend is 0, and the remainder is 0.

Origin: GDD §19.4

### F-FIX.009

The build converts every parameter that has a value, whose decimal text holds a decimal point and whose identifier does not end with `_percent` to a fixed-point number: the exact value of the text is divided exactly by the smallest unit, and the quotient is rounded by the default rounding of F-FIX.004 to the raw value. The raw value is not limited: if it lies above the largest whole number or below the smallest whole number, the build fails and produces no program.

Origin: GDD §19.4

### F-FIX.021

The build reads every parameter that has a value and whose decimal text holds no decimal point as the whole number of that value. Two kinds of parameter are not read in this way: a parameter whose identifier ends with `_percent` (F-FIX.010), and the offset and the two multipliers that F-TICK.024 reads. The build fails and produces no program if the value lies above the largest whole number or below the smallest whole number. The build also fails if a rule uses a parameter that is not read as a whole number in a place where the statement of the rule needs a whole number: as an operand of F-FIX.008, as the exponent of a power of two, or as a count of bits, of terms, of ticks, of cells or of soil slides.

Origin: GDD §19.4

### F-FIX.022

The build fails and produces no program if a rule that the program holds cites a parameter whose entry in the parameter file is marked `value_missing`. A parameter whose entry is marked `formula_only` is computed by the build as `F3-parameters-match-setup.md` states.

Origin: GDD §19.4

### F-FIX.010

The build converts a parameter whose identifier ends with `_percent` as a ratio, whether or not its decimal text holds a decimal point: the exact value of its decimal text is divided exactly by one hundred, and the exact quotient is converted to a fixed-point number as F-FIX.009 states.

Origin: GDD §19.4

### F-FIX.011

The working unit is 1 divided by two to the power param:sim.function.work_bit_count. A working value is an exact whole number that counts working units. The working value of the natural logarithm of two is the whole number that the default rounding of F-FIX.004 gives for the exact natural logarithm of two divided by the working unit. It is a constant of the program.

Origin: GDD §19.4

### F-FIX.012

The exponential of a fixed-point number x is computed in these parts. In them every value is a working value (F-FIX.011): an exact whole number that is not limited. L is the working value of the natural logarithm of two, and W is two to the power param:sim.function.work_bit_count. (a) The value s is the raw value of x multiplied by two to the power (param:sim.function.work_bit_count minus param:sim.fixed.fraction_bit_count). (b) The value k is s divided by L, rounded down, and the value r is s minus the product of k and L. (c) The sum and the term both start as W. For i from 1 to param:sim.function.term_count, in ascending order: the term becomes the term multiplied by r, divided by W, rounded down; the term then becomes the term divided by i, rounded down; the sum then rises by the term. (d) The result is the exact value of the sum multiplied by two to the power k and by the working unit, rounded to a fixed-point number by F-FIX.019. The formulas of §4.2, §5.3, §5.5, §5.7, §8.2, §8.4, §8.7, §8.8, §12.1, §12.3 and §12.5 use the exponential.

Origin: GDD §19.4

### F-FIX.013

The natural logarithm of a fixed-point number x whose raw value is above 0 is computed in these parts, with exact working values that are not limited and with L and W of F-FIX.012. (a) The value n is the largest whole number for which two to the power n is not above the raw value of x. (b) The value m is the raw value of x multiplied by two to the power (param:sim.function.work_bit_count minus n). (c) The value s is (m minus W) multiplied by W, divided by (m plus W), rounded down. (d) The value q is s multiplied by s, divided by W, rounded down. (e) The sum and the term both start as s. For j from 1 to param:sim.function.term_count, in ascending order: the term becomes the term multiplied by q, divided by W, rounded down; the sum then rises by the term divided by (j plus j plus 1), rounded down. (f) The result is the exact value of ((n minus param:sim.fixed.fraction_bit_count) multiplied by L, plus the sum, plus the sum) multiplied by the working unit, rounded to a fixed-point number by F-FIX.019. For a fixed-point number whose raw value is 0 or below 0, the result is the smallest fixed-point number. The formulas of §4.2 and §8.8 use the natural logarithm.

Origin: GDD §19.4

### F-FIX.014

The square root of a fixed-point number x whose raw value is above 0 is the fixed-point number whose raw value is the largest whole number whose square is not above the product of the raw value of x and two to the power param:sim.fixed.fraction_bit_count. The square and the product are exact and are not limited. For a fixed-point number whose raw value is 0 or below 0, the result is 0. The formula of §7.8 uses the square root.

Origin: GDD §19.4

### F-FIX.017

The whole cube root of a whole number v that is above 0 is the largest whole number whose cube is not above v. The cube is exact and is not limited. For a whole number that is 0 or below 0, the result is 0. The formula of §12.4 uses the whole cube root.

Origin: GDD §19.4
Status: withdrawn
Withdrawn by: docs/decisions/2026-12-10-form-answers.md

### F-FIX.015

For every fixed-point number x for which the result of F-FIX.012 is below the largest fixed-point number, that result differs from the exact exponential of the value of x by at most the smallest unit plus the exact exponential divided by two to the power param:sim.function.error_bit_count.

Origin: GDD §19.4

### F-FIX.016

For every fixed-point number x whose raw value is above 0, the result of F-FIX.013 differs from the exact natural logarithm of the value of x by at most the smallest unit.

Origin: GDD §19.4

### F-TICK.001

`sim.tick` is the count of ticks that the simulation has computed. The tick that is computed while `sim.tick` has the value n minus 1 has the tick number n. In `step_count` of every tick (F-TICK.020), `sim.tick` rises by 1.

Origin: GDD §19.4

### F-TICK.002

The game time of the simulation, in seconds, is `sim.tick` divided exactly by param:sim.tick.rate. A rule that needs the time reads `sim.tick`; no rule reads a clock.

Origin: GDD §19.4

### F-TICK.003

A duration is converted to a whole count of ticks: the duration in seconds is multiplied exactly by param:sim.tick.rate, and the product is rounded to a whole number in one of two ways. (a) A duration that is formed from parameters alone, which is one parameter or a sum, a product or a quotient of parameters, is formed exactly from the decimal texts of the parameters, and the product is rounded up (F-FIX.007). (b) Every other duration is a fixed-point number that a rule computed; it enters with its value, and the product is rounded by the default rounding of F-FIX.004. A duration in minutes is first multiplied exactly by sixty. A duration below 0 gives 0 ticks. A count above the largest whole number is limited as F-FIX.018 states.

Origin: GDD §19.4

### F-TICK.004

A rate per second is converted to an amount per tick: the rate is divided exactly by param:sim.tick.rate, and the exact quotient is rounded to a fixed-point number by F-FIX.019. (a) A rate that is formed from parameters alone, which is one parameter or a sum, a product or a quotient of parameters, is formed exactly from the decimal texts of the parameters; a parameter whose identifier ends with `_percent` enters as its decimal text divided exactly by one hundred. (b) Every other rate is a fixed-point number that a rule computed, and it enters with its value. A rate per minute is divided exactly by the product of sixty and param:sim.tick.rate before the one rounding. A speed is a rate in cells per second. A parameter per second squared is not converted by this rule: the rule that cites it computes its formula in seconds and converts the result of the formula.

Origin: GDD §19.4

### F-TICK.005

Every command that the server stores carries three whole numbers: the stamp, which is the tick number of the tick in which the command is applied; the player number of the player who gave the command; and the arrival number. When the server receives a command and does not reject it, it adds the command with the three numbers to the end of `command.stored`. A command stays in `command.stored` after it was applied, and a replay applies it with the stored numbers. The server compares no command with an earlier one: a command with the same content as an earlier command is a command of its own. A rewind does not restore `command.stored` from a snapshot; the rule file `F2-state-snapshots.md` states which commands a rewind removes from it.

Origin: GDD §19.4

### F-TICK.033

When the server receives a command from the client of a player, it sets the stamp of the command to `sim.tick` plus 1, limited as F-FIX.018 states, and the player number of the command to the player number of that player.

Origin: GDD §19.4

### F-TICK.034

The server receives a command only between two ticks: before `step_commands` of the first tick starts, or after `step_snapshot` of one tick has ended and before `step_commands` of the next tick starts. A command that reaches the server while a tick is computed waits. The waiting commands are received after `step_snapshot` of that tick has ended, in the order in which they reached the server.

Origin: GDD §19.4

### F-TICK.006

When the server receives a command from the client of a player, the arrival number of the command is the value of `command.arrival_count` of that player, and `command.arrival_count` of that player then rises by 1, limited as F-FIX.018 states.

Origin: GDD §19.4

### F-TICK.007

A command of a match recording reaches the server with its stamp, its player number and its arrival number, and the server changes none of the three and does not change `command.arrival_count`. The server rejects such a command if its stamp is not above the value of `sim.tick` at the moment at which the server receives it (F-TICK.034), or if its player number is not a player number of the match: the server does not add it to `command.stored`, the simulation does not apply it, and no state value changes.

Origin: GDD §19.4

### F-TICK.008

In `step_commands` of the tick with the tick number n, the commands of `command.stored` whose stamp equals n are applied one after another, each completely before the next, in this order. First by player: the first player is the player whose player number equals the remainder of n divided by the count of players (F-FIX.008); the other players follow in ascending player number, and the player with the player number 0 follows the player with the highest player number. Then, for the commands of one player, in ascending arrival number; two commands of one player with the same arrival number are applied in the order in which they stand in `command.stored`. The player numbers are the whole numbers from 0 to the count of players minus 1; the count of players is the count at the start of the match and includes eliminated players. The count of players and the player numbers are values that match setup sets and that `F3-parameters-match-setup.md` lists. The commands of an eliminated player are applied in this order like the commands of every other player; the rule that rejects the command of an eliminated player in `step_commands` is a rule of `S5-zone-victory.md`.

Origin: GDD §19.4
Question: Q-F1-007

### F-TICK.009

Computing one tick evaluates these steps in this order, each step completely before the next: `step_commands`, `step_behaviour`, `step_movement`, `step_work`, `step_combat`, `step_terrain`, `step_water`, `step_removal`, `step_control`, `step_sight`, `step_count`, `step_snapshot`.

Origin: GDD §19.4

### F-TICK.010

`step_commands` is the step in which the commands of the players are applied (F-TICK.008). For each command, the rules that state what the command changes when it is applied, and the rules that reject the command at that moment, are evaluated in this step, before the next command is applied. All these rules of `step_commands`, of every kind of command, have one order, the order that F-TICK.023 states for the rules of a step: the rules that are followers of no rule in ascending order of their rule identifiers, and the followers of a rule directly after it. A rule of `step_commands` whose statement names another rule of `step_commands` as the rule that it follows is a follower of that rule, also when the two rules are rules of different kinds of command. The rules of one command are evaluated one after another, each completely before the next, in that one order; a rule that is not a rule of the command is left out. A rule that is a follower of a rule that is not a rule of the command keeps the place that it has in the one order: it is not evaluated among the rules that are followers of no rule. The build failure that F-TICK.023 states for a rule that is a follower of itself holds for these rules.

Origin: GDD §19.4

### F-TICK.011

`step_behaviour` is the step in which units, workers, spies and buildings choose, without a new command, a target, a path or a piece of work, and in which the under-attack state of each player is set. No rule of this step changes a position, changes hit points or changes a stock of a resource.

Origin: GDD §19.4

### F-TICK.012

`step_movement` is the step in which positions change: the positions of units, gliders, trade carriers, mutants and time worms. A movement that a gate, a wall, a cliff or another unit stops is stopped in this step.

Origin: GDD §19.4

### F-TICK.013

`step_work` is the step in which work and timers advance: digging, building, raising, repairing, carrying, farming, forestry, mining, recycling, the market, recruiting, forging, research, the opening and closing of gates, the building of gliders. The timers of these activities are counted in this step, and the stocks of resources and the hit points that these activities change are changed in this step.

Origin: GDD §19.4

### F-TICK.014

`step_combat` is the step in which hit points change by an action of a unit or a building: attacks, tower fire, anti-air fire, healing, conversion, sabotage and blasts. The owner of a unit or of a building that a conversion changes, and the cells that a blast changes, are changed in this step.

Origin: GDD §19.4

### F-TICK.015

`step_terrain` is the step in which the terrain changes without the direct work of a worker: soil slides, terrain settling, structural support and collapse.

Origin: GDD §19.4

### F-TICK.016

`step_water` is the step in which water changes: sources, flow, pooling, flooding, mud, sluices and pumps.

Origin: GDD §19.4

### F-TICK.017

`step_removal` is the step in which units whose hit points are 0 and structures whose hit points are 0 leave the world and leave what the rule that removes them states.

Origin: GDD §19.4

### F-TICK.018

`step_control` is the step in which the standing of the players is counted from the result of the earlier steps of the tick: zones of control, population, housing, crystals, the countdown, elimination and victory.

Origin: GDD §19.4

### F-TICK.019

`step_sight` is the step in which what each player sees is brought up to date: sight, the map state of each cell, detection of spies and the intelligence count.

Origin: GDD §19.4

### F-TICK.020

`step_count` is the step in which F-TICK.001 is evaluated. No other rule is evaluated in this step.

Origin: GDD §19.4

### F-TICK.021

`step_snapshot` is the last step of a tick. In it the server saves a snapshot, in the ticks that the rule file of snapshots states (`F2-state-snapshots.md`), and no rule changes a value of the reversible state.

Origin: GDD §19.4

### F-TICK.022

The steps that F-TICK.009 lists are all the steps of a tick. The statement of every rule that is evaluated in a tick names its step, and a rule whose activity one of F-TICK.010 to F-TICK.021 lists names the step of that list, whichever state values the rule changes. No rule changes a state value outside a step, with four exceptions: the receiving of a command between two ticks (F-TICK.005, F-TICK.006, F-TICK.034), match setup, which `F3-parameters-match-setup.md` states, the restoring of a snapshot, which `F2-state-snapshots.md` states, and the acts of the server on the departure of a player, on a pause that is ordered during a pause or during the shown replay of a rewind, and on the pause player and the pause queue, which F-SETUP.045, F-SETUP.046, F-SETUP.047 and F-SETUP.049 state, and the same acts that a server started without clients makes from a match recording (F-SETUP.051).

Origin: GDD §19.4

### F-TICK.023

Within one step other than `step_commands`, the rules of that step are evaluated one after another, each completely before the next. A rule whose statement names a rule of the same step as the rule that it follows is a follower of that rule. The rules that are followers of no rule are evaluated in ascending order of their rule identifiers: first by system identifier, compared character by character by character code, then by the number of the rule. Directly after a rule, its followers are evaluated in ascending order of their rule identifiers, and each follower is evaluated together with its own followers before the next follower. A rule has the same place in this order in every tick, also in a tick in which the rule that it follows changes no state value. The build fails and produces no program if a rule is a follower of itself through one or more rules. In `step_commands` the order of F-TICK.008 and F-TICK.010 holds in place of this order.

Origin: GDD §19.4

### F-TICK.024

A draw changes `random.state` and gives one drawn number. `random.state`, the drawn number and every value of the parts are exact numbers from 0 to M minus 1, where M is two to the power param:sim.number.bit_count; they are not whole numbers of F-FIX.001 and are not limited. Xor is the exclusive or of the bits of two such numbers. (a) `random.state` becomes the remainder of (`random.state` plus param:sim.random.state_offset) divided by M. (b) The value z starts as the new `random.state`. (c) The value z becomes the remainder of the product of (z xor (z divided by two to the power param:sim.random.first_shift, rounded down)) and param:sim.random.first_multiplier, divided by M. (d) The value z becomes the remainder of the product of (z xor (z divided by two to the power param:sim.random.second_shift, rounded down)) and param:sim.random.second_multiplier, divided by M. (e) The drawn number is z xor (z divided by two to the power param:sim.random.third_shift, rounded down). The build reads the offset and the two multipliers as numbers from 0 to M minus 1, and it fails and produces no program if one of them lies outside this range. The build reads the three shifts as whole numbers (F-FIX.021), and it fails and produces no program if one of them is below 0. A shift that is not below param:sim.number.bit_count is accepted, and z divided by two to the power of that shift, rounded down, is then 0. No rule uses the drawn number directly: a rule draws by F-TICK.025 or by F-TICK.036.

Origin: GDD §19.3
Question: Q-F1-006

### F-TICK.025

A draw below a whole number n makes one draw of F-TICK.024 and gives the whole number that is the exact product of the drawn number and n, divided by two to the power param:sim.number.bit_count, rounded down. For n below 1 the draw is made and the result is 0.

Origin: GDD §19.3

### F-TICK.036

A draw of a fraction makes one draw of F-TICK.024 and gives the fixed-point number whose raw value is the drawn number divided by two to the power (param:sim.number.bit_count minus param:sim.fixed.fraction_bit_count), rounded down. The result is not below 0 and is below the fixed-point number of the value 1.

Origin: GDD §19.3

### F-TICK.026

Every rule that needs a random number makes a draw of F-TICK.025 or of F-TICK.036 from the one `random.state`, at the moment at which the rule is evaluated in the order of F-TICK.009 and F-TICK.023. No rule changes `random.state` in another way.

Origin: GDD §19.3

### F-TICK.027

The tick with the tick number n is an update tick if the remainder of n divided by param:sim.slow_update.interval is 0 (F-FIX.008). The rules of water flow and of terrain settling are evaluated in update ticks only; in every other tick they change no state value.

Origin: GDD §19.4

### F-TICK.028

A rule that is evaluated in update ticks only converts a rate per second to an amount per update: the rate is multiplied exactly by param:sim.slow_update.interval and divided exactly by param:sim.tick.rate, and the exact result is rounded to a fixed-point number by F-FIX.019. The rate enters as part (a) or part (b) of F-TICK.004 states, and a rate per minute is also divided exactly by sixty before the one rounding.

Origin: GDD §19.4

### F-TICK.029

In `step_terrain` of an update tick (F-TICK.027), the soil slides that are due are processed in the order that the rule file of soil states (`W4-soil.md`) until param:soil.slide.tick_count_max soil slides have been processed in that tick. In `step_terrain` of every other tick no soil slide is processed. A soil slide that is due and was not processed stays due. A soil slide is terrain settling. The soil slides that are due are a state value that `W4-soil.md` lists.

Origin: GDD §19.4

### F-TICK.030

With no rendering, the server computes every window of consecutive ticks whose count is param:snapshot.save.interval converted to ticks (F-TICK.003), starting at every tick of the match, in at most that duration of real time divided by param:sim.server.speed_factor. The requirement is measured on the machine, with the clock and with the recorded match that `A1-automated-build.md` states for the speed test of the automated build.

Origin: GDD §19.4
Question: Q-A1-002

### F-TICK.031

The state after a tick depends only on the state before the tick, on the commands whose stamp equals the tick number, and on the parameters. The rules read no clock, no random source of the operating system, no file, and no value that differs between two machines or between two runs. Two runs that start from the same state and receive the same commands with the same stamps, player numbers and arrival numbers have the same value in every bit of every state value after every tick.

Origin: GDD §19.4

### F-TICK.032

A timer that starts in the tick with the tick number n and lasts a count of ticks c (F-TICK.003) ends in the tick with the tick number n plus c: the rule that owns the timer applies the effect of its end when that rule is evaluated in that tick. A timer of 0 ticks that starts before the rule that owns it is evaluated in the tick n ends in the tick n; a timer of 0 ticks that starts later in the tick n ends in the tick with the tick number n plus 1.

Origin: GDD §19.4

### F-TICK.035

The build fails and produces no program if one of these parameters is below 1: param:sim.tick.rate, param:sim.slow_update.interval, param:soil.slide.tick_count_max, param:sim.job.region_size.

Origin: GDD §19.4

### F-JOBS.001

A rule whose statement says that its work is parallel has its work divided into jobs, one job for each region. A cell is named by its column number and its row number (F-JOBS.002). A region is the set of the cells of the map whose column number lies in one range of param:sim.job.region_size consecutive column numbers and whose row number lies in one range of param:sim.job.region_size consecutive row numbers. The ranges of column numbers lie side by side from the column number 0, and the ranges of row numbers lie side by side from the row number 0. A region holds only the cells that W-TERRAIN.005 creates: a cell outside the map (W-TERRAIN.019) belongs to no region and to no job, and while `terrain.short_odd_rows` (W-TERRAIN.024) is true, every pair whose row number is odd and whose column number is `terrain.map_width` minus 1 is such a cell. The count of region columns is the exact quotient of `terrain.map_width` and param:sim.job.region_size, rounded up, and the count of region rows is the exact quotient of `terrain.map_height` and param:sim.job.region_size, rounded up (F-FIX.007). W-TERRAIN.004 sets `terrain.map_width` and `terrain.map_height`. The division does not depend on the thread count.

Origin: GDD §19.4
Question: Q-GEN-081

### F-JOBS.002

The region number of the region that holds the cell with the column number x and the row number y (F-JOBS.001) is: the whole quotient of y and param:sim.job.region_size, multiplied by the count of region columns, plus the whole quotient of x and param:sim.job.region_size (F-FIX.008). The formula holds for every row number, even or odd. Column numbers and row numbers are whole numbers that start at 0, as W-TERRAIN.005 creates the cells.

Origin: GDD §19.4

### F-JOBS.003

A job reads the state values as they are at the moment at which the first job of its rule starts, with the changes that the earlier steps and the earlier rules of the same tick made. It can read the values of every cell of the map, in its own region or in another region, the neighbouring cells of the cell that it is going through included. It writes only values of the cell that it is going through. A job goes through the cells of its region in ascending row number and, within one row, in ascending column number. A value that a job writes can be read only after the merge of F-JOBS.004. The value that a job writes for a cell depends only on the values read, on parameters and on the column number and the row number of the cell, and not on the bounds of the regions.

Origin: GDD §19.4
Question: Q-F1-008

### F-JOBS.007

A report is a change that a job cannot write, because the changed value is not a value of the cell that the job is going through: a value of another cell, in the region of the job or in another region, or a value that belongs to no cell. A job makes a report for the cell that it is going through, and the report names that cell and the change. After the merge of F-JOBS.004, the parallel rule applies the reports one after another in the order of the merged list, in the same step, and the list is then empty: no report is kept after the rule has ended.

Origin: GDD §19.4
Question: Q-F1-008

### F-JOBS.004

When all jobs of a rule have ended, their results are merged. The values written become state values, region by region in ascending region number, and within one region in the order in which the job wrote them. The reports of all jobs are placed in one list in ascending row number of the cell that each report names and, within one row, in ascending column number of that cell; the reports of one cell stand in the order in which the job made them.

Origin: GDD §19.4

### F-JOBS.005

The embedding program runs the jobs of a rule on the thread count that it chooses and starts them in the order that it chooses. The state values after the merge of F-JOBS.004, and the merged list of reports, are the same for every thread count and every order.

Origin: GDD §19.4

### F-JOBS.006

A job makes no draw of F-TICK.024, of F-TICK.025 or of F-TICK.036, and it does not change `random.state`.

Origin: GDD §19.4

## 6. Parameters

- param:sim.number.bit_count
- param:sim.fixed.fraction_bit_count
- param:sim.function.work_bit_count
- param:sim.function.term_count
- param:sim.function.error_bit_count
- param:sim.tick.rate
- param:sim.random.state_offset
- param:sim.random.first_shift
- param:sim.random.first_multiplier
- param:sim.random.second_shift
- param:sim.random.second_multiplier
- param:sim.random.third_shift
- param:sim.slow_update.interval
- param:soil.slide.tick_count_max
- param:snapshot.save.interval
- param:sim.server.speed_factor
- param:sim.job.region_size

## 7. Commands and events

This file has no command and no event.

## 8. Interactions

| Rule | Kind | Other rule | State value |
|---|---|---|---|
| F-TICK.001 | is read by | F-SNAP.006 | `sim.tick` |
| F-TICK.001 | is read by | F-SNAP.007 | `sim.tick` |
| F-TICK.001 | is read by | F-SNAP.010 | `sim.tick` |
| F-TICK.001 | is read by | F-SNAP.018 | `sim.tick` |
| F-TICK.001 | is read by | F-SNAP.014 | `sim.tick` |
| F-TICK.001 | is changed by | F-SNAP.011 | `sim.tick` |
| F-TICK.024 | is changed by | F-SNAP.011 | `random.state` |
| F-TICK.005 | is changed by | F-SNAP.013 | `command.stored` |
| F-TICK.005 | is read by | F-SNAP.019 | `command.stored` |
| F-TICK.001 | is read by | A-CI.043 | `sim.tick` |
| F-TICK.001 | is read by | A-CI.017 | `sim.tick` |
| F-TICK.024 | is read by | A-CI.017 | `random.state` |
| F-TICK.006 | is read by | A-CI.017 | `command.arrival_count` |
| F-TICK.005 | is read by | A-CI.017 | `command.stored` |
| F-TICK.007 | reads | F-SETUP.006 | `setup.player_count` |
| F-TICK.008 | reads | F-SETUP.006 | `setup.player_count` |
| F-TICK.024 | is changed by | F-SETUP.012 | `random.state` |
| F-TICK.001 | is changed by | F-SETUP.035 | `sim.tick` |
| F-TICK.006 | is changed by | F-SETUP.035 | `command.arrival_count` |
| F-TICK.005 | is changed by | F-SETUP.035 | `command.stored` |
| F-TICK.001 | is read by | N-SERVER.014 | `sim.tick` |
| F-TICK.001 | is read by | N-SERVER.023 | `sim.tick` |
| F-TICK.001 | is read by | N-BRIDGE.003 | `sim.tick` |
| F-TICK.001 | is read by | N-FFI.006 | `sim.tick` |
| F-TICK.001 | is read by | N-FFI.007 | `sim.tick` |
| F-TICK.024 | is read by | N-FFI.007 | `random.state` |
| F-TICK.001 | is changed by | N-FFI.009 | `sim.tick` |
| F-TICK.024 | is changed by | N-FFI.009 | `random.state` |
| F-TICK.005 | is changed by | N-FFI.009 | `command.stored` |
| F-JOBS.001 | reads | W-TERRAIN.004 | `terrain.map_width` |
| F-JOBS.001 | reads | W-TERRAIN.004 | `terrain.map_height` |
| F-JOBS.001 | reads | W-TERRAIN.024 | `terrain.short_odd_rows` |

## 9. Tests

In the cases, "raw" in a name marks the raw value of a fixed-point number (F-FIX.002).

A probe is a rule that exists only in a test. It does what the line `Start:` of its case states and nothing else, and it is evaluated in the step that the case names.

The cases of `F-JOBS` name a cell by its offset coordinates (x, y): the column number x and the row number y (F-JOBS.002); every row with an odd row number is shifted half a cell to the right (W-TERRAIN.020). S stands for the value of `sim.job.region_size`. A map of w cells and h rows is a map with `terrain.map_width` = w, `terrain.map_height` = h and `terrain.short_odd_rows` = false, and it has the cells (x, y) with y from 0 to h minus 1 and x from 0 to w minus 1. A map of w cells and h rows whose odd rows are one cell shorter has `terrain.short_odd_rows` = true, and a row with an odd row number has the cells with x from 0 to w minus 2 (W-TERRAIN.005). The test sets these three state values of `W1-terrain.md`, and W-TERRAIN.005 then creates the cells. The neighbouring cells of the cell (x, y) are those of W-TERRAIN.021, in its order: (x + 1, y), (x − 1, y), and then, for an even y, (x, y − 1), (x − 1, y − 1), (x, y + 1), (x − 1, y + 1), and for an odd y, (x + 1, y − 1), (x, y − 1), (x + 1, y + 1), (x, y + 1); a pair for which the map has no cell is left out. The neighbour probe is a parallel probe: each cell holds one whole number, and the job of each region writes, for each cell of its region, the number of the cell plus the numbers of its neighbouring cells, all read before the probe starts (F-JOBS.003).

A test parameter file is a copy of `params.toml` with two kinds of difference and no other. First, `sim.slow_update.interval` is 4 ticks and `soil.slide.tick_count_max` is 500 soil slides per update, in every test parameter file. Second, the entries that the case names have the values that the case states; a value that the case states for one of the two entries stands in place of 4 or of 500. A case that names one of the two entries with the value 4 or 500 states the value that the file holds without it. A case that names a test parameter file builds the program with that file. A case that names no parameter file builds the program with the test parameter file in which the case names no entry. A program is built with `params.toml` only where the line `Start:` names "`params.toml` as it is", which only case 62 does. The numbers 4 and 500 are the values that the owner's answers to Q-F1-002 and Q-F1-003 gave the two entries on 2026-12-10. They are starting values of the cases and stay as they are when a measurement changes the two entries. In a case of the build, build_failures is 1 if the build fails and produces no program, and 0 if it produces a program.

### Case 1: the limits of a whole number and of a fixed-point number

- Rules: F-FIX.001, F-FIX.002
- Start: none
- Action: the program states its largest and smallest whole number, its smallest unit, its largest and smallest fixed-point number, and the raw value of the fixed-point number 1
- Expected: whole_largest = 9223372036854775807; computed F1.py
- Expected: whole_smallest = -9223372036854775807; computed F1.py
- Expected: fixed_smallest_unit = 0.00000000023283064365386962890625; computed F1.py
- Expected: fixed_largest = 2147483647.99999999976716935634613037109375; computed F1.py
- Expected: fixed_smallest = -2147483647.99999999976716935634613037109375; computed F1.py
- Expected: raw_of_one = 4294967296; computed F1.py

### Case 2: a sum one step below the limit of a whole number

- Rules: F-FIX.018
- Start: the whole numbers a = the largest whole number minus 2 and b = the smallest whole number plus 2
- Action: a plus 1; b minus 1
- Expected: sum_upper = 9223372036854775806; computed F1.py
- Expected: sum_lower = -9223372036854775806; computed F1.py

### Case 3: a sum at the limit of a whole number

- Rules: F-FIX.018
- Start: the whole numbers a = the largest whole number minus 1 and b = the smallest whole number plus 1
- Action: a plus 1; b minus 1
- Expected: sum_upper = 9223372036854775807; computed F1.py
- Expected: sum_lower = -9223372036854775807; computed F1.py

### Case 4: a sum and a product one step above the limit of a whole number

- Rules: F-FIX.018
- Start: the whole numbers a = the largest whole number and b = the smallest whole number
- Action: a plus 1; b minus 1; a multiplied by 2; a plus 1 and then minus 1, where the sum is limited before the difference is formed
- Expected: sum_upper = 9223372036854775807; computed F1.py
- Expected: sum_lower = -9223372036854775807; computed F1.py
- Expected: product = 9223372036854775807; computed F1.py
- Expected: sum_then_difference = 9223372036854775806; computed F1.py

### Case 5: sum and difference of fixed-point numbers

- Rules: F-FIX.002, F-FIX.003, F-FIX.020
- Start: the fixed-point numbers 1.5, 2.25 and −2000000000; the largest fixed-point number; the whole number 3000000000
- Action: 1.5 plus 2.25; 1.5 minus 2.25; the largest fixed-point number plus the fixed-point number with the raw value 1; the whole number 3000000000 plus the fixed-point number −2000000000; the whole number 3000000000 is compared with the largest fixed-point number, and whole_number_equals_largest is 1 if the two are equal
- Expected: sum = 3.75; computed F1.py
- Expected: difference = -0.75; computed F1.py
- Expected: sum_at_limit_raw = 9223372036854775807; computed F1.py
- Expected: sum_with_whole_number = 147483647.99999999976716935634613037109375; computed F1.py
- Expected: whole_number_equals_largest = 1; computed F1.py

### Case 6: the default rounding at a tie, below a tie and above a tie

- Rules: F-FIX.004
- Start: the exact values 5/2, −5/2, 7/3, −7/3, 8/3, 1/2 and 1/3
- Action: each value is rounded by the default rounding
- Expected: half_of_5 = 3; computed F1.py
- Expected: half_of_minus_5 = -3; computed F1.py
- Expected: third_of_7 = 2; computed F1.py
- Expected: third_of_minus_7 = -2; computed F1.py
- Expected: third_of_8 = 3; computed F1.py
- Expected: half_of_1 = 1; computed F1.py
- Expected: third_of_1 = 0; computed F1.py

### Case 7: products of fixed-point numbers

- Rules: F-FIX.019, F-FIX.005
- Start: the fixed-point numbers 1.5, 2.5, 0.5 and 65536; the fixed-point numbers with the raw values 1 and −1; the fixed-point number h whose raw value is the raw value of 0.5 minus 1; the fixed-point number that F-FIX.009 gives for "0.1"; the whole number 3
- Action: 1.5 times 2.5; raw 1 times 0.5, whose exact product is half a smallest unit; raw −1 times 0.5; raw 1 times h; 65536 times 65536; −65536 times 65536; the fixed-point number of "0.1" times the whole number 3
- Expected: product = 3.75; computed F1.py
- Expected: product_tie_raw = 1; computed F1.py
- Expected: product_negative_tie_raw = -1; computed F1.py
- Expected: product_below_tie_raw = 0; computed F1.py
- Expected: product_large_raw = 9223372036854775807; computed F1.py
- Expected: product_large_negative_raw = -9223372036854775807; computed F1.py
- Expected: product_with_whole_number_raw = 1288490190; computed F1.py

### Case 8: quotients of fixed-point numbers, and a divisor of 0

- Rules: F-FIX.019, F-FIX.006
- Start: the fixed-point numbers 1, 2, −2, 3, 7, 3.75 and 2.5; the fixed-point numbers with the raw values 1, −1 and 0; the largest fixed-point number
- Action: 1 by 3; 2 by 3; 1 by 7; −2 by 3; 3.75 by 2.5; raw 1 by 0; raw −1 by 0; 0 by 0; the largest fixed-point number by the fixed-point number with the raw value 1
- Expected: third_raw = 1431655765; computed F1.py
- Expected: two_thirds_raw = 2863311531; computed F1.py
- Expected: seventh_raw = 613566757; computed F1.py
- Expected: minus_two_thirds_raw = -2863311531; computed F1.py
- Expected: quotient = 1.5; computed F1.py
- Expected: positive_by_zero_raw = 9223372036854775807; computed F1.py
- Expected: negative_by_zero_raw = -9223372036854775807; computed F1.py
- Expected: zero_by_zero_raw = 0; computed F1.py
- Expected: large_quotient_raw = 9223372036854775807; computed F1.py

### Case 9: conversions between whole numbers and fixed-point numbers

- Rules: F-FIX.007, F-FIX.020
- Start: the fixed-point numbers 2.5 and −2.5; the whole numbers 3 and 3000000000
- Action: each fixed-point number is converted to a whole number by each of the four roundings; each whole number is converted to a fixed-point number
- Expected: positive_down = 2; computed F1.py
- Expected: negative_down = -3; computed F1.py
- Expected: positive_up = 3; computed F1.py
- Expected: negative_up = -2; computed F1.py
- Expected: positive_toward_zero = 2; computed F1.py
- Expected: negative_toward_zero = -2; computed F1.py
- Expected: positive_nearest = 3; computed F1.py
- Expected: negative_nearest = -3; computed F1.py
- Expected: fixed_of_3_raw = 12884901888; computed F1.py
- Expected: fixed_of_large_raw = 9223372036854775807; computed F1.py

### Case 10: whole quotient and remainder

- Rules: F-FIX.008
- Start: the whole numbers 7, −7, 2, −2 and 0
- Action: 7 by 2; −7 by 2; 7 by 0; −7 by 0; 0 by 0; 7 by −2; −7 by −2
- Expected: quotient = 3; computed F1.py
- Expected: remainder = 1; computed F1.py
- Expected: negative_quotient = -4; computed F1.py
- Expected: negative_remainder = 1; computed F1.py
- Expected: quotient_by_zero = 9223372036854775807; computed F1.py
- Expected: remainder_by_zero = 0; computed F1.py
- Expected: negative_quotient_by_zero = -9223372036854775807; computed F1.py
- Expected: zero_quotient_by_zero = 0; computed F1.py
- Expected: quotient_by_negative = -4; computed F1.py
- Expected: remainder_by_negative = -1; computed F1.py
- Expected: negative_quotient_by_negative = 3; computed F1.py
- Expected: negative_remainder_by_negative = -1; computed F1.py

### Case 11: decimal text that the format holds exactly and that it does not

- Rules: F-FIX.009
- Start: the decimal texts "0.1", "-0.5" and "6.0"
- Action: the build converts each text; tenth_error is the distance between the value of the converted "0.1" and the exact value 0.1
- Expected: tenth_raw = 429496730; computed F1.py
- Expected: minus_half_raw = -2147483648; computed F1.py
- Expected: six_raw = 25769803776; computed F1.py
- Expected: tenth_error = 0.0000000000931322574615478515625; computed F1.py

### Case 12: decimal text one step below the limit of the build

- Rules: F-FIX.009
- Start: the decimal text of the value of the largest fixed-point number plus one quarter of the smallest unit
- Action: the build converts the text
- Expected: build_failures = 0; computed F1.py

### Case 13: decimal text at the limit of the build

- Rules: F-FIX.009
- Start: the decimal text of the value of the largest fixed-point number, 2147483647.99999999976716935634613037109375
- Action: the build converts the text
- Expected: build_failures = 0; computed F1.py
- Expected: raw = 9223372036854775807; computed F1.py

### Case 14: decimal text above the limit of the build

- Rules: F-FIX.009
- Start: the decimal text of the value of the largest fixed-point number plus one half of the smallest unit; the decimal text of the value of the smallest fixed-point number minus one half of the smallest unit
- Action: the build converts each text
- Expected: build_failures = 1; computed F1.py
- Expected: build_failures_negative = 1; computed F1.py

### Case 15: a parameter in percent

- Rules: F-FIX.010
- Start: the entries `unit.move.uphill_percent` and `unit.move.downhill_percent` of `params.toml`, and the entry `ladder.climb.up_percent`, whose decimal text holds no decimal point
- Action: the build converts each entry
- Expected: uphill_raw = 2654289789; computed F1.py
- Expected: downhill_raw = 6949257085; computed F1.py
- Expected: percent_without_point_raw = 3865470566; computed F1.py

### Case 16: the working value of the natural logarithm of two

- Rules: F-FIX.011
- Start: none
- Action: the program states the constant
- Expected: ln2_work = 3196577161300663915; computed F1.py

### Case 17: exponentials

- Rules: F-FIX.012
- Start: the fixed-point numbers 0, 1, −1, 2, −2, −23 and 20, and the fixed-point number that F-FIX.009 gives for "0.1"
- Action: the exponential of each
- Expected: exp_0_raw = 4294967296; computed F1.py
- Expected: exp_1_raw = 11674931555; computed F1.py
- Expected: exp_minus_1_raw = 1580030169; computed F1.py
- Expected: exp_2_raw = 31735754293; computed F1.py
- Expected: exp_minus_2_raw = 581260615; computed F1.py
- Expected: exp_tenth_raw = 4746672950; computed F1.py
- Expected: exp_minus_23_raw = 0; computed F1.py
- Expected: exp_20_raw = 2083768647442498560; computed F1.py

### Case 18: the results of an exponential that the GDD states

- Rules: F-FIX.012, F-FIX.005
- Start: the results of case 17. Each expected number is the value of a result, rounded by the default rounding to the count of decimal places that the GDD writes. The percentages are the value times 100. The last three numbers are the results that §5.5 writes with three decimal places and in whole percent. The number cube_of_one_minus_exp_minus_1 is the product of (1 minus the exponential of −1) with itself and again with itself, by F-FIX.005
- Action: none
- Expected: exp_minus_1_percent = 36.79 percent; GDD §5.5
- Expected: exp_minus_2_percent = 13.53 percent; GDD §5.5
- Expected: exp_1 = 2.7; GDD §12.1
- Expected: exp_2 = 7.4; GDD §12.1
- Expected: one_minus_exp_minus_1 = 0.632; GDD §8.7
- Expected: cube_of_one_minus_exp_minus_1 = 0.25; GDD §8.4
- Expected: exp_1_to_three_places = 2.718; GDD §5.5
- Expected: exp_minus_1_whole_percent = 37 percent; GDD §5.5
- Expected: exp_minus_2_whole_percent = 14 percent; GDD §5.5

### Case 19: the exponential one step below the argument at which it reaches the largest fixed-point number

- Rules: F-FIX.012, F-FIX.019
- Start: the fixed-point number with the raw value 92288378626
- Action: the exponential
- Expected: argument_raw = 92288378626; computed F1.py
- Expected: exp_raw = 9223372035981320717; computed F1.py

### Case 20: the exponential at the argument at which it reaches the largest fixed-point number

- Rules: F-FIX.012, F-FIX.019
- Start: the fixed-point number with the raw value 92288378627
- Action: the exponential
- Expected: argument_raw = 92288378627; computed F1.py
- Expected: exp_raw = 9223372036854775807; computed F1.py

### Case 21: the exponential above that argument, and of the largest and the smallest fixed-point number

- Rules: F-FIX.012, F-FIX.019
- Start: the fixed-point number with the raw value 92288378628; the largest fixed-point number; the smallest fixed-point number
- Action: the exponential of each
- Expected: argument_raw = 92288378628; computed F1.py
- Expected: exp_raw = 9223372036854775807; computed F1.py
- Expected: exp_largest_argument_raw = 9223372036854775807; computed F1.py
- Expected: exp_smallest_argument_raw = 0; computed F1.py

### Case 22: the error of the exponential

- Rules: F-FIX.015
- Start: first set: every fixed-point number from −24 to 21 whose value is a whole multiple of one sixteenth, 721 numbers. Second set: the arguments of cases 19 and 20, the fixed-point numbers with the raw values 1 and −1, and the smallest fixed-point number
- Action: for each number, the result of F-FIX.012 is compared with a reference value of the exponential; a number whose result breaks the bound of F-FIX.015 counts as a failure. The test computes the reference value outside the simulation, with whole numbers that count 2 to the power −256, by the series of the function `exact_exp` of `spec/calc/F1.py`; its relative error is below 2 to the power −200, which is far below the bound
- Expected: error_failures = 0; computed F1.py
- Expected: error_failures_near_limit = 0; computed F1.py

### Case 23: natural logarithms

- Rules: F-FIX.013
- Start: the fixed-point numbers 1, 2, 0.5, 10 and 1.5; the result exp_1_raw of case 17; the largest fixed-point number
- Action: the natural logarithm of each
- Expected: ln_1_raw = 0; computed F1.py
- Expected: ln_2_raw = 2977044472; computed F1.py
- Expected: ln_half_raw = -2977044472; computed F1.py
- Expected: ln_10_raw = 9889527671; computed F1.py
- Expected: ln_1_and_a_half_raw = 1741459379; computed F1.py
- Expected: ln_of_exp_1_raw = 4294967296; computed F1.py
- Expected: ln_largest_raw = 92288378626; computed F1.py

### Case 24: the natural logarithm one step below 0

- Rules: F-FIX.013
- Start: the fixed-point number with the raw value −1
- Action: the natural logarithm
- Expected: ln_raw = -9223372036854775807; computed F1.py

### Case 25: the natural logarithm of 0

- Rules: F-FIX.013
- Start: the fixed-point number 0
- Action: the natural logarithm
- Expected: ln_raw = -9223372036854775807; computed F1.py

### Case 26: the natural logarithm one step above 0

- Rules: F-FIX.013
- Start: the fixed-point number with the raw value 1
- Action: the natural logarithm
- Expected: ln_raw = -95265423098; computed F1.py

### Case 27: the error of the natural logarithm

- Rules: F-FIX.016
- Start: the fixed-point numbers with these raw values: every power of two from 2 to the power 0 to 2 to the power 62; 2 to the power i, minus 1, for every whole number i from 1 to 63; each of these powers up to 2 to the power 61 plus 1; every power of three from 3 to the power 1 to 3 to the power 39; and every fixed-point number above 0 and not above 64 whose value is a whole multiple of one sixteenth
- Action: for each number, the result of F-FIX.013 is compared with a reference value of the natural logarithm; a number whose result breaks the bound of F-FIX.016 counts as a failure. The test computes the reference value outside the simulation, with whole numbers that count 2 to the power −256, by the series of the function `exact_ln` of `spec/calc/F1.py`; its error is below 2 to the power −200
- Expected: error_failures = 0; computed F1.py

### Case 28: square roots

- Rules: F-FIX.014
- Start: the fixed-point numbers 4, 2, 5 and 0.25; the largest fixed-point number
- Action: the square root of each. square_below is 1 if the square of sqrt_2_raw is not above the raw value of 2 times the raw value of 1; square_above is 1 if the square of sqrt_2_raw plus 1 is above it
- Expected: sqrt_4_raw = 8589934592; computed F1.py
- Expected: sqrt_2_raw = 6074000999; computed F1.py
- Expected: sqrt_5_raw = 9603838834; computed F1.py
- Expected: sqrt_quarter_raw = 2147483648; computed F1.py
- Expected: sqrt_largest_raw = 199032864766430; computed F1.py
- Expected: square_below = 1; computed F1.py
- Expected: square_above = 1; computed F1.py

### Case 29: the square root one step below 0

- Rules: F-FIX.014
- Start: the fixed-point number with the raw value −1
- Action: the square root
- Expected: sqrt_raw = 0; computed F1.py

### Case 30: the square root of 0

- Rules: F-FIX.014
- Start: the fixed-point number 0
- Action: the square root
- Expected: sqrt_raw = 0; computed F1.py

### Case 31: the square root one step above 0

- Rules: F-FIX.014
- Start: the fixed-point number with the raw value 1
- Action: the square root
- Expected: sqrt_raw = 65536; computed F1.py

### Case 32: the results of a square root that the GDD states

- Rules: F-FIX.014, F-FIX.006
- Start: r = the square root of the fixed-point number 5 (case 28). Each expected number is the value of a quotient of F-FIX.006, rounded by the default rounding to the count of decimal places that the GDD writes: level_height is 2 divided by (r plus 1); golden_ratio is (r plus 1) divided by 2; average_hill_speed_percent is 2 divided by r, times 100
- Action: none
- Expected: level_height = 0.618; GDD §3.2
- Expected: golden_ratio = 1.618; GDD §3.2
- Expected: average_hill_speed_percent = 89.4 percent; GDD §10.5

### Case 33: the format holds the largest quantities of the GDD

- Rules: F-FIX.001, F-FIX.002, F-FIX.020, F-FIX.012, F-TICK.003
- Start: the whole number 1280, which §8.5 states as the count of prisms of a deposit at level −7; a match of 3 hours, 10800 s; a tower cost whose exponent (§4.2) is the fixed-point number 22
- Action: the count of prisms is converted to a fixed-point number; the duration is converted to ticks; the exponential of 22 is computed. fits is 1 if deposit_raw and match_ticks are below the largest whole number
- Expected: deposit_prisms = 1280 prisms; GDD §8.5
- Expected: deposit_raw = 5497558138880; computed F1.py
- Expected: match_ticks = 216000 ticks; computed F1.py
- Expected: fits = 1; computed F1.py
- Expected: exp_22_raw = 9223372036854775807; computed F1.py

### Case 34: the count of ticks and the game time

- Rules: F-TICK.001, F-TICK.002, F-TICK.020
- Start: `sim.tick` = 0
- Action: 200 ticks are computed
- Expected: sim.tick = 200 ticks; computed F1.py
- Expected: game_time = 10 s; computed F1.py
- Expected: game_time_of_1_tick = 0.05 s; computed F1.py

### Case 35: durations as ticks

- Rules: F-TICK.003
- Start: the durations 1 minute and 0.5 s, as parameters; a parameter of 0.1 s and a parameter of 3; the fixed-point number that F-FIX.009 gives for "0.1" and the whole number 3 as a state value
- Action: each of the two durations is converted to ticks. The product of the two parameters is formed exactly and converted by part (a). The product of the fixed-point number and the state value is formed by F-FIX.005 and converted by part (b)
- Expected: minute_ticks = 1200 ticks; computed F1.py
- Expected: half_second_ticks = 10 ticks; computed F1.py
- Expected: product_of_parameters_ticks = 6 ticks; computed F1.py
- Expected: computed_product_ticks = 6 ticks; computed F1.py

### Case 36: a duration one step below a limit of the rounding

- Rules: F-TICK.003
- Start: a parameter of 0.2499 s, which is below 5 ticks. A duration that a rule computed: the fixed-point number whose raw value is the raw value of 0.625 minus 1; 0.625 s is 12 ticks and a half
- Action: each duration is converted to ticks
- Expected: ticks = 5 ticks; computed F1.py
- Expected: computed_ticks = 12 ticks; computed F1.py

### Case 37: a duration at a limit of the rounding

- Rules: F-TICK.003
- Start: a parameter of 0.25 s, which is exactly 5 ticks. A duration that a rule computed: the fixed-point number 0.625. A second duration that a rule computed: the fixed-point number that F-FIX.009 gives for "0.05", which lies above the duration of 1 tick by less than one smallest unit
- Action: each duration is converted to ticks
- Expected: ticks = 5 ticks; computed F1.py
- Expected: computed_ticks = 13 ticks; computed F1.py
- Expected: computed_ticks_of_nearest_to_one_tick = 1 ticks; computed F1.py

### Case 38: a duration one step above a limit of the rounding

- Rules: F-TICK.003
- Start: a parameter of 0.2501 s, which is above 5 ticks. A duration that a rule computed: the fixed-point number whose raw value is the raw value of 0.625 plus 1
- Action: each duration is converted to ticks
- Expected: ticks = 6 ticks; computed F1.py
- Expected: computed_ticks = 13 ticks; computed F1.py

### Case 39: a duration one step below 0

- Rules: F-TICK.003
- Start: a duration that a rule computed: the fixed-point number with the raw value −1, in seconds. A second duration that a rule computed: the fixed-point number −1. A parameter of −0.5 s
- Action: each duration is converted to ticks
- Expected: ticks = 0 ticks; computed F1.py
- Expected: ticks_of_minus_one_second = 0 ticks; computed F1.py
- Expected: ticks_of_negative_parameter = 0 ticks; computed F1.py

### Case 40: a duration of 0

- Rules: F-TICK.003
- Start: a duration that a rule computed: the fixed-point number 0, in seconds
- Action: the duration is converted to ticks by part (b)
- Expected: ticks = 0 ticks; computed F1.py

### Case 41: a duration one step above 0

- Rules: F-TICK.003
- Start: a duration that a rule computed: the fixed-point number with the raw value 1, in seconds
- Action: the duration is converted to ticks by part (b)
- Expected: ticks = 0 ticks; computed F1.py

### Case 42: rates as amounts per tick

- Rules: F-TICK.004, F-FIX.019
- Start: the parameter `unit.move.speed`; a rate of 0.01 per minute as a parameter; a rate of 10 percent per second as a parameter whose identifier ends with `_percent`; rates that a rule computed: the fixed-point number that F-FIX.009 gives for "0.3", and the fixed-point numbers with the raw values 10, −10 and 9
- Action: each rate is converted to an amount per tick. amount_per_tick is the exact quotient for `unit.move.speed` before the rounding; distance_after_10_ticks_raw is 10 times amount_per_tick_raw. percent_rate_raw is the result of part (a) for the rate in percent. percent_rate_in_two_roundings_raw is the result of a program that first converts the parameter by F-FIX.010 and then divides the fixed-point number; the rule does not give this number, and the case states it so that the test can tell the two programs apart
- Expected: amount_per_tick = 0.1 cells; GDD §19.4
- Expected: amount_per_tick_raw = 429496730; computed F1.py
- Expected: per_minute_raw = 35791; computed F1.py
- Expected: computed_rate_raw = 64424509; computed F1.py
- Expected: tie_raw = 1; computed F1.py
- Expected: negative_tie_raw = -1; computed F1.py
- Expected: below_tie_raw = 0; computed F1.py
- Expected: distance_after_10_ticks_raw = 4294967300; computed F1.py
- Expected: percent_rate_raw = 21474836; computed F1.py
- Expected: percent_rate_in_two_roundings_raw = 21474837; computed F1.py

### Case 43: a command of a match recording stamped one tick below the count of ticks

- Rules: F-TICK.005, F-TICK.007
- Start: a match of 2 players; `sim.tick` = 5; `command.arrival_count` of player 0 = 0; `command.stored` is empty
- Action: the server receives a command of a match recording with the stamp 4, the player number 0 and the arrival number 0; 3 ticks are computed. commands_stored is the count of commands in `command.stored`
- Expected: commands_applied = 0; computed F1.py
- Expected: commands_stored = 0; computed F1.py
- Expected: command.arrival_count = 0; computed F1.py

### Case 44: a command of a match recording stamped with the count of ticks

- Rules: F-TICK.005, F-TICK.007
- Start: the state of case 43
- Action: the server receives a command of a match recording with the stamp 5, the player number 0 and the arrival number 0; 3 ticks are computed
- Expected: commands_applied = 0; computed F1.py
- Expected: commands_stored = 0; computed F1.py
- Expected: command.arrival_count = 0; computed F1.py

### Case 45: a command of a match recording stamped one tick above the count of ticks

- Rules: F-TICK.005, F-TICK.007, F-TICK.010
- Start: the state of case 43
- Action: the server receives a command of a match recording with the stamp 6, the player number 0 and the arrival number 0; 3 ticks are computed; the command is applied in `step_commands` of the tick with the tick number 6 and stays in `command.stored`. From the same start again: the server receives a command of a match recording with the stamp 6 and the player number 2, which is no player number of the match
- Expected: commands_applied = 1; computed F1.py
- Expected: commands_stored = 1; computed F1.py
- Expected: command.arrival_count = 0; computed F1.py
- Expected: commands_stored_of_unknown_player = 0; computed F1.py

### Case 46: arrival numbers, and the restoring of an earlier reversible state

- Rules: F-TICK.005, F-TICK.006
- Start: `sim.tick` = 5; `command.arrival_count` = 0 for player 0 and for player 1; `command.stored` is empty
- Action: the server receives five commands from the clients, in this order of players: 0, 1, 0, 1, 0. The third command of player 0 has the same content as the first. Then 100 ticks are computed. A probe then sets the reversible state values `sim.tick` and `random.state` to the values that they had after the tick with the tick number 50 and changes no value of the ledger. The server then receives one more command from the client of player 0. commands_stored is the count of commands in `command.stored` at the end
- Expected: arrival_of_third_command_of_player_0 = 2; computed F1.py
- Expected: arrival_of_second_command_of_player_1 = 1; computed F1.py
- Expected: count_of_player_0 = 3; computed F1.py
- Expected: count_of_player_1 = 2; computed F1.py
- Expected: count_of_player_0_after_restoring = 3; computed F1.py
- Expected: arrival_of_next_command_of_player_0_after_restoring = 3; computed F1.py
- Expected: commands_stored = 6; computed F1.py

### Case 47: the order of the commands of one tick

- Rules: F-TICK.008, F-TICK.010, F-TICK.023
- Start: a match of 3 players with the player numbers 0, 1 and 2. For each of the tick numbers 7, 8 and 9, five commands of a match recording carry that stamp. `command.stored` holds them in this order: player 0 with the arrival number 5, player 0 with the arrival number 4, player 1 with the arrival number 9, player 2 with the arrival number 0, player 2 with the arrival number 1. Each command adds its player number and its arrival number to a list. The commands of player 0 are of a kind whose probe has the identifier F-TICK.003, and the commands of the players 1 and 2 are of a kind whose probe has the identifier F-FIX.004, so that the order of F-TICK.023 would place the commands of player 0 last in every tick
- Action: the ticks are computed. Each expected number is the position of a command in the list of its tick, counted from 1
- Expected: tick_7_position_of_player_0_arrival_5 = 5; computed F1.py
- Expected: tick_7_position_of_player_0_arrival_4 = 4; computed F1.py
- Expected: tick_7_position_of_player_1_arrival_9 = 1; computed F1.py
- Expected: tick_7_position_of_player_2_arrival_0 = 2; computed F1.py
- Expected: tick_7_position_of_player_2_arrival_1 = 3; computed F1.py
- Expected: tick_8_position_of_player_0_arrival_5 = 4; computed F1.py
- Expected: tick_8_position_of_player_0_arrival_4 = 3; computed F1.py
- Expected: tick_8_position_of_player_1_arrival_9 = 5; computed F1.py
- Expected: tick_8_position_of_player_2_arrival_0 = 1; computed F1.py
- Expected: tick_8_position_of_player_2_arrival_1 = 2; computed F1.py
- Expected: tick_9_position_of_player_0_arrival_5 = 2; computed F1.py
- Expected: tick_9_position_of_player_0_arrival_4 = 1; computed F1.py
- Expected: tick_9_position_of_player_1_arrival_9 = 3; computed F1.py
- Expected: tick_9_position_of_player_2_arrival_0 = 4; computed F1.py
- Expected: tick_9_position_of_player_2_arrival_1 = 5; computed F1.py

### Case 48: the order of the steps of a tick

- Rules: F-TICK.009, F-TICK.010, F-TICK.011, F-TICK.012, F-TICK.013, F-TICK.014, F-TICK.015, F-TICK.016, F-TICK.017, F-TICK.018, F-TICK.019, F-TICK.020, F-TICK.021, F-TICK.022
- Start: one probe in each step. Each probe adds the name of its step to a list and reads `sim.tick`. One more probe is given to the simulation without a step
- Action: one tick is computed. Each position is the position of the name in the list, counted from 1. steps is the count of steps that the simulation has. probes_outside_a_step is the count of probes that the simulation evaluated outside a step. sim_tick_rise_between_step_sight_and_step_snapshot is the value of `sim.tick` that the probe of `step_snapshot` reads minus the value that the probe of `step_sight` reads. reversible_state_differences is the count of values of the reversible state that differ between the start and the end of `step_snapshot`
- Expected: position_of_step_commands = 1; computed F1.py
- Expected: position_of_step_behaviour = 2; computed F1.py
- Expected: position_of_step_movement = 3; computed F1.py
- Expected: position_of_step_work = 4; computed F1.py
- Expected: position_of_step_combat = 5; computed F1.py
- Expected: position_of_step_terrain = 6; computed F1.py
- Expected: position_of_step_water = 7; computed F1.py
- Expected: position_of_step_removal = 8; computed F1.py
- Expected: position_of_step_control = 9; computed F1.py
- Expected: position_of_step_sight = 10; computed F1.py
- Expected: position_of_step_count = 11; computed F1.py
- Expected: position_of_step_snapshot = 12; computed F1.py
- Expected: steps = 12; computed F1.py
- Expected: probes_outside_a_step = 0; computed F1.py
- Expected: sim_tick_rise_between_step_sight_and_step_snapshot = 1; computed F1.py
- Expected: reversible_state_differences = 0; computed F1.py

### Case 49: the order of the rules of one step

- Rules: F-TICK.023
- Start: four probes in `step_work`, given to the simulation in this order and under these identifiers: F-FIX.012, F-TICK.003, F-FIX.004, F-JOBS.001. Each probe adds its identifier to a list. First run: no probe follows another. Second run: the probe F-FIX.004 states that it follows F-JOBS.001. Third run: the probes F-FIX.012 and F-TICK.003 both state that they follow F-JOBS.001, and the probe F-FIX.004 states that it follows F-FIX.012. Fourth run: the second run, built with the test parameter file of case 55, with `sim.tick` = 0, and the probe F-JOBS.001 is evaluated in update ticks only; the tick that is computed has the tick number 1, which is no update tick, so that the probe adds nothing to the list
- Action: one tick is computed in each run. Each position is counted from 1; the names that start with "named" belong to the second run, with "nested" to the third run and with "skipped" to the fourth run
- Expected: position_of_f_fix_004 = 1; computed F1.py
- Expected: position_of_f_fix_012 = 2; computed F1.py
- Expected: position_of_f_jobs_001 = 3; computed F1.py
- Expected: position_of_f_tick_003 = 4; computed F1.py
- Expected: named_position_of_f_fix_004 = 3; computed F1.py
- Expected: named_position_of_f_fix_012 = 1; computed F1.py
- Expected: named_position_of_f_jobs_001 = 2; computed F1.py
- Expected: named_position_of_f_tick_003 = 4; computed F1.py
- Expected: nested_position_of_f_fix_004 = 3; computed F1.py
- Expected: nested_position_of_f_fix_012 = 2; computed F1.py
- Expected: nested_position_of_f_jobs_001 = 1; computed F1.py
- Expected: nested_position_of_f_tick_003 = 4; computed F1.py
- Expected: skipped_position_of_f_fix_012 = 1; computed F1.py
- Expected: skipped_position_of_f_fix_004 = 2; computed F1.py
- Expected: skipped_position_of_f_tick_003 = 3; computed F1.py

### Case 50: draws of the random generator

- Rules: F-TICK.024
- Start: `random.state` = 1234567. Second start: `random.state` = 0. Third start: `random.state` = 18446744073709551615
- Action: three draws from the first start; one draw from the second; one draw from the third
- Expected: draw_1 = 6457827717110365317; computed F1.py
- Expected: state_after_draw_1 = 11400714819324433052; computed F1.py
- Expected: draw_2 = 3203168211198807973; computed F1.py
- Expected: state_after_draw_2 = 4354685564938079921; computed F1.py
- Expected: draw_3 = 9817491932198370423; computed F1.py
- Expected: state_after_draw_3 = 15755400384261278406; computed F1.py
- Expected: draw_from_state_0 = 16294208416658607535; computed F1.py
- Expected: draw_from_largest_state = 16490336266968443936; computed F1.py
- Expected: state_after_largest_state = 11400714819323198484; computed F1.py

### Case 51: a draw below 0, one step below the lowest count

- Rules: F-TICK.025
- Start: `random.state` = 1234567
- Action: one draw below 0
- Expected: number = 0; computed F1.py
- Expected: random.state = 11400714819324433052; computed F1.py

### Case 52: a draw below 1, the lowest count

- Rules: F-TICK.025
- Start: `random.state` = 1234567
- Action: one draw below 1
- Expected: number = 0; computed F1.py
- Expected: random.state = 11400714819324433052; computed F1.py

### Case 53: a draw below 2, and draws below 6

- Rules: F-TICK.025
- Start: `random.state` = 1234567
- Action: one draw below 2. From the same start again: three draws below 6. From the same start again: one draw below 1000000000000, a count above 2 to the power 32
- Expected: number = 0; computed F1.py
- Expected: random.state = 11400714819324433052; computed F1.py
- Expected: number_below_6_draw_1 = 2; computed F1.py
- Expected: number_below_6_draw_2 = 1; computed F1.py
- Expected: number_below_6_draw_3 = 3; computed F1.py
- Expected: number_below_large_count = 350079542021; computed F1.py

### Case 54: two rules draw in the order of their steps

- Rules: F-TICK.026, F-TICK.009
- Start: `random.state` = 1234567; a probe in `step_combat` and a probe in `step_movement`, given to the simulation in this order; each makes one draw below 1000 (F-TICK.025)
- Action: one tick is computed
- Expected: number_of_probe_in_step_movement = 350; computed F1.py
- Expected: number_of_probe_in_step_combat = 173; computed F1.py
- Expected: random.state = 4354685564938079921; computed F1.py

### Case 55: the tick before an update tick

- Rules: F-TICK.027
- Start: a test parameter file in which `sim.slow_update.interval` is 4 ticks. `sim.tick` = 6; a probe that is evaluated in update ticks only counts its evaluations
- Action: one tick is computed, the tick with the tick number 7
- Expected: update_ticks = 0; computed F1.py

### Case 56: an update tick

- Rules: F-TICK.027
- Start: the state of case 55 with `sim.tick` = 7
- Action: one tick is computed, the tick with the tick number 8
- Expected: update_ticks = 1; computed F1.py

### Case 57: the tick after an update tick, and twenty ticks

- Rules: F-TICK.027
- Start: the state of case 55 with `sim.tick` = 8. Second start: `sim.tick` = 0
- Action: one tick is computed, the tick with the tick number 9. From the second start, 20 ticks are computed
- Expected: update_ticks = 0; computed F1.py
- Expected: update_ticks_in_ticks_1_to_20 = 5; GDD §19.4

### Case 58: a rate as an amount per update

- Rules: F-TICK.028, F-FIX.019
- Start: the test parameter file of case 55; the parameter `unit.move.speed` as a rate; a rate of 0.1 per second as a parameter; a rate of 3 percent per second as a parameter whose identifier ends with `_percent`; a rate that a rule computed: the fixed-point number that F-FIX.009 gives for "0.3"
- Action: each rate is converted to an amount per update
- Expected: amount_per_update_raw = 1717986918; computed F1.py
- Expected: amount_per_update_of_tenth_raw = 85899346; computed F1.py
- Expected: amount_per_update_of_percent_raw = 25769804; computed F1.py
- Expected: amount_per_update_of_computed_rate_raw = 257698038; computed F1.py

### Case 59: soil slides one below the limit of an update tick

- Rules: F-TICK.029
- Start: a test parameter file in which `soil.slide.tick_count_max` is 500 slides per update and `sim.slow_update.interval` is 4 ticks. A probe in `step_terrain` stands in the place of the rule of soil slides of `W4-soil.md`: it holds a count of soil slides that are due, processes them one by one as F-TICK.029 states, and counts the soil slides that it processed in the tick. `sim.tick` = 3; 499 soil slides are due
- Action: one tick is computed, the tick with the tick number 4, which is an update tick. slides_pending is the count of soil slides that are still due after the tick
- Expected: slides_processed = 499; computed F1.py
- Expected: slides_pending = 0; computed F1.py

### Case 60: soil slides at the limit of an update tick

- Rules: F-TICK.029
- Start: the state of case 59 with 500 soil slides due
- Action: one tick is computed, the tick with the tick number 4
- Expected: slides_processed = 500; computed F1.py
- Expected: slides_pending = 0; computed F1.py

### Case 61: soil slides one above the limit of an update tick, and the ticks between two update ticks

- Rules: F-TICK.029, F-TICK.027
- Start: the state of case 59 with 501 soil slides due
- Action: five ticks are computed, the ticks with the tick numbers 4 to 8, and no new soil slide becomes due in them. The ticks 4 and 8 are update ticks; the ticks 5, 6 and 7 are not. slides_processed and slides_pending belong to tick 4; slides_processed_in_ticks_5_to_7 is the sum of the three ticks; slides_pending_after_tick_7 is the count of soil slides that are still due after tick 7
- Expected: slides_processed = 500; computed F1.py
- Expected: slides_pending = 1; computed F1.py
- Expected: slides_processed_in_ticks_5_to_7 = 0; computed F1.py
- Expected: slides_pending_after_tick_7 = 1; computed F1.py
- Expected: slides_processed_in_next_update_tick = 1; computed F1.py

### Case 98: soil slides in one second

- Rules: F-TICK.029, F-TICK.027
- Start: the state of case 59 with `sim.tick` = 0 and 3000 soil slides due
- Action: twenty ticks are computed, the ticks with the tick numbers 1 to 20, which are one second of game time, and no new soil slide becomes due in them. slides_processed_in_ticks_1_to_20 is the sum of the soil slides processed in the twenty ticks; slides_pending_after_tick_20 is the count of soil slides that are still due after tick 20
- Expected: slides_processed_in_ticks_1_to_20 = 2500; GDD §19.4
- Expected: slides_pending_after_tick_20 = 500; computed F1.py

### Case 62: the speed requirement

- Rules: F-TICK.030
- Start: the recorded match, the machine and the clock of the speed test of the automated build; no rendering. `A1-automated-build.md` states the three; the test in code is written when that file exists, and it cites its rule. The program is built with `params.toml` as it is
- Action: the server computes the match. ticks_of_window is the count of ticks of one window of `snapshot.save.interval`. window_time_max is the longest real time that one window is allowed to take; the test measures every window, starting at every tick of the recorded match, and fails if one window takes longer. ticks_per_real_second is the count of ticks that this allows per second of real time
- Expected: window_time_max = 0.5 s; computed F1.py
- Expected: ticks_of_window = 200 ticks; computed F1.py
- Expected: ticks_per_real_second = 400 ticks; computed F1.py

### Case 63: the regions of a map

- Rules: F-JOBS.001, F-JOBS.002
- Start: a map of 100 cells and 70 rows, every row full. Second map: a map of 2 S cells and S rows. Third and fourth map: maps of 2 S − 1 and of 2 S + 1 cells and S rows. Fifth map: a map of 2 S + 1 cells and S rows whose odd rows are one cell shorter, `terrain.short_odd_rows` = true. Sixth map: a map of 2 S cells and S rows whose odd rows are one cell shorter, `terrain.short_odd_rows` = true. Seventh, eighth and ninth map: maps of S cells and of 2 S − 1, 2 S and 2 S + 1 rows, every row full
- Action: each map is divided into regions. region_of_last_cell is the region number of the cell (99, 69) of the first map. The cells of a region are counted. region_rows_one_row_below, region_rows_of_exact_height and region_rows_one_row_above are the counts of region rows of the seventh, eighth and ninth map
- Expected: region_columns = 4; computed F1.py
- Expected: region_rows = 3; computed F1.py
- Expected: regions = 12; computed F1.py
- Expected: region_of_last_cell = 11; computed F1.py
- Expected: region_columns_of_exact_map = 2; computed F1.py
- Expected: region_columns_one_cell_below = 2; computed F1.py
- Expected: region_columns_one_cell_above = 3; computed F1.py
- Expected: cells_of_region_1_of_full_rows_exact = 1024; computed F1.py
- Expected: region_columns_of_shorter_odd_rows = 3; computed F1.py
- Expected: cells_of_region_2_of_shorter_odd_rows = 16; computed F1.py
- Expected: cells_of_region_1_of_shorter_odd_rows_exact = 1008; computed F1.py
- Expected: region_rows_one_row_below = 2; computed F1.py
- Expected: region_rows_of_exact_height = 2; computed F1.py
- Expected: region_rows_one_row_above = 3; computed F1.py

### Case 64: a cell one step below the edge of a region

- Rules: F-JOBS.002
- Start: the first map of case 63; the cell (S − 1, 0); the cell (0, S − 1), whose row number is odd
- Action: the region number of each cell
- Expected: region_of_cell = 0; computed F1.py
- Expected: region_of_cell_in_row = 0; computed F1.py

### Case 65: a cell at the edge of a region

- Rules: F-JOBS.002
- Start: the first map of case 63; the cell (S, 0); the cell (0, S), whose row number is even
- Action: the region number of each cell
- Expected: region_of_cell = 1; computed F1.py
- Expected: region_of_cell_in_row = 4; computed F1.py

### Case 66: a cell one step above the edge of a region

- Rules: F-JOBS.002
- Start: the first map of case 63; the cell (S + 1, 0); the cell (0, S + 1), whose row number is odd
- Action: the region number of each cell
- Expected: region_of_cell = 1; computed F1.py
- Expected: region_of_cell_in_row = 4; computed F1.py

### Case 67: jobs read the state from before their start, and the neighbouring cells across the bounds of the regions

- Rules: F-JOBS.003, F-JOBS.002
- Start: a map of 2 S cells and 2 S rows, every row full, so that it has the regions 0, 1, 2 and 3. Every cell holds the whole number 0, except four cells: A = (S, S − 2) holds 1, B = (S − 1, S + 1) holds 2, C = (S − 1, S − 2) holds 4 and K = (S, S) holds 8. The neighbour probe. The cells D = (S − 1, S − 3), E = (S + 1, S − 3), F = (S − 1, S − 1) and H = (S − 2, S) are read after the probe
- Action: the probe is evaluated once, with one thread and the jobs one after the other in ascending region number. Each value is the number of the cell after the probe; each region is the region number of the cell (F-JOBS.002). cells_written_other_than_the_cell_gone_through is the count of values that a job wrote for a cell other than the cell that it was going through
- Expected: value_of_a = 5; computed F1.py
- Expected: value_of_b = 10; computed F1.py
- Expected: value_of_c = 5; computed F1.py
- Expected: value_of_k = 10; computed F1.py
- Expected: value_of_d = 5; computed F1.py
- Expected: value_of_e = 0; computed F1.py
- Expected: value_of_f = 13; computed F1.py
- Expected: value_of_h = 0; computed F1.py
- Expected: region_of_a = 1; computed F1.py
- Expected: region_of_d = 0; computed F1.py
- Expected: region_of_k = 3; computed F1.py
- Expected: region_of_h = 2; computed F1.py
- Expected: cells_written_other_than_the_cell_gone_through = 0; computed F1.py

### Case 68: the merge puts the reports in the order of their cells

- Rules: F-JOBS.004, F-JOBS.007
- Start: a map of 2 S cells and two rows, every row full, so that it has the regions 0 and 1. A parallel probe: the job of region 1 makes one report for the cell (S + 8, 0); the job of region 0 makes two reports, one after the other, for the cell (0, 1). The probe applies each report by adding its name to a list. The embedding program starts the job of region 1 first
- Action: the probe is evaluated once. Each position is the position of the report in the list, counted from 1. reports_kept_after_the_rule is the count of reports that exist after the probe has ended
- Expected: position_of_report_of_column_cell = 1; computed F1.py
- Expected: position_of_report_of_row_cell_first = 2; computed F1.py
- Expected: position_of_report_of_row_cell_second = 3; computed F1.py
- Expected: reports_kept_after_the_rule = 0; computed F1.py

### Case 69: the same state with a thread count of 1 and of 16

- Rules: F-JOBS.001, F-JOBS.005
- Start: the first map of case 63, every cell with the whole number of its column number plus its row number; the neighbour probe
- Action: the probe is evaluated 10 times with 1 thread, and from the same start 10 times with 16 threads. state_differences is the count of state values that differ between the two runs
- Expected: state_differences = 0; computed F1.py

### Case 70: a job makes no draw

- Rules: F-JOBS.006, F-TICK.026
- Start: `random.state` = 1234567; the map and the probe of case 67. A second parallel probe whose job makes a draw of F-TICK.025 is given to the build
- Action: the first probe is evaluated once. random_state_changes is 1 if `random.state` differs afterwards. programs_built is the count of programs that the build produces from the second probe: the interface of a job gives a job no way to draw, so the build of the second probe fails
- Expected: random_state_changes = 0; computed F1.py
- Expected: programs_built = 0; computed F1.py

### Case 71: a timer of the forging time

- Rules: F-TICK.003, F-TICK.032
- Start: the parameter `unit.forge.soldier_time`; a probe starts a timer of that duration in the tick with the tick number 5 and records the tick number in which the timer ends
- Action: 300 ticks are computed
- Expected: forging_ticks = 200 ticks; GDD §19.4
- Expected: end_tick = 205; computed F1.py

### Case 72: runs of the same match on three machines

- Rules: F-TICK.031
- Start: `random.state` = 1234567; the probes of cases 54 and 67 and a probe that applies the commands of case 47. The simulation is built without the standard library, so that no probe can read a clock, a file or a random source of the operating system
- Action: 100 ticks are computed from the same start with the same commands once on each machine of the determinism test of §19.7: one machine with Windows, one with macOS and one with Linux. `A1-automated-build.md` states the machines; the test in code is completed when that file exists. state_differences is the count of ticks after which a bit of a state value differs between any two of the runs
- Expected: state_differences = 0; computed F1.py

### Case 73: a whole number one step below the largest whole number that F-FIX.020 does not limit

- Rules: F-FIX.020
- Start: the whole number 2147483646 and its negative
- Action: each is converted to a fixed-point number. limited is 1 if the raw value is not the exact product
- Expected: whole_number = 2147483646; computed F1.py
- Expected: fixed_raw = 9223372028264841216; computed F1.py
- Expected: negative_fixed_raw = -9223372028264841216; computed F1.py
- Expected: limited = 0; computed F1.py

### Case 74: the largest whole number that F-FIX.020 does not limit

- Rules: F-FIX.020
- Start: the whole number 2147483647 and its negative
- Action: each is converted to a fixed-point number. limited is 1 if the raw value is not the exact product
- Expected: whole_number = 2147483647; computed F1.py
- Expected: fixed_raw = 9223372032559808512; computed F1.py
- Expected: negative_fixed_raw = -9223372032559808512; computed F1.py
- Expected: limited = 0; computed F1.py

### Case 75: a whole number one step above the largest whole number that F-FIX.020 does not limit

- Rules: F-FIX.020
- Start: the whole number 2147483648 and its negative
- Action: each is converted to a fixed-point number. limited is 1 if the raw value is not the exact product
- Expected: whole_number = 2147483648; computed F1.py
- Expected: fixed_raw = 9223372036854775807; computed F1.py
- Expected: negative_fixed_raw = -9223372036854775807; computed F1.py
- Expected: limited = 1; computed F1.py

### Case 76: a parameter one step below the largest whole number

- Rules: F-FIX.021
- Start: a test parameter file in which `sim.tick.rate` has the decimal text "9223372036854775806"; a second file in which it has the text "-9223372036854775806"
- Action: the build reads the parameter of each file as a whole number; the other checks of the build are left out
- Expected: build_failures = 0; computed F1.py
- Expected: build_failures_negative = 0; computed F1.py

### Case 77: a parameter at the largest whole number

- Rules: F-FIX.021
- Start: the test parameter files of case 76 with the texts "9223372036854775807" and "-9223372036854775807"
- Action: the build reads the parameter of each file as a whole number
- Expected: build_failures = 0; computed F1.py
- Expected: build_failures_negative = 0; computed F1.py

### Case 78: a parameter one step above the largest whole number, and a decimal point in a count

- Rules: F-FIX.021
- Start: the test parameter files of case 76 with the texts "9223372036854775808" and "-9223372036854775808"; a third file in which `sim.tick.rate`, which F-TICK.003 uses as a count of ticks, has the text "20.5"
- Action: the build reads the parameter of each file
- Expected: build_failures = 1; computed F1.py
- Expected: build_failures_negative = 1; computed F1.py
- Expected: build_failures_of_decimal_point = 1; computed F1.py

### Case 79: a rule cites a parameter without a value

- Rules: F-FIX.022
- Start: a copy of `params.toml` in which the entry `sim.slow_update.interval` holds no value and is marked `value_missing`; a program that holds F-TICK.027. Second start: the test parameter file of case 55
- Action: the build builds the program with each file
- Expected: build_failures = 1; computed F1.py
- Expected: build_failures_with_value = 0; computed F1.py

### Case 84: the stamp of a command of a client

- Rules: F-TICK.033, F-TICK.005
- Start: a match of 2 players; `sim.tick` = 5; `command.stored` is empty
- Action: the server receives a command from the client of player 1; 3 ticks are computed. stamp and player_number are the numbers of the command in `command.stored`; tick_of_application is the tick number of the tick in whose `step_commands` the command is applied
- Expected: stamp = 6; computed F1.py
- Expected: player_number = 1; computed F1.py
- Expected: tick_of_application = 6; computed F1.py

### Case 85: commands that reach the server while a tick is computed

- Rules: F-TICK.034, F-TICK.033, F-TICK.006
- Start: `sim.tick` = 5; `command.arrival_count` of player 0 = 0; `command.stored` is empty. While the tick with the tick number 6 is computed, one command of the client of player 0 reaches the server during `step_commands` and one during `step_work`
- Action: the ticks with the tick numbers 6 and 7 are computed. Each stamp is the stamp of the command in `command.stored`, and each arrival number is the arrival number of the command in `command.stored`
- Expected: stamp_of_command_during_step_commands = 7; computed F1.py
- Expected: stamp_of_command_during_step_work = 7; computed F1.py
- Expected: commands_applied_in_tick_6 = 0; computed F1.py
- Expected: commands_applied_in_tick_7 = 2; computed F1.py
- Expected: arrival_of_command_during_step_commands = 0; computed F1.py
- Expected: arrival_of_command_during_step_work = 1; computed F1.py

### Case 86: two rules that follow each other

- Rules: F-TICK.023
- Start: the four probes of case 49; the probe F-FIX.004 states that it follows F-JOBS.001, and the probe F-JOBS.001 states that it follows F-FIX.004. Second start: the second run of case 49
- Action: the build builds the program of each start
- Expected: build_failures = 1; computed F1.py
- Expected: build_failures_without_circle = 0; computed F1.py

### Case 87: a multiplier of the random generator one step below its largest value

- Rules: F-TICK.024
- Start: a test parameter file in which `sim.random.first_multiplier` has the decimal text "18446744073709551614"
- Action: the build reads the parameter
- Expected: build_failures = 0; computed F1.py

### Case 88: a multiplier of the random generator at its largest value

- Rules: F-TICK.024
- Start: a test parameter file in which `sim.random.first_multiplier` has the decimal text "18446744073709551615"
- Action: the build reads the parameter
- Expected: build_failures = 0; computed F1.py

### Case 89: a multiplier of the random generator one step above its largest value

- Rules: F-TICK.024
- Start: a test parameter file in which `sim.random.first_multiplier` has the decimal text "18446744073709551616"; a second file in which `sim.random.state_offset` has the text "-1"
- Action: the build reads the parameter
- Expected: build_failures = 1; computed F1.py
- Expected: build_failures_negative = 1; computed F1.py

### Case 90: a parameter one step below 1

- Rules: F-TICK.035
- Start: four test parameter files; in each, one of these entries is 0: `sim.slow_update.interval`, `sim.tick.rate`, `soil.slide.tick_count_max`, `sim.job.region_size`. In each file, `sim.slow_update.interval` and `soil.slide.tick_count_max` otherwise have the values of cases 55 and 59
- Action: the build builds the program with each file; build_failures belongs to the file in which `sim.slow_update.interval` is 0
- Expected: build_failures = 1; computed F1.py
- Expected: build_failures_of_tick_rate = 1; computed F1.py
- Expected: build_failures_of_slide_limit = 1; computed F1.py
- Expected: build_failures_of_region_size = 1; computed F1.py

### Case 91: the update interval at 1

- Rules: F-TICK.035, F-TICK.027
- Start: the test parameter file of case 55 with `sim.slow_update.interval` = 1 tick; `sim.tick` = 0; the probe of case 55
- Action: the build builds the program; 20 ticks are computed
- Expected: build_failures = 0; computed F1.py
- Expected: update_ticks_in_ticks_1_to_20 = 20; computed F1.py

### Case 92: the update interval one step above 1

- Rules: F-TICK.035, F-TICK.027
- Start: the test parameter file of case 55 with `sim.slow_update.interval` = 2 ticks; `sim.tick` = 0; the probe of case 55
- Action: the build builds the program; 20 ticks are computed
- Expected: build_failures = 0; computed F1.py
- Expected: update_ticks_in_ticks_1_to_20 = 10; computed F1.py

### Case 93: draws of a fraction

- Rules: F-TICK.036, F-TICK.024
- Start: `random.state` = 1234567. Second start: `random.state` = 0. Third start: `random.state` = 18446744073709551615
- Action: three draws of a fraction from the first start; one from the second; one from the third. fractions_not_below_one is the count of the first draws of the three starts whose result is not below the fixed-point number 1
- Expected: fraction_1_raw = 1503580183; computed F1.py
- Expected: fraction_2_raw = 745795716; computed F1.py
- Expected: fraction_3_raw = 2285812965; computed F1.py
- Expected: random.state = 15755400384261278406; computed F1.py
- Expected: fraction_from_state_0_raw = 3793791033; computed F1.py
- Expected: fractions_not_below_one = 0; computed F1.py

### Case 94: timers of 0 ticks and of 1 tick

- Rules: F-TICK.032
- Start: a probe in `step_work` owns four timers and records the tick number in which each ends. A probe in `step_behaviour` starts a timer of 0 ticks and a timer of 1 tick in the tick with the tick number 5. A probe in `step_combat` starts a timer of 0 ticks and a timer of 1 tick in the same tick, after the probe that owns the timers was evaluated
- Action: 3 ticks are computed, the ticks with the tick numbers 5, 6 and 7
- Expected: end_tick_of_0_ticks = 5; computed F1.py
- Expected: end_tick_of_1_tick = 6; computed F1.py
- Expected: end_tick_of_0_ticks_started_after_owner = 6; computed F1.py
- Expected: end_tick_of_1_tick_started_after_owner = 6; computed F1.py

### Case 95: a job reads what an earlier step of the same tick changed

- Rules: F-JOBS.003
- Start: the map of case 67 with the whole number 0 in every cell. A probe in `step_work` adds 5 to the cell (0, 0), the first cell of region 0. A parallel probe in `step_water` copies the number of each cell into a second number of the same cell
- Action: one tick is computed. value_read_by_job is the second number of the first cell of region 0
- Expected: value_read_by_job = 5; computed F1.py

### Case 96: the order of the rules of one command

- Rules: F-TICK.010, F-TICK.023
- Start: a match of 1 player with the player number 0; `sim.tick` = 6. Two commands of a match recording carry the stamp 7, the player number 0 and the arrival numbers 0 and 1. Both are of a kind for which two probes hold, given to the simulation in this order and under these identifiers: F-TICK.003, F-FIX.004. Each probe adds its identifier and the arrival number of the command to a list. First run: no probe follows another. Second run: the probe F-FIX.004 states that it follows F-TICK.003
- Action: one tick is computed in each run, the tick with the tick number 7. Each position is the position of the entry in the list, counted from 1; the names that start with "named" belong to the second run
- Expected: position_of_f_fix_004_of_arrival_0 = 1; computed F1.py
- Expected: position_of_f_tick_003_of_arrival_0 = 2; computed F1.py
- Expected: position_of_f_fix_004_of_arrival_1 = 3; computed F1.py
- Expected: position_of_f_tick_003_of_arrival_1 = 4; computed F1.py
- Expected: named_position_of_f_tick_003_of_arrival_0 = 1; computed F1.py
- Expected: named_position_of_f_fix_004_of_arrival_0 = 2; computed F1.py
- Expected: named_position_of_f_tick_003_of_arrival_1 = 3; computed F1.py
- Expected: named_position_of_f_fix_004_of_arrival_1 = 4; computed F1.py

### Case 97: a follower of a rule that is not a rule of the command

- Rules: F-TICK.010
- Start: a match of 1 player with the player number 0; `sim.tick` = 6. Two commands of a match recording carry the stamp 7, the player number 0 and the arrival numbers 0 and 1. The command with the arrival number 0 is of a first kind, and the command with the arrival number 1 is of a second kind. Three probes are given to the simulation in this order and under these identifiers: F-FIX.004, F-FIX.012, F-TICK.003. The probe F-FIX.012 is a rule of a command of the first kind only. The probe F-TICK.003 is a rule of a command of the second kind only. The probe F-FIX.004 is a rule of a command of either kind and states that it follows F-TICK.003. Each probe adds its identifier and the arrival number of the command to a list
- Action: the build builds the program, and one tick is computed, the tick with the tick number 7. Each position is the position of the entry in the list, counted from 1
- Expected: build_failures = 0; computed F1.py
- Expected: position_of_f_fix_012_of_arrival_0 = 1; computed F1.py
- Expected: position_of_f_fix_004_of_arrival_0 = 2; computed F1.py
- Expected: position_of_f_tick_003_of_arrival_1 = 3; computed F1.py
- Expected: position_of_f_fix_004_of_arrival_1 = 4; computed F1.py

### Case 99: a change of another cell is a report, inside a region as across its bound

- Rules: F-JOBS.003, F-JOBS.007
- Start: a map of 2 S cells and one row, so that it has the regions 0 and 1; every cell holds the whole number 0. A parallel probe: for each cell, the job writes the number that it read for the cell, and makes one report that adds 1 to the number of the cell (x + 1, 0), the east neighbouring cell, if the map has that cell. The probe applies each report by adding 1 to the number of the cell that the change names. A second parallel probe whose job writes the number of the cell (x + 1, 0) is given to the build
- Action: the first probe is evaluated once. cells_with_1 is the count of cells whose number is 1 afterwards. programs_built is the count of programs that the build produces from the second probe: the interface of a job gives a job no way to write a value of another cell, so the build of the second probe fails
- Expected: value_of_first_cell_of_region_0 = 0; computed F1.py
- Expected: value_of_second_cell_of_region_0 = 1; computed F1.py
- Expected: value_of_first_cell_of_region_1 = 1; computed F1.py
- Expected: cells_with_1 = 63; computed F1.py
- Expected: programs_built = 0; computed F1.py

### Case 100: a shift of the random generator one step below 0

- Rules: F-TICK.024
- Start: a test parameter file in which `sim.random.first_shift` has the decimal text "-1"; a second file in which `sim.random.second_shift` has the text "-1"; a third file in which `sim.random.third_shift` has the text "-1"
- Action: the build builds the program with each file
- Expected: build_failures = 1; computed F1.py
- Expected: build_failures_of_second_shift = 1; computed F1.py
- Expected: build_failures_of_third_shift = 1; computed F1.py

### Case 101: a shift of the random generator at 0

- Rules: F-TICK.024
- Start: a test parameter file in which `sim.random.first_shift` has the decimal text "0"; `random.state` = 1234567
- Action: the build builds the program; one draw of F-TICK.024. In part (c), z xor (z divided by two to the power 0) is 0
- Expected: build_failures = 0; computed F1.py
- Expected: draw_with_first_shift_0 = 0; computed F1.py

### Case 102: a shift of the random generator one step above 0

- Rules: F-TICK.024
- Start: a test parameter file in which `sim.random.first_shift` has the decimal text "1"
- Action: the build builds the program
- Expected: build_failures = 0; computed F1.py

### Case 103: two commands of one player with the same arrival number

- Rules: F-TICK.008, F-TICK.007
- Start: a match of 1 player with the player number 0; `sim.tick` = 6; `command.stored` is empty. The server receives three commands of a match recording, each with the stamp 7 and the player number 0, in this order: the first with the arrival number 1, the second with the arrival number 0, the third with the arrival number 1. Each command adds its place of receipt (first, second or third) to a list
- Action: one tick is computed, the tick with the tick number 7. Each position is the position of the command in the list, counted from 1
- Expected: position_of_first_received_command = 2; computed F1.py
- Expected: position_of_second_received_command = 1; computed F1.py
- Expected: position_of_third_received_command = 3; computed F1.py

### Case 104: a shift of the random generator one step below the bit count

- Rules: F-TICK.024
- Start: a test parameter file in which `sim.random.first_shift` has as its decimal text the number shift, which is param:sim.number.bit_count minus 1; `random.state` = 1234567
- Action: the build builds the program; one draw of F-TICK.024
- Expected: shift = 63; computed F1.py
- Expected: build_failures = 0; computed F1.py
- Expected: draw_with_first_shift = 1936462546991887429; computed F1.py

### Case 105: a shift of the random generator at the bit count

- Rules: F-TICK.024
- Start: a test parameter file in which `sim.random.first_shift` has as its decimal text the number shift, which is param:sim.number.bit_count; `random.state` = 1234567
- Action: the build builds the program; one draw of F-TICK.024. In part (c), z divided by two to the power of the shift, rounded down, is 0
- Expected: shift = 64; computed F1.py
- Expected: build_failures = 0; computed F1.py
- Expected: draw_with_first_shift = 887498530553025407; computed F1.py

### Case 106: a shift of the random generator one step above the bit count

- Rules: F-TICK.024
- Start: a test parameter file in which `sim.random.first_shift` has as its decimal text the number shift, which is param:sim.number.bit_count plus 1; `random.state` = 1234567
- Action: the build builds the program; one draw of F-TICK.024. In part (c), z divided by two to the power of the shift, rounded down, is 0, so the draw equals the draw of case 105
- Expected: shift = 65; computed F1.py
- Expected: build_failures = 0; computed F1.py
- Expected: draw_with_first_shift = 887498530553025407; computed F1.py

## 10. Questions for the owner

- Q-F1-001
- Q-F1-002
- Q-F1-003
- Q-F1-004
- Q-F1-005
- Q-F1-006 (written for the recommended option)
- Q-F1-007 (written for the recommended option)
- Q-F1-008 (written for the recommended option)
- Q-A1-002 (written for the recommended option)
- Q-GEN-081 (written for the recommended option)

## 11. Choices of the specification

| Choice | Rule | Why a player cannot see or use the difference |
|---|---|---|
| A whole number has 64 bits, and a fixed-point number has 32 bits after the point. §19.4 names 1/65,536, which is 16 bits, as an example | F-FIX.001, F-FIX.002 | The smallest unit is below one billionth of a cell, of a resource or of a hit point. A player sees whole resources, whole hit points and positions on a screen, so no number that a player reads differs. The largest fixed-point number is above 2 billion, more than any amount a player can hold: the largest deposit is 1,280 prisms (case 33) |
| A result beyond the largest or smallest number is replaced by that limit, after each single operation | F-FIX.018, F-FIX.003, F-FIX.005, F-FIX.019, F-FIX.020 | No quantity of a match reaches 2 billion. A cost that reaches the limit is above every stock a player can hold, so the purchase fails with or without the limit |
| A whole number is converted to a fixed-point number before it is added to one, subtracted or compared with one | F-FIX.002, F-FIX.003 | The two readings differ only for a whole number above 2 billion, which no quantity of a match reaches |
| The default rounding goes to the nearest number, and a tie goes away from 0 | F-FIX.004, F-FIX.019, F-FIX.005, F-FIX.006 | One rounding moves a result by at most half a smallest unit. The rounding is the same for a value and for its negative, so a movement toward lower coordinates and one toward higher coordinates are rounded alike and no side of the map is favoured |
| A division by 0 gives the largest number, the smallest number or 0 | F-FIX.006, F-FIX.008 | No formula of the GDD divides by a quantity that can be 0 in a match; the rule only keeps two programs equal if a later rule has a defect |
| A parameter whose decimal text holds a decimal point is a fixed-point number, and every other parameter is a whole number; a percentage is always a fixed-point ratio. Decimal text that the format cannot hold exactly is rounded to the nearest fixed-point number; a value beyond the limits, a missing value, a fraction in a count, an offset or a multiplier of the random generator that is below 0 or above 2 to the power 64 minus 1, and a shift of the random generator below 0 (`Q-F1-006`) stop the build. A shift of the random generator of 64 or more, the bit count of a number, is accepted, and the quotient by two to the power of that shift is 0 | F-FIX.009, F-FIX.010, F-FIX.021, F-FIX.022, F-TICK.024 | A whole number and the fixed-point number of the same value give the same result in every sum, product and quotient. The converted value differs from the text by at most half a smallest unit. A failed build never reaches a player. The shifts of `params.toml` are 30, 27 and 31; the quotient for a shift of 64 or more is the exact value of parts (c) to (e) of F-TICK.024, so two programs give the same bits for every shift, and the numbers drawn look random to a player whatever the shift |
| The method of the exponential and of the natural logarithm: the working unit, the count of terms, the order of the operations | F-FIX.011, F-FIX.012, F-FIX.013 | Any method with the error of F-FIX.015 and F-FIX.016 gives results that differ by at most a few smallest units, below anything a player reads. The method is fixed so that all machines give the same bits |
| The square root is rounded down; the square root of a number below 0 is 0; the natural logarithm of 0 or of a number below 0 is the smallest fixed-point number | F-FIX.013, F-FIX.014 | The rounding moves a result by less than one smallest unit. No formula of the GDD takes the root of a number below 0 or the logarithm of a number that is not above 0: §4.2 and §8.8 take the logarithm of 1 plus a quantity that is not below 0 |
| The error bounds of the exponential and of the natural logarithm | F-FIX.015, F-FIX.016 | The bounds are below anything a player reads; they state what a later rule can rely on |
| A duration of parameters that is not a whole count of ticks is rounded up; a duration that a rule computed is rounded to the nearest count of ticks | F-TICK.003 | Either rounding moves the end of a timer by less than one tick, 0.05 s at the provisional tick rate. A computed duration differs from its exact value by a few smallest units; rounded up, a computed duration of exactly 6 ticks would last 7 ticks whenever its fixed-point number lies above the exact value (case 35) |
| A rate is divided by the tick rate and rounded once; a rate per minute and a rate in percent are divided in one division | F-TICK.004, F-TICK.028 | One rounding moves the amount of a tick by at most half a smallest unit. Over a match of 3 hours, 216,000 ticks, the sum differs from the exact amount by at most 0.00003 units |
| A timer of c ticks that starts in tick n ends in tick n plus c; a timer of 0 ticks that starts after its rule was evaluated ends in the next tick | F-TICK.032 | Another convention moves a timer by one tick, 0.05 s |
| The arrival number is counted for each player, starts at 0, and belongs to the ledger, so that a rewind does not lower it. The stored commands belong to the ledger | F-TICK.005, F-TICK.006 | A player never sees the number. It decides only the order of two commands of one player in one tick, which is the order in which the player gave them. §19.5 states that the server keeps the commands for the whole match and that a rewind discards the commands after its tick, so a snapshot does not hold them |
| The server stamps a command of a client with the next tick, and it receives commands only between two ticks | F-TICK.033, F-TICK.034 | §19.6 states that a command takes effect one round trip after the player gives it. The next tick is the earliest tick in which the command can be applied; a command that reaches the server during a tick waits less than one tick, 0.05 s |
| A command of a match recording whose stamp is not above the count of ticks, or whose player number the match does not have, is rejected | F-TICK.007 | A recording that the server wrote holds no such command (F-TICK.033); the case arises only from a changed recording |
| The twelve steps of a tick and their order | F-TICK.009, F-TICK.010, F-TICK.011, F-TICK.012, F-TICK.013, F-TICK.014, F-TICK.015, F-TICK.016, F-TICK.017, F-TICK.018, F-TICK.019, F-TICK.020, F-TICK.021, F-TICK.022 | Another order moves an effect to the next tick at most, 0.05 s at the provisional tick rate. A rule file whose rule needs a result within the same tick places the rule in a later step |
| Within one step, and for one command in `step_commands`, rules are evaluated in the order of their identifiers, and the followers of a rule directly after it | F-TICK.010, F-TICK.023 | The order within a step moves an effect by less than one tick. The order of the rules of one command decides only which of two rules of that command is evaluated first within `step_commands`. A rule file whose rules depend on each other within a step or for one command states their order |
| The random generator: one addition, two multiplications and three shifts on 64 bits. It is the generator SplitMix64, and its constants were compared with the source text of its author (https://prng.di.unimi.it/splitmix64.c); a draw below n multiplies and keeps the upper bits, and a draw of a fraction keeps the upper 32 bits | F-TICK.024, F-TICK.025, F-TICK.036 | A player sees only outcomes that look random. With a draw below n, one result is more likely than another by less than n divided by 2 to the power 64 |
| Every rule draws from one generator, in the order in which the rules are evaluated | F-TICK.026 | Another fixed order gives other random numbers of the same kind |
| Update ticks are the ticks whose number is a whole multiple of the interval, and water flow and terrain settling update in the same ticks | F-TICK.027 | Another phase moves every update by less than one interval and changes no speed in game time |
| The tick rate, the update interval, the limit of soil slides and the region size are 1 or more; a lower value stops the build | F-TICK.035 | A failed build never reaches a player |
| The speed requirement holds for every window of the length of the snapshot interval | F-TICK.030 | The requirement is about the time of computing. No player sees that time: §19.4 states that the replay of a rewind is shown at the speed of play, and that the requirement is the measure by which the largest map and the population are set. A window of another length changes only which slow part of a match fails the measurement |
| Regions are ranges of 32 columns and 32 rows (`sim.job.region_size`), numbered row by row. On hexagonal cells the rows lie √3/2 cell widths apart and every odd row is shifted half a cell to the right, so such a region is not a square | F-JOBS.001, F-JOBS.002 | F-JOBS.003 and F-JOBS.004 make the result of a parallel rule independent of the bounds of the regions, so the size, the shape and the numbering change only the time of computing |
| The values that a job writes for its cell become state values in the order in which the job wrote them | F-JOBS.004 | Each value belongs to the cell that the job went through, and one job goes through each cell, so no value of another job comes between them |
| A job goes through its cells row by row, and the reports of all jobs are ordered by the cell of each report | F-JOBS.003, F-JOBS.004, F-JOBS.007 | The order of the reports is then the same for every region size and every thread count. Another fixed order changes only which of two reports of one tick is applied first |
| A job makes no draw | F-JOBS.006 | A rule that needs random numbers for parallel work draws them before its jobs start; the outcomes look the same to a player |

## 12. Change history

- Version 1, 2026-12-09: first version, task `PP1-01a`.
- Version 2, 2026-12-09: corrected after the reviews `docs/tasks/PP1-01b-review.md` and `docs/tasks/PP1-01c-review.md`, task `PP1-01d`. New rules F-FIX.017 to F-FIX.022, F-TICK.033 to F-TICK.036 and F-JOBS.007; new state value `command.stored`; new questions Q-F1-004 and Q-F1-005; cases 73 to 95.
- Version 3, 2026-12-09: corrected after the closing review `docs/tasks/PP1-01e-review.md`, task `PP1-01f`. F-TICK.010 states the order of the rules of one command; F-FIX.009 does not hold for a parameter whose identifier ends with `_percent`; section 9 states the parameter file of a case that names none; cases 27, 49 and 85 changed; new case 96; three rows of section 11 changed.
- Version 4, 2026-12-09: corrected after the second closing review `docs/tasks/PP1-01g-review.md`, task `PP1-01h`. Section 9 defines a test parameter file as a file that holds 4 ticks and 500 soil slides per tick and names the cases that build with `params.toml`; case 62 states its parameter file; F-TICK.010 states one order of all rules of `step_commands` and the place of a follower of a rule that is not a rule of the command; new case 97.
- Version 5, 2026-12-09: status "reviewed" after the third closing review `docs/tasks/PP1-01i-review.md`, task `PP1-01i`, which found no open difference. No rule, no case and no number changed.
- Version 6, 2026-12-09: section 8 receives the seven rows of the interactions with `F2-state-snapshots.md` (`spec/README.md`, section 10.5), task `PP1-02a`. No rule, no case and no number changed.
- Version 7, 2026-12-09: section 8 corrected for difference 13 of `docs/tasks/PP1-02b-review.md`, task `PP1-02d`: the rows of F-SNAP.006 and F-SNAP.011 name the rules that set the values (F-TICK.001, F-TICK.024), and two rows are new (F-SNAP.014, F-SNAP.019). No rule, no case and no number changed.
- Version 8, 2026-12-09: section 8 receives the five rows of the interactions with `A1-automated-build.md` (`spec/README.md`, section 10.5), task `PP1-03a`: the build match reads `sim.tick` (A-CI.014), and the record of a tick reads the four state values of this file (A-CI.017). No rule, no case and no number changed.
- Version 9, 2026-12-09: one row of section 8 corrected for version 2 of `A1-automated-build.md` (`spec/README.md`, section 10.5), task `PP1-03d`: the rule that reads `sim.tick` when a match file is computed is A-CI.043, not A-CI.014. No rule, no case and no number changed.
- Version 10, 2026-12-09: section 8 receives the six rows of the interactions with `F3-parameters-match-setup.md` (`spec/README.md`, section 10.5), task `PP1-04a`: match setup sets the starting values, the rules of this file read the count of players of the match. No rule, no case and no number changed.
- Version 11, 2026-12-09: 3 rows of section 8 corrected for version 2 of `F3-parameters-match-setup.md` (`spec/README.md`, section 10.5), task `PP1-04d`: the rule of match setup that gives the state values their starting values is F-SETUP.035, not F-SETUP.002. No rule, no case and no number changed.
- Version 12, 2026-12-10: section 8 receives the seven rows of the interactions with `N1-protocol-server-bridge.md` (`spec/README.md`, section 10.5), task `PP1-05a`: the views, the bridge and the C interface read `sim.tick`, and the snapshot functions of the C interface read and change `sim.tick` and `random.state`. No rule, no case and no number changed.
- Version 13, 2026-12-10: section 8 receives one row for version 2 of `N1-protocol-server-bridge.md` (`spec/README.md`, section 10.5), task `PP1-05d`: the function of the C interface that restores a snapshot drops stored commands from `command.stored` (N-FFI.009). No rule, no case and no number changed.
- Version 14, 2026-12-10: section 8 receives one row for version 3 of `N1-protocol-server-bridge.md` (`spec/README.md`, section 10.5), task `PP1-05f`: the headless server program writes the value of `sim.tick` at the stop to its standard output (N-SERVER.023). No rule, no case and no number changed.
- Version 15, 2026-12-10: brought in line with the owner's answers of 2026-12-10 (`docs/decisions/2026-12-10-form-answers.md`, `docs/decisions/2026-12-10-gdd-changes-applied.md`) by the change procedure, task `PP1-22`. F-TICK.029 processes soil slides in update ticks only and states that a soil slide is terrain settling (`Q-F1-003`, option 3). F-FIX.017, the whole cube root, is withdrawn, because a charge destroys exactly its box (`Q-F1-004`); cases 80 to 83 are removed. F-TICK.030 carries the line `Question:` of `Q-A1-002`. Cases 59 to 61 are computed in update ticks; case 62 computes the longest time of a window, which §19.4 no longer states; case 79 names a copy of `params.toml` in which the interval has no value. The coverage table follows the sentences of §19.3 and §19.4 as they stand; two rows of section 11 changed. The status is "draft" until the closing review `PP1-21e`.
- Version 16, 2026-12-10: corrected after the reviews `docs/tasks/PP1-21b-review.md` and `docs/tasks/PP1-21c-review.md`, task `PP1-21d`, and set to "reviewed" (`docs/decisions/2026-12-10-faster-procedure.md`, section 2). The introduction of section 9 no longer says that the two entries of the update interval and of the soil slides have no value, and names case 62 as the only case built with `params.toml` as it is (difference 1 of `PP1-21c`). F-TICK.022 names the acts of the server of F-SETUP.045, F-SETUP.046, F-SETUP.047, F-SETUP.049 and F-SETUP.051 as a fourth exception (difference 3 of `PP1-21c`). Case 57 gives the 5 updates of one second the source "GDD §19.4", and the new case 98 holds the 2,500 soil slides of one second (difference 2 of `PP1-21c`). The soil slides are counted "per update", the unit of `soil.slide.tick_count_max` (difference 23 of `PP1-21b`).
- Version 17, 2026-12-10: section 10 lists the questions `Q-F1-006` and `Q-F1-007`, which task `PP1-08` recorded while it built the tick loop (`spec/README.md`, section 10.7). No rule, no case and no number changed; the rules F-TICK.024 and F-TICK.008 do not yet state the recommended options and carry no line `Question:`, and a line at the end of the defects table of `STATUS.md` hands them to the specification lane.
- Version 18, 2026-12-12: rewritten for hexagonal cells (`docs/decisions/2026-12-12-hex-switch.md`, `docs/hex-switch-plan.md` section 2), task `HX-12` step a, by the change procedure; status "draft" until step d. F-JOBS.001 names a cell by its offset coordinates and states a region as a range of columns and a range of rows, the width of the map as the count of cells of an even row, and the cells of a row that is one cell shorter (`Q-GEN-081`). F-JOBS.002 holds for even and odd rows. F-JOBS.003 lets a job read every cell, its neighbouring cells across a bound included, and write only the cell that it is going through, and F-JOBS.007 makes every change of another cell a report (`Q-F1-008`, from the defect line of `PP1-11`). F-JOBS.004 states the order of the values that one job writes. F-TICK.024 fails the build for a shift below 0 (`Q-F1-006`), and F-TICK.008 orders two commands of one player with the same arrival number by `command.stored` (`Q-F1-007`). Section 9 defines the offset coordinates and the neighbouring cells of the cases and the neighbour probe; cases 33, 63 to 69 and 95 changed; cases 99 to 103 are new. Case 33 counts prisms (`Q-GEN-076`). Two rows of section 11 changed and one is new.
- Version 19, 2026-12-12: corrected after the review `docs/tasks/HX-12-review.md`, task `HX-12` step d, and set to "reviewed" (`docs/decisions/2026-12-10-faster-procedure.md`, section 2). F-JOBS.001 no longer restates §3.2: it cites W-TERRAIN.005, W-TERRAIN.019 and W-TERRAIN.024 for the cells of the map and reads `terrain.map_width`, `terrain.map_height` and `terrain.short_odd_rows`, which `W1-terrain.md` lists; its origin is §19.4 (differences 1 to 3). F-JOBS.002 again states that column numbers and row numbers are whole numbers that start at 0, which F-STATE.009 cites, and its origin is §19.4 (difference 4). F-TICK.024 states that a shift not below the bit count is accepted and gives the quotient 0 (difference 7). The header names the files whose state values the rules read. Section 9 states the three state values of a map of the cases and cites W-TERRAIN.021 for the neighbouring cells; case 63 names `terrain.short_odd_rows` and has three maps for the count of region rows (differences 3 and 6); case 67 names F-JOBS.002 and counts the cells written other than the cell gone through (difference 9); cases 104 to 106 are new (difference 7). Two rows of section 11 changed (differences 7 and 8).
- Version 20, 2026-12-12: task `HX-14` (exclusive): section 8 lists the three interactions of F-JOBS.001 with `W1-terrain.md` (`terrain.map_width` and `terrain.map_height`, set by W-TERRAIN.004, and `terrain.short_odd_rows`, set by W-TERRAIN.024), which `W1-terrain.md` version 5 mirrors (difference 2 of `docs/tasks/HX-12-review.md`). No rule and no case changed; the status stays "reviewed".
