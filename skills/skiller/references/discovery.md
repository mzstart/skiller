# Playbook: `discovery`

Use for spikes, technical studies, option comparisons, benchmarks, feasibility checks, or "how does X work today?" investigations where the right change is not yet known. Core rule: **no production code is modified — the deliverable is knowledge (a report, optionally an ADR draft and a starter spec) plus a recommended next playbook**.

## Guardrails
- Leave production source, tests, configs, migrations, and dependencies untouched: a discovery answers a question, and any code change belongs to a later change with its own Gate 1.
- Throwaway prototypes and benchmark scripts live in `.skiller/changes/<slug>/prototype/` and are archived with the report; keeping them out of the app keeps the guardrail check below trivial.
- **Timebox**: agree on a duration during the Phase 1 grill (e.g. `2h`) and write it to `state.yaml.timebox`; without one it stays `null` and the current session is the budget. When it runs out, stop and report what is known and what is still open — do not silently extend.
- If the investigation turns into "just fix it", stop, finish the report, and recommend the right playbook instead of coding.

## Phases

1. **Frame (`../skiller-grill/SKILL.md`)**:
   - Grill with cap `discovery`: the exact question to answer, decision criteria (what would make option A win), constraints, and timebox.
   - Choose a kebab-case `<slug>` (folder `.skiller/changes/<slug>/`, branch `spike/<slug>`).
2. **🛑 Gate 1 — Framing Approval**:
   - Create `.skiller/changes/<slug>/` with:
     - `state.yaml` ([state.yaml.tmpl](../../skiller-spec/resources/state.yaml.tmpl): `playbook: discovery`, `phase: gate1`, `started_at` (now), `timebox` (the duration agreed in the grill, else `null`), `auto: true` if `--auto` was passed to `/skiller`, else `false`)
     - `proposal.md` (Question, Context, Decision criteria, Options to evaluate, Timebox, Out-of-scope)
     - `evidence.md` (initialized header)
   - Present the framing; wait for approval (a quick "ok" is enough).
   - On approval, run the **GitHub Issue Sync** of `../skiller-spec/SKILL.md` Step 4 (title prefix `docs(<domain>): spike ...`, task list = options to evaluate), set `gates.gate1_approved: true`, `phase: investigate`. Unless `local: true` in `.skiller/config.yaml`, run a clean-tree check, create branch `spike/<slug>`, and commit `.skiller/changes/<slug>/` (`docs(skiller): frame spike <slug>`).
3. **Investigate**:
   - Use `../skiller-explore/SKILL.md` for code tracing and Git archaeology.
   - Run prototypes/benchmarks only inside `prototype/`. Every command whose result supports a conclusion is logged in `evidence.md` (scope `SPIKE`), exactly like *Prove It Works*: no claim without an observed output or a cited source (file:line, doc URL, commit).
   - Before writing the report, verify the guardrail: `git status --porcelain` must show changes only under `.skiller/changes/<slug>/`. Revert anything else.
4. **Report**:
   - Write `.skiller/changes/<slug>/report.md` ([report.md.tmpl](../../skiller-spec/resources/report.md.tmpl)), prose in `user_language`: answer in 3 lines, findings with evidence references, options compared against the decision criteria, risks/unknowns, and the **recommended next step** (`feature` / `bugfix` / `migration` / `refactor` / `quickfix` / "do nothing"), with a draft one-line `/skiller <playbook> ...` command.
   - Optional outputs, each produced once the user agrees (they land in shared docs):
     - **ADR draft**: `docs/adr/ADR-NNN-<slug>.md` from [adr.md.tmpl](../../skiller-init/resources/adr.md.tmpl) with status `Proposed`.
     - **Starter spec (brownfield baseline)**: when the investigation documented how an existing module behaves, write `.skiller/specs/<domain>.md` with `REQ-<domain>-<NNN>` + `Given/When/Then` describing **current** behavior only (no wishes). This is the only way Skiller back-fills specs for legacy code, one module at a time.
   - Update `state.yaml`: `phase: gate2`.
5. **🛑 Gate 2 — Report Review** *(skipped if `auto: true`)*:
   - Summarize the answer, recommendation, and optional outputs. On approval set `gates.gate2_approved: true`, `phase: archive`.
6. **Archive (`../skiller-archive/SKILL.md`, discovery variant) -> optional `../skiller-pr/SKILL.md`**:
   - `skiller-archive` skips the slice/review preconditions and delta-spec merge for `discovery` (see its Preconditions), archives the folder via `git mv` (`mv` when `local: true`), and commits any approved ADR/starter spec with it (unless `local: true`).
   - Unless `local: true` (and no tracked files changed), offer `skiller-pr` (a docs-only PR) so the report, ADR, and starter spec land on `base_branch`.
   - **Handoff**: if the user accepts the recommendation, start the next change with `/skiller <playbook> ...` and reference the archived report path in its `proposal.md` (`## Context: .skiller/archive/YYYY-MM-DD-<slug>/report.md`).
