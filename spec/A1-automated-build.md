# A1 Automated build

## 1. Header

- Systems: `A-CI`
- GDD sections: §19.3, §19.4, §19.7
- Needs: F1-numbers-time-jobs.md, F2-state-snapshots.md
- Status: reviewed
- Version: 7

## 2. Function

The automated build checks every change to the repository before a player receives a program that was built from it. It builds every part of the repository, runs the tests, computes one recorded match on Windows, macOS and Linux and compares the world state after every tick, builds the rules for a processor without an operating system, starts the Godot project with no window, and measures the speed of the server. It reports for each change whether every check passed, and for a failed comparison the first tick and the first value that differ. A player sees none of this directly: the player sees that a rewind, a match recording and a match between two computers give the same match. This file holds no game rule; its rules state what the automated build checks and when a run fails.

## 3. Coverage of the GDD

| GDD section | Sentence | Stated by |
|---|---|---|
| §19.3 | The repository holds one Rust workspace and one Godot project: | A-CI.004, A-CI.032 |
| §19.3 | `crates/sim` Rust library, no standard library | A-CI.004, A-CI.021, A-CI.032 |
| §19.3 | `crates/protocol` Rust library, no standard library | A-CI.004, A-CI.021, A-CI.032 |
| §19.3 | `crates/server` Rust program | A-CI.004, A-CI.032 |
| §19.3 | `crates/godot-bridge` Rust library loaded by Godot | A-CI.004, A-CI.032 |
| §19.3 | `crates/sim-ffi` Rust library with a C interface | A-CI.004, A-CI.032 |
| §19.3 | `godot/` Godot project | A-CI.028 |
| §19.3 | The simulation needs no standard library. | A-CI.021 |
| §19.3 | Rust's standard library is the part of Rust that calls | Explanation: defines a term of the language Rust; no check follows from it |
| §19.3 | `crates/sim` is written without it. | A-CI.021 |
| §19.3 | Rust calls such code `no_std`: it uses only the core | Explanation: names the kind of code; the check is A-CI.021 |
| §19.3 | This costs little, because a deterministic simulation must not read | Other file: `F1-numbers-time-jobs.md` states what the rules read as F-TICK.031 |
| §19.3 | The library gets each of the four things it would otherwise | Explanation: introduces the list of four items that follows |
| §19.3 | Memory: the program that embeds the library supplies the allocator. | Other file: `N1-protocol-server-bridge.md` states what the embedding program supplies |
| §19.3 | Time: the simulation counts ticks (§19.4) and never reads a clock. | Other file: `F1-numbers-time-jobs.md` states the count of ticks as F-TICK.001 and F-TICK.002 |
| §19.3 | Randomness: a seeded random generator whose state is part of | Other file: `F1-numbers-time-jobs.md` states the random generator as F-TICK.024, F-TICK.025, F-TICK.026 and F-TICK.036 |
| §19.3 | The server forms the seed by chance when a match with | Other file: `F3-parameters-match-setup.md` states who forms the seed and who learns it |
| §19.3 | A match between computer players and a test name their seed. | Other file: `F3-parameters-match-setup.md` states the seed that a setup names |
| §19.3 | Parallel work: the simulation splits a tick's work into independent jobs | Other file: `F1-numbers-time-jobs.md` states the jobs as F-JOBS.001 and F-JOBS.005 |
| §19.3 | Consequence: `crates/sim` compiles for any processor that Rust's compiler supports | Explanation: follows from A-CI.021 |
| §19.3 | Godot scripts hold no rules. | Other file: `N2-player-views.md` states that a number reaches Godot only as part of a view |
| §19.3 | GDScript, Godot's own scripting language, is used for scene logic: | Explanation: describes what the scripts of the Godot project do; they hold no rule |
| §19.3 | Any number that decides an outcome — a range, a cost, | Other file: `N2-player-views.md` states that a number reaches Godot only as part of a view |
| §19.3 | Consequence: a balance change is a change to Rust code and | Explanation: follows from the sentence before it |
| §19.4 | The simulation advances in fixed steps called ticks, 20 per second | Other file: `F1-numbers-time-jobs.md` states the ticks as F-TICK.001, F-TICK.002 and F-TICK.035 |
| §19.4 | Every timer, speed and rate in this document converts to whole | Other file: `F1-numbers-time-jobs.md` states the conversions as F-TICK.003, F-TICK.004 and F-TICK.032 |
| §19.4 | Godot draws at the display's frame rate and places each object | Other file: `V3-units-buildings-look.md` states how a unit is drawn between two ticks |
| §19.4 | The same starting state and the same commands always produce the | A-CI.016, A-CI.018, A-CI.024, A-CI.040 |
| §19.4 | Determinism is required for three things: a rewind restores a snapshot | Explanation: gives the reason for F-TICK.031 and for the checks A-CI.016, A-CI.018 and A-CI.024 |
| §19.4 | The simulation achieves determinism with four rules: | Explanation: introduces the list of four items that follows |
| §19.4 | No floating-point numbers in the rules. | A-CI.022 |
| §19.4 | Floating-point results can differ between processors and compiler settings. | Explanation: gives the reason for A-CI.022 and for A-CI.040 |
| §19.4 | The simulation uses fixed-point numbers: integers that count fixed fractions | Other file: `F1-numbers-time-jobs.md` states the fixed-point numbers as F-FIX.001 to F-FIX.010 and F-FIX.018 to F-FIX.022 |
| §19.4 | Functions such as the exponentials in tower cost (§4.2), market prices | Other file: `F1-numbers-time-jobs.md` states the routines as F-FIX.011 to F-FIX.016 |
| §19.4 | Godot converts positions to floating point only for drawing, and applies | Other file: `V2-terrain-water-drawing.md` states the ratio of level height to cell width in drawing |
| §19.4 | Ordered collections only. | A-CI.023 |
| §19.4 | The rules iterate over lists and ordered maps, never over hash | A-CI.023 |
| §19.4 | Commands are stamped with a tick. | Other file: `F1-numbers-time-jobs.md` states the stamp as F-TICK.005, F-TICK.007 and F-TICK.033 |
| §19.4 | The server applies each command at the start of its tick, | Other file: `F1-numbers-time-jobs.md` states the order as F-TICK.008 and F-TICK.010 |
| §19.4 | The first player changes with every tick: in tick \(n\) | Other file: `F1-numbers-time-jobs.md` states the first player of a tick as F-TICK.008 |
| §19.4 | Simultaneous rewind requests (§15.4) follow from this rule. | Other file: `T1-crystals-rewind.md` states how rewind requests of one tick resolve |
| §19.4 | Parallel jobs write separate data. | Other file: `F1-numbers-time-jobs.md` states it as F-JOBS.003 |
| §19.4 | A job — for example the water flow of one map region | Other file: `F1-numbers-time-jobs.md` states the jobs as F-JOBS.001, F-JOBS.002, F-JOBS.003, F-JOBS.006 and F-JOBS.007 |
| §19.4 | No job reads what another job of the same rule writes. | Other file: `F1-numbers-time-jobs.md` states it as F-JOBS.003 |
| §19.4 | The results merge in a fixed order. | Other file: `F1-numbers-time-jobs.md` states the merge as F-JOBS.004 |
| §19.4 | The outcome is therefore the same with 1 thread or 16, | Other file: `F1-numbers-time-jobs.md` states it as F-JOBS.005 |
| §19.4 | The server must step the simulation at least 20 times faster | A-CI.030, A-CI.042 |
| §19.4 | A rewind does not need this speed, because its replay is | Other file: `N1-protocol-server-bridge.md` states the real time in which the server computes a replayed tick |
| §19.4 | The requirement stays as the measure by which the largest map | Question: Q-A1-002 |
| §19.4 | Water flow and terrain settling may update every few ticks instead | Other file: `F1-numbers-time-jobs.md` states the update ticks as F-TICK.027 and F-TICK.028 |
| §19.4 | The interval is 4 ticks, which gives 5 updates per second | Other file: `F1-numbers-time-jobs.md` states the update ticks as F-TICK.027 |
| §19.4 | Soil sliding (§6.3) is terrain settling: slides are processed only in | Other file: `F1-numbers-time-jobs.md` states the soil slides of an update tick as F-TICK.029 |
| §19.4 | The number is 500 (provisional), which is 2,500 slides per second | Other file: `F1-numbers-time-jobs.md` states the limit as F-TICK.029 |
| §19.7 | `crates/sim` carries the tests. | A-CI.006, A-CI.007, A-CI.008, A-CI.009, A-CI.033 |
| §19.7 | Every number this document states as a result of its rules becomes | A-CI.010, A-CI.011, A-CI.012, A-CI.013, A-CI.039, A-CI.044 |
| §19.7 | Examples: | Explanation: introduces the list of eight examples that follows |
| §19.7 | Range head start (§10.2): with damage dealt as an even flow, | Other file: `U4-combat.md` states the fights and holds the test case of the 195 fights |
| §19.7 | The test is restated from the list computed with hits (§10.2). | Other file: `U4-combat.md` states damage in hits and holds the test case |
| §19.7 | Siege brute damage (§5.7): Melee-magic-ranged deals 30/s, 2 Melee · 1 Magic | Other file: `U7-siege-brutes.md` states the damage of a siege brute and holds the test cases |
| §19.7 | Ladders (§5.6, §5.7): a unit crosses a 4-level ladder in 4.0 s | Other file: `U7-siege-brutes.md` states ladders and climbing and holds the test cases |
| §19.7 | Forging (§10.8): a 6-soldier unit merges in 120 s and splits | Other file: `U6-intelligence-field-merging.md` states merging and splitting and holds the test cases |
| §19.7 | Burning (§8.4): burning at harvest age gives fertility 1.0, at twice | Other file: `E3-forestry.md` states slash and burn and holds the test cases |
| §19.7 | Rewind (§15): stepping a match, rewinding to tick \(t\) and comparing | Other file: `T1-crystals-rewind.md` states the rewind allowance, the simultaneous requests and the opening of time worms, and holds their test cases; the comparison with a saved copy is F-SNAP.016 |
| §19.7 | Undermining (§6.5): a structure with one supporting column stands, and falls | Other file: `W6-structural-support.md` states support, collapse and tower sinking and holds the test cases |
| §19.7 | Hill speed (§10.5): a unit walks 10 cells uphill and 10 | Other file: `U2-movement.md` states the hill speed and holds the test case |
| §19.7 | Two further tests run on every change: | A-CI.001, A-CI.002, A-CI.003, A-CI.031, A-CI.034, A-CI.035, A-CI.036, A-CI.037, A-CI.038, A-CI.045 |
| §19.7 | Determinism: the same recorded match runs on Windows, macOS and Linux, | A-CI.003, A-CI.014, A-CI.015, A-CI.016, A-CI.017, A-CI.018, A-CI.019, A-CI.020, A-CI.041, A-CI.043, A-CI.045 |
| §19.7 | No standard library: `crates/sim` and `crates/protocol` compile for `aarch64-unknown-none`, a | A-CI.021 |
| §19.7 | Any code that needs the standard library fails this build on | A-CI.021 |
| §19.7 | The automated build also starts the Godot project with no window | A-CI.028, A-CI.029 |

## 4. State

This file stores no value.

## 5. Rules

### A-CI.001

A change is a commit that becomes the newest commit of the branch `main` of the repository. For every change the automated build (A-CI.038) makes one run. The run evaluates every check that A-CI.002 lists on the files of that commit, and it reads no file of another commit. Commits that reach the branch together and are not the newest commit are no changes, and no run is made for them.

Origin: GDD §19.7

### A-CI.038

The automated build is made of two things. The workflow files are the files of the directory `.github/workflows` of the repository. For the commits that reach the branch `main` together they start the three machines of A-CI.003 once, and they hand each machine the identifiers of these commits in the order in which the branch holds them. The check program is the Rust program of the directory `tools/build-check` of the repository. Each machine takes the files of the last commit of the list, builds the check program from them and starts it. On each machine the check program evaluates the checks, and the parts of checks, that the rules state for that machine. The check program of the Windows machine and the check program of the macOS machine each write one machine file, which holds the result of every build and of every test that the rules state for that machine and the lists of records that the machine wrote (A-CI.016, A-CI.020); the workflow files hand both machine files to the Linux machine. The check program of the Linux machine forms the result of every check and the result of the run (A-CI.036) and writes the report (A-CI.037). If the check program cannot be built or started on the Linux machine, the workflow files show the result "failed" for the commit, without a report. The check program is none of the five Rust parts of A-CI.004, and no program that players receive holds it.

Origin: GDD §19.7

### A-CI.002

The checks of a run are the checks that these rules state: A-CI.004, A-CI.009, A-CI.010, A-CI.011, A-CI.012, A-CI.013, A-CI.014, A-CI.015, A-CI.016, A-CI.018, A-CI.020, A-CI.021, A-CI.022, A-CI.023, A-CI.024, A-CI.025, A-CI.026, A-CI.027, A-CI.028, A-CI.029, A-CI.030, A-CI.032, A-CI.033, A-CI.039.

Origin: GDD §19.7

### A-CI.034

Every check of A-CI.002 is evaluated in every run, also when another check of the same run has failed. The two runs of A-CI.031 are the exceptions: a run whose time limit has no value above 0 evaluates no check, and a run that its time limit ends evaluates no check after that moment.

Origin: GDD §19.7

### A-CI.035

A check fails if the run did not produce a thing that the check needs, because a build or another check failed or because a machine file did not reach the Linux machine. The things that a check needs from outside its own statement are these and no others. (a) The check of A-CI.014 needs the program `crates/server` that the Linux machine built for A-CI.016. (b) The checks of A-CI.015 and A-CI.016 need a build match that can be read (A-CI.014), and the check of A-CI.015 needs the list of applied kinds that the program of the Linux machine wrote (A-CI.015). (c) The check of A-CI.018 needs the three lists of records of A-CI.016. (d) The checks of A-CI.016, A-CI.018 and A-CI.020 need the machine file of the Windows machine and the machine file of the macOS machine (A-CI.038). (e) The check of A-CI.027 needs the file that the tool wrote for A-CI.026. (f) The check of A-CI.028 needs the library `crates/godot-bridge` that A-CI.004 built. (g) The check of A-CI.029 needs the count file of A-CI.028. Every other check reads files of the commit or makes a build of its own, whose failure its own statement names.

Origin: GDD §19.7

### A-CI.036

The result of a run is one of two words, "passed" and "failed". It is "failed" if at least one check failed, if the time limit ended the run, or if the time limit has no value above 0 (A-CI.031). In every other run it is "passed".

Origin: GDD §19.7

### A-CI.037

The check program of the Linux machine writes the report of a run as lines of text to its standard output, and the workflow files show these lines for the commit of the run. The first line is `result: passed` or `result: failed`, with the result of A-CI.036. For each check that failed, one line `failed: <rule identifier>` follows, with the identifier of the rule of the check; these lines stand in ascending order of the numbers of the identifiers. If A-CI.031 ended the run or let it evaluate no check, the line `failed: A-CI.031` stands among these lines at the place of its number. The lines that A-CI.005 states follow, and then the lines that A-CI.019 states, as one group of lines for each comparison that found a difference. The group of the comparison of A-CI.018 stands first. The groups of the comparisons of A-CI.020 follow in ascending order of the names of the rule files of their determinism cases, compared character by character by character code, and the groups of several determinism cases of one rule file in ascending order of their case numbers, compared as whole numbers. The order in which the comparisons end changes nothing in the order of the groups. The report holds no other line. The check program ends with the exit code 0 if the result is "passed" and with the exit code 1 if it is "failed".

Origin: GDD §19.7

### A-CI.003

A run uses three machines: one whose operating system is Windows, one whose operating system is macOS and one whose operating system is Linux. A check whose statement names no machine is evaluated on the Linux machine. Each machine holds the files of the commit of the run, the Rust compiler of the version that the file `rust-toolchain.toml` of the commit names and, where a check starts Godot, the Godot of the version that the file `tools/setup.sh` of the commit names. The workflow files (A-CI.038) install the compiler on a machine before the machine builds the check program, and Godot on the Linux machine before the check program starts there. Each machine builds from the source text of the commit every program and every library of the repository that it runs: the check program, the five Rust parts of A-CI.004 and the tool `tools/spec-index`. No machine receives such a program or library from another machine; the compiler, Godot and `python3` are not built by a machine. A-CI.045 states what a run does where one of the two files names no version and where a named version cannot be installed.

Origin: GDD §19.7

### A-CI.045

The file `rust-toolchain.toml` names the version of the Rust compiler as the value of the key `channel` of its table `toolchain`. The file `tools/setup.sh` names the version of Godot in a line of the form `GODOT_TAG="<version>"`. A file names no version if it is absent, if it does not hold that key or that line, or if the value holds no character. The check program finds a file that names no version, in this way. (a) Where the file `rust-toolchain.toml` of the commit names no version, the workflow files install on each machine the compiler of the version that the workflow files name for a commit without a named version, and each machine builds the check program with that compiler. When the check program starts on a machine, before its first build, it reads the file `rust-toolchain.toml` of the commit. If the file names no version, the check program makes no build on that machine, runs no test and starts no program of the repository there. Every build that a rule of this file states for that machine then fails and produces no program and no library; the build of the tool `tools/spec-index` and the build of the check program for its tests (A-CI.039) are among these builds. Each check fails that names the failure of such a build in its statement or that needs what the build did not produce (A-CI.035). The check program of the Windows machine and the check program of the macOS machine write their machine files with these failed builds, and the check program of the Linux machine writes the report. (b) Where the file `tools/setup.sh` of the commit names no version, the workflow files install no Godot. Before the check program of the Linux machine starts Godot for the check of A-CI.028, it reads the file `tools/setup.sh` of the commit. If the file names no version, the check program starts no Godot process, and the check of A-CI.028 fails. (c) Where the installation of a named version ends with an error, the check program does not find it by a reading. If the compiler was not installed on a machine, the check program is not built on that machine: for the Linux machine A-CI.038 states the result, and from the Windows machine or the macOS machine no machine file reaches the Linux machine (A-CI.035). If Godot was not installed, no Godot process starts, and the check of A-CI.028 fails.

Origin: GDD §19.7

### A-CI.040

The release settings are the settings of the Rust compiler that the profile named `release` of the file `Cargo.toml` at the root of the repository states. The programs that players receive are built with the release settings. Every build of the five Rust parts that a rule of this file states is made with the release settings: the builds of A-CI.004, of A-CI.009, of A-CI.016, of A-CI.021 and of A-CI.030, and every test build (A-CI.006). The check program and the tool `tools/spec-index` are built with the settings that their own manifests state.

Origin: GDD §19.4

### A-CI.004

In every run the Linux machine builds the five Rust parts of the repository, each for its own processor and operating system: the library `crates/sim`, the library `crates/protocol`, the program `crates/server`, the library `crates/godot-bridge`, and the library `crates/sim-ffi` as a static library, which is a file that a linker of the language C links into another program. It builds them with the parameter file of the run (A-CI.005). The check fails if the build of at least one part fails and produces no program or library. A build fails in the cases that the Rust compiler reports as errors and in the cases that these rules state: F-FIX.009, F-FIX.021, F-FIX.022, F-TICK.010, F-TICK.023, F-TICK.024, F-TICK.035, F-STATE.002, F-STATE.003, F-STATE.004, F-STATE.005, F-STATE.006, F-STATE.008, F-STATE.015, F-STATE.017, F-SNAP.008. The two failures of F-STATE.003 and F-STATE.008 are found in this way: every build of the library `crates/sim` that a rule of this file states, on every machine and for every target, first makes the three readings of A-CI.022, A-CI.023 and A-CI.024 on the text that those rules name. If at least one of the three readings fails, the build fails and produces no library, and no part that depends on `crates/sim` is built.

Origin: GDD §19.3

### A-CI.032

The check reads the file `Cargo.toml` of each of the five Rust parts of A-CI.004 and, in it, every dependency, of every kind that the file can state, that names another of the five parts. The parts that a part is allowed to name are: for `crates/sim`, none; for `crates/protocol`, `crates/sim`; for `crates/server`, `crates/sim` and `crates/protocol`; for `crates/godot-bridge`, `crates/protocol` and `crates/server`; for `crates/sim-ffi`, `crates/sim`. The check fails if at least one part names a part that it is not allowed to name. The check does not read the dependencies on libraries outside the repository: A-CI.021 limits them for `crates/sim` and `crates/protocol`, and `N1-protocol-server-bridge.md` names the network library and the library that connects Rust to Godot.

Origin: GDD §19.3

### A-CI.005

The parameter file of a run is chosen once, before the first build of the run. The check program counts the entries of `params.toml` that are marked `value_missing` and that the statement of at least one implemented rule (A-CI.012) cites with a parameter reference. If the count is 0, the parameter file of the run is `params.toml`, and the report (A-CI.037) holds no line of this rule. If the count is above 0, the parameter file of the run is the test parameter file in which no entry is named, as the section "Tests" of `F1-numbers-time-jobs.md` defines it, and the report holds the line `entries without a value: <count>` and, for each counted entry, one line `entry without a value: <parameter identifier>`, in ascending order of the identifiers, compared character by character by character code. The choice fails no check: a counted entry to which that test parameter file gives no value fails the build by F-FIX.022, and with it the check of A-CI.004.

Origin: docs/decisions/2026-12-09-pipeline.md

### A-CI.006

Every test function (A-CI.044) of the part `crates/sim` runs against a test build of the library `crates/sim`, whether or not its case names a test parameter file, a probe or a row. A test function of another part, or of the check program, whose case names a test parameter file, a probe, a probe value, a probe command, a probe event or a row of a table "State" makes a test build in the same way and builds its own part with the library of the test build. A test build is made by the build steps of A-CI.004 with three inputs, which the build script of `crates/sim` receives from the test, and with no other difference. (a) The path of the test parameter file of the case, which stands in place of the parameter file of the run. (b) The names of the probe files of the case: the files of the directory `crates/sim/probes` that hold the probes, the probe values, the probe commands and the probe events that the lines `Start:` and `Action:` of the case name. Each probe is added to the rules of the program in the step of the tick that the case names. (c) The rows of tables "State" that the case states; each is read in place of the row of the same name of the rule files. A case that names no parameter file, and a test function that names no case, is built with the test parameter file in which no entry is named; a case that names no probe and no row is built with no probe file and no row. Two test builds with the same three inputs are one build, and their tests use the same library. The programs and libraries that A-CI.004, A-CI.016, A-CI.021 and A-CI.030 build receive the parameter file of the run as input (a) and nothing as inputs (b) and (c): they hold no probe, no probe value, no probe command and no probe event.

Origin: GDD §19.7

### A-CI.007

A test build (A-CI.006) that fails and produces no program fails no check by itself. The test that made the test build receives the failure as a result. If the case of the test states a count of build failures or of programs built, the test counts the failure as the case states, compares the count with the expected number of the case, and reports a failure, which A-CI.009 reads, only if the count differs from the expected number. If the case states no such count, or if the test names no case, the test reports a failure. For the test of a determinism case, A-CI.020 states the result in place of this rule.

Origin: GDD §19.7

### A-CI.008

A test build makes the three readings that A-CI.004 states for every build of the library `crates/sim` on the source text of the simulation (A-CI.022) together with the probe files of its case (A-CI.006). If at least one of the three readings fails for this text, the test build fails and produces no program, and A-CI.007 holds for it. The checks A-CI.022, A-CI.023 and A-CI.024 of the run itself, and the builds of the run, read no file of the directory `crates/sim/probes`.

Origin: GDD §19.7

### A-CI.044

The checked source text is every file of Rust source text in the directory of each of the five Rust parts of A-CI.004 and in the directory `tools/build-check`, the build script `build.rs` of a part included, and every file of GDScript source text in the directory `godot`. A file belongs to the part in whose directory it stands. A function is a Rust item `fn`, which includes a method and a function inside another function, or a GDScript `func`. A test function is a Rust function that carries the attribute `test`. A GDScript function is never a test function. A test in code is one test function. A test in a documentation comment is no test function: no check runs it, and no check reads it.

Origin: GDD §19.7

### A-CI.009

In every run the Linux machine runs every test function (A-CI.044) of the five Rust parts of A-CI.004, each once, except the test functions of determinism cases, which A-CI.020 runs. The check fails if at least one test reports a failure, or if at least one of the five parts could not be built for its tests.

Origin: GDD §19.7

### A-CI.010

A rule line is a line of the checked source text (A-CI.044) whose first characters other than spaces and tabs are a comment sign, one space and the text `Rule:`. The comment signs are `//`, `///` and `//!` in Rust and `#` in GDScript; the text of a block comment of Rust is not read. The comment block of a function is the unbroken row of comment lines that ends directly above the function, or directly above the lines of the attributes of the function, which in GDScript are its annotations, where such lines stand directly above the function. No empty line stands inside the row or between the row and the function. A rule line can stand at any line of its comment block. The check reads every rule line. It fails if at least one rule line has one of these defects: (a) after `Rule:` it holds anything but one space and then one rule identifier or several that are separated by a comma and one space, as `spec/README.md` states under the heading "The comment that carries a rule identifier"; (b) it names an identifier that is not the identifier of an active rule of a rule file of the commit; (c) it stands in the comment block of no function; (d) it does not have the comment sign of its place, which is `///` in the comment block of a Rust function that is no test function, `//` in the comment block of a test function, and `#` in GDScript.

Origin: GDD §19.7

### A-CI.011

The check fails if at least one test function of the checked source text (A-CI.044) has no rule line in its comment block (A-CI.010), or carries the attribute `ignore`, with which a test is not run.

Origin: GDD §19.7

### A-CI.012

A rule is implemented if at least one function of the checked source text (A-CI.044) that is no test function has, in its comment block, a rule line (A-CI.010) that names the identifier of the rule. The check fails if at least one implemented rule is named by no rule line of a test function. A rule that only a GDScript function implements needs a Rust test function like every other rule.

Origin: GDD §19.7

### A-CI.033

The check fails if at least one rule that a function in the directory `crates/sim` implements (A-CI.012) is named by no rule line of a test function that stands in a file of the directory `crates/sim`.

Origin: GDD §19.7

### A-CI.013

The check reads every test case of every rule file of the commit. A case needs a test in code if at least one of its lines `Expected:` has the source `GDD` and every rule that its line `Rules:` names is implemented (A-CI.012). A case line is a comment line that stands directly below a rule line in the comment block of a test function and has the form `// Case <number> of <file name>.`, which `spec/README.md` states under the heading "The comment that carries a rule identifier". The check fails in each of three cases: (a) for at least one case that needs a test in code, no case line names the case by its number and by the name of its rule file; (b) at least one case line names a rule file that the commit does not hold, or a case number that the named rule file does not hold; (c) the rule line directly above at least one case line does not name every rule that the line `Rules:` of the named case names.

Origin: GDD §19.7

### A-CI.041

A match file is a file in the form TOML with three keys and no other. The key `setup` is a table that holds the values from which match setup makes the start of a match, under the names that `F3-parameters-match-setup.md` lists. The key `tick_count` is a whole number. The key `commands` is a list of commands of a match recording, in the order in which the server receives them. Each command is a table with the keys `stamp`, `player` and `arrival`, which are whole numbers (F-TICK.007), the key `kind`, which is the name of the command as the heading of the section "Commands and events" of its rule file writes it, and one key for each argument of the command, under the name that the line `Arguments:` of the command gives the argument. A probe command has one of the three kinds that `F2-state-snapshots.md` states in its section "Tests" under the words "Probe commands", and it has the one argument `content`. A match file cannot be read if the file is absent, if it does not have this form, or if a command names a kind that the program which reads the file does not hold, lacks an argument of its kind, or holds a key that is no argument of its kind. The repository holds three match files, in the directory `tools/build-check/matches`: `build-match.toml` (A-CI.014), `speed-match.toml` (A-CI.042) and `scripted-match.toml` (A-CI.028).

Origin: GDD §19.7

### A-CI.043

A program computes a match file (A-CI.041) in this way. Match setup, which `F3-parameters-match-setup.md` states (F-TICK.022), makes the start from the table `setup` with the parameter file with which the program was built. The server then receives every command of the list, in the order of the list, as a command of a match recording (F-TICK.007), before the first tick is computed; a command that the server rejects is left out, and the server goes on with the next command. The server then computes ticks, with the rewinds that the commands order (F-SNAP.009), and stops at the first moment at which all of these hold: a tick that is not a replayed tick has ended; the reading of F-SNAP.009 that follows that tick has been made, and the rewind that it carried out has ended; and `sim.tick` equals the tick count. A command whose stamp is above the tick count is received, is never applied and fails nothing. If the tick count is below 1, the program computes no tick and stops when the commands have been received.

Origin: GDD §19.7

### A-CI.014

The build match is the match file `tools/build-check/matches/build-match.toml` (A-CI.041), which the determinism test computes (A-CI.016). The check fails if the build match cannot be read, if its tick count is below the snapshot interval in ticks (F-SNAP.004), or if the program that the Linux machine built for A-CI.016 rejects at least one command of the list while it computes the build match (A-CI.043, F-TICK.007).

Origin: GDD §19.7

### A-CI.015

A kind of command is the name of one command of the section "Commands and events" of a rule file. While the program that the Linux machine built for A-CI.016 computes the build match, it writes the kind of each command that F-TICK.008 applies in `step_commands` of a tick that is not a replayed tick into the list of applied kinds. A kind of command is covered if the list of applied kinds holds it. A command that a rule rejects in `step_commands` is applied and covers its kind. A command that is never applied covers nothing: a command whose stamp is above the tick count, a command that the server rejected when it received it, and a command that a rewind removed from `command.stored` before its tick. A kind of command needs covering if the section "Commands and events" of a rule file of the commit lists it and every rule that its line `Rejected by:` names is implemented (A-CI.012). The check fails if at least one kind of command that needs covering is not covered.

Origin: GDD §19.7

### A-CI.016

The determinism test is made of the check of this rule and the check of A-CI.018. In every run, each of the three machines of A-CI.003 builds the program `crates/server` for its own processor and operating system with the parameter file of the run (A-CI.005), and that program, started in its record mode, computes the build match (A-CI.014) as A-CI.043 states, with no rendering and with the thread count that the program chooses on that machine. In the record mode the program writes one record (A-CI.017) at the end of match setup, before the server receives the first command of the list, and one record directly after `step_snapshot` of every tick that it computes has ended, replayed ticks included, before F-SNAP.009 reads `snapshot.rewind_pending`. The records of one machine form a list in the order in which they were written, and the list reaches the check program of the Linux machine as A-CI.038 states. A server that is not started in the record mode writes no record. The check fails if the build fails on at least one machine, or if the program of at least one machine ends before it has stopped as A-CI.043 states.

Origin: GDD §19.7

### A-CI.017

A record holds the value of `sim.tick` at the moment at which it is written, which is its tick number, and every state entry (F-SNAP.001) of the world state at that moment: the state entries of the reversible state and the state entries of the ledger. Each state entry stands in the record with its name, the two numbers of its owner (F-SNAP.023) and its value. The state entries stand in ascending order of their keys (F-SNAP.023). A record is written as text, and each value has one written form. (a) A whole number, the raw value of a fixed-point number, an identifier, a player number and a number without sign are written in decimal digits, with the sign `-` before a number below 0. (b) True is written as `1` and false as `0`. (c) A text, which is the kind of a command or one name of a state value whose type is a list of names, is written between two double quotes. (d) A list is written as `[`, its entries in the order of its walk (F-STATE.007) with one comma and no space between two entries, and `]`. (e) An ordered map is written as `{`, its entries in ascending order of their keys, each as the key, a colon and the entry, with one comma and no space between two entries, and `}`. (f) A value of several parts, which is a command, a snapshot, a pair or a row of whole numbers, is written as `(`, its parts in the order in which the row of the table "State" or the rule that defines the value names them, with one comma and no space between two parts, and `)`. Two values of one state entry are equal as F-SNAP.024 states exactly if their written forms are the same character by character.

Origin: GDD §19.7

### A-CI.018

The check compares the three lists of records that A-CI.016 produced. It fails if the three lists do not hold the same count of records, or if at least at one position two of the three records of that position differ. Two records differ in each of three cases: their tick numbers differ; one of them holds a state entry, identified by its name and its owner, that the other lacks; or the two values of one state entry are not equal as F-SNAP.024 states.

Origin: GDD §19.7

### A-CI.019

When a comparison of three lists of records (A-CI.018, A-CI.020) finds a difference, the report (A-CI.037) holds the first difference in lines of the forms that follow. In each line the three machines stand in the order Windows, macOS, Linux, and each value and each entry stands in its written form (A-CI.017). (a) If two records differ at a position that all three lists hold, the first line is `difference at record <position>`, with the lowest such position, counted from 1, and the second line is `tick number: windows <number>, macos <number>, linux <number>`, with the tick number of the record of each machine at that position. (b) Where the three tick numbers of (a) are the same, a third line `state entry: <name>, owner <number>, <number>` names the state entry with the lowest key (F-SNAP.023) among the state entries that are not the same on all three machines at that position, with the two numbers of its owner, and a fourth line follows. For a state entry that the records of all three machines hold and that is a list, the fourth line is `list position <position>: windows <entry>, macos <entry>, linux <entry>`, with the lowest position of the list, counted from 1, at which the entries of two machines differ or at which one machine has no entry, and with the word `none` for a machine that has no entry at that position. For a state entry that the records of all three machines hold and that is an ordered map, the fourth line is `map key <key>: windows <entry>, macos <entry>, linux <entry>`, with the lowest key at which the entries of two machines differ or which one machine lacks, and with the word `none` for a machine that lacks the key. In every other case the fourth line is `value: windows <value>, macos <value>, linux <value>`, with the word `absent` for a machine whose record lacks the state entry. (c) Where the three tick numbers of (a) are not the same, the report holds no third and no fourth line. (d) If no two records differ at a position that all three lists hold, the one line is `records: windows <count>, macos <count>, linux <count>`, with the count of records of each machine and with the word `none` for a machine that produced no list. For a comparison of A-CI.020, the line `case <number> of <file name>` stands before these lines.

Origin: GDD §19.7

### A-CI.020

A determinism case is a case of a rule file whose line `Action:` holds the words "each machine of the determinism test". The test function of a determinism case is run once on each of the three machines of A-CI.003, each machine with its own test build (A-CI.006), and A-CI.009 does not run it. On each machine the test writes the records that A-CI.016 states, for the match setup and the ticks that the case computes, and it reports no failure for the comparison; the list reaches the check program of the Linux machine as A-CI.038 states. The check program of the Linux machine compares the three lists as A-CI.018 states, shows a difference as A-CI.019 states, and forms the count of the case: the count of positions at which two of the three records differ, to which 1 is added if the lists do not hold the same count of records. The expected number of the case is the number of its line `Expected:` whose name is `state_differences`. The check fails if, for at least one determinism case, one of these holds: the count differs from the expected number; the case has no line with that name; the test build fails on at least one machine; or the test reports a failure on at least one machine.

Origin: GDD §19.7

### A-CI.021

In every run the Linux machine builds the library `crates/sim` and the library `crates/protocol`, each together with every library that it depends on, for the target `aarch64-unknown-none`, with the parameter file of the run (A-CI.005). The check fails if at least one of the two builds fails.

Origin: GDD §19.7

### A-CI.022

The source text of the simulation holds three groups of files. The first group is every file of Rust source text in the directory `crates/sim` of the commit, the build script `build.rs` included, except the files of the directory `crates/sim/tests` and of the directory `crates/sim/probes`. The second group is every file of Rust source text that the build of the library generates. The third group is every file of Rust source text in the directory `src` of each library outside the repository that the library `crates/sim` depends on, directly or through another library, as a dependency of the library itself and not only of its tests or of its build script. A file of the three groups belongs to the source text of the simulation whether or not the compiler reads it for the processor, the operating system and the settings of a build. A token is one of the units into which the Rust compiler divides source text; the text inside a comment and the text inside a string are not read by the checks that read tokens. The check fails if at least one token of the source text of the simulation is one of the type names `f16`, `f32`, `f64` and `f128`, or is a floating-point literal. A floating-point literal is a number token that is written with a decimal point, with an exponent, or with one of these four names as its ending, with two exceptions. A number token that is written in base sixteen is never a floating-point literal, whichever letters it holds. A number token that stands directly after a token that is one dot names the position of a field and is never a floating-point literal, also where the compiler reads two positions and the dot between them as one token.

Origin: GDD §19.4

### A-CI.023

The list of rejected collection types holds three names: `HashMap`, `HashSet` and `HashTable`. The check fails if at least one token (A-CI.022) of the source text of the simulation is an identifier that equals one of the three names or ends with one of them. This is the check of the build that F-STATE.008 names.

Origin: GDD §19.4

### A-CI.024

The check fails if the source text of the simulation (A-CI.022) holds at least one of these: (a) an item `static` that is declared with the word `mut`; (b) an item `static` whose type holds a type name that starts with `Atomic` or is one of `Cell`, `RefCell`, `UnsafeCell`, `OnceCell`, `LazyCell`, `Mutex`, `RwLock`, `OnceLock` and `LazyLock`; (c) a use of the macro `thread_local` or of the macro `lazy_static`. The check reads an item `static` inside a function as it reads one outside every function, because both live as long as the program. An item `static` that falls under none of (a) to (c) holds a value that never changes, and the check does not fail for it. This is the check of the build that F-STATE.003 names for a changeable value that lives as long as the program.

Origin: GDD §19.4

### A-CI.025

In every run the Linux machine runs every test in code of the tool `tools/spec-index`. The check fails if at least one test reports a failure, or if the tool could not be built for its tests.

Origin: docs/decisions/2026-12-09-plan-revised.md

### A-CI.026

In every run the Linux machine runs the tool `tools/spec-index` on the directory `spec` of the commit, with no network and with a program `python3` whose version is not below the version that `spec/README.md` states for calculation scripts. The tool runs the calculation script of every rule file that has one and compares its output with the expected numbers of the file, as `spec/README.md` states under the heading "How expected numbers are computed"; a script that fails and a number that differs are errors of the tool. The check fails if the tool could not be built, or if the tool ends with an exit code other than 0.

Origin: docs/decisions/2026-12-09-plan-revised.md

### A-CI.027

When the tool of A-CI.026 has ended with the exit code 0, the check compares the file `spec/index.md` that the tool wrote with the file `spec/index.md` of the commit, byte by byte. The check fails if the two files differ.

Origin: docs/decisions/2026-12-09-plan-revised.md

### A-CI.039

In every run the Linux machine runs every test function (A-CI.044) of the check program (A-CI.038). The check fails if at least one test reports a failure, or if the check program could not be built for its tests.

Origin: GDD §19.7

### A-CI.028

In every run the Linux machine starts Godot with no window on the Godot project `godot/` and hands it two arguments of the command line: the path of the scripted match and the path of the count file (A-CI.029). The scripted match is the match file `tools/build-check/matches/scripted-match.toml` (A-CI.041). A Godot project that receives the two arguments runs the scripted match in place of the game: a script hands the file to the bridge; the in-process server of the library `crates/godot-bridge` computes it as A-CI.043 states, one tick directly after another, without waiting for real time; and the script ends the Godot process with the exit code 0 when the server has stopped. The script ends the process with an exit code other than 0 if the scripted match cannot be read (A-CI.041), if its tick count is below 1, or if the in-process server rejects a command of the list. The check fails if no Godot process starts (A-CI.045), if Godot does not load the library `crates/godot-bridge`, or if the Godot process ends with an exit code other than 0.

Origin: GDD §19.7

### A-CI.029

During the scripted match of A-CI.028, a script of the Godot project counts the views that the bridge hands to the scripts of the Godot project. Before the script of A-CI.028 ends the process, it writes the count, as a whole number in decimal digits, into the count file, which is the file whose path the project received as its second argument. The count does not change the exit code of the process. The check fails if the count of the count file is below 1.

Origin: GDD §19.7

### A-CI.042

The speed match is the match file `tools/build-check/matches/speed-match.toml` (A-CI.041), which the speed test computes (A-CI.030). Its table `setup` names the largest width of the map, the largest height of the map and the largest count of players that `F3-parameters-match-setup.md` allows. The check of A-CI.030 fails if the speed match cannot be read, if its table `setup` names a width, a height or a count of players below the largest, if its tick count is below the snapshot interval in ticks (F-SNAP.004), or if the program of A-CI.030 rejects at least one command of the list while it computes the speed match (A-CI.043, F-TICK.007).

Origin: GDD §19.4
Question: Q-A1-002

### A-CI.030

The speed test is this check. In every run the Linux machine builds the program `crates/server` with the parameter file of the run (A-CI.005), and that program, started in its speed mode, computes the speed match (A-CI.042) as A-CI.043 states, with no rendering and with the thread count that the program chooses. In the speed mode the program writes no record, and it reads a clock of the operating system that never goes backwards, in whole nanoseconds, at two moments of each tick that is not a replayed tick: directly before `step_commands` of the tick starts, and directly after `step_snapshot` of the tick has ended, before F-SNAP.009 reads `snapshot.rewind_pending`. The program keeps the readings in memory and writes them into a file when it has stopped. A window is a row of consecutive ticks that are not replayed ticks, in the order in which the server computes them, whose count is the count of ticks that F-TICK.030 states. The real time of a window is the reading after its last tick minus the reading before its first tick, so that the real time of a rewind that the server carries out between two ticks of the window is part of it. The windows of the check are all windows that lie completely within the ticks of the speed match, one starting at each tick. The allowed real time of a window, in nanoseconds, is the exact decimal text of param:snapshot.save.interval, which is in seconds, multiplied exactly by one thousand million and divided exactly by the exact decimal text of param:sim.server.speed_factor; the check program reads both entries from the parameter file of the run, and the quotient is not rounded. The check fails if the build fails and produces no program, if the program ends before it has stopped as A-CI.043 states, so that it wrote no file of readings, if the real time of at least one window is above the allowed real time, or if the entry of param:sim.server.speed_factor has no value or a value that is not above 0. The check states the speed for the Linux machine that the workflow files name, and for no other machine.

Origin: GDD §19.4
Question: Q-A1-002

### A-CI.031

The time limit of a run, in seconds, is the exact decimal text of param:build.run.time_max, which is in minutes, multiplied exactly by sixty; it is not rounded. The run reads the parameter from the file `params.toml` of the commit, also when the parameter file of the run (A-CI.005) is a test parameter file. The start of a run is the moment at which the check program starts on the Linux machine, and the real time of the run is counted from that moment in whole seconds that have fully passed. When the real time of the run is above the time limit, the check program of the Linux machine ends the run: every check that has not ended at that moment fails, whether or not its evaluation has started and on whichever machine it is evaluated. A check that needs a machine file (A-CI.035) has not ended while the Linux machine has not received that machine file. If the entry has no value, or a value that is not above 0, the run evaluates no check. In both cases the result of the run is "failed" (A-CI.036), and the report holds the line of this rule (A-CI.037).

Origin: GDD §19.7

## 6. Parameters

- param:snapshot.save.interval
- param:sim.server.speed_factor
- param:build.run.time_max

## 7. Commands and events

This file has no command and no event.

## 8. Interactions

| Rule | Kind | Other rule | State value |
|---|---|---|---|
| A-CI.043 | reads | F-TICK.001 | `sim.tick` |
| A-CI.017 | reads | F-TICK.001 | `sim.tick` |
| A-CI.017 | reads | F-TICK.024 | `random.state` |
| A-CI.017 | reads | F-TICK.006 | `command.arrival_count` |
| A-CI.017 | reads | F-TICK.005 | `command.stored` |
| A-CI.017 | reads | F-STATE.010 | `state.next_identifier` |
| A-CI.017 | reads | F-SNAP.006 | `snapshot.stored` |
| A-CI.017 | reads | F-SNAP.009 | `snapshot.rewind_pending` |
| A-CI.017 | reads | F-SNAP.009 | `snapshot.rewind_target` |
| A-CI.017 | reads | F-SNAP.014 | `snapshot.replaying` |
| A-CI.017 | reads | F-SNAP.018 | `snapshot.rewinds` |
| A-CI.017 | reads | F-SNAP.019 | `snapshot.discarded_commands` |

## 9. Tests

A probe, a test parameter file and a test build are those that the sections "Tests" of `F1-numbers-time-jobs.md` and of `F2-state-snapshots.md` define. The probe values, the probe commands, the start of a case, the small test parameter file and the base match are those of `F2-state-snapshots.md`.

**A test repository.** A test repository is a copy of the files of a commit in which the files that the case names have the content that the case states, and every other file is as in the commit. A test of this file gives the check program (A-CI.038) a test repository in place of the commit. In a test repository "the simulation holds" a line means: one file of the directory `crates/sim/src` holds the line in addition. Where a case says that a rule "is implemented", a function of the test repository that is no test function carries its rule line, a test function carries its rule line too, and the rules that the case does not name are implemented as in the commit.

**Where a test stands, and what is given.** The test of a case of this file is a test function of the check program (A-CI.039), with three exceptions: case 29 is a determinism case (A-CI.020), and its test function stands in `crates/sim`; the tests of cases 14, 15 and 16 stand in `crates/sim`; the tests of cases 23, 24, 25, 27, 56, 57 and 63 stand in `crates/server` and build that program with the compiler. A test of the check program gives the check program given values in place of the work of a machine: the result of a build, of a test run, of a program and of the Godot process, a machine file, a list of records, a list of applied kinds, clock readings, an exit code and a count file are given wherever the case states them, and then no compiler, no Godot and no second machine works. The check program really evaluates what reads files of the test repository: the rule lines, the cases, the tokens, the manifests, the match files, the tool `tools/spec-index`, the comparison of records, the windows and the time limit. A case whose line `Action:` says "real build" makes the builds that it names with the compiler. In a case whose line `Action:` says "one run", the check program forms the result of a run (A-CI.031, A-CI.034 to A-CI.037) from the result of every check; each check that the case does not name has the given result "passed".

**Cases that need a rule file that does not exist yet.** The test of each of the cases 22 to 28, 45 to 52, 56 to 58, 61, 63 and 64 reads or computes a match file, whose table `setup` holds values under the names that `F3-parameters-match-setup.md` lists; in none of these cases is the reading of the match file a given result. The match file of the cases 49 to 52, 58 and 64, and of the seventh, eighth and ninth start of case 61, is the speed match: its table `setup` names the largest width of the map, the largest height of the map and the largest count of players of that file, or, where the case says so, a value below one of them. Cases 45 to 48 also need the in-process server, the bridge and the views that `N1-protocol-server-bridge.md` states. Neither file exists. The test in code of each of these cases is written when every file that it needs exists. In every other case of this file the test reads no match file, and no program and no Godot process computes one. What the checks of A-CI.014, A-CI.015, A-CI.016, A-CI.028 and A-CI.030 take from a match file is given in such a case, and it is this wherever the case states no other result: the match file can be read; its tick count and its table `setup` fail no check; the program that computes it rejects no command of its list and stops as A-CI.043 states; the list of applied kinds holds every kind of command that needs covering; and the clock readings of the speed test are those of 400 ticks of which each takes 1 nanosecond, with no time between two ticks. The check program takes such a given result only for a program that the run built, and the result of a Godot process is given only where the case states it. The result of one of the five checks is itself given only where the case does not expect it. Where the case expects it, the check program forms it from these given results and from the results of the builds and of the processes that the case gives: in the second start of case 8 and in the first run of case 39 the check of A-CI.030 fails because its build produces no program, and for no other reason.

**What a test counts.** A name that ends with `_failures` is 1 if the named check or the run fails, and 0 if it does not; a longer name that holds `_failures_` is the same value for the start that the rest of the name describes. run_failures is the value for the run (A-CI.036). checks_evaluated is the count of checks to which the run gave a result, "passed" or "failed"; checks_failed is the count of checks with the result "failed". rules_shown is the count of lines `failed:` of the report (A-CI.037). A test of A-CI.018 and A-CI.019 gives the comparison three lists of records that the case states, in the order Windows, macOS, Linux, in place of the lists of three machines. A test of A-CI.030 and of A-CI.031 gives the check the clock readings that the case states in place of a clock.

**The values of the test repository for the entries without a value.** Where a case says "the two entries have a value", the file `params.toml` of the test repository gives `sim.slow_update.interval` the value 8 and `soil.slide.tick_count_max` the value 300, and no implemented rule cites another entry that is marked `value_missing`. The two values differ from the values 4 and 500 of every test parameter file, so that a case can tell the two files apart.

**The small record.** In a test build with the start of a case of `F2-state-snapshots.md` (2 players, no cell, no thing, no probe collection), the world state holds 14 state entries whose names `F1-numbers-time-jobs.md`, `F2-state-snapshots.md` and the probe values of `F2-state-snapshots.md` state. Their names in ascending order of their keys are: `command.arrival_count` of the player 0, `command.arrival_count` of the player 1, `command.stored`, `probe.ledger_value`, `probe.value`, `random.state`, `sim.tick`, `snapshot.discarded_commands`, `snapshot.replaying`, `snapshot.rewind_pending`, `snapshot.rewind_target`, `snapshot.rewinds`, `snapshot.stored`, `state.next_identifier`. The state registry of the test build also holds the name `probe.thing_value`, because the probe thing exists in every case (`F2-state-snapshots.md`, section 9, "Probe values" and "A test build"); while no thing exists, no state entry has that name. A test build holds the rules and the state registry of every rule file that is programmed, so a later rule file adds names and state entries. The cases that use the small record therefore count positions and state entries among the names of this paragraph only, and a test leaves out every other name: the count of 14 state entries, the positions of case 30, and the position of a name among the names of the state registry, which is counted from 0 (F-SNAP.023): `command.arrival_count` 0, `command.stored` 1, `probe.ledger_value` 2, `probe.thing_value` 3, `probe.value` 4, `random.state` 5, `sim.tick` 6.

### Case 1: one run for each change

- Rules: A-CI.001, A-CI.038
- Start: the check program receives, one after another, three lists of one commit each, and then one list of two commits, of which the second is the newest (A-CI.038). In the files of the first of the three commits, a rule file holds one rule identifier twice; the files of the second of the three commits lack the duplicate
- Action: the check program makes its runs; in each run it really evaluates the check of A-CI.026 on the files of the commit of the run. runs_for_three_changes is the count of runs for the three lists; runs_for_two_commits_together is the count of runs for the list of two commits; commit_of_run_for_two is the position in that list, counted from 1, of the commit whose files the run reads; first_run_failures and second_run_failures are the results of the runs of the first and of the second of the three commits
- Expected: runs_for_three_changes = 3; computed A1.py
- Expected: runs_for_two_commits_together = 1; computed A1.py
- Expected: commit_of_run_for_two = 2; computed A1.py
- Expected: first_run_failures = 1; computed A1.py
- Expected: second_run_failures = 0; computed A1.py

### Case 2: a run in which no check fails

- Rules: A-CI.002, A-CI.034, A-CI.036, A-CI.037
- Start: a test repository in which the two entries have a value; every check has the given result "passed"
- Action: one run. The count of A-CI.005 is 0, so the report holds no line of that rule. report_lines is the count of lines of the report; exit_code is the exit code of the check program
- Expected: checks_evaluated = 24; computed A1.py
- Expected: checks_failed = 0; computed A1.py
- Expected: run_failures = 0; computed A1.py
- Expected: report_lines = 1; computed A1.py
- Expected: exit_code = 0; computed A1.py

### Case 3: one check fails, and the other checks are evaluated

- Rules: A-CI.034, A-CI.036, A-CI.037
- Start: the test repository of case 2, in which the committed file `spec/index.md` lacks its last line; the checks of A-CI.026 and A-CI.027 are really evaluated, and the check of A-CI.027 is the first check that the check program evaluates
- Action: one run
- Expected: checks_evaluated = 24; computed A1.py
- Expected: checks_failed = 1; computed A1.py
- Expected: rules_shown = 1; computed A1.py
- Expected: report_lines = 2; computed A1.py
- Expected: run_failures = 1; computed A1.py
- Expected: exit_code = 1; computed A1.py

### Case 4: a check that needs a library that was not built

- Rules: A-CI.035, A-CI.004, A-CI.037
- Start: the test repository of case 2. The given results: the build of `crates/godot-bridge` fails with an error of the Rust compiler, and no other part uses this library. The checks end in this order: A-CI.029, A-CI.004, A-CI.028, A-CI.009, and then the others
- Action: one run. Four checks fail: the check of A-CI.004 because a part does not build, the check of A-CI.009 because a part could not be built for its tests, the check of A-CI.028 because it needs the library, and the check of A-CI.029 because it needs the count file, which no Godot process wrote. Each name that starts with shown_position is the position of the line of that check among the lines `failed:` of the report, counted from 1
- Expected: build_check_failures = 1; computed A1.py
- Expected: checks_evaluated = 24; computed A1.py
- Expected: checks_failed = 4; computed A1.py
- Expected: shown_position_of_build_check = 1; computed A1.py
- Expected: shown_position_of_test_check = 2; computed A1.py
- Expected: shown_position_of_godot_start_check = 3; computed A1.py
- Expected: shown_position_of_view_check = 4; computed A1.py
- Expected: run_failures = 1; computed A1.py

### Case 5: a check that ends one second below the time limit

- Rules: A-CI.031
- Start: the test repository of case 2. The given clock readings: the last check ends 1 second before the time limit of `build.run.time_max` has passed since the start of the run
- Action: one run. time_limit_seconds is the limit in seconds; end_second is the count of whole seconds after which the last check ends
- Expected: time_limit_seconds = 3600 s; computed A1.py
- Expected: end_second = 3599 s; computed A1.py
- Expected: run_failures = 0; computed A1.py

### Case 6: a check that ends at the time limit

- Rules: A-CI.031
- Start: the start of case 5; the last check ends when exactly the limit has passed
- Action: one run
- Expected: end_second = 3600 s; computed A1.py
- Expected: run_failures = 0; computed A1.py

### Case 7: checks that have not ended one second above the time limit

- Rules: A-CI.031, A-CI.034, A-CI.037
- Start: the start of case 5. First start: when the real time of the run is 1 second above the time limit, the check of A-CI.030 is being evaluated, the evaluation of the check of A-CI.039 has not started, and every other check has ended with the result "passed". Second start: at that moment every check that needs no machine file has ended with the result "passed", and the machine file of the macOS machine has not reached the Linux machine
- Action: one run with each start. second_of_failure is the count of whole seconds at which the checks fail and the run ends. rules_shown counts the line of A-CI.031 too
- Expected: second_of_failure = 3601 s; computed A1.py
- Expected: checks_failed = 2; computed A1.py
- Expected: rules_shown = 3; computed A1.py
- Expected: checks_evaluated = 24; computed A1.py
- Expected: run_failures = 1; computed A1.py
- Expected: checks_failed_without_machine_file = 3; computed A1.py

### Case 8: the three machines of a run

- Rules: A-CI.003, A-CI.038, A-CI.045
- Start: a test repository; every build and every test has the given result "passed". Second start: the test repository lacks the file `rust-toolchain.toml`. Third start: the file `rust-toolchain.toml` of the test repository holds no key `channel`. Fourth start: the file `tools/setup.sh` of the test repository holds no line of the form `GODOT_TAG="<version>"`. Fifth start: the test repository lacks the file `tools/setup.sh`. Sixth start: the first start, with the given result that no Godot process starts, as it is when the installation of Godot ended with an error. Seventh start: the file `rust-toolchain.toml` of the test repository holds the line `channel = ""` in place of the line that names the version, so that the value of the key holds no character. Eighth start: the file `tools/setup.sh` of the test repository holds the line `GODOT_TAG=""` in place of the line that names the version. The given results of the first start stay in every start, and in every start but the sixth the given result of the Godot process is that it starts, loads the library `crates/godot-bridge`, writes a count file that holds the count 1 and ends with the exit code 0. The check program takes a given result only for a build or a test that it makes and for a process that it starts: where it makes no build, it takes no result of a build, of a test or of a program, and where it starts no Godot process, it takes no result of a Godot process and no count file. The check program has been built in every start, and it really reads the two files
- Action: one run with each start. machines is the count of machines that the run uses. machines_that_ran_the_tests is the count of machines on which the check of A-CI.009 was evaluated, and tests_on_linux is 1 if the Linux machine is among them. server_builds is the count of machines that built the program `crates/server` for the check of A-CI.016. programs_received is the count of programs and libraries of the repository that a machine ran and did not build itself. machine_files is the count of machine files that the Linux machine received. builds_made_without_compiler_version is the count of builds that the check program of the Linux machine makes in the second start. The other names that end with without_compiler_version are the results of the checks of A-CI.004, of A-CI.026 and of A-CI.030 in the second start, and build_check_failures_without_channel is the result of the check of A-CI.004 in the third start. The names that end with without_godot_version are the results of the checks of A-CI.028, of A-CI.029 and of A-CI.004 in the fourth start: no Godot process starts, so no count file is written (A-CI.035), and the builds are made. godot_start_failures_without_setup_file is the result of the check of A-CI.028 in the fifth start, and godot_start_failures_without_godot_process the result in the sixth start. build_check_failures_with_empty_channel is the result of the check of A-CI.004 in the seventh start, and godot_start_failures_with_empty_godot_version the result of the check of A-CI.028 in the eighth start
- Expected: machines = 3; computed A1.py
- Expected: machines_that_ran_the_tests = 1; computed A1.py
- Expected: tests_on_linux = 1; computed A1.py
- Expected: server_builds = 3; computed A1.py
- Expected: programs_received = 0; computed A1.py
- Expected: machine_files = 2; computed A1.py
- Expected: builds_made_without_compiler_version = 0; computed A1.py
- Expected: build_check_failures_without_compiler_version = 1; computed A1.py
- Expected: tool_failures_without_compiler_version = 1; computed A1.py
- Expected: speed_failures_without_compiler_version = 1; computed A1.py
- Expected: build_check_failures_without_channel = 1; computed A1.py
- Expected: godot_start_failures_without_godot_version = 1; computed A1.py
- Expected: view_failures_without_godot_version = 1; computed A1.py
- Expected: build_check_failures_without_godot_version = 0; computed A1.py
- Expected: godot_start_failures_without_setup_file = 1; computed A1.py
- Expected: godot_start_failures_without_godot_process = 1; computed A1.py
- Expected: build_check_failures_with_empty_channel = 1; computed A1.py
- Expected: godot_start_failures_with_empty_godot_version = 1; computed A1.py

### Case 9: the five parts are built

- Rules: A-CI.004
- Start: a test repository in which the two entries have a value. Second start: a file of `crates/sim-ffi`, which no other part uses, holds a line that the Rust compiler reports as an error
- Action: real build: the check of A-CI.004 with each start. parts_built is the count of parts that the first build produced. static_library_built is 1 if the first build of `crates/sim-ffi` produced a static library
- Expected: parts_built = 5; computed A1.py
- Expected: static_library_built = 1; computed A1.py
- Expected: build_check_failures = 0; computed A1.py
- Expected: build_check_failures_with_error = 1; computed A1.py

### Case 10: a build failure that a rule of another file states

- Rules: A-CI.004
- Start: a test repository in which the two entries have a value, F-TICK.035 is implemented, and the entry `sim.job.region_size` has the value 0
- Action: real build, and one run. The build fails by F-TICK.035
- Expected: build_check_failures = 1; computed A1.py
- Expected: run_failures = 1; computed A1.py

### Case 11: the parameter file of a run when every cited entry has a value

- Rules: A-CI.005
- Start: a test repository in which F-FIX.001 and F-TICK.001 are implemented and no other rule is. `params.toml` is as it is: it holds entries that are marked `value_missing`, and the two implemented rules cite none of them
- Action: real build, and one run. entries_counted is the count of A-CI.005. uses_params_toml is 1 if the parameter file of the run is `params.toml`. entry_lines is the count of lines of the report that A-CI.005 states
- Expected: entries_counted = 0; computed A1.py
- Expected: uses_params_toml = 1; computed A1.py
- Expected: build_check_failures = 0; computed A1.py
- Expected: entry_lines = 0; computed A1.py

### Case 12: the parameter file of a run when an implemented rule cites an entry without a value

- Rules: A-CI.005
- Start: the test repository of case 11, in which F-TICK.027 and F-TICK.029 are implemented too. `sim.slow_update.interval` and `soil.slide.tick_count_max` are marked `value_missing` in `params.toml`
- Action: real build, and one run. interval_in_program is the value of `sim.slow_update.interval` that the built program holds. entry_lines is the count of lines of the report that A-CI.005 states: one line with the count and one line for each entry. first_entry_is_update_interval is 1 if the first line of an entry names `sim.slow_update.interval`, which stands before `soil.slide.tick_count_max` by character code
- Expected: entries_counted = 2; computed A1.py
- Expected: uses_params_toml = 0; computed A1.py
- Expected: interval_in_program = 4 ticks; computed A1.py
- Expected: build_check_failures = 0; computed A1.py
- Expected: entry_lines = 3; computed A1.py
- Expected: first_entry_is_update_interval = 1; computed A1.py

### Case 13: an entry without a value to which the test parameter file gives none

- Rules: A-CI.005, A-CI.004
- Start: the test repository of case 11, in which F-JOBS.001 is implemented too and the entry `sim.job.region_size` of `params.toml` is marked `value_missing`
- Action: real build, and one run. The test parameter file in which no entry is named gives `sim.job.region_size` no value, so the build fails by F-FIX.022
- Expected: entries_counted = 1; computed A1.py
- Expected: uses_params_toml = 0; computed A1.py
- Expected: build_check_failures = 1; computed A1.py

### Case 14: a test build has the parameter file and the probes of its case

- Rules: A-CI.006
- Start: a test repository in which the two entries have a value. A test of a case that names the small test parameter file of `F2-state-snapshots.md` and one probe in `step_work` that adds 1 to `probe.value` in every tick. A second test of a case that names no parameter file, no probe and no row, as case 34 of `F1-numbers-time-jobs.md` does. A third test function of `crates/sim` that names no case
- Action: real build. The first test computes 5 ticks in its test build; the check of A-CI.004 builds the programs of the run. interval_in_test_build and interval_in_run are the snapshot interval in ticks in the test build and in the program `crates/server` of the run. update_interval_in_second_test and update_interval_in_third_test are the values of `sim.slow_update.interval` in the libraries that the second and the third test use, and update_interval_in_run is its value in the program of the run. builds_for_second_and_third_test is the count of test builds that are made for these two tests. probes_in_run is the count of probes, probe values, probe commands and probe events that the programs and libraries of the run hold
- Expected: interval_in_test_build = 10 ticks; computed A1.py
- Expected: interval_in_run = 200 ticks; computed A1.py
- Expected: probe.value = 5; computed A1.py
- Expected: update_interval_in_second_test = 4 ticks; computed A1.py
- Expected: update_interval_in_third_test = 4 ticks; computed A1.py
- Expected: update_interval_in_run = 8 ticks; computed A1.py
- Expected: builds_for_second_and_third_test = 1; computed A1.py
- Expected: probes_in_run = 0; computed A1.py

### Case 15: a test build that fails is a result of its test

- Rules: A-CI.007
- Start: a test repository in which the two entries have a value. A test of a case that expects build_failures = 1 and whose test build fails by F-FIX.022, because its test parameter file marks an entry that a rule cites as `value_missing`. Second start: the same test build, and the case expects build_failures = 0. Third start: the same test build, and the case states no count of build failures and no count of programs built
- Action: real build of the test build; the check of A-CI.009 and the check of A-CI.004 with each start. tests_that_report_a_failure is the count of tests that report a failure in the first start
- Expected: tests_that_report_a_failure = 0; computed A1.py
- Expected: test_check_failures = 0; computed A1.py
- Expected: build_check_failures = 0; computed A1.py
- Expected: test_check_failures_with_other_expectation = 1; computed A1.py
- Expected: test_check_failures_without_count = 1; computed A1.py

### Case 16: the probe files are read in their test build and not in the run

- Rules: A-CI.008
- Start: a test repository in which no check fails. Three tests, each of a case with one probe, whose probe file stands in the directory `crates/sim/probes`: the first probe file names the type `HashMap`, the second the type `f64`, the third holds the line `static mut COUNT: i64 = 0;`. Each case expects programs_built = 0
- Action: each test makes its test build; the checks of A-CI.022, A-CI.023, A-CI.024 and A-CI.004 of the run are evaluated. programs_built is the count of programs that the three test builds produce
- Expected: programs_built = 0; computed A1.py
- Expected: float_check_failures = 0; computed A1.py
- Expected: collection_check_failures = 0; computed A1.py
- Expected: static_check_failures = 0; computed A1.py
- Expected: build_check_failures = 0; computed A1.py

### Case 17: a test that reports a failure

- Rules: A-CI.009
- Start: a test repository in which the five parts hold 12 test functions, of which one is the test function of a determinism case; the given results: every test passes. Second start: one test of `crates/protocol` reports a failure. Third start: the part `crates/server` cannot be built for its tests
- Action: the check with each start. parts_tested is the count of parts whose tests the check ran in the first start, and tests_run the count of test functions that it ran
- Expected: parts_tested = 5; computed A1.py
- Expected: tests_run = 11; computed A1.py
- Expected: test_check_failures = 0; computed A1.py
- Expected: test_check_failures_with_failing_test = 1; computed A1.py
- Expected: test_check_failures_without_build = 1; computed A1.py

### Case 18: the form, the place and the comment sign of a rule line

- Rules: A-CI.010, A-CI.044
- Start: a test repository in which no check fails and in which one rule file holds a withdrawn rule. One comment line is added in `crates/sim`, a different line in each of ten runs. Above a function that is no test function: `/// Rule: F-FIX.001, F-FIX.002`; `/// Rule: F-FIX.001 and F-FIX.002`; `/// Rule: ` followed by an identifier of the system `F-FIX` whose number no rule has; `/// Rule: ` followed by the identifier of the withdrawn rule; `/// Rule: F-FIX.001,F-FIX.002`, with no space after the comma; `/// See the rule ` followed by the identifier that no rule has; `// Rule: F-FIX.001`, which is the comment sign of a test function; `/* Rule: ` followed by the identifier that no rule has and ` */`, which is a block comment. As the first line of a file: `//! Rule: F-FIX.001`. Above an item `struct`: `/// Rule: F-FIX.001`. An eleventh run adds `# Rule: ` followed by the identifier that no rule has above a function of a script of the Godot project
- Action: the check with each line
- Expected: rule_line_failures_with_two_rules = 0; computed A1.py
- Expected: rule_line_failures_with_other_words = 1; computed A1.py
- Expected: rule_line_failures_with_unknown_rule = 1; computed A1.py
- Expected: rule_line_failures_with_withdrawn_rule = 1; computed A1.py
- Expected: rule_line_failures_without_space = 1; computed A1.py
- Expected: rule_line_failures_with_citation = 0; computed A1.py
- Expected: rule_line_failures_with_sign_of_test = 1; computed A1.py
- Expected: rule_line_failures_in_block_comment = 0; computed A1.py
- Expected: rule_line_failures_with_inner_sign = 1; computed A1.py
- Expected: rule_line_failures_above_no_function = 1; computed A1.py
- Expected: rule_line_failures_in_script = 1; computed A1.py

### Case 19: a test function without a rule line

- Rules: A-CI.011, A-CI.010, A-CI.044
- Start: a test repository in which no check fails. One test function of `crates/sim` has a comment block of one line, its rule line, and the line `#[test]` between the comment block and the function. Second start: the rule line is removed. Third start: an empty line is added between the comment block and the line `#[test]`. Fourth start: the comment block has three lines, and the rule line is the first of them. Fifth start: the first start, and the function carries the attribute `ignore` too. Sixth start: the first start, and a test in a documentation comment of `crates/sim` has no rule line
- Action: the check with each start
- Expected: test_line_failures = 0; computed A1.py
- Expected: test_line_failures_without_line = 1; computed A1.py
- Expected: test_line_failures_with_empty_line = 1; computed A1.py
- Expected: test_line_failures_with_line_first_in_block = 0; computed A1.py
- Expected: test_line_failures_with_ignore = 1; computed A1.py
- Expected: test_line_failures_with_documentation_test = 0; computed A1.py

### Case 20: an implemented rule without a test

- Rules: A-CI.012, A-CI.044
- Start: a test repository in which a function of `crates/sim` that is no test function has the rule line `/// Rule: F-FIX.004` and a test function has the rule line `// Rule: F-FIX.004`. Second start: the rule line of the test function names F-FIX.001 in place of F-FIX.004, and F-FIX.001 is implemented and has a test of its own. Third start: the second start, and the rule line of the function that is no test function is removed. Fourth start: no Rust function that is no test function names F-FIX.004; a function of a script of the Godot project has the rule line `# Rule: F-FIX.004`, and the Rust test function of the first start names the rule. Fifth start: the fourth start, in which no Rust test function names F-FIX.004 and a second function of the script, whose name starts with `test`, has the rule line `# Rule: F-FIX.004`
- Action: the check with each start. implemented is 1 if F-FIX.004 is implemented in the first start; implemented_without_line is the same for the third start, and implemented_by_script for the fourth
- Expected: implemented = 1; computed A1.py
- Expected: rule_test_failures = 0; computed A1.py
- Expected: rule_test_failures_without_test = 1; computed A1.py
- Expected: implemented_without_line = 0; computed A1.py
- Expected: rule_test_failures_not_implemented = 0; computed A1.py
- Expected: implemented_by_script = 1; computed A1.py
- Expected: rule_test_failures_with_script = 0; computed A1.py
- Expected: rule_test_failures_with_test_in_script = 1; computed A1.py

### Case 21: a number of the GDD needs a test in code

- Rules: A-CI.013
- Start: a test repository in which F-TICK.003 and F-TICK.032 are implemented. Case 71 of `F1-numbers-time-jobs.md` names these two rules and holds one line `Expected:` with the source `GDD`. A test function has the rule line `// Rule: F-TICK.003, F-TICK.032` and directly below it the line `// Case 71 of F1-numbers-time-jobs.md.`. Second start: the line that names the case is removed. Third start: the second start, and F-TICK.032 is not implemented. Fourth start: the first start, and the line names the case 70. Fifth start: the first start, and a second test function has a case line that names the case 999 of that file, which the file does not hold. Sixth start: the first start, and a second test function has the rule line `// Rule: F-TICK.003` and directly below it the line `// Case 71 of F1-numbers-time-jobs.md.`
- Action: the check with each start. In the second start, case 35 of that file, whose rules are implemented and whose lines `Expected:` all have the source `computed`, has no test in code either
- Expected: case_test_failures = 0; computed A1.py
- Expected: case_test_failures_without_line = 1; computed A1.py
- Expected: case_test_failures_not_implemented = 0; computed A1.py
- Expected: case_test_failures_with_other_number = 1; computed A1.py
- Expected: case_test_failures_with_unknown_case = 1; computed A1.py
- Expected: case_test_failures_with_missing_rule = 1; computed A1.py

### Case 22: a build match one tick below the snapshot interval

- Rules: A-CI.014
- Start: a test repository in which the two entries have a value; the build match has no command and the tick count 199
- Action: the check. interval_ticks is the snapshot interval in ticks
- Expected: interval_ticks = 200 ticks; computed A1.py
- Expected: tick_count = 199 ticks; computed A1.py
- Expected: build_match_failures = 1; computed A1.py

### Case 23: a build match of the snapshot interval

- Rules: A-CI.014
- Start: the start of case 22; the tick count is 200
- Action: the check; the program of the Linux machine computes the build match. ticks_computed is the value of `sim.tick` at which the program of the Linux machine stops
- Expected: tick_count = 200 ticks; computed A1.py
- Expected: build_match_failures = 0; computed A1.py
- Expected: ticks_computed = 200 ticks; computed A1.py

### Case 24: a build match one tick above the snapshot interval

- Rules: A-CI.014
- Start: the start of case 22; the tick count is 201
- Action: the check; the program of the Linux machine computes the build match
- Expected: tick_count = 201 ticks; computed A1.py
- Expected: build_match_failures = 0; computed A1.py
- Expected: ticks_computed = 201 ticks; computed A1.py

### Case 25: a build match with a command that the server rejects

- Rules: A-CI.014, A-CI.043
- Start: the start of case 23; the list of commands holds one command with the stamp 0, which F-TICK.007 rejects, because the server receives it while `sim.tick` is 0. Second start: the stamp is 1
- Action: the program computes the build match with each start, and the test gives the checks of A-CI.014 and of A-CI.016 what the program did. ticks_computed_with_rejected_command is the value of `sim.tick` at which the program of the Linux machine stops in the first start
- Expected: build_match_failures = 1; computed A1.py
- Expected: ticks_computed_with_rejected_command = 200 ticks; computed A1.py
- Expected: determinism_run_failures = 0; computed A1.py
- Expected: build_match_failures_with_stamp_1 = 0; computed A1.py

### Case 26: a kind of command that the build match does not cover

- Rules: A-CI.015
- Start: a test repository with one more rule file, whose section "Commands and events" lists the two commands `test_order` and `test_plan`, each with one rule in its line `Rejected by:`. The rule of `test_order` is implemented and the rule of `test_plan` is not. The given list of applied kinds is empty. Second start: the given list of applied kinds holds `test_order`. Third start: the build match holds one command of the kind `test_order`, and the given list of applied kinds is empty, as it is when the stamp of the command is above the tick count
- Action: the check with each start. kinds_that_need_covering is the count in the first start
- Expected: kinds_that_need_covering = 1; computed A1.py
- Expected: command_kind_failures = 1; computed A1.py
- Expected: command_kind_failures_with_command = 0; computed A1.py
- Expected: command_kind_failures_with_command_not_applied = 1; computed A1.py

### Case 27: the records of a build match

- Rules: A-CI.016
- Start: the test repository of case 23, with a build match of 200 ticks and one command, a probe command of the kind `add` with the stamp 5, the player 0, the arrival number 0 and the content 3, in a test build that holds the probe commands
- Action: the program computes the build match in its record mode three times, and the test takes the three lists as the lists of the Windows machine, of the macOS machine and of the Linux machine. records_on_windows, records_on_macos and records_on_linux are the counts of records of the three lists. first_tick_number and last_tick_number are the tick numbers of the first and of the last record of the Linux machine. commands_in_first_record and commands_in_second_record are the counts of commands that `command.stored` holds in the first and in the second record
- Expected: records_on_windows = 201; computed A1.py
- Expected: records_on_macos = 201; computed A1.py
- Expected: records_on_linux = 201; computed A1.py
- Expected: first_tick_number = 0; computed A1.py
- Expected: last_tick_number = 200; computed A1.py
- Expected: commands_in_first_record = 0; computed A1.py
- Expected: commands_in_second_record = 1; computed A1.py
- Expected: determinism_run_failures = 0; computed A1.py

### Case 28: a machine whose program ends early

- Rules: A-CI.016, A-CI.035
- Start: the start of case 27, with given lists of records: the program of the macOS machine ends after the tick 150, so that it wrote 151 records
- Action: one run. The check of A-CI.016 fails, and the check of A-CI.018 fails because the lists do not hold the same count of records
- Expected: determinism_run_failures = 1; computed A1.py
- Expected: comparison_failures = 1; computed A1.py
- Expected: checks_failed = 2; computed A1.py

### Case 29: records are written for replayed ticks

- Rules: A-CI.016, A-CI.020
- Start: the base match of `F2-state-snapshots.md` as a test build. The server computes the ticks 1 to 27; the rewind that the command of the tick 27 orders restores the snapshot of the tick 10 and replays the ticks 11 to 17
- Action: the test runs once on each machine of the determinism test, until the rewind has ended. records is the count of records of each machine: one of match setup, one for each of the ticks 1 to 27, and one for each replayed tick. tick_number_of_record_29 is the tick number of the record at the position 29, counted from 1, which is the first record of a replayed tick. state_differences is the count that A-CI.020 compares with the expected number of the case
- Expected: records = 35; computed A1.py
- Expected: tick_number_of_record_29 = 11; computed A1.py
- Expected: state_differences = 0; computed A1.py

### Case 30: what a record holds

- Rules: A-CI.017
- Start: the start of a case of `F2-state-snapshots.md` as a test build, as "The small record" states it
- Action: the program writes the record of the end of match setup. All counts and positions are taken among the names of "The small record". state_entries is the count of state entries of the record; reversible_entries and ledger_entries are the counts for the two parts. position_of_sim_tick and position_of_next_identifier are the positions of `sim.tick` and of `state.next_identifier` in the record, counted from 1. first_owner_player is the player number of the owner of the first state entry
- Expected: state_entries = 14; computed A1.py
- Expected: reversible_entries = 4; computed A1.py
- Expected: ledger_entries = 10; computed A1.py
- Expected: position_of_sim_tick = 7; computed A1.py
- Expected: position_of_next_identifier = 14; computed A1.py
- Expected: first_owner_player = 0; computed A1.py
- Expected: tick_number = 0; computed A1.py

### Case 31: three equal lists of records

- Rules: A-CI.018
- Start: three lists of 6 small records with the tick numbers 0 to 5. In the record of the tick number n, `probe.value` is 10 times n and `random.state` is 100 plus n, on every machine; `sim.tick` is n; every other state entry has its starting value
- Action: the comparison
- Expected: comparison_failures = 0; computed A1.py

### Case 32: one machine differs in one value

- Rules: A-CI.018
- Start: the lists of case 31; on the Linux machine, `probe.value` of the record of the tick number 3 is 31. The Windows machine and the macOS machine agree
- Action: the comparison. differing_positions is the count of positions at which two of the three records differ
- Expected: comparison_failures = 1; computed A1.py
- Expected: differing_positions = 1; computed A1.py

### Case 33: a state entry that one machine lacks, and a tick number that differs

- Rules: A-CI.018, A-CI.019
- Start: the lists of case 31. First start: the record of the tick number 2 of the macOS machine lacks `probe.ledger_value`. Second start: the record at the position 5 of the Windows machine has the tick number 3 in place of 4, and its state entries are those of the other two machines at that position
- Action: the comparison with each start. In the second start the three shown tick numbers are those of the second line of the report, and state_entry_lines_shown is the count of lines `state entry:` of the report
- Expected: comparison_failures_with_absent_entry = 1; computed A1.py
- Expected: comparison_failures_with_other_tick_number = 1; computed A1.py
- Expected: shown_position_with_other_tick_number = 5; computed A1.py
- Expected: shown_tick_number_on_windows = 3; computed A1.py
- Expected: shown_tick_number_on_macos = 4; computed A1.py
- Expected: shown_tick_number_on_linux = 4; computed A1.py
- Expected: state_entry_lines_shown = 0; computed A1.py

### Case 34: lists of different length, and a machine without a list

- Rules: A-CI.018, A-CI.019
- Start: the lists of case 31; the list of the macOS machine lacks its last record. Second start: the lists of case 31, and the macOS machine produced no list
- Action: the comparison with each start. No two records differ at a position that all three lists hold, so the first difference is the three counts of records. none_shown_for_macos is 1 if the word `none` stands for the macOS machine in the second start
- Expected: comparison_failures = 1; computed A1.py
- Expected: shown_records_on_windows = 6; computed A1.py
- Expected: shown_records_on_macos = 5; computed A1.py
- Expected: shown_records_on_linux = 6; computed A1.py
- Expected: comparison_failures_without_list = 1; computed A1.py
- Expected: none_shown_for_macos = 1; computed A1.py

### Case 35: the first difference of three lists

- Rules: A-CI.019
- Start: the lists of case 31, with these changes on the macOS machine: in the record of the tick number 3, `random.state` is 999 and `probe.value` is 31; in the record of the tick number 4, `probe.value` is 41. On the Linux machine, `random.state` of the record of the tick number 5 is 0
- Action: the comparison. shown_position is the position of the first difference, counted from 1; shown_tick_number is the tick number of the three records of that position; shown_name_position is the position of the name of the shown state entry among the names of the state registry that "The small record" lists, counted from 0; the three shown values follow
- Expected: shown_position = 4; computed A1.py
- Expected: shown_tick_number = 3; computed A1.py
- Expected: shown_name_position = 4; computed A1.py
- Expected: shown_value_on_windows = 30; computed A1.py
- Expected: shown_value_on_macos = 31; computed A1.py
- Expected: shown_value_on_linux = 30; computed A1.py

### Case 36: the first difference in a list, in an ordered map, and for an absent state entry

- Rules: A-CI.019
- Start: the lists of case 31 in a test build that names `probe.list` and `probe.map`. First start: in the record of the tick number 2, `probe.list` holds the entries 7, 8, 9, 4 on the Windows machine and on the Linux machine, and 7, 8, 5 on the macOS machine. Second start: in the record of the tick number 2, `probe.map` holds the keys 2, 5 and 9 with the entries 20, 50 and 90 on the Windows machine and on the macOS machine, and the keys 2 and 9 with the entries 20 and 91 on the Linux machine. Third start: the record of the tick number 2 of the macOS machine lacks `probe.ledger_value`. Fourth start: in the record of the tick number 2, `probe.list` holds the entries 7, 8, 9, 4 on the Windows machine and on the Linux machine, and 7, 8, 9 on the macOS machine
- Action: the comparison with each start. shown_list_position is the position in `probe.list`, counted from 1, that the report shows, with the entry of each machine. shown_map_key is the key of `probe.map` that the report shows; shown_map_entry_none_on_linux is 1 if the word `none` stands for the Linux machine at that key. absent_shown_for_macos is 1 if the word `absent` stands for the macOS machine. none_shown_for_short_list is 1 if the word `none` stands for the macOS machine in the fourth start
- Expected: shown_list_position = 3; computed A1.py
- Expected: shown_list_entry_on_windows = 9; computed A1.py
- Expected: shown_list_entry_on_macos = 5; computed A1.py
- Expected: shown_map_key = 5; computed A1.py
- Expected: shown_map_entry_on_windows = 50; computed A1.py
- Expected: shown_map_entry_none_on_linux = 1; computed A1.py
- Expected: absent_shown_for_macos = 1; computed A1.py
- Expected: shown_list_position_with_short_list = 4; computed A1.py
- Expected: none_shown_for_short_list = 1; computed A1.py

### Case 37: a determinism case and its three lists of records

- Rules: A-CI.020
- Start: a test repository whose only determinism case is case 72 of `F1-numbers-time-jobs.md`, which computes 100 ticks and expects state_differences = 0. The given lists of records of the three machines are equal. Second start: in the given lists, `probe.value` is higher from the tick 40 on by the tick number minus 39 on the Windows machine and on the macOS machine, and by 2 times that number on the Linux machine, as a probe gives that adds 1 or 2 in every tick from the tick 40 on. Third start: the first start, and the given result of the test build of the macOS machine is a failure. Fourth start: the first start, and a second determinism case of the test repository has no line `Expected:` with the name `state_differences`
- Action: the check with each start. machines_that_ran_the_test is the count of machines on which the test of the case ran. records is the count of records of each machine. state_differences_with_probe is the count of A-CI.020 in the second start
- Expected: machines_that_ran_the_test = 3; computed A1.py
- Expected: records = 101; computed A1.py
- Expected: determinism_case_failures = 0; computed A1.py
- Expected: state_differences_with_probe = 61; computed A1.py
- Expected: determinism_case_failures_with_probe = 1; computed A1.py
- Expected: determinism_case_failures_without_test_build = 1; computed A1.py
- Expected: determinism_case_failures_without_expected_line = 1; computed A1.py

### Case 38: the build without the standard library

- Rules: A-CI.021
- Start: a test repository in which no check fails. Second start: the simulation holds the line `use std::time::Instant;`. Third start: `crates/protocol` depends on one more library, which needs the standard library. Fourth start: `crates/server` holds the line `use std::time::Instant;`
- Action: real build: the check with each start. target_builds is the count of builds for the target `aarch64-unknown-none` that the first run made
- Expected: target_builds = 2; computed A1.py
- Expected: no_std_failures = 0; computed A1.py
- Expected: no_std_failures_with_clock = 1; computed A1.py
- Expected: no_std_failures_with_dependency = 1; computed A1.py
- Expected: no_std_failures_in_server = 0; computed A1.py

### Case 39: floating-point types and literals in the simulation

- Rules: A-CI.022, A-CI.004, A-CI.030
- Start: a test repository in which no check fails. In each of ten runs the simulation holds one line: `let a: f32 = x;`; `let a = 1.5;`; `let a = 2e3;`; `let a = 1f64;`; `// a value of the type f64`; `let a = "1.5";`; `let f32_bits = 15;`; `for i in 1..5 {}`; `let a = pair.0.1;`; `let a = 0x1f32 + 0x2e3;`. In each of six more runs one file holds the line `let a: f64 = x;`: inside a test function of a file of `crates/sim/src`; the build script of `crates/sim`; a file of `crates/sim/src` that the compiler reads only when it builds for Windows; a file of the directory `src` of a library outside the repository that `crates/sim` depends on; a file of `crates/sim/tests`; a file of `crates/server`
- Action: the check of A-CI.022 with each line. build_check_failures_with_type is the result of the check of A-CI.004 in the first run, with the given result that the compiler reports no error. speed_failures_with_type is the result of the check of A-CI.030 in the first run, with the same given result: the build of the program `crates/server` for that check makes the reading of A-CI.022 first (A-CI.004), the reading fails, and the build produces no program
- Expected: float_check_failures_with_type = 1; computed A1.py
- Expected: float_check_failures_with_decimal_point = 1; computed A1.py
- Expected: float_check_failures_with_exponent = 1; computed A1.py
- Expected: float_check_failures_with_ending = 1; computed A1.py
- Expected: float_check_failures_in_comment = 0; computed A1.py
- Expected: float_check_failures_in_string = 0; computed A1.py
- Expected: float_check_failures_with_longer_name = 0; computed A1.py
- Expected: float_check_failures_with_range = 0; computed A1.py
- Expected: float_check_failures_with_field_positions = 0; computed A1.py
- Expected: float_check_failures_with_base_sixteen = 0; computed A1.py
- Expected: float_check_failures_in_test_of_library = 1; computed A1.py
- Expected: float_check_failures_in_build_script = 1; computed A1.py
- Expected: float_check_failures_in_file_of_other_system = 1; computed A1.py
- Expected: float_check_failures_in_dependency = 1; computed A1.py
- Expected: float_check_failures_in_test_directory = 0; computed A1.py
- Expected: float_check_failures_in_server = 0; computed A1.py
- Expected: build_check_failures_with_type = 1; computed A1.py
- Expected: speed_failures_with_type = 1; computed A1.py

### Case 40: rejected collection types in the simulation

- Rules: A-CI.023, A-CI.004
- Start: a test repository in which no check fails. In each of seven runs the simulation holds one line: `let m: HashMap<i64, i64> = make();`; `let m: FxHashMap<i64, i64> = make();`; `let s: HashSet<i64> = make();`; `let t: HashTable<i64> = make();`; `let m: BTreeMap<i64, i64> = make();`; `// a HashMap would not keep its order`; `let hash_map_count = 0;`. An eighth run holds the first line in a file of `crates/server`, and a ninth in a file of the directory `src` of a library outside the repository that `crates/sim` depends on
- Action: the check of A-CI.023 with each line. build_check_failures_with_hash_map is the result of the check of A-CI.004 in the first run, with the given result that the compiler reports no error
- Expected: collection_check_failures_with_hash_map = 1; computed A1.py
- Expected: collection_check_failures_with_longer_name = 1; computed A1.py
- Expected: collection_check_failures_with_hash_set = 1; computed A1.py
- Expected: collection_check_failures_with_hash_table = 1; computed A1.py
- Expected: collection_check_failures_with_ordered_map = 0; computed A1.py
- Expected: collection_check_failures_in_comment = 0; computed A1.py
- Expected: collection_check_failures_with_other_name = 0; computed A1.py
- Expected: collection_check_failures_in_server = 0; computed A1.py
- Expected: collection_check_failures_in_dependency = 1; computed A1.py
- Expected: build_check_failures_with_hash_map = 1; computed A1.py

### Case 41: changeable values that live as long as the program

- Rules: A-CI.024, A-CI.004
- Start: a test repository in which no check fails. In each of seven runs the simulation holds one item: `static mut COUNT: i64 = 0;` outside every function; the same item inside a function; `static COUNT: AtomicI64 = AtomicI64::new(0);`; `static LOCK: Mutex<i64> = Mutex::new(0);`; `thread_local! { static COUNT: i64 = 0; }`; `static TABLE: [i64; 4] = [1, 2, 4, 8];`; `const LIMIT: i64 = 8;`
- Action: the check of A-CI.024 with each item. build_check_failures_with_mut is the result of the check of A-CI.004 in the first run, with the given result that the compiler reports no error
- Expected: static_check_failures_with_mut = 1; computed A1.py
- Expected: static_check_failures_inside_function = 1; computed A1.py
- Expected: static_check_failures_with_atomic = 1; computed A1.py
- Expected: static_check_failures_with_mutex = 1; computed A1.py
- Expected: static_check_failures_with_thread_local = 1; computed A1.py
- Expected: static_check_failures_with_table = 0; computed A1.py
- Expected: static_check_failures_with_constant = 0; computed A1.py
- Expected: build_check_failures_with_mut = 1; computed A1.py

### Case 42: the tests of the tool

- Rules: A-CI.025
- Start: a test repository in which no check fails. Second start: the value of the entry `tower.range.base` of `params.toml` is 7, so that the test of the tool that compares `params.toml` with GDD §23 reports a failure
- Action: one run with each start
- Expected: tool_test_failures = 0; computed A1.py
- Expected: tool_test_failures_with_changed_value = 1; computed A1.py

### Case 43: the tool on the specification

- Rules: A-CI.026
- Start: a test repository in which no check fails. Second start: a rule file holds one rule identifier twice. Third start: the calculation script of a rule file ends with the exit code 1. Fourth start: the first start, with the given result that the build of the tool fails with an error of the Rust compiler, so that no tool runs
- Action: one run with each start
- Expected: tool_failures = 0; computed A1.py
- Expected: tool_failures_with_duplicate = 1; computed A1.py
- Expected: tool_failures_with_script = 1; computed A1.py
- Expected: tool_failures_without_build = 1; computed A1.py

### Case 44: the committed index

- Rules: A-CI.027, A-CI.035
- Start: a test repository in which no check fails. Second start: the committed file `spec/index.md` lacks its last line. Third start: the second start of case 43, in which the tool writes no file
- Action: one run with each start. In the third start the check of A-CI.027 needs a file that the run did not produce
- Expected: index_failures = 0; computed A1.py
- Expected: index_failures_with_old_index = 1; computed A1.py
- Expected: index_failures_without_tool_output = 1; computed A1.py

### Case 45: the Godot project starts and loads the bridge

- Rules: A-CI.028
- Start: a test repository in which no check fails; the scripted match has the tick count 20 and no command. Second start: the file of the Godot project that names the library `crates/godot-bridge` names a file that does not exist. Third start: the script of the scripted match ends the Godot process with the exit code 3. Fourth, fifth and sixth start: the first start with the tick counts 0, 1 and 2. Seventh start: the first start, and the list of commands holds one command with the stamp 0, which F-TICK.007 rejects. Eighth start: the test repository lacks the file of the scripted match
- Action: the check with each start. ticks_of_scripted_match is the count of ticks that the in-process server has computed when the process ends in the first start
- Expected: ticks_of_scripted_match = 20 ticks; computed A1.py
- Expected: godot_start_failures = 0; computed A1.py
- Expected: godot_start_failures_without_library = 1; computed A1.py
- Expected: godot_start_failures_with_exit_code = 1; computed A1.py
- Expected: godot_start_failures_with_tick_count_0 = 1; computed A1.py
- Expected: godot_start_failures_with_tick_count_1 = 0; computed A1.py
- Expected: godot_start_failures_with_tick_count_2 = 0; computed A1.py
- Expected: godot_start_failures_with_rejected_command = 1; computed A1.py
- Expected: godot_start_failures_without_match_file = 1; computed A1.py

### Case 46: no view reaches Godot

- Rules: A-CI.029, A-CI.035, A-CI.028
- Start: the first start of case 45, with a bridge that hands no view to the scripts. Second start: the Godot process ends with the exit code 0 and writes no count file. Third start: the seventh start of case 45, with a bridge that hands exactly one view to the scripts; the script writes the count file and then ends the Godot process with an exit code other than 0, because the in-process server rejected the command
- Action: the checks of A-CI.028 and of A-CI.029 with each start. The three names that end with with_rejected_command are the count of the count file and the results of the two checks in the third start
- Expected: views_counted = 0; computed A1.py
- Expected: view_failures = 1; computed A1.py
- Expected: godot_start_failures = 0; computed A1.py
- Expected: view_failures_without_count_file = 1; computed A1.py
- Expected: views_counted_with_rejected_command = 1; computed A1.py
- Expected: view_failures_with_rejected_command = 0; computed A1.py
- Expected: godot_start_failures_with_rejected_command = 1; computed A1.py

### Case 47: one view reaches Godot

- Rules: A-CI.029
- Start: the first start of case 45, with a bridge that hands exactly one view to the scripts
- Action: the check
- Expected: views_counted = 1; computed A1.py
- Expected: view_failures = 0; computed A1.py

### Case 48: two views reach Godot

- Rules: A-CI.029
- Start: the first start of case 45, with a bridge that hands exactly two views to the scripts
- Action: the check
- Expected: views_counted = 2; computed A1.py
- Expected: view_failures = 0; computed A1.py

### Case 49: the slowest window one nanosecond below the limit

- Rules: A-CI.030
- Start: a test repository in which the two entries have a value; a speed match of 400 ticks without a command. The given clock readings: every tick takes 1000000 nanoseconds, and no time passes between two ticks, except that the tick 250 takes 300999999 nanoseconds
- Action: the check. window_ticks is the count of ticks of a window; windows is the count of windows of the check; limit_nanoseconds is the allowed real time of a window; slowest_window_nanoseconds is the longest real time of a window
- Expected: window_ticks = 200 ticks; computed A1.py
- Expected: windows = 201; computed A1.py
- Expected: limit_nanoseconds = 500000000; computed A1.py
- Expected: slowest_window_nanoseconds = 499999999; computed A1.py
- Expected: speed_failures = 0; computed A1.py

### Case 50: the slowest window at the limit

- Rules: A-CI.030
- Start: the start of case 49; the tick 250 takes 301000000 nanoseconds
- Action: the check. limit_seconds is the limit of a window in seconds
- Expected: limit_seconds = 0.5 s; computed A1.py
- Expected: slowest_window_nanoseconds = 500000000; computed A1.py
- Expected: speed_failures = 0; computed A1.py

### Case 51: the slowest window one nanosecond above the limit

- Rules: A-CI.030
- Start: the start of case 49; the tick 250 takes 301000001 nanoseconds
- Action: the check
- Expected: slowest_window_nanoseconds = 500000001; computed A1.py
- Expected: speed_failures = 1; computed A1.py

### Case 52: time between two ticks, a slow tick at the end of the match, and the tick count of the speed match

- Rules: A-CI.030, A-CI.042
- Start: the start of case 49, in which every tick takes 1000000 nanoseconds. First start: 400000000 nanoseconds pass between the reading after the tick 250 and the reading before the tick 251, as the real time of a rewind between the two ticks does. Second start: no time passes between two ticks, and the tick 400 takes 301000001 nanoseconds. Third, fourth and fifth start: a speed match of 200 ticks, of 199 ticks and of 201 ticks, in which every tick takes 1000000 nanoseconds
- Action: the check with each start. windows_of_short_match is the count of windows in the third start, and windows_one_tick_above_interval in the fifth
- Expected: slowest_window_nanoseconds_with_gap = 600000000; computed A1.py
- Expected: speed_failures_with_gap = 1; computed A1.py
- Expected: speed_failures_with_slow_last_tick = 1; computed A1.py
- Expected: windows_of_short_match = 1; computed A1.py
- Expected: speed_failures_of_short_match = 0; computed A1.py
- Expected: speed_failures_one_tick_below_interval = 1; computed A1.py
- Expected: windows_one_tick_above_interval = 2; computed A1.py
- Expected: speed_failures_one_tick_above_interval = 0; computed A1.py

### Case 53: a time limit that is not above 0, and a time limit below one minute

- Rules: A-CI.031, A-CI.034, A-CI.036, A-CI.037
- Start: the test repository of case 2. First start: the entry `build.run.time_max` of `params.toml` has the value 0. Second start: the entry is marked `value_missing`. Third start: the entry has the value 0.5, and the last check ends when exactly the time limit has passed. Fourth start: the entry has the value -1
- Action: one run with each start. half_minute_limit_seconds is the time limit in seconds in the third start. rules_shown_with_zero is the count of lines `failed:` of the report in the first start, which is the line of A-CI.031
- Expected: checks_evaluated_with_zero = 0; computed A1.py
- Expected: run_failures_with_zero = 1; computed A1.py
- Expected: rules_shown_with_zero = 1; computed A1.py
- Expected: checks_evaluated_without_value = 0; computed A1.py
- Expected: run_failures_without_value = 1; computed A1.py
- Expected: half_minute_limit_seconds = 30 s; computed A1.py
- Expected: checks_evaluated_with_half_minute = 24; computed A1.py
- Expected: run_failures_with_half_minute = 0; computed A1.py
- Expected: checks_evaluated_below_zero = 0; computed A1.py
- Expected: run_failures_below_zero = 1; computed A1.py

### Case 54: the test of a rule of the simulation stands in the simulation

- Rules: A-CI.033
- Start: a test repository in which a function of `crates/sim` has the rule line `/// Rule: F-FIX.004` and a test function of `crates/sim` has the rule line `// Rule: F-FIX.004`. Second start: the test function with that rule line stands in a file of `crates/server`, and no test function of `crates/sim` names the rule. Third start: the second start, and the function that implements the rule stands in `crates/server` too
- Action: the checks of A-CI.033 and of A-CI.012 with each start
- Expected: sim_test_failures = 0; computed A1.py
- Expected: sim_test_failures_with_test_in_server = 1; computed A1.py
- Expected: rule_test_failures_with_test_in_server = 0; computed A1.py
- Expected: sim_test_failures_for_rule_of_server = 0; computed A1.py

### Case 55: the parts that a part depends on

- Rules: A-CI.032
- Start: a test repository in which the file `Cargo.toml` of each part names the parts that A-CI.032 allows. Second start: the file of `crates/sim-ffi` names `crates/server` too. Third start: the file of `crates/protocol` names one more library outside the repository. Fourth start: the file of `crates/godot-bridge` names `crates/sim` too. Fifth start: the file of `crates/sim` names `crates/protocol` as a dependency of its tests only
- Action: the check with each start
- Expected: dependency_failures = 0; computed A1.py
- Expected: dependency_failures_with_server_in_sim_ffi = 1; computed A1.py
- Expected: dependency_failures_with_outside_library = 0; computed A1.py
- Expected: dependency_failures_with_sim_in_bridge = 1; computed A1.py
- Expected: dependency_failures_with_protocol_in_tests_of_sim = 1; computed A1.py

### Case 56: a command stamped below, at and above the tick count

- Rules: A-CI.043
- Start: a test build with the small test parameter file. A match file with the tick count 12 and one probe command of the kind `add` with the player 0, the arrival number 0 and the content 7. First start: the stamp is 11. Second start: the stamp is 12. Third start: the stamp is 13
- Action: the server computes the match file with each start. ticks_computed is the value of `sim.tick` at which the server stops in the third start, and commands_rejected_at_receiving the count of commands that the server rejected in the third start
- Expected: probe_value_with_stamp_below = 7; computed A1.py
- Expected: probe_value_with_stamp_at = 7; computed A1.py
- Expected: probe_value_with_stamp_above = 0; computed A1.py
- Expected: ticks_computed = 12 ticks; computed A1.py
- Expected: commands_rejected_at_receiving = 0; computed A1.py

### Case 57: the stop of a match with a rewind in the tick of the tick count

- Rules: A-CI.043, A-CI.016
- Start: a test build with the small test parameter file; the server is in its record mode. A match file with the tick count 12 and one probe command of the kind `order` with the stamp 12, the player 0 and the arrival number 0. First start: the content is 11, so that the rewind restores the snapshot of the tick 10 and replays the tick 11; the rewind removes the command from `command.stored`, and the server computes the tick 12 once more. Second start: the content is 12, so that the rewind replays the ticks 11 and 12. Third start: a match file with the tick count 0 and no command
- Action: the server computes the match file with each start. records is the count of records, ticks_not_replayed the count of ticks that were computed outside a replay, replayed_ticks the count of replayed ticks, and sim_tick_at_stop the value of `sim.tick` at the stop, in the first start. replaying_at_stop is the value of `snapshot.replaying` at the stop in the second start
- Expected: records = 15; computed A1.py
- Expected: ticks_not_replayed = 13 ticks; computed A1.py
- Expected: replayed_ticks = 1 ticks; computed A1.py
- Expected: sim_tick_at_stop = 12 ticks; computed A1.py
- Expected: records_with_target_at_tick_count = 15; computed A1.py
- Expected: replayed_ticks_with_target_at_tick_count = 2 ticks; computed A1.py
- Expected: replaying_at_stop = 0; computed A1.py
- Expected: records_with_tick_count_0 = 1; computed A1.py
- Expected: ticks_computed_with_tick_count_0 = 0 ticks; computed A1.py

### Case 58: the allowed real time of a window, and a speed factor that is not above 0

- Rules: A-CI.030
- Start: the start of case 49, in which every tick takes 1000000 nanoseconds. First start: a test parameter file in which `sim.server.speed_factor` is 40. Second start: the value is 0. Third start: the value is -1. Fourth start: the entry is marked `value_missing`. Fifth start: the value is 3, and the tick 250 takes so long that the slowest window takes 3333333333 nanoseconds. Sixth start: the fifth start with 3333333334 nanoseconds
- Action: the check with each start
- Expected: limit_nanoseconds_with_factor_40 = 250000000; computed A1.py
- Expected: speed_failures_with_factor_40 = 0; computed A1.py
- Expected: speed_failures_with_factor_0 = 1; computed A1.py
- Expected: speed_failures_with_factor_below_0 = 1; computed A1.py
- Expected: speed_failures_without_factor = 1; computed A1.py
- Expected: speed_failures_below_limit_without_exact_decimal_text = 0; computed A1.py
- Expected: speed_failures_above_limit_without_exact_decimal_text = 1; computed A1.py

### Case 59: the written form of a value of a record

- Rules: A-CI.017
- Start: these values: true; false; the whole number −5; the fixed-point number 1.5; the list of the whole numbers 7, 8 and 9; the ordered map with the keys 5 and 2, added in this order, and the entries 50 and 20; the pair of the whole numbers 25 and 0; the text `add`
- Action: each value is written in its written form. Each name that starts with characters_of is the count of characters of a written form: `[7,8,9]`, `{2:20,5:50}`, `(25,0)` and the text between its two double quotes
- Expected: written_true = 1; computed A1.py
- Expected: written_false = 0; computed A1.py
- Expected: written_whole_number = -5; computed A1.py
- Expected: written_fixed_point_number = 6442450944; computed A1.py
- Expected: characters_of_list = 7; computed A1.py
- Expected: characters_of_ordered_map = 11; computed A1.py
- Expected: characters_of_pair = 6; computed A1.py
- Expected: characters_of_text = 5; computed A1.py

### Case 60: the builds of a run use the release settings

- Rules: A-CI.040
- Start: a test repository in which no check fails, and one test function of `crates/sim`
- Action: one run with real builds. builds_with_release_settings is the count of builds of the five Rust parts that the run makes with the release settings: five of A-CI.004, five of A-CI.009, three of A-CI.016, two of A-CI.021 and one of A-CI.030. builds_with_other_settings is the count of builds of the five Rust parts that the run makes with other settings. test_builds_with_release_settings is the same count for the one test build
- Expected: builds_with_release_settings = 16; computed A1.py
- Expected: builds_with_other_settings = 0; computed A1.py
- Expected: test_builds_with_release_settings = 1; computed A1.py

### Case 61: a match file that cannot be read

- Rules: A-CI.041, A-CI.014, A-CI.042, A-CI.035
- Start: a test repository in which no check fails. Second start: the test repository lacks the build match. Third start: the build match lacks the key `tick_count`. Fourth start: one command of the build match names the kind `test_unknown`, which the program does not hold. Fifth start: one probe command of the build match holds the key `amount` in place of the key `content`. Sixth start: the tick count of the build match is the text "200" in double quotes. Seventh start: the table `setup` of the speed match names a width of the map that is 1 cell below the largest width. Eighth start: the table `setup` of the speed match names a height of the map that is 1 cell below the largest height, and the largest width. Ninth start: the table `setup` of the speed match names a count of players that is 1 below the largest count, and the largest width and height. Tenth start: the build match holds a fourth key, `notes`, whose value is a text. Eleventh start: one probe command of the build match holds the key `content` and one more key, `amount`. Twelfth start: one probe command of the build match holds no key `content` and no key in its place
- Action: the check of A-CI.014 with each of the first six starts and with the tenth, the eleventh and the twelfth start, one run with the second start, and the check of A-CI.030 with the seventh, the eighth and the ninth start; in these three starts the speed match is that of case 49, and every tick takes 1000000 nanoseconds. checks_failed_without_build_match is the count of failed checks of the run: the checks of A-CI.014, A-CI.015, A-CI.016 and A-CI.018
- Expected: build_match_failures = 0; computed A1.py
- Expected: build_match_failures_without_file = 1; computed A1.py
- Expected: checks_failed_without_build_match = 4; computed A1.py
- Expected: build_match_failures_without_tick_count = 1; computed A1.py
- Expected: build_match_failures_with_unknown_kind = 1; computed A1.py
- Expected: build_match_failures_with_unknown_argument = 1; computed A1.py
- Expected: build_match_failures_with_text_as_tick_count = 1; computed A1.py
- Expected: speed_failures_with_smaller_map = 1; computed A1.py
- Expected: speed_failures_with_smaller_height = 1; computed A1.py
- Expected: speed_failures_with_fewer_players = 1; computed A1.py
- Expected: build_match_failures_with_fourth_key = 1; computed A1.py
- Expected: build_match_failures_with_additional_argument = 1; computed A1.py
- Expected: build_match_failures_without_argument = 1; computed A1.py

### Case 62: the tests of the check program

- Rules: A-CI.039
- Start: a test repository; the given results: every test function of the check program passes. Second start: one test function of the check program reports a failure. Third start: the check program cannot be built for its tests
- Action: the check with each start
- Expected: check_program_test_failures = 0; computed A1.py
- Expected: check_program_test_failures_with_failing_test = 1; computed A1.py
- Expected: check_program_test_failures_without_build = 1; computed A1.py

### Case 63: the kinds of command that a computed match applies

- Rules: A-CI.015
- Start: a test build with the small test parameter file. A match file with the tick count 12 and four probe commands, in this order: kind `add`, stamp 13, player 0, arrival number 0, content 1; kind `create`, stamp 9, player 0, arrival number 1, content 4; kind `order`, stamp 6, player 1, arrival number 0, content 5; kind `create`, stamp 0, player 1, arrival number 1, content 4. The server rejects the fourth command when it receives it. The rewind that the third command orders goes to the tick 5 and removes the second command from `command.stored` before its tick. Second start: the same test build with one probe in `step_commands`, which rejects every probe command of the kind `create`: the command creates no probe thing and changes no state value. The match file has the tick count 12 and one probe command: kind `create`, stamp 3, player 0, arrival number 0, content 4
- Action: the server computes the match file of each start and writes the list of applied kinds. kinds_applied is the count of different kinds in the list in the first start; each name that ends with _covered is 1 if the list holds that kind in the first start. In the second start, kinds_applied_with_rejected_command is the count of different kinds in the list, create_covered_with_rejected_command is 1 if the list holds the kind `create`, and things_with_rejected_command is the count of probe things that exist when the server stops
- Expected: kinds_applied = 1; computed A1.py
- Expected: order_covered = 1; computed A1.py
- Expected: add_covered = 0; computed A1.py
- Expected: create_covered = 0; computed A1.py
- Expected: kinds_applied_with_rejected_command = 1; computed A1.py
- Expected: create_covered_with_rejected_command = 1; computed A1.py
- Expected: things_with_rejected_command = 0; computed A1.py

### Case 64: a speed test whose program is not built, or ends early

- Rules: A-CI.030
- Start: the start of case 49, in which every tick takes 1000000 nanoseconds. First start: the given result of the build of the program `crates/server` for the check of A-CI.030 is a failure with an error of the Rust compiler; no program runs, and the test gives no clock reading. Second start: the given result of the program is that it ends after the tick 150 and writes no file of readings
- Action: the check with each start
- Expected: speed_failures_without_program = 1; computed A1.py
- Expected: speed_failures_with_early_end = 1; computed A1.py

### Case 65: the differences of several comparisons in one report

- Rules: A-CI.037, A-CI.019, A-CI.020
- Start: the test repository of case 2 with one more rule file, `B1-test.md`. The determinism cases of the test repository are case 29 of `A1-automated-build.md`, the cases 2 and 10 of `B1-test.md` and case 72 of `F1-numbers-time-jobs.md`; each expects state_differences = 0. The given lists of records of the build match are the lists of case 31, in which the list of the macOS machine lacks its last record. The given lists of records of each of the four determinism cases are the lists of case 31, in which the list of the Linux machine lacks its last record. The comparisons end in this order: case 10 of `B1-test.md`, the build match, case 72 of `F1-numbers-time-jobs.md`, case 29 of `A1-automated-build.md`, case 2 of `B1-test.md`
- Action: one run. The checks of A-CI.018 and of A-CI.020 fail. Each comparison adds its group of lines to the report: one line `records:` for the build match, and one line `case <number> of <file name>` and one line `records:` for each determinism case. line_of_build_match_difference is the position, counted from 1 among all lines of the report, of the line `records:` of the build match. Each name that starts with line_of_case is the position of the line `case <number> of <file name>` of that determinism case; the first file is `A1-automated-build.md`, the second `B1-test.md` and the third `F1-numbers-time-jobs.md`
- Expected: checks_failed = 2; computed A1.py
- Expected: rules_shown = 2; computed A1.py
- Expected: report_lines = 12; computed A1.py
- Expected: line_of_build_match_difference = 4; computed A1.py
- Expected: line_of_case_29_of_first_file = 5; computed A1.py
- Expected: line_of_case_2_of_second_file = 7; computed A1.py
- Expected: line_of_case_10_of_second_file = 9; computed A1.py
- Expected: line_of_case_72_of_third_file = 11; computed A1.py

## 10. Questions for the owner

- Q-A1-001
- Q-A1-002 (written for the recommended option)

## 11. Choices of the specification

| Choice | Rule | Why a player cannot see or use the difference |
|---|---|---|
| A change is the newest commit that reaches the branch `main`; commits that reach it together with a newer one have no run of their own | A-CI.001 | A player receives a program only from a commit that a release names, and that commit is the newest commit of its push or is checked when the release is made. The choice changes only how many runs are made |
| The automated build is the workflow files and one check program, `tools/build-check`, which is built on each machine; the Windows machine and the macOS machine hand their results to the Linux machine in a machine file | A-CI.038, A-CI.039 | The check program is a tool of the repository and no part of a program that a player receives. The choice decides where the rules of this file are programmed and tested |
| Every check is evaluated also after another check has failed, and a check that lacks what a failed build did not produce fails; the rule lists what each check needs. A check whose own build fails, or whose program ends early, fails | A-CI.034, A-CI.035, A-CI.026, A-CI.030 | The result of the run is "failed" in both readings. The choice changes only how many failed checks a session sees at once |
| The report of a run is lines of text of a fixed form on the standard output of the check program, with the failed checks in ascending order of their identifiers and with the differences of several comparisons in one order: the build match first, then the determinism cases by the name of their rule file and by their case number | A-CI.036, A-CI.037 | A report is read by sessions and by the owner on the page of the build service; no player receives it |
| A check that names no machine runs on the Linux machine; every machine builds what it runs of the repository; the versions of the compiler and of Godot are those of two named files | A-CI.003, A-CI.009, A-CI.021, A-CI.028, A-CI.030 | §19.7 requires three operating systems for the determinism test only. A rule that gives another state on Windows or macOS fails the check of A-CI.018. A program that one machine built for another would hide a difference between the compilers of two machines, which the determinism test exists to find |
| Every build of the five Rust parts in a run, and every test build, uses the release settings | A-CI.040 | The determinism test and the tests then compare and run what the compiler makes for the programs that players receive. With other settings a difference between two machines could stay unseen in the build and appear in a match |
| The build fails in the cases that the rules of the other files state, and this file lists those rules; the three readings of the source text are made in every build of the library `crates/sim` | A-CI.004 | A failed build never reaches a player |
| The library `crates/sim-ffi` is built as a static library | A-CI.004 | §19.3 keeps the library for the console path, and §19.8 states that it is compiled into a static library. No program for a PC uses it |
| The check of the dependencies reads the dependencies among the five parts only, and it fails only for a dependency that §19.3 does not list | A-CI.032 | The libraries outside the repository are named by `N1-protocol-server-bridge.md` and limited by A-CI.021. A part that does not use a part that §19.3 lists for it still builds the same game |
| While an implemented rule cites an entry without a value, the run builds with the test parameter file in which no entry is named, and the report shows the entries | A-CI.005 | A program that players receive is built from a commit in which every cited entry has a value, because F-FIX.022 fails its build otherwise. The choice lets the checks run while entries that implemented rules cite have no value: 68 entries of `params.toml` have none on 2026-12-10. The values 4 and 500 of the test parameter file are the values that the owner's answers to Q-F1-002 and Q-F1-003 gave `params.toml` on 2026-12-10 |
| Every test function of `crates/sim` runs against a test build; a test build receives its parameter file, its probe files and its rows as inputs of the build script; the probe files stand in `crates/sim/probes`; its failure is a result of the test | A-CI.006, A-CI.007, A-CI.008 | A probe exists in no program that a player receives (A-CI.006). The choice decides only how a test in code is given what its case states |
| The checked source text is the five Rust parts, the check program and the scripts of the Godot project; a test function is a Rust function with the attribute `test`; a test with the attribute `ignore` fails the check | A-CI.044, A-CI.011, A-CI.012 | A test and its comment are no part of a program. A test that is not run proves nothing, so it is not accepted as the test of a rule |
| A test cites the rule identifier, and the rule cites the section of the GDD. §19.7 writes that a test cites the section. The place and the comment sign of a rule line are part of its form | A-CI.010, A-CI.011, A-CI.012 | The comment of a test is no part of a program. Through the line `Origin:` of the rule, each test still leads to the section whose number it proves |
| The test of a rule that a function of `crates/sim` implements stands in `crates/sim`; other tests stand in the part or the tool whose function they test | A-CI.033 | §19.7 states that `crates/sim` carries the tests. Where a test stands changes no program |
| The check for a test in code covers the cases with a number of the GDD whose rules are all implemented; a case line names an existing case, and its rule line names every rule of the case | A-CI.013 | §19.7 requires a test for every number that the GDD states as a result. A case with computed numbers only is proved through A-CI.012, which requires a test for each implemented rule. Neither reading changes a program |
| A match file is a TOML file of a fixed form, and the repository holds three of them in one directory; a file that cannot be read fails its check | A-CI.041, A-CI.014, A-CI.042, A-CI.028 | A match file is a file of the repository that no player receives |
| A match file is computed with all its commands received before the first tick; a rejected command is left out and the match is computed further; the server stops when a tick outside a replay has ended, the rewind after it has ended and the tick count is reached | A-CI.043 | The order of receiving follows F-TICK.007. The stop decides only how many ticks the checks compare and measure |
| The build match serves the determinism test. Its tick count is at least one snapshot interval, and it applies each kind of command whose rules are implemented in a tick outside a replay | A-CI.014, A-CI.015 | The build match is a file of the repository that no player receives. A longer or richer match makes the determinism test find more defects and changes no rule of the game |
| The workflow files install the compiler and Godot. The check program, which is built before, reads the two files that name the versions: on a machine without a named version of the compiler it makes no build, so that every build of that machine fails and the report shows the failed checks; without a named version of Godot no Godot process starts, and the check of the Godot project fails. An installation that ends with an error leaves a machine without the check program or without Godot | A-CI.045, A-CI.028 | A commit without a named version fails its run in each reading, and no program is released from it. The choice decides only whether a session reads the failed checks in a report or the word "failed" without a report |
| Each machine runs with the thread count that its program chooses | A-CI.016, A-CI.030 | F-JOBS.005 states that the state is the same for every thread count, so the choice changes no state; different counts on the three machines make the determinism test also compare thread counts |
| The server program has a record mode and a speed mode for the automated build; in the record mode a record is written at the end of match setup, before the first command is received, and after every tick, replayed ticks included; a record holds both parts of the world state in the order of the keys, as text with one written form for each value | A-CI.016, A-CI.017 | §19.7 requires the state at every tick. F-TICK.031 states equality for every bit of every state value, and the ledger holds state values. A server that players start is in neither mode. The order and the written form of a record change only which difference is shown first and how |
| Records are compared position by position; the first difference shown is the state entry with the lowest key at the lowest position, in lines of a fixed form | A-CI.018, A-CI.019 | The check fails for every difference in each reading. The choice decides only which of several differences a session reads first |
| A determinism case is found by fixed words of its line `Action:`; it is run on the three machines with the same comparison, and its expected number has the name `state_differences` | A-CI.020 | The case is a test; no player receives a test build |
| The source text of the simulation holds the files of the directory `crates/sim` with the tests inside them and the build script, the generated files, and the files of the libraries that `crates/sim` depends on, whichever of them a build reads; comments and strings are not read | A-CI.022, A-CI.023, A-CI.024 | A comment and a string compute nothing. A test inside the library is compiled with the rules and can be called by them, so it is checked with them; a test program in the directory `crates/sim/tests` embeds the library as the server does and needs threads and a clock. A library that the rules call computes for the rules, so §19.4 holds for it. A rejected file stops a build and reaches no player |
| The names that the three checks of the source text reject: four type names and the literals of floating-point numbers, without the numbers in base sixteen and the positions of fields; three names of collections that find an entry by a number computed from its key, also at the end of a longer name; items `static` that can change, and two macros | A-CI.022, A-CI.023, A-CI.024 | A rejected name stops a build and reaches no player. A name that the lists lack and that makes two machines differ is found by the check of A-CI.018 |
| An item `static` inside a function is rejected like one outside every function | A-CI.024 | In Rust both live as long as the program, so both keep a value outside the world state, which a rewind would not restore (F-STATE.003). No player sees a rejected build |
| The tests of the tool `tools/spec-index` run in every run | A-CI.025 | `docs/decisions/2026-12-09-plan-revised.md`, section 1, item 4, states that the tool checks the form of every file on every change. The tests of the tool prove that it does, among them the comparison of `params.toml` with §23 (`spec/README.md`, section 5.3). No player receives the tool |
| The committed file `spec/index.md` is compared byte by byte with the file that the tool writes | A-CI.027 | `spec/README.md`, section 1, states that the tool writes the file and that it is never written by hand. The file is a list for sessions; no player receives it |
| The Godot project runs on the Linux machine and receives the scripted match and the count file as arguments; the in-process server computes without waiting for real time; the check requires at least one view, and the count reaches the check in a file | A-CI.028, A-CI.029 | §19.7 states the purpose of the check: the bridge loads and views reach Godot. How many views a match sends is a rule of `N1-protocol-server-bridge.md`; a player sees the views of a real match, not of the scripted match |
| The speed test reads a clock that never goes backwards, in nanoseconds, before and after each tick, inside the server program; a window includes the time between its ticks; only complete windows are measured; the allowed real time is not rounded | A-CI.030 | The readings and the windows decide how the time of computing is measured, not how fast the game is. For which match and on which machine the speed requirement holds is no choice: the owner's answer to Q-A1-001 names the largest match on the machine of the automated build. Whether the requirement stays is the question Q-A1-002 |
| A run ends when its time limit has passed, counted from the start of the check program on the Linux machine, and every check that has not ended fails; a run whose time limit has no value above 0 fails | A-CI.031 | A run without an end shows no result, which is the same for a player as a failed run: no program is released from the commit |

## 12. Change history

- Version 1, 2026-12-09: first version, task `PP1-03a`.
- Version 2, 2026-12-09: corrected after the reviews `docs/tasks/PP1-03b-review.md` and `docs/tasks/PP1-03c-review.md`, task `PP1-03d`. New rules A-CI.032 to A-CI.044; A-CI.002 divided into A-CI.002 and A-CI.034 to A-CI.037; A-CI.014 divided into A-CI.014, A-CI.041 and A-CI.043; the speed match (A-CI.042) apart from the build match; new cases 54 to 63; question Q-A1-001.
- Version 3, 2026-12-09: corrected after the closing review `docs/tasks/PP1-03e-review.md`, task `PP1-03f`. New rule A-CI.045, taken out of A-CI.003: a file that names no version of the compiler or of Godot, and a version that cannot be installed. A-CI.026 and A-CI.030 state the failure of their own build, A-CI.030 also the program that ends early, and A-CI.028 a Godot process that does not start. A-CI.037 states the order of the lines of several comparisons. A-CI.041 cites the kinds of a probe command. Cases 2, 8, 39, 43, 46, 61 and 63 changed; new cases 64 and 65; the paragraph on the cases that need a rule file names every case that reads a match file.
- Version 4, 2026-12-09: corrected after the second closing review `docs/tasks/PP1-03g-review.md`, task `PP1-03h`. Case 8 has a seventh and an eighth start, for a file that names a version with no character, and states which given results the check program takes. The paragraph on the cases that need a rule file states what is given in every other case in place of a match file. The comparisons of case 65 end in an order that is neither the order of the report nor its reverse.
- Version 5, 2026-12-09: status "reviewed" after the third closing review `docs/tasks/PP1-03i-review.md`, task `PP1-03i`, which found no open difference. No rule and no case changed.
- Version 6, 2026-12-10: brought in line with the owner's answers of 2026-12-10 (`docs/decisions/2026-12-10-form-answers.md`, `docs/decisions/2026-12-10-gdd-changes-applied.md`) by the change procedure, task `PP1-22`. No statement of a rule changed: the owner chose the recommended option of `Q-A1-001` and of `Q-F1-002`, and option 3 of `Q-F1-003`, not the recommended option 1; this file uses only the number 500, which both options hold (sentence corrected by task `PP1-21d`, difference 8 of `docs/tasks/PP1-21c-review.md`). A-CI.030 and A-CI.042 carry the line `Question:` of the follow-up question `Q-A1-002`. Case 50 takes the limit of a window in seconds from the calculation script, because §19.4 no longer states 0.5 s. The coverage table follows the sentences of §19.3 and §19.4 as they stand. The status is "draft" until the closing review `PP1-21e`.
- Version 7, 2026-12-10: corrected after the review `docs/tasks/PP1-21c-review.md`, task `PP1-21d`, and set to "reviewed" (`docs/decisions/2026-12-10-faster-procedure.md`, section 2). The line of version 6 names the option that the owner chose for `Q-F1-003` (difference 8), and the row of A-CI.005 in section 11 gives its reason without the two answered questions (difference 9). No rule and no case changed.
