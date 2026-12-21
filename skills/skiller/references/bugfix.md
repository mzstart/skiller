# Playbook: `bugfix`

Use for crashes, regressions, wrong behavior, or security bugs. Philosophy: **reproduce and find root cause BEFORE touching application code**.

## Phases

1. **Reproduce & Trace (`../skiller-spec/SKILL.md` light)**:
   - Inspect failing behavior, logs, and Git history (`git log -S` / `git blame` / `why`) read-only.
   - **Cap Grill**: Run `../skiller-grill/SKILL.md` with cap `bugfix`, only if expected behavior, edge cases, or reproduction steps are ambiguous.
   - Reproduce the failure first (command, test, or exact repro script).
2. **Diagnostic & Mini-Spec (`../skiller-spec/SKILL.md` light)**:
   - Choose a clean kebab-case `<slug>` (without `fix-` prefix, so the folder is `.skiller/changes/<slug>/` and branch is `fix/<slug>`):
     - `state.yaml` (`playbook: bugfix`, `phase: gate1`)
     - `proposal.md` (Symptom, Root Cause, Minimal Fix Strategy, Out-of-scope)
     - `design.md` *(optional for trivial bugs; required if interfaces or test seams need documentation)*
     - `tasks.md` (usually `SLICE-01`: failing regression test + minimal fix + verification)
     - `specs/<domain>.md` only when the existing living spec needs an explicit clarification or `REQ-*` fix (otherwise note "No contract change").
     - `evidence.md` (write the captured initial reproduction failure!)
   - **Promotion Check**: If root cause exposes a missing architectural design or requires changing public contracts across modules -> promote to `feature` or `migration` (see `reclassification.md`).
3. **🛑 Gate 1 — Diagnostic Confirmation**:
   - Show root cause + proposed minimal fix. Wait for user confirmation (fast approval).
   - Verify working tree is clean (aside from `.skiller/changes/<slug>/`), create branch `fix/<slug>`, set `gates.gate1_approved: true`, and commit `.skiller/changes/<slug>/` (`docs(skiller): spec <slug>`).
4. **TDD Fix (`../skiller-build/SKILL.md`)**:
   - Write/run the failing regression test first (Red) -> apply minimal fix under Laziness Protocol (Green) -> coordinator re-runs regression + impacted suite (*Prove It Works*, log in `evidence.md`) -> 1 commit.
5. **Fast Review (`../skiller-review/SKILL.md`)**:
   - Read-only review checking that regression test covers root cause, diff is minimal, and no unintended side effects exist (max 2 iterations).
6. **🛑 Gate 2 *(skipped if `auto: true`; the test guide still appears in the `--auto` summary)* -> `../skiller-archive/SKILL.md` -> `../skiller-pr/SKILL.md`**:
   - Present changed files, regression evidence, and the **How to Test & Data Provenance** block ([skiller-core.md](./skiller-core.md) Section 13).
   - On approval, set `gates.gate2_approved: true` and `phase: archive`, then archive `<slug>/` via `git mv` (and sync delta spec if any) on `fix/<slug>` and run `skiller-pr`.
