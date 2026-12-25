<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../assets/skiller-logo-dark.svg">
  <img src="../../assets/skiller-logo-light.svg" alt="Skiller" width="160">
</picture>

# Playbooks

[← README](../../README.md) · [Getting started](getting-started.md) · [Concepts](concepts.md) · **Playbooks** · [Skills](skills.md) · [Configuration](configuration.md)

`/skiller <task>` classifies every request into exactly one playbook and announces it, so you can override it: `/skiller <playbook> [--auto] [--local] <task>`.

| Playbook | Select when | Branch | Grill cap (rounds, +opt-in) |
| :--- | :--- | :--- | :--- |
| `quickfix` | Isolated, unambiguous, ≤ `quickfix_max_files` files, no contract change | optional `fix/` or `chore/` | none |
| `bugfix` | Unexpected behavior, crash, regression, failing test | `fix/<slug>` | 1 round, up to 3 questions |
| `migration` | Legacy to modern implementation, breaking major upgrade | `migrate/<slug>` | 2 rounds (+1), up to 8 questions |
| `refactor` | Restructuring with no intended behavior change | `refactor/<slug>` | 1 round (+1), up to 4 questions |
| `discovery` | A question to answer rather than code to ship | `spike/<slug>` | 1 round (+1), up to 4 questions |
| `blueprint` | Greenfield project whose features are not all known | `blueprint/<slug>` | nature: 2 rounds (+1); domains: 1 round (+1) per batch |
| `feature` | New capability, behavior change, multi-slice work, ambiguous scope | `feat/<slug>` | 2 rounds (+1), up to 8 questions |

## `feature`

New capabilities, API/schema/UI additions, ambiguous requirements.

1. **Explore and grill.** Trace the affected modules, glossary, specs and ADRs; draft-first grill until scope, edge cases and non-goals are clear.
2. **Propose and slice.** `state.yaml`, `proposal.md`, delta `specs/` with `REQ-*` and scenarios, `design.md` (contracts, test seams), `tasks.md` (vertical slices), `evidence.md`.
3. **🛑 Gate 1.** For UI/UX changes (or on explicit opt-in), preview the self-contained interactive prototype (`.skiller/changes/<slug>/prototype/index.html`, excluded from Git per-slug, removed before `git mv` at archive when `local: false`, assisted local launch reused). Approve; Skiller creates `feat/<slug>` and commits the spec.
4. **Build.** Slices in order, TDD, coordinator-verified evidence, at most 3 attempts each, one commit each.
5. **Review.** Dual-axis review and full verification, at most 2 iterations.
6. **🛑 Gate 2.** Review coverage, evidence, and the **How to Test & Data Provenance** guide (local app auto-launched when safe and non-destructive or exact command, steps, real vs mocked data, and stop offered on decision), then approve (in `--auto` when green, the stop and auto-launch are skipped while the command and test guide still print).
7. **Archive and PR.** Merge delta specs into living specs, archive the folder, then write the PR.

## `bugfix`

Reproduce and find the root cause **before** touching application code.

1. **Reproduce and trace.** Read logs and history (`git log -S`, `git blame`), reproduce the failure with a command or script, and grill only if the expected behavior is unclear.
2. **Diagnose.** `proposal.md` holds Symptom, Root cause, Minimal fix, Out of scope. The initial reproduction goes into `evidence.md`. Usually a single slice: failing regression test, minimal fix, verification.
3. **🛑 Gate 1.** Confirm the diagnosis (a quick approval); branch `fix/<slug>`.
4. **TDD fix.** Red regression test, minimal fix, regression plus impacted suite, one commit.
5. **Fast review.** Does the test cover the root cause? Is the diff minimal?
6. **🛑 Gate 2**, archive, PR.

If the root cause needs a new capability or a cross-module contract change, the bugfix is promoted to `feature`.

## `quickfix`

Trivial, isolated, unambiguous changes: at most `limits.quickfix_max_files` files (default 3), no public contract, API or schema change, or a minor/patch dependency bump without breaking changes.

1. **Scope check.** No change folder. One or two lines: which files, which check proves it. On the base branch, Skiller asks whether to open a short branch.
2. **Minimal implementation**, with a test when a behavioral tweak has a seam.
3. **Prove It Works**, even for one line: the run is the only record that the fix was verified.
4. **Commit and report**: files changed, command, exit code, output snippet, commit hash.

A quickfix is promoted as soon as it needs more files, touches a public contract or a spec, or a test failure reveals a deeper cause.

## `migration`

Replace legacy code or perform a breaking upgrade. Prove parity before switching, migrate in strangler slices, remove legacy last.

1. **Audit and parity contract.** Explore the legacy module and all its callers; grill on what must stay 100% identical (outputs, error codes, side effects, performance) and what intentionally changes.
2. **Specs and slices.** Parity requirements in delta specs; `design.md` with the adapter boundary and cutover plan. Slices:
   - `SLICE-01` (`characterize`): golden parity tests that pass on the legacy code;
   - `SLICE-02..N-1`: incremental modern slices, parity tests green on the new code;
   - `SLICE-N`: point parity tests at the new code, cut over callers, delete dead legacy code.
3. **🛑 Gate 1**, branch `migrate/<slug>` (for UI/UX migrations or explicit opt-in, includes the interactive Gate 1 prototype with assisted local launch, excluded from Git per-slug and removed before `git mv` at archive when `local: false`).
4. **Incremental migration**, one commit per slice for easy rollback.
5. **Dual review**: every parity requirement has green evidence, no orphaned legacy references.
6. **🛑 Gate 2**, archive, PR.

## `refactor`

Behavior-preserving restructuring in the same stack: extract, rename, split, deduplicate, untangle.

1. **Trace and invariants.** Map callers, public contracts, side effects and test coverage; grill on the target structure and the invariants that must hold.
2. **Design and atomic steps.** `proposal.md` lists the invariants; `design.md` holds the before/after structure and an **invariant → test** table. No delta specs: a refactor changes no requirement. A **BASELINE** run of the full suite is recorded first; if it is red, Skiller stops before Gate 1.
3. **🛑 Gate 1**, branch `refactor/<slug>`.
4. **Incremental refactor.**
   - `SLICE-01` (`characterize`) adds tests for uncovered invariants.
   - Each later slice makes one structural move (`invariant` mode): full suite green before and after, existing assertions frozen apart from mechanical import or rename updates.
5. **Dual review**: invariants preserved, public contracts unchanged, target structure reached.
6. **🛑 Gate 2**, archive (no spec merge), PR.

## `discovery`

Spikes, studies, option comparisons, benchmarks, "how does X work today?". No production code changes: the deliverable is knowledge.

- **Guardrails.** Production code, tests, configs and dependencies stay untouched. Prototypes live in `.skiller/changes/<slug>/prototype/`. A timebox agreed during framing bounds the work.
1. **Frame.** Grill on the exact question, decision criteria, constraints and timebox.
2. **🛑 Gate 1.** `proposal.md` (question, criteria, options) and approval.
3. **Investigate.** Trace, `why`, prototypes. Every conclusion cites an observed output or a source; runs are logged as `SPIKE`.
4. **Report.** `report.md`: the answer in 3 lines, findings with evidence, options against the criteria, risks, and a recommended next playbook with a draft `/skiller ...` command. Optional, on agreement: an ADR draft, or a **starter spec** documenting how an existing module behaves today (the way Skiller back-fills specs for legacy code).
5. **🛑 Gate 2** on the report, archive, optional docs-only PR.

## `blueprint`

Greenfield projects: map the product before the first feature. No application code: the deliverable is the permanent `.skiller/blueprint/` tree.

1. **Nature grill.** Core differentiator, killer constraint, MVP cut-line. The decisions land in `blueprint.md`.
2. **Polygon.** 1-10 domains in dependency order, drawn as Mermaid (a `core` node, vertices, dependency arrows) with a status table.
3. **🛑 Gate 1** on the polygon, branch `blueprint/<slug>`.
4. **Domain loop**, in batches of 2-3 domains: draft each `domains/<domain>/spec.md` (`REQ-<DOMAIN>-NNN`), grill on cross-domain seams, **🛑 approve the batch**, commit.
5. **Close.** Consistency check, PR, then hand off to `/skiller feature ...` on the first specced domain.

Add a vertex later with `/skiller-blueprint --add-domain <name>`. If meaningful application code turns out to exist, use `discovery` instead.

## Reclassification

The router can misjudge scope. When a trigger fires, Skiller reclassifies immediately instead of forcing the wrong playbook:

| From | Trigger | To |
| :--- | :--- | :--- |
| `quickfix` | Too many files, a public contract changes, or a deeper design issue appears | `bugfix` or `feature` |
| `quickfix` | It is really a restructuring across many files | `refactor` |
| `bugfix` | The fix changes specified behavior, adds a capability, or alters more than one module's contract | `feature` |
| `bugfix` | The legacy module cannot be patched cleanly | `migration` |
| `refactor` | An invariant cannot hold, an assertion or public contract must change | `feature` (or `bugfix`) |
| `refactor` | It turns into replacing the module or technology | `migration` |
| `discovery` | A change is needed | none: archive the report, then start a **new** change |
| any | The real question is unknown | `discovery` |
| `feature` | On a greenfield repo the request is really "the whole product" | `blueprint` |
| `blueprint` | Meaningful application code exists | `discovery` |
| `feature` | A blocking legacy dependency must be replaced first | split: `migration` prerequisite + `feature` |

On promotion Skiller updates `state.yaml` (`playbook`, `promoted_from`, back to `spec` if Gate 1 is needed again), renames the branch if it was never pushed, logs the reason in `proposal.md`, and tells you why. Uncommitted work is kept; nothing is discarded without your confirmation.

## Next

- What each phase skill does: [Skills](skills.md).
- Limits such as `quickfix_max_files`: [Configuration](configuration.md).
