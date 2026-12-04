# Forge Skills

**Forge** is a multi-tool, spec-driven agent engineering workflow combining the strongest ideas from:
- **pstack (`poteto`)**: single smart router (`/forge`), task-specific playbooks, *Laziness Protocol*, *Prove It Works* evidence gate, `trace`/`why` exploration, and `architect` contracts before coding.
- **OpenSpec**: repo-first living specs (`.forge/specs/`), isolated change folders (`.forge/changes/<slug>/`), `REQ-*` + `Given/When/Then` traceability, session state recovery (`state.yaml`), and `sync`/`archive` lifecycle.
- **Matt Pocock**: human intent lock-in (`/forge-spec` interview + Gate 1), vertical end-to-end slices, strict TDD (Red-Green-Refactor), dual-axis parallel review (*Spec Compliance* vs *Code Standards*), `GLOSSARY.md` + `docs/adr/`, and concise PRs (`/forge-pr`).

## Scope

### 7 Playbooks
1. `feature`: Full spec-driven pipeline (Explore → Capped Grill → Propose/Delta Specs/Design/Vertical Slices → Gate 1 → Branch → TDD Slice Subagents + Evidence → Dual Review → Gate 2 → Archive → PR).
2. `bugfix`: Reproduce & trace root cause first → minimal regression plan → failing test → minimal fix + evidence → fast review → archive.
3. `quickfix`: Lightweight fast-track for trivial, isolated fixes or minor/patch dependency bumps (max 3 files, no public contract change, still requires *Prove It Works* verification).
4. `migration`: Legacy-to-modern or breaking major dependency upgrades (Audit & Parity contract → Characterization/Golden tests → Incremental Strangler slices → Cleanup → Dual Review → Archive).
5. `refactor`: Behavior-preserving restructuring (Trace & Invariants → Characterization tests for coverage gaps → Atomic structural slices, green before and after, assertions frozen → Invariant review → Archive).
6. `discovery`: Spike / study with zero production edits (Frame → Investigate with cited evidence, prototypes in the change folder only → `report.md` + optional ADR draft and brownfield starter spec → recommended next playbook).
7. `blueprint`: Greenfield project map before the first feature (Nature grill → polygon of 1-10 domains as Mermaid + status table → Gate 1 → one target spec per domain, written in batches of 2-3 domains, each batch approved and committed on `blueprint/<slug>` → PR). The permanent `.forge/blueprint/` tree (`blueprint > domain > spec > tasks`) then anchors every `feature`: same `REQ-*` IDs end to end, domains turn `built` at archive.

### 11 Skills
- `/forge` — Smart router, session resume (`state.yaml`), playbook loader, and reclassification handler.
- `/forge-init` — Greenfield & brownfield project bootstrap (`.forge/`, `AGENTS.md`, `GLOSSARY.md`, `docs/adr/`). Pass `--local` for Local Mode (`local: true`).
- `/forge-blueprint` — Greenfield project map: nature grill, polygon of 1-10 domains (Mermaid + table), domain specs in batches of 2-3 (`REQ-<DOMAIN>-NNN`), resume, and `--add-domain` amendments (max 10 vertices).
- `/forge-explore` — Read-only `trace` (callers, contracts, coverage) and `why` (Git archaeology) with cited findings.
- `/forge-grill` — Draft-first interview: a concise draft with sourced assumptions, stress-tested against playbook blind-spot lenses, then grouped trade-off questions (native multiple-choice UI with `multi-select` when available), per-playbook caps with an optional +1 targeted bonus round, producing a decision log.
- `/forge-spec` — Exploration (via `forge-explore`), capped grill (via `forge-grill`), and generation of `state.yaml`, `proposal.md`, delta `specs/`, `design.md`, and vertical `tasks.md`. At Gate 1, opens (or updates) a GitHub issue for the change when `github.issues` is enabled.
- `/forge-build` — Sequential vertical-slice executor (fresh subagent per slice or sequential fallback), TDD + Laziness Protocol, `evidence.md`, and 1 commit per slice.
- `/forge-review` — Parallel dual-axis review (*Spec Compliance* vs *Code Standards*), bounded fix loop, plus `--drift` mode.
- `/forge-archive` — Merges delta specs into `.forge/specs/`, moves change folder to `.forge/archive/`, updates `GLOSSARY.md` / `docs/adr/`, commits on the change branch **before** `/forge-pr`.
- `/forge-pr` — Generates a scannable PR description from `proposal.md`, slices, and `evidence.md`, linking the change's issue with `Closes #N`.
- `/forge-retro` — Post-change retrospective: mines retries, review loops and reclassifications, then proposes `AGENTS.md` rules and Forge skill diffs, applied only on approval.

### Codebase Standards
`skills/forge/references/codebase-standards.md` holds 18 stack-agnostic rules (`STD-01..18`) for agent-friendly code: placement decided in `design.md`, briefed to every slice worker, and checked by Reviewer B on the diff only (`MUST`/`AVOID` block, `SHOULD` advise).

## Installation

```bash
chmod +x install.sh
./install.sh
```

This symlinks all `forge*` skills into `~/.agents/skills/` (cross-tool standard), `~/.claude/skills/` (Claude Code), and `~/.gemini/config/skills/` (Antigravity global discovery, verified in Antigravity docs). Pass `--gemini-cli` to also link into `~/.gemini/skills/` for Gemini CLI.

### Windows

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Same targets under `%USERPROFILE%`, using directory junctions (no admin rights or Developer Mode required). Options: `-GeminiCli` (also link into `~\.gemini\skills\`) and `-Uninstall` (remove the links). Keep the repository on a local NTFS drive: junctions don't work with network shares.

## Project Layout Created by `/forge-init`

```text
<project>/
├── AGENTS.md
├── GLOSSARY.md
├── docs/
│   └── adr/
└── .forge/
    ├── config.yaml
    ├── specs/
    ├── blueprint/             # optional, greenfield: /forge blueprint
    │   ├── blueprint.md       # nature, Mermaid polygon, domain table
    │   ├── state.yaml
    │   └── domains/<domain>/spec.md
    ├── changes/
    │   └── <slug>/
    │       ├── state.yaml
    │       ├── proposal.md
    │       ├── specs/
    │       ├── design.md
    │       ├── tasks.md
    │       ├── evidence.md
    │       └── report.md      # discovery only
    └── archive/
```

## Local Mode (try Forge without committing it)

To use Forge in a shared repository without committing its files:

1. Run `/forge --local <task>` directly (initializes in local mode then runs the task) or `/forge-init --local` first (sets `local: true` in `.forge/config.yaml`):
   - Appends every **untracked** Forge path (`/.forge/`, `/AGENTS.md`, `/CLAUDE.md`, `/GLOSSARY.md`, `/docs/adr/`) to `"$(git rev-parse --git-common-dir)/info/exclude"` (never versioned; shared by all worktrees of the repo).
   - Leaves already-tracked `AGENTS.md` / `CLAUDE.md` untouched and defaults `github.issues` to `false`.
2. Run Forge as usual — with `local: true`, every skill automatically keeps Forge files out of Git:
   - **Gate 1**: skips the `docs(forge): spec <slug>` commit (and lets you stay on an existing dedicated non-`base_branch` branch).
   - **Build & Review**: stages and commits only code and test files (never `.forge/`).
   - **Archive**: uses `mv` instead of `git mv`, and skips the `chore(forge)` commit.
   - **Discovery / Blueprint / Retro**: keeps artifacts local without creating Forge-only commits or PRs.
3. To stop: remove the Forge lines from `$(git rev-parse --git-common-dir)/info/exclude` and delete the local Forge files.
