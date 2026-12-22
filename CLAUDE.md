# Undermine Time

Repository for the video game Undermine Time. `GDD.md` holds the game design document. `PLAN.md` holds the master plan. `STATUS.md` holds the state of every task.

## Current procedure: the playable game comes first

This section replaces the task procedure below until the owner has reviewed the playable game (`docs/decisions/2026-12-22-playable-game-first.md`). A session builds and corrects the game directly, needs no task code and no claim, and does not ask the owner about rules: it takes the best option and records question and answer in `docs/review-later.md`. The rules on Git, writing, numbers 3, 6 and 10 of "Rules of work", and secrets stay in force. `docs/tests-client.md` lists the checks of the client, `tools/export-game.sh` packs the game.

## Git workflow

- Never open pull requests in this repository.
- Commit and merge changes directly into `main`, then push `main`.
- If a session is assigned a working branch, push the work to `main` as well (for example `git push origin <branch>:main`), so `main` always holds the latest work.
- A session whose push is rejected fetches `main`, merges, runs the tests again and pushes.

## How a session starts

1. The owner starts a session with one line: a task code such as `PP0-02`.
2. Read this file, then the task's line in `STATUS.md`, then the task file `docs/tasks/<code>.md`.
3. Read every file in the task's read list completely. Find related rules through `spec/index.md`. Do not read the whole GDD or the whole codebase unless the read list says so.
4. Set the task to "in work" in `STATUS.md` before changing anything.

## Where work is recorded

| What | Where |
|---|---|
| Code, specification, tools | `main` |
| State of the task, commit, sessions used | `STATUS.md` |
| What was done, what was not, deviations, test results | The result section of the task file |
| A question about a game rule | `spec/questions.md`: what the GDD says, the options with their effects in play, a recommendation. The session does not decide. |
| A decision of the owner, or a default a session took | `docs/decisions/<date>-<topic>.md` |
| A measurement | `docs/measurements/` |
| A defect outside the task | A new line in `STATUS.md`. The session does not correct it. |

## What the owner is asked

The owner is asked only about game rules and about what the owner sees or hears in the game. For every question about money, subscriptions, stores, hosting, legal form and tools, take the option that costs nothing and record it in `docs/decisions/`. A question to the owner states the facts with their numbers in ordinary words, explains each option by its effect, and marks the recommended option.

## Who writes what

`GDD.md`, `PLAN.md`, `spec/glossary.md`, `spec/params.toml` and every specification file are written, reviewed and corrected by the model of the session the owner started on 2026-12-10, or by workflow agents on the same model (`docs/decisions/2026-12-10-specification-model.md`, which replaces item 2 of `docs/decisions/2026-12-09-gdd-changes-approved.md`). Forms, tools and other code may be given to any agent.

By the owner's decision of 2026-12-09 (`docs/decisions/2026-12-09-pipeline.md`), such a session may run tasks as a pipeline of agents. Each agent does one task on the same model as the session and counts as such a session. An agent records each question for the owner with its recommended option and continues. It never accepts a file for the owner: a file ends as "reviewed", and later tasks may start on reviewed files. Sessions work without asking the owner (`docs/decisions/2026-12-10-specification-model.md`, section 2).

A specification file passes through three tasks, each a session of its own (`PLAN.md` Part 5.7, as changed by `docs/decisions/2026-12-10-faster-procedure.md`): a writes the file, b reviews it with the checklists of both the GDD review and the programmer's reading, d corrects it, sets the status "reviewed" and writes the owner's page. Steps c and e are not performed. A session of step b reads no conversation and no notes of step a. Build tasks start on the rule files as they stand and do not wait for the owner's acceptance. `spec/README.md` holds the format of a file and the checklists.

Questions for the owner are collected in a form that keeps answers outside the browser window (see `docs/questions-form.html`), with the recommended option preselected. The owner is not asked the same point twice.

## Rules of work

1. One task per session. Write only the files in the task's write list.
2. Never change a rule in `GDD.md`, and never change an accepted specification file, outside the change procedure.
3. Never change the expected numbers of a test to make the test pass. If the rule seems wrong, stop and record a question.
4. Every function that implements a rule and every test cites the rule identifier (`PLAN.md` Part 5.3), for example `W-WATER.014`.
5. No number is typed into code. Code reads parameters from `spec/params.toml` (`PLAN.md` Part 5.4).
6. `crates/sim` obeys §19.4: no floating-point types, no hash maps, no standard library. The build enforces this.
7. A task is done when its check has passed. Checks: T = the automated build passes on `main` after the push; R = a review session found no open difference; O = the owner has looked at the result. A session that cannot finish writes a continuation task file that states the remaining work, and sets its task to "split".
8. A review session starts without the conversation of the session it reviews. It reads the task file, the changes and the specification, and writes the differences into `docs/tasks/<code>-review.md`. A separate session corrects them.
9. Sessions that write different directories may run in parallel.
10. Signing keys and store passwords never enter the repository or a session.
11. Claim rule. It prevents two agents or sessions from doing the same task.
    1. Before any work on a task, run `git fetch origin main` and read the task's line in `origin/main:STATUS.md`. If the state is neither "open" nor a "split" that hands the work to this task, stop at once, change nothing, and return "claimed by another".
    2. Otherwise set the line to `in work (session <session id>, <UTC time>)`, commit only `STATUS.md` with the message "claim <task code>" and push to `main`. If the push is rejected, fetch, merge and read the line again; if another claim is now there, stop as in point 1. The work starts only after the own claim is on `main`.
    3. A claim older than 8 hours, with no commit for that task on `main` in those 8 hours, is stale. Only the session that holds it, or that session's restart check, may take it over, after it checks `git worktree list` and the task file for work already done.
    4. Before writing a task file, check that the file does not exist on `origin/main`. Never overwrite a task file another agent wrote.
12. Shared-file rules. Several agents commit to the same files.
    1. Every agent works in its own git worktree. It starts with `git pull --no-edit origin main` inside the worktree and commits with explicit paths. Before pushing it fetches `main`, merges, runs `tools/spec-index` (which rewrites `spec/index.md`) and `cargo test` in `tools/spec-index`, commits, and pushes with `git push origin HEAD:main`. On a rejected push it repeats fetch, merge, tests and push, up to 5 times.
    2. `STATUS.md`: an agent changes only the lines of its own tasks, and adds defect lines only at the end of the defects table. On a merge conflict it takes the version of `main` and applies its own line changes again.
    3. `spec/index.md` is never edited by hand. On a merge conflict take either side, then run the tool, which rewrites the file.
    4. `spec/questions.md`: the agents of a rule file add questions only in the section of that file, with identifiers `Q-<file code>-NNN` numbered after the highest of that section on `main`. `Q-GEN` questions are added only by exclusive tasks.
    5. `spec/glossary.md` and `spec/params.toml`: the agents of a rule file add new entries, and change an existing entry only if their own file introduced it. A needed change to another entry becomes a defect line in `STATUS.md` for the next exclusive task. On a merge conflict keep the entries of both sides, in the order the file requires, and run the tests.
    6. `GDD.md`, `PLAN.md`, `spec/README.md`, `spec/changes.md`, and the `spec/calc/` scripts of another file are never changed by a lane of parallel work. A lane that finds a defect in one of them records a question or a defect line and continues with its own file.
    7. A merge conflict in a rule file means two agents wrote the same file, which the claim rule forbids. The agent stops, records the conflict in `STATUS.md`, and returns.

## Change procedure

Authority has one order: `GDD.md`, then the specification in `spec/`, then the tests, then the code. A change is made in the same order.

1. A wrong, missing or contradictory rule is recorded as a question.
2. The owner decides. If the decision changes a rule of the GDD, the owner approves the new wording, and the commit that changes `GDD.md` cites the decision.
3. A session lists from `spec/index.md` every rule that cites the changed section. It corrects those rules, the parameters and the glossary, keeps the identifiers, adds a line to `spec/changes.md` and raises the version of each changed file.
4. For systems already built, the tests are corrected first, from the specification, and then the code.
5. The automated build passes, and `STATUS.md` records the change as done.

A balance change is a change of a parameter with the status "provisional". One commit changes `spec/params.toml` and §23 of the GDD together.

## Writing

All prose in this repository follows the same rules: state what a thing does first; define each term at first use; no metaphor and no idiom; one term per concept (`spec/glossary.md`); cite GDD rules as §x.y; check a claim about the outside world against a primary source or mark it unverified. No model identifier appears in any file.

## Defect classes

1. The match is lost or its result is wrong. 2. A system cannot be used as specified. 3. Something looks or reads wrong. 4. A wish. Classes 1 and 2 block a milestone exit.
