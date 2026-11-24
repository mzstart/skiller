---
name: forge-pr
disable-model-invocation: true
description: >-
  Generate a crisp, under-1-minute scannable Pull Request title and description
  from the Forge change artifacts (proposal, slices, evidence) and git diff.
  Explicitly invoked by /forge or /forge-pr only.
---

# Forge PR

Produce a concise, high-signal Pull Request summary designed for human review in under 60 seconds.

## Preconditions & Change Resolution
1. Read `.forge/config.yaml` (`base_branch`, `github.enabled`, `github.repo`, `github.issues`).
2. Check if `.forge/changes/<slug>/` is still active (unarchived):
   - If 1 active change exists, warn the user and recommend running `/forge-archive` **first** on this branch so living specs ship in the same PR.
   - If >1 active changes exist, ask which `<slug>` to target.
   - If 0 active changes exist, locate the matching archived folder in `.forge/archive/*-<slug>/` for the current branch (or fall back to `git diff <base_branch>...HEAD`).

## Steps

1. **Gather Context**:
   - Read `proposal.md` (Why / Scope / Non-goals), `tasks.md` (completed slices; for `discovery` read `report.md` instead), `evidence.md` (real verification commands & results), `state.yaml.issue` (active or archived folder), and `git diff --stat <base_branch>...HEAD`.

2. **Generate PR Title & Body**:
   Keep it scannable:
   - **Title**: Follow the repository's existing PR/commit title convention (inspect `git log --oneline -20 <base_branch>` and recent merged PRs). Fall back to conventional commit style (`feat(<scope>): ...`, `fix(<scope>): ...`, `refactor(<scope>): ...`, `docs(<scope>): spike ...` for `discovery`) only when the repo has no clear convention.
   - For `discovery`, summarize from `report.md` (answer, recommendation, ADR/starter spec added) instead of slices; for `refactor`, list the invariants proved instead of `REQ-*`.
   - **Summary (Why & What)**: 2–4 bullet points max.
   - **Requirements & Slices Covered**: Compact list (`REQ-*` / `SLICE-01..NN`).
   - **Verification (`Prove It Works`)**: Exact commands run + outcomes from `evidence.md` (no fabricated checks).
   - **Review Focus / Risks**: 1–2 pointers telling the reviewer where to look first.
   - **Linked Issue**: if `state.yaml.issue` is set, end the body with `Closes #<issue>` (GitHub only auto-closes it when the PR targets the repo's default branch; if `base_branch` is not the default branch, tell the user the issue must be closed manually after merge).

3. **Optional GitHub PR Creation**:
   - **Never** push or run `gh pr create` automatically unless the user explicitly asks to push/open the PR.
   - Present the PR title & body ready to copy.
   - If `github.enabled == true` in `.forge/config.yaml`, offer to run `git push -u origin <branch> && gh pr create --repo <github.repo>` if requested; if `github.enabled == false`, output the markdown summary only.
   - After `gh pr create` succeeds and `state.yaml.issue` is set, post the PR URL on the issue: `gh issue comment <issue> --repo <github.repo> --body "PR: <url>"`.

4. **Retro Offer**: if the change showed friction (a `FAIL` before a slice passed, more than one `REVIEW-N`, `promoted_from` set, or a Gate 2 rejection), end with one line offering `/forge-retro`. Do not run it unasked.
