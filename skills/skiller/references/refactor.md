# Playbook: `refactor`

Use for **behavior-preserving** internal restructuring inside the same stack: extracting modules, renaming, splitting files, removing duplication, untangling dependencies, improving types. Core rule: observable behavior stays the same, because invariants are locked by tests before the first structural edit and every step stays green.

Not a refactor (reclassify instead, see `reclassification.md`):
- Any intended change of observable behavior, output, API, schema, or CLI flag -> `feature` (or `bugfix` if fixing wrong behavior).
- Replacing a legacy module with a new implementation/technology, or a major breaking dependency upgrade -> `migration`.

## Phases

1. **Trace & Invariants (`../skiller-spec/SKILL.md`)**:
   - Map the target area read-only with `../skiller-explore/SKILL.md`: callers, public contracts (exports, endpoints, events, DB access), side effects, and existing test coverage of the code to restructure.
   - Grill via `../skiller-grill/SKILL.md` (cap `refactor`): target structure, invariants that must hold, and what is explicitly out of scope.
2. **Design & Atomic Steps (`../skiller-spec/SKILL.md`)**:
   - Choose a clean kebab-case `<slug>` (no `refactor-` prefix; folder `.skiller/changes/<slug>/`, branch `refactor/<slug>`):
     - `state.yaml` (`playbook: refactor`, `phase: gate1`)
     - `proposal.md` (Why, Current pain, Target structure, **Invariants**, Out-of-scope, Risks)
     - `design.md` (Before/after structure, public contracts that stay byte-identical, **Invariant -> Test** table, coverage gaps)
     - `tasks.md` in **small atomic steps**, each leaving the codebase green:
       - `SLICE-01`: **Characterization tests** for every invariant not already covered by an existing test (skip only if `design.md` shows full coverage with the existing test names).
       - `SLICE-02..N`: one structural move per slice (extract, move, rename, inline, delete dead code), never mixed with behavior edits.
     - **No delta `specs/`**: a refactor does not change requirements. If exploration shows a living spec must change, it is not a refactor -> reclassify.
     - `evidence.md` — record a **BASELINE** run of the full test suite before any edit. If the baseline is red, stop before Gate 1: a refactor cannot prove invariants on a failing suite. Report the failures and propose fixing them first (`bugfix`, or `quickfix` if trivial), or excluding known-broken tests explicitly with user approval (listed in `design.md`).
3. **🛑 Gate 1 — Human Approval**:
   - Validate target structure, invariants, coverage plan, and step list.
   - Clean-tree check, set `gates.gate1_approved: true`, create branch `refactor/<slug>`, commit `.skiller/changes/<slug>/` (`docs(skiller): spec <slug>`).
4. **Incremental Refactor (`../skiller-build/SKILL.md`)**:
   - `SLICE-01` uses `TDD Mode: characterize`: new tests must pass **on the current code** (they lock behavior, they do not drive it), plus the vacuity check from `skiller-core.md`.
   - Structural slices use **Green -> Refactor -> Green** (`TDD Mode: invariant`): the coordinator runs the full suite before and after each slice; both runs must be green.
   - **Assertion freeze**: existing test assertions stay as they are during structural slices, since they are the proof that behavior did not change. Mechanical updates (import paths, renamed symbols) are allowed and listed in the slice's `evidence.md` entry; new tests (e.g., for an extracted module) are allowed.
   - Max 3 attempts per slice; 1 commit per slice (`refactor(<slug>): ...`).
5. **Dual Review (`../skiller-review/SKILL.md`)**:
   - Reviewer A checks **invariant preservation** instead of `REQ-*` coverage: every invariant has a green test, public contracts are unchanged, and no test assertion was weakened.
   - Reviewer B checks the target structure in `design.md` was reached without speculative abstraction (max 2 iterations).
6. **🛑 Gate 2 *(skipped if `auto: true`; the test guide still appears in the `--auto` summary)* -> `../skiller-archive/SKILL.md` -> `../skiller-pr/SKILL.md`**:
   - Present changed files, invariant coverage, and the **How to Test & Data Provenance** block ([skiller-core.md](./skiller-core.md) Section 13).
   - Archive on `refactor/<slug>` (no spec merge; record new module names in `GLOSSARY.md` if the domain vocabulary moved; suggest an ADR if the structure change is a durable decision), then run `skiller-pr`.
