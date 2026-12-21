<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/skiller-logo-dark.svg">
  <img src="assets/skiller-logo-light.svg" alt="Skiller" width="240">
</picture>

# Skiller

**Spec-driven engineering workflow for coding agents, shipped as agent skills.**

Type one command, `/skiller <task>`. Skiller picks the right playbook, grills you on the decisions that matter, writes a spec you approve, builds in vertical slices with recorded proof, reviews its own diff on two axes, and hands you a scannable PR. It runs in Claude Code, Antigravity, Gemini CLI and any tool that reads `~/.agents/skills/`.

**[Interactive presentation →](https://mzstart.github.io/skiller/)**

```text
/skiller add CSV export to the reports page
  → playbook: feature · mode: interactive
  → explore → grill → spec → 🛑 Gate 1 → build (slices + evidence) → dual review → 🛑 Gate 2 → archive → PR
```

## Quickstart

```bash
git clone https://github.com/mzstart/skiller.git
cd skiller && ./install.sh          # add --gemini-cli to also link ~/.gemini/skills
```

On Windows: `powershell -ExecutionPolicy Bypass -File .\install.ps1` (directory junctions, no admin rights needed).

Then, inside any project, ask your agent:

```text
/skiller-init                 # scaffold .skiller/, AGENTS.md, GLOSSARY.md, docs/adr/
/skiller <describe the task>  # route, spec, build, review, archive, PR
/skiller                      # resume the active change where you left off
```

Want to try it in a shared repository without committing anything? Use `/skiller --local <task>`: every Skiller file stays out of Git. Details in [Getting started](docs/guide/getting-started.md).

## Playbooks

The router classifies each request into exactly one playbook. Override it any time with `/skiller <playbook> <task>`.

| Playbook | Use it for | Shape |
| :--- | :--- | :--- |
| `feature` | New capability, behavior change, API/schema/UI addition | Grill → delta specs → vertical slices → dual review |
| `bugfix` | Crash, regression, wrong output | Reproduce and find the root cause first → failing regression test → minimal fix |
| `quickfix` | Trivial, isolated change (≤ 3 files, no contract change) | No spec, minimal diff, still verified |
| `migration` | Legacy replacement, breaking major upgrade | Parity contract → characterization tests → strangler slices → cutover |
| `refactor` | Behavior-preserving restructuring | Invariants locked by tests → one structural move per slice, green before and after |
| `discovery` | Spike, study, option comparison | No production code → `report.md` + recommended next playbook |
| `blueprint` | Greenfield project, features not all known | Polygon of 1-10 domains → one target spec per domain |

When work outgrows its playbook (a quickfix touching a public API, a refactor that must change behavior), Skiller reclassifies instead of forcing it. See [Playbooks](docs/guide/playbooks.md).

## Skills

| Skill | Role |
| :--- | :--- |
| `/skiller` | Router: classifies the task, resumes the active change, loads the playbook |
| `/skiller-init` | Bootstraps a project (`.skiller/`, `AGENTS.md`, `GLOSSARY.md`, `docs/adr/`), `--local` for local mode |
| `/skiller-blueprint` | Greenfield project map: domain polygon and one spec per domain |
| `/skiller-explore` | Read-only `trace` (callers, contracts, coverage) and `why` (Git archaeology) |
| `/skiller-grill` | Draft-first interview with per-playbook question caps |
| `/skiller-ui` | UI/UX specialist: adopts existing design codes or defines a modern system in `.skiller/design-system.md` |
| `/skiller-spec` | Writes the change: `proposal.md`, delta specs, `design.md`, `tasks.md`, Gate 1 |
| `/skiller-build` | Builds slice by slice: TDD, minimal diff, evidence, one commit per slice |
| `/skiller-review` | Dual-axis review (spec compliance vs code standards), `--drift` check |
| `/skiller-archive` | Syncs with the base branch, merges delta specs into living specs, archives |
| `/skiller-pr` | Scannable PR title and body from the proposal, slices and evidence |
| `/skiller-retro` | Post-change retrospective: proposes project rules and workflow fixes |

Phase skills are orchestrated by `/skiller`; you rarely call them directly. See [Skills](docs/guide/skills.md).

## What makes it different

- **Two human gates.** Gate 1 locks intent (spec and slices) before any code; Gate 2 approves the result. Gate 1 holds even in `--auto`.
- **Prove It Works.** No "it passes" without a real command run, logged verbatim in `evidence.md`, red runs included.
- **Bounded loops.** At most 3 attempts per slice and 2 review passes, then Skiller hands over instead of spinning.
- **Living specs.** `REQ-*` requirements with `Given/When/Then` scenarios merge into `.skiller/specs/` at archive, so the repository keeps a source of truth for what is built.
- **Laziness Protocol.** The smallest diff that meets the spec, no speculative abstractions.

## Documentation

| Page | Contents |
| :--- | :--- |
| [Getting started](docs/guide/getting-started.md) | Install, init, first change, local mode, resuming |
| [Concepts](docs/guide/concepts.md) | Changes, gates, specs, slices, evidence, `--auto`, timebox, harness issues |
| [Playbooks](docs/guide/playbooks.md) | The 7 playbooks phase by phase, reclassification rules |
| [Skills](docs/guide/skills.md) | Each of the 12 skills: when to call it, inputs, outputs |
| [Configuration](docs/guide/configuration.md) | Every `.skiller/config.yaml` key, project layout, codebase standards |

## Credits

Skiller combines ideas from three sources:

- **pstack** (`poteto`): a single smart router, task-specific playbooks, the Laziness Protocol, the *Prove It Works* gate, `trace`/`why` exploration.
- **OpenSpec**: repo-first living specs, isolated change folders, `REQ-*` + `Given/When/Then` traceability, the archive lifecycle.
- **Matt Pocock**: intent lock-in before coding, vertical slices, strict TDD, dual-axis review, `GLOSSARY.md` and ADRs, concise PRs.
