---
name: skiller-pr
disable-model-invocation: true
description: >-
  Generate a crisp, under-1-minute scannable Pull Request title and description
  from the Skiller change artifacts (proposal, slices, evidence) or the
  .skiller/blueprint/ tree, and git diff.
  Explicitly invoked by /skiller or /skiller-pr only.
---

# Skiller PR

Produce a concise, high-signal Pull Request summary designed for human review in under 60 seconds.

## Preconditions & Change Resolution
0. **Blueprint variant**: on a `blueprint/<slug>` branch (called by `skiller-blueprint` at close), skip item 2 below (there is no change folder) and read `.skiller/blueprint/` instead.
1. Read `.skiller/config.yaml` (`base_branch`, `github.enabled`, `github.repo`, `github.issues`).
2. Check if `.skiller/changes/<slug>/` is still active (unarchived):
   - If 1 active change exists, warn the user and recommend running `/skiller-archive` **first** (so living specs ship in the same PR when `local: false`, or stay synced locally when `local: true`).
   - If >1 active changes exist, ask which `<slug>` to target.
   - If 0 active changes exist, locate the matching archived folder in `.skiller/archive/*-<slug>/` for the current branch (or fall back to `git diff <base_branch>...HEAD`).

## Steps

1. **Gather Context**:
   - Read `proposal.md` (Why / Scope / Non-goals), `tasks.md` (completed slices; for `discovery` read `report.md` instead), `evidence.md` (real verification commands & results), `state.yaml.issue` (active or archived folder), and `git diff --stat <base_branch>...HEAD`.

2. **Generate PR Title & Body**:
   Keep it scannable:
   - **Title**: Follow the repository's existing PR/commit title convention (inspect `git log --oneline -20 <base_branch>` and recent merged PRs). Fall back to conventional commit style (`feat(<scope>): ...`, `fix(<scope>): ...`, `refactor(<scope>): ...`, `docs(<scope>): spike ...` for `discovery`) only when the repo has no clear convention.
   - For `blueprint`, the title is `docs(blueprint): <slug> polygon and domain specs` (unless the repo has its own convention) and the body replaces slices and evidence with: the nature summary (2-3 lines), the Mermaid polygon, the domain table (status + spec link), the `REQ-*` count per domain, `deferred` domains, and the Consistency Check result.
   - For `discovery`, summarize from `report.md` (answer, recommendation, ADR/starter spec added) instead of slices; for `refactor`, list the invariants proved instead of `REQ-*`.
   - **Summary (Why & What)**: 2–4 bullet points max.
   - **Requirements & Slices Covered**: Compact list (`REQ-*` / `SLICE-01..NN`).
   - **Verification (`Prove It Works`)**: Exact commands run + outcomes from `evidence.md` (no fabricated checks).
   - **How to Test & Data Provenance** *(for code playbooks: `feature`, `bugfix`, `migration`, `refactor`)*: concise entry point, 2–5 numbered test steps with expected result, and data source transparency flagging any `MOCK`/`STUB`/`FIXTURE`/`HARDCODED` data with `path:line` (per [../skiller/references/skiller-core.md](../skiller/references/skiller-core.md) Section 13), so PR reviewers can verify the behavior without re-reading the entire diff.
   - **Review Focus / Risks**: 1–2 pointers telling the reviewer where to look first.
   - **Linked Issue**: if `state.yaml.issue` is set, end the body with `Closes #<issue>` (GitHub only auto-closes it when the PR targets the repo's default branch; if `base_branch` is not the default branch, tell the user the issue must be closed manually after merge).

3. **Optional GitHub PR Creation**:
   - Push or run `gh pr create` only when the user asks for it: both publish the branch to others and cannot be taken back quietly.
   - Present the PR title & body ready to copy.
   - If `github.enabled == true` in `.skiller/config.yaml`, offer to run `git push -u origin <branch> && gh pr create --repo <github.repo>` if requested; if `github.enabled == false`, output the markdown summary only.
   - After `gh pr create` succeeds and `state.yaml.issue` is set, post the PR URL on the issue: `gh issue comment <issue> --repo <github.repo> --body "PR: <url>"`.

4. **Retro Offer**: if the change showed friction (a `FAIL` before a slice passed, more than one `REVIEW-N`, `promoted_from` set, or a Gate 2 rejection), end with one line offering `/skiller-retro`. Do not run it unasked.
