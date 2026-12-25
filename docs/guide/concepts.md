<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../assets/skiller-logo-dark.svg">
  <img src="../../assets/skiller-logo-light.svg" alt="Skiller" width="160">
</picture>

# Concepts

[← README](../../README.md) · [Getting started](getting-started.md) · **Concepts** · [Playbooks](playbooks.md) · [Skills](skills.md) · [Configuration](configuration.md)

The vocabulary Skiller uses, and the rules that hold across every playbook.

## Change

A **change** is one unit of work, from request to PR. It lives in `.skiller/changes/<slug>/`:

| File | Purpose |
| :--- | :--- |
| `state.yaml` | Where the change stands: `playbook`, `phase`, `branch`, `current_slice`, `slice_attempts`, `review_iteration`, `gates`, `auto`, `started_at`, `timebox` |
| `proposal.md` | Why, scope, out of scope, decisions, risks |
| `specs/<domain>.md` | Delta specs: the requirements this change adds, modifies or removes |
| `design.md` | Contracts, types, touched files, test seams |
| `tasks.md` | Vertical slices `SLICE-01..NN`, each with its covered `REQ-*` and verification command |
| `evidence.md` | Every verification run, pass or fail |
| `report.md` | Discovery only: the answer to the investigated question |

`phase` moves through `spec → gate1 → build → review → gate2 → archive → done` (`investigate` replaces `build` for a discovery). Because the state is on disk, `/skiller` with no argument resumes any change, in any session or tool.

## Gates

Two human checkpoints bound every change:

- **🛑 Gate 1** approves intent: proposal, requirements, design and slices. Nothing is coded before it. For UI/UX changes on `feature`/`migration` (or on explicit opt-in), `/skiller-ui` (`prototype` mode) also generates a self-contained interactive HTML prototype (`.skiller/changes/<slug>/prototype/index.html`, scripted in-memory behavior with `MOCK`/`FIXTURE` data, scenario/state switcher, always excluded from Git per-slug via `info/exclude` so `discovery` spike prototypes remain trackable, removed before `git mv` at archive when `local: false` and `playbook != discovery`) and reuses Gate 2's assisted local launch (auto-launched when safe, stop offered on Gate 1 decision, still available under `--auto`). On approval Skiller checks the tree is clean, creates the change branch (`feat/`, `fix/`, `migrate/`, `refactor/`, `spike/`, `blueprint/`) and commits the spec.
- **🛑 Gate 2** approves the result: changed files, requirement coverage, evidence summary, and — for code playbooks — a concise **How to Test & Data Provenance** guide (focusing on the local app, launching it automatically in the background when safe and non-destructive or giving the exact command otherwise, offering to stop it on Gate 2 decision, plus 2–5 steps and real vs `MOCK`/`STUB`/`FIXTURE`/`HARDCODED` sources). On approval the change is archived.

Rejecting Gate 2 sends the change back to `spec` when the requirements change, or re-opens a slice when only the implementation needs work.

## Specs and requirements

Requirements use stable IDs and testable scenarios:

```markdown
### REQ-EXPORT-001: CSV export
The reports page SHALL offer a CSV export of the visible rows.

#### Scenario: export filtered rows
- Given a report filtered to 3 rows
- When the user clicks "Export CSV"
- Then a file with a header and 3 data rows is downloaded
```

- **Delta specs** (`ADDED` / `MODIFIED` / `REMOVED`) live in the change folder.
- **Living specs** in `.skiller/specs/` are the source of truth for what is built. Delta specs merge into them at archive, after a check for colliding IDs.
- **Language rule**: structural keywords (`REQ-*`, `SHALL`/`MUST`, `Given`/`When`/`Then`), code, branches and commits stay in English; the prose follows `user_language`.

## Vertical slices

`tasks.md` cuts the work into **end-to-end slices**: each delivers a thin, working path through every layer it touches, cites the `REQ-*` it covers, and names the command that proves it. A slice is committed once, when it is green.

`skiller-build` runs a slice inline, or in a fresh subagent when the context is heavy, the slice is risky, it is marked `UI: true`, or it is a retry. A subagent's "it passes" is a claim: the coordinator re-runs the verification itself.

## Prove It Works

No slice, fix or review is called done without running the real commands from `.skiller/config.yaml` (test, lint, typecheck, build, or a targeted check). Each run is appended to `evidence.md` with:

- timestamp and scope (`REPRO`, `BASELINE`, `SLICE-XX`, `SLICE-XX PRE`, `REVIEW-N`, `POST-SYNC`, `SPIKE`);
- the verbatim command, runnable as is;
- exit code, outcome, and an output snippet covering every claim.

Failing runs are recorded too. A failure is diagnosed and fixed, never explained away.

## TDD modes

| Mode | Used by | Rule |
| :--- | :--- | :--- |
| `strict` | Behavioral slices, bugfixes | Red → Green → Refactor: capture the failing test first |
| `characterize` | `SLICE-01` of `refactor` and `migration` | Tests lock current behavior, so they pass on the current code; each new test file is proved non-vacuous by breaking one expected value once |
| `invariant` | Structural refactor slices | Green → Refactor → Green: full suite before and after, assertions frozen |
| `escape-hatch` | Pure styling, infra, static config, glue | Allowed only when justified in `design.md` and backed by alternative proof in `evidence.md` (smoke test, DOM check, dry run) |

## Laziness Protocol

The smallest change that fully meets the spec. No refactoring of unrelated code, no speculative abstraction, no unrequested feature, and only the files a slice lists as allowed.

## Bounded loops

- A slice gets at most `limits.max_slice_attempts` tries (default 3). After the last failure Skiller writes down what it tried and the exact error, then hands over.
- Review gets at most `limits.max_review_iterations` passes (default 2: one review plus one fix-and-re-review). Remaining findings are escalated.

## Dual-axis review

`skiller-review` runs independent read-only reviewers, in parallel subagents when the tool supports them:

- **Reviewer A: spec and traceability.** Every `REQ-*` and scenario maps to a test and a passing evidence entry; every state transition is covered by a requirement.
- **Reviewer B: code standards and laziness.** Design contracts, glossary naming, minimal diff, error handling, and the `STD-*` [codebase standards](configuration.md#codebase-standards) on the changed lines only.
- **Reviewer C: UI/UX and accessibility (UI diffs only).** Triggered only when the diff touches UI files or a slice has `UI: true`. Checks `.skiller/design-system.md` (created in `adopt` or `create` mode by `/skiller-ui`), required states, responsive layout, and WCAG AA rules as objective blockers, while keeping aesthetic polish as advisory.

The coordinator alone applies fixes, which avoids concurrent edits.

## Git guardrails

- Never commit to the base branch for `feature`, `bugfix`, `migration`, `refactor` or `discovery` work.
- One branch per change, one commit per validated slice, files staged by name.
- Archive before PR, so the living spec update travels with the code.
- Never `git push`, `git reset --hard` or rewrite history unless you ask.

## `--auto` mode

`/skiller --auto <task>` runs unattended after Gate 1. The user is not watching, so every question would stall the run. Skiller stops only for:

- **Gate 1**, which always needs a human;
- a merge conflict while syncing at archive;
- a reached limit (slice attempts or review iterations);
- an exceeded timebox (see below);
- an irreversible or out-of-scope action: push, PR, history rewrite, data deletion, or a file outside the allowed list;
- a reclassification;
- a safety stop: a red `BASELINE`, `SLICE-XX PRE` or unfixable `POST-SYNC` run, or a dirty tree before a branch switch;
- a harness issue with no safe interpretation.

Any other judgment call is decided, written to `evidence.md` with its reason, and the run continues. Gate 2 is skipped when review and verification are green, while the **How to Test & Data Provenance** block still appears in the final summary without stopping or launching a persistent background server. The `blueprint` playbook ignores `--auto`: both its gates are product decisions.

## Timebox (`timebox`)

`state.yaml.timebox` is an optional budget for a whole change (`2h`, `1d`), measured from `started_at`. It is `null` unless you give one; a discovery agrees on it during its framing grill.

- On resume, `/skiller` shows elapsed time against the timebox (`3h elapsed / 2h timebox`) and flags an overrun.
- In `--auto`, the build stops at the next slice boundary once the timebox is exceeded. If it was already exceeded when the run starts, Skiller asks you to extend it, clear it, or switch to interactive mode, and records the choice.
- A discovery that runs out of time stops and reports what is known and what is still open, instead of silently extending.

## Harness issues (`HARNESS-ISSUE`)

When a skill instruction is contradictory, impossible in the current environment, or works against the change's goal, Skiller does not work around it silently. It appends a `HARNESS-ISSUE` entry to `evidence.md` (the instruction and its file, what happened, the interpretation chosen and why), then continues with the safest interpretation that keeps gates, evidence and allowed files intact. It stops only when no safe interpretation exists.

`/skiller-retro` turns these entries into proposed fixes for the skills themselves, so the workflow improves instead of being bypassed.

## Blueprint

On a greenfield project, `.skiller/blueprint/` maps the product as a **polygon of domains**, each with a target spec. Once it exists, it is the root of all work (`blueprint > domain > spec > tasks`): every `feature` attaches to a domain, and requirement IDs stay the same from domain spec to delta spec, slices and living spec. Domain status moves `todo → specced → in-progress → built` at fixed points (blueprint approval, Gate 1, archive).

## Next

- See how each playbook chains these pieces: [Playbooks](playbooks.md).
- Tune limits and commands: [Configuration](configuration.md).
- Look up a single skill: [Skills](skills.md).
