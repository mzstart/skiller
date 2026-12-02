# Playbook: `feature`

Use for new capabilities, multi-slice work, API/schema/UI additions, or ambiguous requirements.

## Phases

1. **Explore & Grill (`../forge-spec/SKILL.md`)**:
   - Perform read-only exploration (`trace` affected modules, `GLOSSARY.md`, existing `.forge/specs/`, relevant `docs/adr/`).
   - Run the **draft-first grill** (`../forge-grill/SKILL.md`: a complete draft, then at most 3 grouped load-bearing questions per round, each with a recommended answer, max 2 rounds) until scope, edge cases, and non-goals are clear.
2. **Propose & Slice (`../forge-spec/SKILL.md`)**:
   - Create `.forge/changes/<slug>/`:
     - `state.yaml` (`playbook: feature`, `phase: gate1`)
     - `proposal.md` (Why, Scope, Out-of-scope, Risks)
     - `specs/<domain>.md` (Delta specs `ADDED`/`MODIFIED`/`REMOVED` with `REQ-<domain>-<NNN>` + `SHALL`/`MUST` + `Given/When/Then`)
     - `design.md` (contracts/types/interfaces via `architect` thinking, *test seams* or justified TDD escape hatch, touched files)
     - `tasks.md` (vertical end-to-end slices `SLICE-01..NN`, each citing covered `REQ-*` + verification command)
     - `evidence.md` (initialized empty log)
3. **🛑 Gate 1 — Human Approval**:
   - Present a concise summary of `proposal.md`, delta `REQ-*`, `design.md`, and the vertical slices.
   - Wait for explicit user approval. Once approved: set `gates.gate1_approved: true` in `state.yaml`, create branch `feat/<slug>` from `base_branch`, and commit `.forge/changes/<slug>/` (`docs(forge): spec <slug>`).
4. **Build (`../forge-build/SKILL.md`)**:
   - Execute slices sequentially using fresh slice subagents (or sequential fallback) with `slice-brief.md.tmpl`.
   - Enforce Red-Green-Refactor TDD (or justified escape hatch), Laziness Protocol, and **coordinator-verified** *Prove It Works* (`evidence.md`).
   - Max 3 attempts per slice before escalating. Commit once per validated slice.
5. **Review & Verify (`../forge-review/SKILL.md`)**:
   - Run read-only parallel Dual-Axis Review (Spec & Traceability Compliance vs Code Standards & Laziness) + full test/build verification.
   - Bounded fix loop by the coordinator (max 2 iterations; escalate if unresolved).
6. **🛑 Gate 2 — Human Approval** *(skipped only if `auto: true` and Review/Verify are green)*:
   - Present changed files, `REQ-*` coverage matrix, and `evidence.md` summary.
   - On approval, set `gates.gate2_approved: true` and `phase: archive` in `state.yaml`.
7. **Archive & PR (`../forge-archive/SKILL.md` -> `../forge-pr/SKILL.md`)**:
   - Run `forge-archive` **on `feat/<slug>` before `forge-pr`**: check `REQ-*` collisions, merge delta specs into `.forge/specs/`, move change folder to `.forge/archive/`, update `GLOSSARY.md`/`docs/adr/` if needed, commit.
   - Run `forge-pr` to generate the PR summary (push/open PR only if user asks).
