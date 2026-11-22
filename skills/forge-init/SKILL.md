---
name: forge-init
disable-model-invocation: true
description: >-
  Bootstrap the Forge workflow in a greenfield or brownfield repository.
  Explicitly invoked by the user (/forge-init) or the /forge router only;
  do not auto-trigger.
---

# Forge Init

Bootstrap `.forge/`, `AGENTS.md`, `GLOSSARY.md`, and `docs/adr/` in the current repository.

## Brownfield Rule (Critical)
- **Never** attempt to write full living specs for the entire existing codebase during `/forge-init`.
- Living specs in `.forge/specs/` grow incrementally with each change (or via targeted exploration when modifying a module).

## Steps

1. **Inspect Repository (Read-Only)**:
   - Detect project name, primary language(s)/framework(s), package manager, and Git default branch (`git symbolic-ref refs/remotes/origin/HEAD` or `git branch --show-current`).
   - Detect real verification commands (test, lint, typecheck, build) from `package.json`, `Cargo.toml`, `pyproject.toml`, `Makefile`, `docker-compose.yml`, etc.
   - Check existing files: `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `GLOSSARY.md`, `docs/adr/`, `docs/`, `.forge/`.
   - Check if `gh` CLI remote exists (for optional GitHub PR/issue integration).

2. **Confirm Detected Configuration**:
   - Present detected `base_branch` and verification commands (`test`, `lint`, `typecheck`, `build`) and ask the user to confirm or adjust any missing/wrong command.

3. **Scaffold Forge Structure (Non-Destructive)**:
   - Create directories: `.forge/specs/`, `.forge/changes/`, `.forge/archive/`, `docs/adr/`.
   - Create `.forge/config.yaml` using [config.yaml.tmpl](./resources/config.yaml.tmpl).
   - If `GLOSSARY.md` does not exist, create it using [GLOSSARY.md.tmpl](./resources/GLOSSARY.md.tmpl).
   - If `docs/adr/` has no template/index yet, leave `docs/adr/` ready (reference [adr.md.tmpl](./resources/adr.md.tmpl) when creating ADRs).
   - If `AGENTS.md` does not exist, create it from [AGENTS.md.tmpl](./resources/AGENTS.md.tmpl). If `AGENTS.md` or `CLAUDE.md` already exists, **do not overwrite** — append or propose a short `## Forge Workflow` pointer section linking to `.forge/config.yaml`, `GLOSSARY.md`, and `docs/adr/`.
   - Keep `.forge/specs/.gitkeep` and `.forge/archive/.gitkeep` if empty so Git tracks the layout.

4. **Verify Setup**:
   - Show the created/updated files and run the configured smoke/test command if appropriate to verify `.forge/config.yaml` commands are valid.
