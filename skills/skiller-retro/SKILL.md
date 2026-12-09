---
name: skiller-retro
disable-model-invocation: true
description: >-
  Post-change retrospective for Skiller: mine an archived change's state,
  evidence and history for friction, then propose project rules for AGENTS.md
  and workflow improvements for the Skiller skills themselves as diffs the user
  approves. Explicitly invoked by /skiller or /skiller-retro only.
---

# Skiller Retro

Learn from a finished change so the next one goes smoother. Two destinations, never mixed:
- **Project rules** -> the project's `AGENTS.md` (e.g., "integration tests need `docker compose up db` first").
- **Workflow improvements** -> the Skiller repository (e.g., "bugfix grill cap is too low for UI bugs").

## 1. Select the Change
- Default: the most recent folder in `.skiller/archive/` for the current branch; else the most recent overall. If the user named a `<slug>`, use `.skiller/archive/*-<slug>/`.
- Read its `state.yaml`, `proposal.md` (incl. `## Reclassification History`, `## Decisions`), `tasks.md`, `evidence.md`, `report.md` (discovery), and `git log --oneline <base_branch>..HEAD` (or the commits referencing the slug if already merged).

## 2. Mine Friction Signals (facts first)
List only what the artifacts show, each with its source:
- **Retries**: slices with `FAIL` entries in `evidence.md` before passing; any slice that hit `max_slice_attempts`.
- **Review loops**: number of `REVIEW-N` passes; findings that recurred.
- **Reclassification**: `promoted_from` set, and why.
- **Scope drift**: files touched outside `Allowed Files`, slices added after Gate 1, Gate 2 rejections.
- **Escape hatches**: TDD escape hatches used and whether the alternative proof was weak.
- **Verification gaps**: config commands that were empty/broken, flaky tests, slow suites.
- **Harness issues**: `HARNESS-ISSUE` entries in `evidence.md`. Each names an instruction that failed in practice and the interpretation chosen, which makes it a ready-made workflow improvement candidate.

## 3. Ask the User (cap `retro`)
Use `../skiller-grill/SKILL.md` with cap `retro`: a short draft of the signals found, then grouped trade-off questions with recommendations. Typical: "What slowed you down most?", "Was any gate useless or missing?", confirm the root cause of the top signal.

## 4. Propose Improvements
Write `retro.md` in the archived change folder (prose in `user_language`):

```markdown
# Retro: <slug> (<date>)
## Signals
- <signal> — <source>
## Project rules (AGENTS.md)
- [ ] <rule> — because <signal>
## Workflow improvements (Skiller)
- [ ] <skill/file>: <change> — because <signal>
## Keep doing
- ...
```

Rules for proposals:
- Each proposal is tied to at least one observed signal. No generic advice.
- Prefer tightening an existing rule over adding a new one; at most 3 proposals per destination.
- A workflow improvement must hold for any repository (any skiller, stack, branching model). If it only matters for this project, it is a project rule for `AGENTS.md`, not a skill change.
- Never put project names, paths, or internal details in skill text: the skills repository may be public.

## 5. Apply on Approval Only
- **Project rules**: show the exact `AGENTS.md` diff. On approval, apply it.
  - When `local: true` in `.skiller/config.yaml`: if `AGENTS.md` is excluded/untracked, update it locally without committing `retro.md` or `AGENTS.md`; if `AGENTS.md` is Git-tracked by the shared repo, warn and ask before modifying it.
  - Otherwise (`local: false`): commit `retro.md` + `AGENTS.md` (`docs(skiller): retro <slug>`) on the change branch if it is not merged yet; otherwise ask whether to commit on a short `docs/retro-<slug>` branch or leave uncommitted.
- **Workflow improvements**: locate the Skiller source by resolving this skill's real path (`readlink -f` on the skill directory, then its repository root). Show each proposed edit as a unified diff. Apply the ones the user approves, and leave committing or pushing in the skills repository to the user unless they ask (it is a separate repository with its own history). If the source is not writable or not found, leave the proposals in `retro.md` only.
- Tick the applied items in `retro.md`.
