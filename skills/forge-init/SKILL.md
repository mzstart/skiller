---
name: forge-init
disable-model-invocation: true
description: >-
  Bootstrap the Forge workflow in a greenfield or brownfield repository.
  Explicitly invoked by the user (/forge-init) or the /forge router only;
  do not auto-trigger.
---

# Forge Init

Bootstrap `.forge/`, `AGENTS.md`, `CLAUDE.md` (bridge for Claude Code), `GLOSSARY.md`, and `docs/adr/` in the current repository.

## Brownfield Rule (Critical)
- **Never** attempt to write full living specs for the entire existing codebase during `/forge-init`.
- Living specs in `.forge/specs/` grow incrementally with each change (or via targeted exploration when modifying a module).

## Steps

1. **Inspect Repository (Read-Only)**:
   - Detect project name, primary language(s)/framework(s), package manager, and Git default branch (`git symbolic-ref refs/remotes/origin/HEAD` or `git branch --show-current`).
   - Detect `user_language` from the user's prompt and existing repository docs (e.g., `fr`, `en`).
   - Detect real verification commands (test, lint, typecheck, build) from `package.json`, `Cargo.toml`, `pyproject.toml`, `Makefile`, `docker-compose.yml`, etc.
   - Check existing files: `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `GLOSSARY.md`, `docs/adr/`, `docs/`, `.forge/`.
   - Check if `gh` CLI remote exists (`gh_enabled: true/false`, `gh_repo`).

2. **Confirm Detected Configuration**:
   - Present detected `base_branch`, `user_language`, `github` settings (including whether to sync each change to a GitHub issue), and verification commands (`test`, `lint`, `typecheck`, `build`) and ask the user to confirm or adjust any missing/wrong value.

3. **Scaffold Forge Structure (Non-Destructive)**:
   - Create directories: `.forge/specs/`, `.forge/changes/`, `.forge/archive/`, `docs/adr/`.
   - Create `.forge/config.yaml` using [config.yaml.tmpl](./resources/config.yaml.tmpl) (populating `user_language`, `github.enabled`, `github.repo`, `github.issues` (default: same as `github.enabled`), and commands).
   - If `GLOSSARY.md` does not exist, create it using [GLOSSARY.md.tmpl](./resources/GLOSSARY.md.tmpl).
   - Leave `docs/adr/` ready (reference [adr.md.tmpl](./resources/adr.md.tmpl) when creating ADRs).
   - **Agent Entry Files**:
     - If `AGENTS.md` does not exist, create it from [AGENTS.md.tmpl](./resources/AGENTS.md.tmpl). If `AGENTS.md` already exists, **do not overwrite** — append or propose a short `## Forge Workflow` pointer section.
     - **Claude Code compatibility**: If `CLAUDE.md` does not exist, create `CLAUDE.md` containing `@AGENTS.md` so Claude Code loads project & Forge rules automatically. If `CLAUDE.md` already exists and does not reference `AGENTS.md` or `.forge/`, propose adding `@AGENTS.md` (or a `## Forge Workflow` pointer).
   - Keep `.forge/specs/.gitkeep` and `.forge/archive/.gitkeep` if empty so Git tracks the layout.

4. **Verify Setup**:
   - Show the created/updated files and run the configured smoke/test command if appropriate to verify `.forge/config.yaml` commands are valid.
