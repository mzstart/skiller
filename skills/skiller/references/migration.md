# Playbook: `migration`

Use for replacing legacy code/modules with modern implementations or executing major breaking dependency upgrades. Core rule: **prove parity before switching, migrate incrementally via Strangler slices, clean up legacy only after parity is proven**.

## Phases

1. **Audit, Parity Contract & Grill (`../skiller-spec/SKILL.md`)**:
   - Explore legacy module, all callers/dependents (`trace`), and target stack/constraints.
   - Grill (capped to key contract decisions): clarify what **must stay 100% identical** (outputs, error codes, side effects, performance bounds) vs what is **intentionally changing or deprecated**.
2. **Propose, Parity Specs & Strangler Slices (`../skiller-spec/SKILL.md`)**:
   - Choose a clean kebab-case `<slug>` (without `migrate-` prefix, so the folder is `.skiller/changes/<slug>/` and branch is `migrate/<slug>`):
     - `state.yaml` (`playbook: migration`, `phase: gate1`)
     - `proposal.md` (Legacy scope, Target state, Parity invariants, Rollback strategy)
     - `specs/<domain>.md` (Delta specs with `REQ-<domain>-<NNN>` capturing **parity contracts** and intentional behavioral changes via `Given/When/Then`)
     - `design.md` (Adapter/Strangler boundary, types/interfaces, feature flag or cutover plan, test seams)
     - `tasks.md` structured into **safe migration slices**:
       - `SLICE-01` (`TDD Mode: characterize`): **Characterization / Golden Parity Tests** against the legacy behavior (must pass on legacy before touching prod logic!)
       - `SLICE-02..N-1`: Incremental modern slices + parity tests passing on new implementation
       - `SLICE-N`: Redirect characterization/parity tests to the new implementation, cut over callers, remove dead legacy code, and run full verification
     - `evidence.md`
3. **🛑 Gate 1 — Human Approval**:
   - Validate parity contract, cutover strategy, and slices.
   - For UI/UX migrations (or on explicit opt-in), `skiller-spec` also generates a self-contained interactive prototype (`.skiller/changes/<slug>/prototype/index.html`, excluded from Git) via `skiller-ui` (`prototype` mode) and reuses the assisted local launch rules from [skiller-core.md](./skiller-core.md) Section 13.
   - Verify working tree is clean (aside from `.skiller/changes/<slug>/`), set `gates.gate1_approved: true`, create branch `migrate/<slug>`, and commit `.skiller/changes/<slug>/` (`docs(skiller): spec <slug>`).
4. **Incremental Migration (`../skiller-build/SKILL.md`)**:
   - Run `SLICE-01` first to lock down characterization tests.
   - Execute each migration slice (a fresh subagent suits most of them: migrations are risky, see `skiller-build` Step 2) with **coordinator-verified** parity checks + `evidence.md` + 1 commit per slice (easy rollback!).
   - Max 3 attempts per slice.
5. **Dual Review & Full Parity Verify (`../skiller-review/SKILL.md`)**:
   - Read-only dual review checking that every parity `REQ-*` has green characterization/parity evidence and no orphaned legacy references remain (max 2 iterations).
6. **🛑 Gate 2 *(skipped if `auto: true`; the test guide still appears in the `--auto` summary)* -> `../skiller-archive/SKILL.md` -> `../skiller-pr/SKILL.md`**:
   - Present changed files, parity coverage, and the **How to Test & Data Provenance** block ([skiller-core.md](./skiller-core.md) Section 13).
   - On approval, set `gates.gate2_approved: true` and `phase: archive`, then archive `<slug>/` via `git mv` and sync delta specs on `migrate/<slug>`, then run `skiller-pr`.
