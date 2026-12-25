---
name: skiller-init
disable-model-invocation: true
description: >-
  Bootstrap the Skiller workflow in a greenfield or brownfield repository.
  Explicitly invoked by the user (/skiller-init) or the /skiller router only;
  do not auto-trigger.
---

# Skiller Init

Bootstrap `.skiller/`, `AGENTS.md`, `CLAUDE.md` (bridge for Claude Code), `GLOSSARY.md`, and `docs/adr/` in the current repository. Supports `/skiller-init --local` to enable **Local Mode** (`local: true` in `.skiller/config.yaml`) and keep all Skiller files out of Git.

## Brownfield Rule (Critical)
- Do not write full living specs for the whole existing codebase during `/skiller-init`: specs grow change by change, and a bulk spec written blind would be unverified.
- Living specs in `.skiller/specs/` grow incrementally with each change (or via targeted exploration when modifying a module).

## Steps

1. **Inspect Repository (Read-Only)**:
   - Detect project name, primary language(s)/framework(s), package manager, and a candidate `base_branch` = the branch change PRs merge into. Start from `git symbolic-ref refs/remotes/origin/HEAD` (or `git branch --show-current`), but treat it as a guess only: the default branch is not always the integration or deployment branch.
   - Detect `user_language` from the user's prompt and existing repository docs (e.g., `fr`, `en`).
   - Detect real verification commands (test, lint, typecheck, build) from `package.json`, `Cargo.toml`, `pyproject.toml`, `Makefile`, `docker-compose.yml`, etc.
   - Check existing files: `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `GLOSSARY.md`, `docs/adr/`, `docs/`, `.skiller/`, and check which of them are already tracked in Git (`git ls-files`).
   - Check if `gh` CLI remote exists (`gh_enabled: true/false`, `gh_repo`).
   - Check if `--local` was passed (sets proposed `local: true`; otherwise `false`).

2. **Confirm Detected Configuration**:
   - **Confirmation stop** (kept even when the user is in a hurry, because a wrong `base_branch` or command silently breaks every later phase): present detected `base_branch` (worded as "PRs will target `<branch>`"), `local` (`true` if `--local`, else `false`), `user_language`, `github` settings (including whether to sync each change to a GitHub issue — default `github.issues: false` when `local: true`, otherwise same as `github.enabled`), and verification commands (`test`, `lint`, `typecheck`, `build`) and wait for the user to explicitly confirm or adjust any missing/wrong value before scaffolding.

3. **Scaffold Skiller Structure (Non-Destructive)**:
   - Create directories: `.skiller/specs/`, `.skiller/changes/`, `.skiller/archive/`, `docs/adr/`.
   - Create `.skiller/config.yaml` using [config.yaml.tmpl](./resources/config.yaml.tmpl) (populating `local`, `user_language`, `github.enabled`, `github.repo`, `github.issues`, and commands).
   - If `GLOSSARY.md` does not exist, create it using [GLOSSARY.md.tmpl](./resources/GLOSSARY.md.tmpl).
   - Leave `docs/adr/` ready (reference [adr.md.tmpl](./resources/adr.md.tmpl) when creating ADRs).
   - **Agent Entry Files**:
     - When `local: true`, leave an `AGENTS.md` or `CLAUDE.md` already tracked in Git unmodified: local mode promises the shared repo a clean working tree.
     - If `AGENTS.md` does not exist, create it from [AGENTS.md.tmpl](./resources/AGENTS.md.tmpl); if it exists (and is not skipped above), **do not overwrite** — append or propose a short `## Skiller Workflow` pointer section.
     - **Claude Code compatibility**: if `CLAUDE.md` does not exist, create `CLAUDE.md` containing `@AGENTS.md` so Claude Code loads project & Skiller rules automatically. If `CLAUDE.md` already exists (and is not skipped above) and does not reference `AGENTS.md` or `.skiller/`, propose adding `@AGENTS.md` (or a `## Skiller Workflow` pointer).
   - **Git tracking vs Local Mode**:
     - When `local: false`: keep `.skiller/specs/.gitkeep` and `.skiller/archive/.gitkeep` if empty so Git tracks the layout. Also append `/.skiller/changes/*/prototype/` to `"$(git rev-parse --git-common-dir)/info/exclude"` if not already listed (never edit `.gitignore`), so Gate 1 HTML prototypes stay out of Git.
     - When `local: true`: do not create `.gitkeep` files. Append every untracked Skiller path (out of `/.skiller/`, `/AGENTS.md`, `/CLAUDE.md`, `/GLOSSARY.md`, `/docs/adr/`) that is not already listed to `"$(git rev-parse --git-common-dir)/info/exclude"` (never edit `.gitignore`, never exclude paths already tracked by Git). Verify with `git status --porcelain` that none of the new Skiller files appear as untracked.

4. **Verify Setup**:
   - Show the created/updated files, then run **every** non-empty command in `.skiller/config.yaml` (`test`, `lint`, `typecheck`, `build`) once and show its output.
   - Reject a vacuous pass: an exit code `0` counts only if the output proves real work (a non-zero test count, or at least one file checked). If a command can examine nothing (e.g. it lists files with `git` inside a container that cannot see `.git`, or diffs against `HEAD` after commit), fix it before finishing init.

5. **Greenfield Handoff**: if the repository has no meaningful application code yet, end with one line suggesting `/skiller blueprint <pitch>` to map the project's domains and target specs before the first feature. Never start it unasked.
