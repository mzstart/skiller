# Playbook: `feature`

Use for new capabilities, multi-slice work, API/schema/UI additions, or ambiguous requirements.

## Phases

1. **Explore & Grill (`../skiller-spec/SKILL.md`)**:
   - Perform read-only exploration (`trace` affected modules, `GLOSSARY.md`, existing `.skiller/specs/`, relevant `docs/adr/`).
   - Run the **draft-first grill** (`../skiller-grill/SKILL.md`, cap `feature` — single source of truth for caps, blind-spot lenses, and adaptive depth) until scope, edge cases, and non-goals are clear.
2. **Propose & Slice (`../skiller-spec/SKILL.md`)**:
   - Create `.skiller/changes/<slug>/`:
     - `state.yaml` (`playbook: feature`, `phase: gate1`)
     - `proposal.md` (Why, Scope, Out-of-scope, Risks)
     - `specs/<domain>.md` (Delta specs `ADDED`/`MODIFIED`/`REMOVED` with `REQ-<domain>-<NNN>` + `SHALL`/`MUST` + `Given/When/Then`)
     - `design.md` (contracts/types/interfaces via `architect` thinking, *test seams* or justified TDD escape hatch, touched files)
     - `tasks.md` (vertical end-to-end slices `SLICE-01..NN`, each citing covered `REQ-*` + verification command)
     - `evidence.md` (initialized empty log)
3. **🛑 Gate 1 — Human Approval**:
   - Present a concise summary of `proposal.md`, delta `REQ-*`, `design.md`, and the vertical slices.
   - For UI/UX changes (or on explicit opt-in), `skiller-spec` also generates a self-contained interactive prototype (`.skiller/changes/<slug>/prototype/index.html`, excluded from Git) via `skiller-ui` (`prototype` mode) and reuses the assisted local launch rules from [skiller-core.md](./skiller-core.md) Section 13.
   - Wait for explicit user approval. Once approved: set `gates.gate1_approved: true` in `state.yaml`, create branch `feat/<slug>` from `base_branch`, and commit `.skiller/changes/<slug>/` (`docs(skiller): spec <slug>`).
4. **Build (`../skiller-build/SKILL.md`)**:
   - Execute slices sequentially, each inline or in a fresh subagent depending on context and risk, with `slice-brief.md.tmpl`.
   - Enforce Red-Green-Refactor TDD (or justified escape hatch), Laziness Protocol, and **coordinator-verified** *Prove It Works* (`evidence.md`).
   - Max 3 attempts per slice before escalating. Commit once per validated slice.
5. **Review & Verify (`../skiller-review/SKILL.md`)**:
   - Run read-only parallel Dual-Axis Review (Spec & Traceability Compliance vs Code Standards & Laziness) + full test/build verification.
   - Bounded fix loop by the coordinator (max 2 iterations; escalate if unresolved).
6. **🛑 Gate 2 — Human Approval** *(skipped only if `auto: true` and Review/Verify are green; the test guide still appears in the `--auto` summary)*:
   - Present changed files, `REQ-*` coverage matrix, `evidence.md` summary, and the **How to Test & Data Provenance** block ([skiller-core.md](./skiller-core.md) Section 13).
   - On approval, set `gates.gate2_approved: true` and `phase: archive` in `state.yaml`.
7. **Archive & PR (`../skiller-archive/SKILL.md` -> `../skiller-pr/SKILL.md`)**:
   - Run `skiller-archive` **on `feat/<slug>` before `skiller-pr`**: check `REQ-*` collisions, merge delta specs into `.skiller/specs/`, move change folder to `.skiller/archive/`, update `GLOSSARY.md`/`docs/adr/` if needed, commit.
   - Run `skiller-pr` to generate the PR summary (push/open PR only if user asks).
