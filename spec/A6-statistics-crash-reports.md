# A6 Statistics and crash reports

## 1. Header

- Systems: `A-TELEM`
- GDD sections: none
- Needs: `F1-numbers-time-jobs.md`, `F2-state-snapshots.md`, `F3-parameters-match-setup.md`, `A1-automated-build.md`, `N1-protocol-server-bridge.md`
- Status: reviewed
- Version: 4

## 2. Function

The system counts, for each player, six numbers of a match: the prisms of soil that the player's workers dug, the enemy structures that the player brought down by undermining, and the time that the workers waited for a free place at the dig face, carried dug soil, stood idle while a job was open, and worked in all. A rewind sets the counts back with the world. When a match ends, every player sees the counts of all players and the length of the match on an end screen, and the game writes them into a statistics file on the player's computer for balance work; the headless server program writes one for each match file that it computes. When the Rust code of the game or of the headless server program fails, the program writes a short crash report and ends, and the game shows a notice at its next start. Nothing is sent over a network: a player who wants to help sends the files by hand.

## 3. Coverage of the GDD

This file covers no sentence of the GDD.

## 4. State

| Name | Type | Unit | Range | Start | Kind |
|---|---|---|---|---|---|
| `statistics.prisms_dug` | whole number (F-FIX.001), one for each player: the count of prisms of soil that workers of the player dug, as the rules of `X1-digging-tunnels.md` report them (A-TELEM.002) | prisms | 0 to the largest whole number | 0, set by A-TELEM.001 | reversible |
| `statistics.structures_collapsed` | whole number (F-FIX.001), one for each player: the count of structures that collapsed by undermining when the excavation of a worker of the player broke their last support column, and whose owner was an enemy of the player at that moment, as the rules of `W6-structural-support.md` report them (A-TELEM.002; Q-A6-003) | none | 0 to the largest whole number | 0, set by A-TELEM.001 | reversible |
| `statistics.dig_wait_ticks` | whole number (F-FIX.001), one for each player: the count of worker ticks in which a worker of the player waited for a free place at the dig face of its digging job, as the rules of `X1-digging-tunnels.md` report them (A-TELEM.002) | ticks | 0 to the largest whole number | 0, set by A-TELEM.001 | reversible |
| `statistics.soil_carry_ticks` | whole number (F-FIX.001), one for each player: the count of worker ticks in which a worker of the player carried dug soil, as the rules of `X2-spoil-underground-buildings.md` report them (A-TELEM.002) | ticks | 0 to the largest whole number | 0, set by A-TELEM.001 | reversible |
| `statistics.idle_ticks` | whole number (F-FIX.001), one for each player: the count of worker ticks in which a worker of the player was idle while a job of the player was open, as the rules of `U3-workers-unit-behaviour.md` report them (A-TELEM.002) | ticks | 0 to the largest whole number | 0, set by A-TELEM.001 | reversible |
| `statistics.worker_ticks` | whole number (F-FIX.001), one for each player: the count of worker ticks of all workers of the player, as the rules of `U3-workers-unit-behaviour.md` report them (A-TELEM.002) | ticks | 0 to the largest whole number | 0, set by A-TELEM.001 | reversible |

## 5. Rules

### A-TELEM.001

A-TELEM.001 is evaluated in match setup, in act (h) of F-SETUP.002. It gives each of the six statistics values `statistics.prisms_dug`, `statistics.structures_collapsed`, `statistics.dig_wait_ticks`, `statistics.soil_carry_ticks`, `statistics.idle_ticks` and `statistics.worker_ticks` the value 0, once for each player number from 0 to the setup value `player_count` that it receives minus 1, with the player of that player number as the owner of the state entry (F-SNAP.001).

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md

### A-TELEM.002

In `step_control`, A-TELEM.002 receives every event `statistic_counted` that was reported to A-TELEM (F-STATE.018). The content of the event is three values in this order: statistic, a name; player, a player number; and amount, a whole number. For each event that A-TELEM.003 does not leave out, in the order of the event list, A-TELEM.002 raises the statistics value whose name is `statistics.` followed by the value of statistic, of the player whose player number is the value of player, by the value of amount. The sum is limited (F-FIX.018). An event `statistic_counted` that a rule reports after A-TELEM.002 has been evaluated in a tick raises no statistics value, because the event list is emptied at the end of that tick (F-STATE.018).

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md

### A-TELEM.003

A-TELEM.002 leaves out an event `statistic_counted`, and changes no state value for it, if one of three conditions holds: (a) its statistic is none of the six names `prisms_dug`, `structures_collapsed`, `dig_wait_ticks`, `soil_carry_ticks`, `idle_ticks` and `worker_ticks`; (b) its player is a player number to which A-TELEM.001 gave no statistics value, which holds for every player number below 0 and for every player number from the count of players of the match upward; (c) its amount is below 0. A-TELEM.002 handles the events of the list before and after a left-out event as it states.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md

### A-TELEM.004

In `step_snapshot`, A-TELEM.004 receives every event `statistics_requested` that was reported to A-TELEM (F-STATE.018); the event has no content. If it receives one or more, it reports exactly one event `match_statistics` to the view with no player named (N-SERVER.016). The content of `match_statistics` is seven values in this order: tick_rate, the number that the parameter set of the match holds for param:sim.tick.rate (F-PARAM.004), read as a whole number (F-FIX.021); then one list for each of the six statistics values, in the order of A-TELEM.001, named as the statistics value without `statistics.`, that holds the value of each player in ascending order of the player numbers. If it receives none, it reports nothing.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md
Question: Q-A6-001

### A-TELEM.005

When a node `MatchBridge` emits the signal `match_removed` (N-BRIDGE.005, N-BRIDGE.008) and its method `latest_view` returns a view, a script of the Godot project writes one statistics file (A-TELEM.007) into the folder `user://statistics/`, which it creates first if it does not exist. The name of the file has the prefix `statistics-` and the extension `.toml` (A-TELEM.006). If `latest_view` returns nothing, the script writes no statistics file. A-TELEM.015 states what the script does when it cannot create the folder or write the file.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md

### A-TELEM.006

The name of a file that A-TELEM.005, A-TELEM.010 or A-TELEM.016 writes is its prefix, its date stamp and its extension, in this order. The date stamp is the date and the time that the clock of the operating system gives in coordinated universal time at the moment of the writing: the year with four digits, the month and the day with two digits each, a hyphen, and the hour, the minute and the second with two digits each, every part in decimal digits. If the folder already holds a file of that name, a hyphen and the smallest whole number from 1 upward, in decimal digits, for which the folder holds no file of the name stand between the date stamp and the extension.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md

### A-TELEM.007

A statistics file is text in the form of TOML with one key and its value on each line, each whole number in decimal digits and each truth value as `true` or `false`, in this order: (a) `player_number`, `tick_number` and `rewind_count`, the values of these names of the latest view (N-BRIDGE.001); (b) `statistics_received`, which is true if the value `events` of the latest view holds an event `match_statistics` (N-BRIDGE.009) and false otherwise; (c) only if `statistics_received` is true, the seven content values of the first event `match_statistics` of the latest view, in the order of A-TELEM.004 and under their names: `tick_rate` as a whole number and each list as an array of TOML with its entries in their order; (d) the lines that a rule of another rule file adds to the statistics file of A-TELEM.005 by naming A-TELEM.007, in ascending order of the identifiers of those rules, compared as F-TICK.023 compares them. No rule adds a line of part (d) yet.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md

### A-TELEM.008

When a node `MatchBridge` emits the signal `match_removed` and the value `events` of the view that its method `latest_view` returns holds an event `match_statistics` (N-BRIDGE.009), a script of the Godot project shows the end screen (A-TELEM.009) and keeps it on screen until the player presses its one button. In every other case the script shows no end screen at the signal, also when A-TELEM.005 could write no statistics file.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md
Question: Q-A6-001

### A-TELEM.009

The end screen shows the match length and one row for each entry of the lists of the first event `match_statistics` of the latest view (A-TELEM.008), in the order of the entries, which is the ascending order of the player numbers. A row shows six numbers: the entry of `prisms_dug`, the entry of `structures_collapsed`, and the entries of `dig_wait_ticks`, `soil_carry_ticks`, `idle_ticks` and `worker_ticks`, each converted to whole seconds. The match length is the value `tick_number` of the latest view converted to whole seconds, and it is shown as whole minutes and the whole seconds that remain. A count of ticks is converted to whole seconds as the whole quotient (F-FIX.008) of the count and the value `tick_rate` of the event. Below the rows, the end screen shows what a rule of another rule file adds to it by naming A-TELEM.009, in ascending order of the identifiers of those rules, compared as F-TICK.023 compares them; no rule adds anything yet. A-TELEM.017 states the texts of the end screen.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md
Question: Q-A6-001
Question: Q-A6-004

### A-TELEM.010

The bridge, when Godot loads it, and the headless server program, when it starts, set a panic hook. When a thread of the program panics, the panic hook writes one crash report (A-TELEM.011): a file with the prefix `crash-` and the extension `.txt` (A-TELEM.006), in the folder `user://crash/` for the game process, and in the folder `crash` of the current folder of the process for the headless server program. The hook creates the folder first if it does not exist. The bridge takes the path of the folder `user://crash/` in the file system from Godot when Godot loads it. A-TELEM.018 states the end of the process after the report.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md

### A-TELEM.011

A crash report is text in the form of TOML with six keys, one on each line, in this order: `version`, the base value of param:protocol.version.number (F-PARAM.004) in decimal digits; `commit`, the identifier of the commit that the command `git rev-parse HEAD` gives in the repository from which the program is built, read when the program is built, and the empty text if the build finds no repository; `system`, the text of the constant `std::env::consts::OS` of the Rust standard library; `thread`, the name of the thread that panicked; `place`, the source file, the line and the column of the panic, separated by colons; and `message`, the text that the panic carries. The name of a thread without a name, the place of a panic that names no place and the message of a panic that carries no text are the empty text. Each text is written as a basic string of TOML.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md

### A-TELEM.012

If the panic hook cannot create the folder or write the file that A-TELEM.010 names, it writes the text of the crash report (A-TELEM.011) to the standard error output of the process and writes no file.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md

### A-TELEM.013

When the first scene of the Godot project is ready after the game process has started, a script lists the files of the folder `user://crash/` whose names start with `crash-` and end with `.txt`. If it lists one or more, it shows the crash notice: a notice that states the count of these files and the path of the folder in the file system, with one button. If it lists none, or the folder does not exist, it shows no crash notice.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md
Question: Q-A6-002

### A-TELEM.014

When the player presses the button of the crash notice, the script removes the notice and moves each file that the notice counted into the folder `user://crash/shown/`, which it creates first if it does not exist, one file after another in ascending order of their names, compared character by character by character code. A moved file keeps its name; if that folder already holds a file of that name, a hyphen and the smallest whole number from 1 upward, in decimal digits, for which the folder holds no file of the name stand before the extension. A file that the script cannot move stays where it is, and the crash notice of the next start counts it again (A-TELEM.013).

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md
Question: Q-A6-002

### A-TELEM.015

If the script of A-TELEM.005 or the program of A-TELEM.016 cannot create the folder of a statistics file, or cannot write the whole text of the file, it deletes the part of the file that it has written, so that the folder holds no statistics file of that match; a part that it cannot delete stays as it is. Nothing else depends on the failure: the script shows the end screen as A-TELEM.008 states, and the headless server program writes its line to the standard output and ends with the exit code as N-SERVER.023 states.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md

### A-TELEM.016

When the headless server program that was started with the path of a match file (part (b) of N-SERVER.023) has stopped after computing it (A-CI.043), it writes one statistics file into the folder `statistics` of its current folder, which it creates first if it does not exist, before it writes its line to the standard output. The name of the file has the prefix `statistics-` and the extension `.toml` (A-TELEM.006). The text is in the form of A-TELEM.007 and holds these lines in this order: `tick_rate`, the number that the parameter set of the match holds for param:sim.tick.rate (F-PARAM.004), read as a whole number (F-FIX.021); one list for each of the six statistics values, in the order of A-TELEM.001 and under the names of A-TELEM.004, that holds the value of each player at the stop in ascending order of the player numbers; and the lines that a rule of another rule file adds to this file by naming A-TELEM.016, in ascending order of the identifiers of those rules, compared as F-TICK.023 compares them. No rule adds a line yet. A program that ends as part (c) of N-SERVER.023 states writes no statistics file.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md

### A-TELEM.017

The end screen shows, from the top down: the text `Match length`, one space and the match length of A-TELEM.009, written as the whole minutes in decimal digits, a colon and the whole seconds that remain in two decimal digits; a line of seven headings, `Player`, `Prisms dug`, `Structures collapsed`, `Waiting to dig (s)`, `Carrying soil (s)`, `Idle (s)` and `Worker time (s)`, in this order, each above its column; the rows of A-TELEM.009, each with its label in the column `Player` and its six numbers in decimal digits in the other columns, in the order of the headings, and below them what A-TELEM.009 adds; and the one button, with the text `Continue`. The label of the row of the player number p is the text `You` if p is the value `player_number` of the latest view, and otherwise the text `Player`, one space and p plus 1 in decimal digits.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md
Question: Q-A6-001

### A-TELEM.018

When the panic hook has written the crash report of A-TELEM.010, or has written the text of A-TELEM.012 or failed to write it, it ends the process at once by the function `std::process::abort` of the Rust standard library. The hook does not return to the code that panicked, no thread of the process runs on, and the operating system reports for the process neither the exit code 0 nor the exit code 1.

Origin: docs/decisions/2026-12-10-statistics-crash-reports.md

## 6. Parameters

- param:sim.tick.rate
- param:protocol.version.number

## 7. Commands and events

### Event: `statistic_counted`

- Reported to: A-TELEM
- Content: statistic (name: one of the six names of A-TELEM.003), player (player number: the player whose statistics value rises), amount (whole number: the amount by which it rises)
- Reported by: no rule of this file; the rules of `X1-digging-tunnels.md`, `W6-structural-support.md`, `X2-spoil-underground-buildings.md` and `U3-workers-unit-behaviour.md` that count will report it, and A-TELEM.002 receives it

### Event: `match_statistics`

- Reported to: the view
- Content: tick_rate (whole number: ticks per second of the match), prisms_dug (list of whole number entries, one for each player in ascending order of the player numbers), structures_collapsed (list of whole number entries, in the same order), dig_wait_ticks (list of whole number entries, in the same order), soil_carry_ticks (list of whole number entries, in the same order), idle_ticks (list of whole number entries, in the same order), worker_ticks (list of whole number entries, in the same order)
- Reported by: A-TELEM.004

## 8. Interactions

This file has no interaction.

## 9. Tests

A probe, a test parameter file and a test build are those that section 9 of `F1-numbers-time-jobs.md` and of `F2-state-snapshots.md` define, and the probe command of the kind `order` and the counts rewinds_carried_out and replayed_ticks are those of section 9 of `F2-state-snapshots.md`. The setup test parameter file, the base setup and the computer setup are those of section 9 of `F3-parameters-match-setup.md`; the setup test parameter file has the snapshot interval of 10 ticks of the small test parameter file. The protocol build, the test transport, the two-client match, the bridge cases, the local setup and the local match are those of section 9 of `N1-protocol-server-bridge.md`.

**The statistics build.** A statistics build is a protocol build that also holds the rules of this file. Every case is built as a statistics build with the setup test parameter file. A case whose server is started without clients is started as F-SETUP.036 states.

**Probe events of this file.** No rule of a rule file reports the events `statistic_counted` and `statistics_requested` yet: the rules of `X1-digging-tunnels.md`, `W6-structural-support.md`, `X2-spoil-underground-buildings.md`, `U3-workers-unit-behaviour.md` and `S5-zone-victory.md` will. In a statistics build a counting probe reports `statistic_counted`, and the event registry holds it with the content of its heading in section 7 (N-PROTO.012). `statistics_requested` is a probe event (N-PROTO.012) with no content, which the event registry of a statistics build holds. A counting probe reports `statistic_counted` to A-TELEM in `step_work` of the ticks that the case names, unless the case names another step; a case writes the content of one event as (statistic, player, amount), and a probe reports the events of one tick in the order of the case. A request probe reports `statistics_requested` to A-TELEM in `step_work` of the ticks that the case names, unless the case names another step. In a case that names several probes of one step, the probes are evaluated in the order that the case states, and a probe that the case places after A-TELEM.002 is evaluated after that rule.

**Godot cases.** The cases 8 to 11, 13, 15, 16, 18 and 20 run in Godot with no window, as the bridge cases of `N1-protocol-server-bridge.md`, with the scripts of the Godot project that A-TELEM.005, A-TELEM.007 to A-TELEM.009, A-TELEM.013 to A-TELEM.015 and A-TELEM.017 name. The user data folder of Godot, which the path `user://` names, is an empty folder that the test makes for the case, unless the case states files in it. The script reads the date and the time of A-TELEM.006 through one function, which the test replaces by a function that returns the date and the time that the case states, and it writes the text of a statistics file into the file through one function, which a case can replace. To end the local match, the script of the test calls `end_match` (N-BRIDGE.008). The second local match is the match that a bridge without a server starts when a script calls `start_local` with the local setup in which the `player_kinds` are computer, human; the script is then the client of the player 1 (N-SERVER.008). The counted match is the local match in which the date and the time are 2027-01-05 14:03:09 and a counting probe reports in the tick 1 the events (prisms_dug, 0, 12), (prisms_dug, 1, 7), (dig_wait_ticks, 0, 39), (soil_carry_ticks, 1, 130), (idle_ticks, 0, 61), (worker_ticks, 0, 900) and (worker_ticks, 1, 880), in this order. The tests in code of these cases are written when the Godot project holds the scripts of this file.

**Headless cases.** In the cases 12, 14 and 19 the headless server program is built as a statistics build with the probes that the case states, and it is started with the path of a match file (A-CI.041) that holds the base setup, the `tick_count` 5 and no command. Its current folder is an empty folder that the test makes for the case, unless the case states a file in it. A panic probe is a probe that panics with the text `probe panic` in `step_work` of the tick that the case names; in case 13 the bridge is built with one.

**What a test counts.** A value that is true or false is written as 1 or 0. A name of the form `<statistic>_of_player_<p>` is the statistics value `statistics.<statistic>` of the player p at the end of the action, and the same name followed by `after_tick_<n>` is its value directly after `step_snapshot` of the tick n. statistics_entries is the count of state entries of the reversible state whose names start with `statistics.`, and statistics_entries_in_snapshot_of_tick_0 the same count for the full snapshot of the tick 0 (F-SNAP.005). A name that ends with `with_three_players` is the count for the second match of case 1. A name that starts with statistics_events_in_view_of_tick is the count of events `match_statistics` that the view of that tick holds for the named client. content_values is the count of content values of that event, tick_rate is its content value of that name, a name that starts with position_of is the position of the named content value, counted from 1, and a name that starts with first_entry_of or second_entry_of is that entry of the named list. statistics_files is the count of files of the folder `user://statistics/`, and server_statistics_files the count of files of the folder `statistics` of the current folder of the headless server program whose names start with `statistics-` and end with `.toml`. A name that starts with files_named is the count of files of one name in one folder: the words between files_named and the last word in are the name of the file, in which each underscore stands for a hyphen or for the dot of the extension as A-TELEM.006 and A-TELEM.014 write them, and the words after that last word in name the folder, statistics_folder the folder `user://statistics/` and shown_folder the folder `user://crash/shown/`. A name that starts with file_ concerns the statistics file that the action wrote: file_lines is its count of lines that are not empty, a name that starts with file_line_of is the position of the line of the named key, counted from 1, a name that starts with file_first_entry_of or file_second_entry_of is that entry of the array of the named key, and every other name that starts with file_ is the value of the named key. end_screens_shown is the count of end screens on screen at the end of the action before the test presses a button, and shown_rows the count of rows of the end screen. A name that ends with `after_button` is the count after the test has pressed the button. statistics_events_in_latest_view is the count of events `match_statistics` of the view that `latest_view` returns at the end of the action, and tick_rate_in_latest_view the content value tick_rate of that event. A name that starts with shown_ is the number that the end screen shows: shown_match_minutes and shown_match_seconds the two parts of the match length, and a name of the form `shown_<value>_of_player_<p>` the number in the row of the player p in the column of the statistics value of that name, in which `seconds` stands for `ticks`. length_text_as_stated is 1 if the end screen shows the text `Match length`, one space, shown_match_minutes in decimal digits, a colon and shown_match_seconds in two decimal digits. headings_shown is the count of headings above the columns of the end screen, and headings_as_stated is 1 if they are the seven texts of A-TELEM.017 in its order. row_labelled_you is the position of the row whose label is `You`, counted from 1, and rows_labelled_you the count of such rows; a name of the form `label_number_of_row_<r>` is the number in the label of the row at the position r, counted from 1, and 0 for the label `You`. button_text_as_stated is 1 if the button of the end screen shows the text `Continue`. crash_reports is the count of files of the folder `crash` of the current folder whose names start with `crash-` and end with `.txt`, and crash_reports_in_crash_folder the same count for the folder `user://crash/`. A name that starts with report_ concerns the crash report that the action wrote: report_lines is its count of lines that are not empty, a name that starts with report_line_of is the position of the line of the named key, counted from 1, report_version is the value of the key `version`, report_commit_is_build_commit is 1 if the key `commit` holds the text that `git rev-parse HEAD` gives in the repository from which the test built the program, report_message_is_probe_text is 1 if the key `message` holds the text `probe panic`, report_system_is_os_constant is 1 if the key `system` holds the text of `std::env::consts::OS` of the build, and report_place_names_probe_file is 1 if the key `place` starts with the source file of the panic probe. report_name_is_stamp_of_run is 1 if the name of the crash report, and server_file_name_is_stamp_of_run is 1 if the name of the statistics file of the headless server program, is the prefix of the file, a date stamp of the form of A-TELEM.006 and the extension of the file, and the date and the time of that date stamp are not before the date and the time that the test reads from the clock of the operating system in coordinated universal time directly before it starts the program, rounded down to the second, and not after those that it reads after the program has ended. output_lines is the count of lines that the program wrote to its standard output, exit_code the exit code with which the program ended, and exit_code_0_or_1 is 1 if the operating system reports that the process ended with the exit code 0 or 1, and 0 otherwise. report_keys_in_error_output is the count of the six keys of A-TELEM.011 that the standard error output of the program holds. notices_shown is the count of crash notices on screen, and shown_report_count the count that the notice states. reports_in_crash_folder and files_in_crash_folder are the counts of files of the folder `user://crash/` whose names start with `crash-` and end with `.txt`, and of all its files, without its folders; files_in_shown_folder is the count of files of `user://crash/shown/`. A name that ends with `_of_second_start`, `_at_second_start`, `_at_third_start` or `_of_fourth_start` is the value of the name before that ending for that start of the case and its action, and a name that ends with `_at_restart_of_fourth_start` is the value of the name before that ending for the start of Godot that ends the fourth action.

### Case 1: the statistics values at the start of a match

- Rules: A-TELEM.001
- Start: a statistics build. First match: the base setup. Second match, of a second program: the base setup with `player_count` 3, the `player_kinds` human, human, human, the `teams` 0, 1, 2 and `map_kind` balanced, because part (g) of F-SETUP.005 rejects a symmetric map for three players
- Action: match setup of each setup; no tick is computed
- Expected: statistics_entries = 12; computed A6.py
- Expected: prisms_dug_of_player_1 = 0; computed A6.py
- Expected: worker_ticks_of_player_0 = 0; computed A6.py
- Expected: statistics_entries_in_snapshot_of_tick_0 = 12; computed A6.py
- Expected: statistics_entries_with_three_players = 18; computed A6.py
- Expected: idle_ticks_of_player_2_with_three_players = 0; computed A6.py

### Case 2: each of the six statistics values counts its events

- Rules: A-TELEM.002
- Start: a statistics build of the base setup on a server started without clients. A counting probe reports in the tick 1: (prisms_dug, 0, 12), (structures_collapsed, 1, 2), (dig_wait_ticks, 0, 39), (soil_carry_ticks, 1, 130), (idle_ticks, 0, 61), (worker_ticks, 1, 880), (prisms_dug, 0, 5); and in the tick 2: (prisms_dug, 1, 7), (worker_ticks, 0, 900)
- Action: the server computes the ticks 1 and 2
- Expected: prisms_dug_of_player_0_after_tick_1 = 17; computed A6.py
- Expected: prisms_dug_of_player_1_after_tick_1 = 0; computed A6.py
- Expected: prisms_dug_of_player_0 = 17; computed A6.py
- Expected: prisms_dug_of_player_1 = 7; computed A6.py
- Expected: structures_collapsed_of_player_0 = 0; computed A6.py
- Expected: structures_collapsed_of_player_1 = 2; computed A6.py
- Expected: dig_wait_ticks_of_player_0 = 39; computed A6.py
- Expected: soil_carry_ticks_of_player_1 = 130; computed A6.py
- Expected: idle_ticks_of_player_0 = 61; computed A6.py
- Expected: idle_ticks_of_player_1 = 0; computed A6.py
- Expected: worker_ticks_of_player_0 = 900; computed A6.py
- Expected: worker_ticks_of_player_1 = 880; computed A6.py

### Case 3: events that are reported after A-TELEM.002

- Rules: A-TELEM.002
- Start: the start of case 2 without its counting probe. In the tick 1, four counting probes report, each one event: (prisms_dug, 0, 3) in `step_combat`; (prisms_dug, 1, 6) in `step_control` before A-TELEM.002; (prisms_dug, 0, 9) in `step_control` after A-TELEM.002; and (prisms_dug, 0, 4) in `step_sight`
- Action: the server computes the ticks 1 and 2
- Expected: prisms_dug_of_player_0_after_tick_1 = 3; computed A6.py
- Expected: prisms_dug_of_player_1_after_tick_1 = 6; computed A6.py
- Expected: prisms_dug_of_player_0_after_tick_2 = 3; computed A6.py
- Expected: prisms_dug_of_player_1_after_tick_2 = 6; computed A6.py

### Case 4: events that A-TELEM.003 leaves out

- Rules: A-TELEM.003, A-TELEM.002
- Start: the start of case 2 without its counting probe. A counting probe reports in the tick 1: (prisms_dug, 0, 10), (prisms_dug, 2, 5), (prisms_dug, -1, 5), (prisms_dug, 1, 1), (prisms_dug, 0, -1), (prisms_dug, 1, 0), (prisms_excavated, 0, 5), (statistics.prisms_dug, 0, 5), (worker_ticks, 0, 2)
- Action: the server computes the tick 1
- Expected: prisms_dug_of_player_0 = 10; computed A6.py
- Expected: prisms_dug_of_player_1 = 1; computed A6.py
- Expected: worker_ticks_of_player_0 = 2; computed A6.py
- Expected: statistics_entries = 12; computed A6.py

### Case 5: a sum at the largest whole number

- Rules: A-TELEM.002
- Start: the start of case 2 without its counting probe. A counting probe reports in the tick 1: (worker_ticks, 0, the largest whole number minus 5), (worker_ticks, 0, 5), (worker_ticks, 1, the largest whole number minus 6), (worker_ticks, 1, 5), (idle_ticks, 0, the largest whole number minus 4), (idle_ticks, 0, 5), (idle_ticks, 0, 1)
- Action: the server computes the tick 1
- Expected: worker_ticks_of_player_0 = 9223372036854775807; computed A6.py
- Expected: worker_ticks_of_player_1 = 9223372036854775806; computed A6.py
- Expected: idle_ticks_of_player_0 = 9223372036854775807; computed A6.py

### Case 6: a rewind sets the statistics values back

- Rules: A-TELEM.002, A-TELEM.001
- Start: a statistics build of the base setup on a server started without clients. A counting probe reports (prisms_dug, 0, 1) in every tick. Before the first tick the server receives one probe command of a match recording: stamp 27, player 0, arrival number 0, kind `order`, content 17
- Action: the server computes the ticks 1 to 27 and carries out the rewind that the command orders (F-SNAP.009), which restores the snapshot of the tick 10 and replays the ticks 11 to 17
- Expected: prisms_dug_of_player_0_after_tick_26 = 26; computed A6.py
- Expected: prisms_dug_of_player_0_after_tick_27 = 27; computed A6.py
- Expected: rewinds_carried_out = 1; computed A6.py
- Expected: replayed_ticks = 7; computed A6.py
- Expected: prisms_dug_of_player_0 = 17; computed A6.py

### Case 7: the event `match_statistics` reaches the view of every player once

- Rules: A-TELEM.004
- Start: a statistics build; the two-client match. A counting probe reports in the tick 1: (prisms_dug, 0, 12), (prisms_dug, 1, 7), (soil_carry_ticks, 1, 130). A request probe reports `statistics_requested` twice in the tick 2
- Action: the server computes the ticks 1 to 3 and sends their views
- Expected: statistics_events_in_view_of_tick_1_of_client_0 = 0; computed A6.py
- Expected: statistics_events_in_view_of_tick_2_of_client_0 = 1; computed A6.py
- Expected: statistics_events_in_view_of_tick_2_of_client_1 = 1; computed A6.py
- Expected: statistics_events_in_view_of_tick_3_of_client_1 = 0; computed A6.py
- Expected: content_values = 7; computed A6.py
- Expected: tick_rate = 20; computed A6.py
- Expected: position_of_prisms_dug = 2; computed A6.py
- Expected: position_of_worker_ticks = 7; computed A6.py
- Expected: first_entry_of_prisms_dug = 12; computed A6.py
- Expected: second_entry_of_prisms_dug = 7; computed A6.py
- Expected: second_entry_of_soil_carry_ticks = 130; computed A6.py
- Expected: first_entry_of_structures_collapsed = 0; computed A6.py

### Case 8: the statistics file of a match that ended with statistics

- Rules: A-TELEM.005, A-TELEM.006, A-TELEM.007
- Start: the counted match, with the second local match in place of the local match. A request probe reports `statistics_requested` in the tick 3
- Action: the server computes the tick 1 and a frame handles its view. The script of the test then calls `send_command` with the probe command `order` and the `content` 1, which the server receives after the tick 1 with the stamp 2 (F-TICK.033). The server computes the tick 2, carries out the rewind that the command orders, which restores the snapshot of the tick 0 and replays the tick 1, and then computes the ticks 2 and 3; a frame handles the byte sequences after each view. The script of the test then calls `end_match`
- Expected: statistics_files = 1; computed A6.py
- Expected: files_named_statistics_20270105_140309_toml_in_statistics_folder = 1; computed A6.py
- Expected: file_lines = 11; computed A6.py
- Expected: file_player_number = 1; computed A6.py
- Expected: file_tick_number = 3; computed A6.py
- Expected: file_rewind_count = 1; computed A6.py
- Expected: file_statistics_received = 1; computed A6.py
- Expected: file_tick_rate = 20; computed A6.py
- Expected: file_line_of_player_number = 1; computed A6.py
- Expected: file_line_of_tick_number = 2; computed A6.py
- Expected: file_line_of_rewind_count = 3; computed A6.py
- Expected: file_line_of_statistics_received = 4; computed A6.py
- Expected: file_line_of_tick_rate = 5; computed A6.py
- Expected: file_line_of_prisms_dug = 6; computed A6.py
- Expected: file_line_of_worker_ticks = 11; computed A6.py
- Expected: file_first_entry_of_dig_wait_ticks = 39; computed A6.py
- Expected: file_second_entry_of_prisms_dug = 7; computed A6.py
- Expected: file_second_entry_of_worker_ticks = 880; computed A6.py

### Case 9: the statistics file of a match whose latest view holds no statistics

- Rules: A-TELEM.005, A-TELEM.007, A-TELEM.008
- Start: the counted match. A request probe reports `statistics_requested` in the tick 2. Second start: a Godot case with an empty user data folder and a node `MatchBridge` that holds no server and no view
- Action: the server computes the ticks 1 to 3, a frame handles the byte sequences after each tick, and the script of the test calls `end_match`. Second action: the script of the test emits the signal `match_removed` of the node of the second start
- Expected: statistics_files = 1; computed A6.py
- Expected: file_lines = 4; computed A6.py
- Expected: file_tick_number = 3; computed A6.py
- Expected: file_statistics_received = 0; computed A6.py
- Expected: end_screens_shown = 0; computed A6.py
- Expected: statistics_files_of_second_start = 0; computed A6.py

### Case 10: a statistics file whose name the folder already holds

- Rules: A-TELEM.006
- Start: the counted match. A request probe reports `statistics_requested` in the tick 1. Before the start the folder `user://statistics/` holds the files `statistics-20270105-140309.toml`, `statistics-20270105-140309-1.toml` and `statistics-20270105-140309-3.toml`
- Action: the server computes the tick 1, a frame handles the byte sequences, and the script of the test calls `end_match`
- Expected: statistics_files = 4; computed A6.py
- Expected: files_named_statistics_20270105_140309_2_toml_in_statistics_folder = 1; computed A6.py

### Case 11: the end screen

- Rules: A-TELEM.008, A-TELEM.009, A-TELEM.015
- Start: the counted match. A request probe reports `statistics_requested` in the tick 1257. Second start: the same, with a file named `statistics` in the user data folder, so that the folder `user://statistics/` cannot be created
- Action: the server computes the ticks 1 to 1257, a frame handles the byte sequences after the tick 1257, and the script of the test calls `end_match`. Then the test presses the button of the end screen. Second action: the same up to the call of `end_match`
- Expected: end_screens_shown = 1; computed A6.py
- Expected: shown_rows = 2; computed A6.py
- Expected: shown_match_minutes = 1; computed A6.py
- Expected: shown_match_seconds = 2; computed A6.py
- Expected: shown_prisms_dug_of_player_0 = 12; computed A6.py
- Expected: shown_structures_collapsed_of_player_1 = 0; computed A6.py
- Expected: shown_dig_wait_seconds_of_player_0 = 1; computed A6.py
- Expected: shown_soil_carry_seconds_of_player_1 = 6; computed A6.py
- Expected: shown_idle_seconds_of_player_0 = 3; computed A6.py
- Expected: shown_worker_seconds_of_player_0 = 45; computed A6.py
- Expected: shown_worker_seconds_of_player_1 = 44; computed A6.py
- Expected: end_screens_shown_after_button = 0; computed A6.py
- Expected: statistics_files_of_second_start = 0; computed A6.py
- Expected: end_screens_shown_of_second_start = 1; computed A6.py

### Case 12: the crash report of the headless server program

- Rules: A-TELEM.010, A-TELEM.011, A-TELEM.006, A-TELEM.018
- Start: the headless server program of the headless cases, with a panic probe in the tick 2
- Action: the test starts the program with the path of the match file and waits until the program has ended
- Expected: crash_reports = 1; computed A6.py
- Expected: report_name_is_stamp_of_run = 1; computed A6.py
- Expected: report_lines = 6; computed A6.py
- Expected: report_line_of_version = 1; computed A6.py
- Expected: report_line_of_commit = 2; computed A6.py
- Expected: report_line_of_system = 3; computed A6.py
- Expected: report_line_of_thread = 4; computed A6.py
- Expected: report_line_of_place = 5; computed A6.py
- Expected: report_line_of_message = 6; computed A6.py
- Expected: report_version = 1; computed A6.py
- Expected: report_commit_is_build_commit = 1; computed A6.py
- Expected: report_message_is_probe_text = 1; computed A6.py
- Expected: report_system_is_os_constant = 1; computed A6.py
- Expected: report_place_names_probe_file = 1; computed A6.py
- Expected: output_lines = 0; computed A6.py
- Expected: server_statistics_files = 0; computed A6.py
- Expected: exit_code_0_or_1 = 0; computed A6.py

### Case 13: the crash report of the game process

- Rules: A-TELEM.010, A-TELEM.018
- Start: a Godot case with the local match, whose bridge is built as a statistics build with a panic probe in the tick 2
- Action: the server computes the ticks 1 and 2, and the test waits until the game process has ended
- Expected: crash_reports_in_crash_folder = 1; computed A6.py
- Expected: report_lines = 6; computed A6.py
- Expected: statistics_files = 0; computed A6.py
- Expected: exit_code_0_or_1 = 0; computed A6.py

### Case 14: the crash report on the standard error output

- Rules: A-TELEM.012, A-TELEM.018
- Start: the start of case 12, with a file named `crash` in the current folder, so that the folder `crash` cannot be created
- Action: the action of case 12
- Expected: crash_reports = 0; computed A6.py
- Expected: report_keys_in_error_output = 6; computed A6.py
- Expected: exit_code_0_or_1 = 0; computed A6.py

### Case 15: the crash notice

- Rules: A-TELEM.013, A-TELEM.014
- Start: a Godot case whose user data folder holds the files `crash/crash-20270105-140309.txt`, `crash/crash-20270106-090000.txt`, `crash/crash-20270105-140309-1.txt`, `crash/notes.txt` and `crash/shown/crash-20270105-140309.txt`. Second start: Godot starts again on the user data folder as the first action left it. Third start: Godot starts with an empty user data folder. Fourth start: the user data folder holds the file `crash/crash-20270105-140309.txt` and a file named `crash/shown`, so that the folder `user://crash/shown/` cannot be created
- Action: Godot starts on the Godot project with no window and the first scene is ready; the test then presses the button of the crash notice. Second and third action: Godot starts and the first scene is ready. Fourth action: Godot starts, the first scene is ready, the test presses the button, and Godot starts again
- Expected: notices_shown = 1; computed A6.py
- Expected: shown_report_count = 3; computed A6.py
- Expected: notices_shown_after_button = 0; computed A6.py
- Expected: reports_in_crash_folder = 0; computed A6.py
- Expected: files_in_crash_folder = 1; computed A6.py
- Expected: files_in_shown_folder = 4; computed A6.py
- Expected: files_named_crash_20270105_140309_1_txt_in_shown_folder = 1; computed A6.py
- Expected: files_named_crash_20270105_140309_2_txt_in_shown_folder = 1; computed A6.py
- Expected: files_named_crash_20270105_140309_1_1_txt_in_shown_folder = 0; computed A6.py
- Expected: notices_shown_at_second_start = 0; computed A6.py
- Expected: notices_shown_at_third_start = 0; computed A6.py
- Expected: reports_in_crash_folder_of_fourth_start = 1; computed A6.py
- Expected: shown_report_count_at_restart_of_fourth_start = 1; computed A6.py

### Case 16: the tick rate of a match whose setup changes it

- Rules: A-TELEM.004
- Start: a Godot case. A match file (A-CI.041) holds the computer setup with the `parameter_changes` (`sim.tick.rate`, `25`), the `tick_count` 2 and no command. A request probe reports `statistics_requested` in the tick 2
- Action: the script of the test calls `start_match_file` with the path of the match file (N-BRIDGE.003) and waits for the signal `match_file_finished`
- Expected: statistics_events_in_latest_view = 1; computed A6.py
- Expected: tick_rate_in_latest_view = 25; computed A6.py

### Case 17: a request that is reported after `step_sight`

- Rules: A-TELEM.004
- Start: a statistics build; the two-client match. A counting probe reports (prisms_dug, 1, 4) in the tick 1 and (prisms_dug, 0, 9) in `step_combat` of the tick 2. A request probe reports `statistics_requested` once, in `step_count` of the tick 2
- Action: the server computes the ticks 1 to 3 and sends their views
- Expected: statistics_events_in_view_of_tick_2_of_client_0 = 1; computed A6.py
- Expected: statistics_events_in_view_of_tick_2_of_client_1 = 1; computed A6.py
- Expected: statistics_events_in_view_of_tick_3_of_client_0 = 0; computed A6.py
- Expected: first_entry_of_prisms_dug = 9; computed A6.py
- Expected: second_entry_of_prisms_dug = 4; computed A6.py

### Case 18: a statistics file that cannot be written completely

- Rules: A-TELEM.015, A-TELEM.005
- Start: the counted match. A request probe reports `statistics_requested` in the tick 1. The test replaces the function with which the script writes the text of a statistics file by a function that writes the first line of the text into the file and then reports a failure
- Action: the server computes the tick 1, a frame handles the byte sequences, and the script of the test calls `end_match`
- Expected: statistics_files = 0; computed A6.py
- Expected: end_screens_shown = 1; computed A6.py

### Case 19: the statistics file of the headless server program

- Rules: A-TELEM.016, A-TELEM.006, A-TELEM.015
- Start: the headless server program of the headless cases, with a counting probe that reports in the tick 1: (prisms_dug, 0, 12), (prisms_dug, 1, 7), (worker_ticks, 1, 880). Second start: the same, with a file named `statistics` in the current folder, so that the folder `statistics` cannot be created
- Action: the test starts the program with the path of the match file and waits until the program has ended. Second action: the same
- Expected: server_statistics_files = 1; computed A6.py
- Expected: server_file_name_is_stamp_of_run = 1; computed A6.py
- Expected: file_lines = 7; computed A6.py
- Expected: file_line_of_tick_rate = 1; computed A6.py
- Expected: file_tick_rate = 20; computed A6.py
- Expected: file_line_of_prisms_dug = 2; computed A6.py
- Expected: file_line_of_worker_ticks = 7; computed A6.py
- Expected: file_first_entry_of_prisms_dug = 12; computed A6.py
- Expected: file_second_entry_of_prisms_dug = 7; computed A6.py
- Expected: file_first_entry_of_structures_collapsed = 0; computed A6.py
- Expected: file_second_entry_of_worker_ticks = 880; computed A6.py
- Expected: output_lines = 1; computed A6.py
- Expected: exit_code = 0; computed A6.py
- Expected: server_statistics_files_of_second_start = 0; computed A6.py
- Expected: output_lines_of_second_start = 1; computed A6.py
- Expected: exit_code_of_second_start = 0; computed A6.py

### Case 20: the texts of the end screen

- Rules: A-TELEM.017
- Start: the start of case 11. Second start: the same, with the second local match in place of the local match
- Action: the action of case 11 up to the call of `end_match`. Second action: the same
- Expected: length_text_as_stated = 1; computed A6.py
- Expected: headings_shown = 7; computed A6.py
- Expected: headings_as_stated = 1; computed A6.py
- Expected: row_labelled_you = 1; computed A6.py
- Expected: rows_labelled_you = 1; computed A6.py
- Expected: label_number_of_row_2 = 2; computed A6.py
- Expected: button_text_as_stated = 1; computed A6.py
- Expected: row_labelled_you_of_second_start = 2; computed A6.py
- Expected: label_number_of_row_1_of_second_start = 1; computed A6.py

## 10. Questions for the owner

- Q-A6-001 (written for the recommended option)
- Q-A6-002 (written for the recommended option)
- Q-A6-003 (written for the recommended option)
- Q-A6-004 (written for the recommended option)
- Q-GEN-076

## 11. Choices of the specification

| Choice | Rule | Why a player cannot see or use the difference |
|---|---|---|
| The statistics values are counted in `step_control`, from the events that the steps before it and the rules of `step_control` before A-TELEM.002 report | A-TELEM.002 | No rule reports `statistic_counted` yet, and the files that will report it report it before A-TELEM.002 (`docs/decisions/2026-12-10-statistics-crash-reports.md`, section 2). Every count then reaches its statistics value in the tick of its report, and a player sees a statistics value only in the event `match_statistics`, which is made after the counting of the same tick |
| An event `statistic_counted` with a statistic, a player or an amount outside its range changes nothing and stops nothing | A-TELEM.003 | Only rules of the simulation report the event; no command of a player reaches it |
| A sum above the largest whole number is limited | A-TELEM.002 | A statistics value of worker ticks reaches the largest whole number only after more worker ticks than all workers of any match can count; no match lasts long enough |
| The event `match_statistics` is made in `step_snapshot`, the last step of a tick, once in a tick, whatever count of requests the tick holds | A-TELEM.004 | A player sees the statistics only after the tick has ended; the step decides only that every count of the tick is in the event |
| The statistics file is written for every match that the bridge removes, also without statistics, and it holds the values of the latest view; a file that cannot be written completely is deleted. A match file that the bridge computes leaves no statistics file. The headless server program writes one for each match file that it computes, with the values at the stop and without the tick number, which its line on the standard output holds (N-SERVER.023) | A-TELEM.005, A-TELEM.007, A-TELEM.015, A-TELEM.016 | The game shows nothing of the files, and the end screen does not depend on them (A-TELEM.008, A-TELEM.015); the files serve the balance work of the developer. The latest view at the removal is the view of the tick in which the match ended (N-SERVER.024). A match file that the bridge computes ends with `match_file_finished` and no `match_removed` (N-BRIDGE.003); the automated matches of balance work are computed by the headless server program (`docs/decisions/2026-12-10-statistics-crash-reports.md`, section 2) |
| The form of the files: TOML, the order of the keys, a name from the date stamp in coordinated universal time and the number after a hyphen for a name that the folder already holds | A-TELEM.006, A-TELEM.007, A-TELEM.011, A-TELEM.016 | The game shows nothing of the files; a person or a program of the developer reads them outside the game |
| Lines that later rule files add to a statistics file, and what they add to the end screen, follow the lines and the rows of this file in ascending order of the identifiers of the rules that add them | A-TELEM.007, A-TELEM.009, A-TELEM.016 | No rule adds a line or a part of the end screen yet. The rule that adds one states what a player sees; the order only places it after the parts of this file |
| The bridge and the headless server program write a crash report from the panic hook, into the folder `crash` of the user data folder or of the current folder, with six keys, and to the standard error output when no file can be written | A-TELEM.010, A-TELEM.011, A-TELEM.012 | The game shows no part of a crash report; the crash notice shows only the count of reports and the folder (Q-A6-002) |
| After the crash report the panic hook ends the process at once by an abort | A-TELEM.018 | After a panic the server or the bridge computes no further tick, so the match cannot go on either way; the crash notice of the next start reports the failure (A-TELEM.013) |
| A file that the crash notice counted moves into a folder of its own, in the order of the names, under its name, or with a number after a hyphen where that folder holds the name | A-TELEM.014 | The game shows nothing of the folder `user://crash/shown/`; the notice of the next start counts only the files that it did not show |

## 12. Change history

- Version 1, 2026-12-10: first version, task `PP4-02a`.
- Version 2, 2026-12-11: corrected after the review `docs/tasks/PP4-02b-review.md`, task `PP4-02d`: the statistics `cubes_dug` and `dig_wait_ticks` in place of the counts of excavation; the player of a collapse (Q-A6-003); the heading of `statistic_counted`; the rules A-TELEM.015 to A-TELEM.018 for a file that cannot be written, the statistics file of the headless server program, the texts of the end screen and the end of the process after a panic; the key `commit` of a crash report; lines and parts that later files add; the length of the match (Q-A6-004); the cases 17 to 20 and stronger cases 8, 12 and 15. Status "reviewed".
- Version 3, 2026-12-12: hexagonal cells (`docs/decisions/2026-12-12-hex-switch.md`, section 2), step a of task `HX-13`; status "draft" until the review of step b and the correction of step d. The statistic `cubes_dug` is named `prisms_dug`, the state value `statistics.cubes_dug` is named `statistics.prisms_dug`, the heading `Cubes dug` of the end screen reads `Prisms dug`, and the unit of the state value is prisms. Changed rules: A-TELEM.001, A-TELEM.003, A-TELEM.009 and A-TELEM.017; the content of the event `match_statistics`; the cases 1 to 4, 6 to 8, 11, 17 and 19 with the new name, whose numbers stay as they were. The four changed rules carry `Q-GEN-076`, which section 10 lists. The second match of case 1 has `map_kind` balanced, because part (f) of F-SETUP.005 (version 7 of `F3-parameters-match-setup.md`) rejects a symmetric map for three players with an even height.
- Version 4, 2026-12-12: step d of task `HX-13`, after the review `docs/tasks/HX-13-review.md`, which found no difference in this file; set to "reviewed" (`docs/decisions/2026-12-10-faster-procedure.md`, section 2). Case 1 names part (g) of F-SETUP.005, which rejects a symmetric map for three players at every height since version 8 of `F3-parameters-match-setup.md`; its numbers are unchanged.
