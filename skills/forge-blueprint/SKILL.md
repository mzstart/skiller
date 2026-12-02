---
name: forge-blueprint
disable-model-invocation: true
description: >-
  Map a greenfield project before coding: a "nature" grill turns the project
  into a polygon of 1-10 domains (Mermaid + status table), then one target spec
  per domain is written, one after the other, each approved and committed.
  Produces the permanent .forge/blueprint/ tree (blueprint > domain > spec >
  tasks) that every later feature change attaches to. Explicitly invoked by
  /forge (playbook `blueprint`) or /forge-blueprint only.
---

# Forge Blueprint

Give a greenfield project its **root map** before any feature is specified: the project's *nature* in the center, its **domains** as the vertices of a polygon, and a **target spec** at the end of each vertex. Once a blueprint exists, every `feature` change hangs under one of its domains (`blueprint > domain > spec > tasks`).

Follow [../forge/references/forge-core.md](../forge/references/forge-core.md). Dialogue and spec prose in `user_language`; structural keywords (`REQ-*`, `SHALL`/`MUST`, `Given`/`When`/`Then`), domain identifiers, branches and commits in English. When `local: true` in `.forge/config.yaml`, keep `.forge/blueprint/` purely local: still run every **Consistency Check**, but skip branch creation (`blueprint/<slug>` / `blueprint/add-<name>`), blueprint commits, and `forge-pr`.

## Modes
- **create** (default, `/forge blueprint <pitch>` or `/forge-blueprint <pitch>`): build a new blueprint.
- **resume** (no argument, `.forge/blueprint/state.yaml` exists with `phase != done`): continue where the session stopped.
- **`--add-domain <name>`**: add one vertex to an existing blueprint (see the mode section below).

## Artifacts (in the target project)

```text
.forge/blueprint/
├── blueprint.md              # ## Nature (decision log), ## Polygon (Mermaid), ## Domains (status table)
├── state.yaml                # slug, phase, order, current_domain, branch, gates, updated_at
└── domains/
    └── <domain>/spec.md      # role, boundaries, dependencies, decisions, REQ-<DOMAIN>-NNN
```

Templates: [blueprint.md.tmpl](./resources/blueprint.md.tmpl), [blueprint-state.yaml.tmpl](./resources/blueprint-state.yaml.tmpl), [domain-spec.md.tmpl](./resources/domain-spec.md.tmpl).

**Domain status** (table column): `todo` (no spec yet) -> `specced` (spec approved) -> `in-progress` (a `feature` change attached to it passed Gate 1) -> `built` (every `REQ-*` of the domain is `implemented`); `deferred` = postponed by the user.

## Step 0: Guards
1. `.forge/config.yaml` must exist; otherwise run [../forge-init/SKILL.md](../forge-init/SKILL.md) first.
2. **Existing blueprint**: if `.forge/blueprint/state.yaml` exists, never recreate it — resume if `phase != done`, otherwise offer `--add-domain` and stop.
3. **Greenfield only**: list tracked application source files (`git ls-files`, excluding docs, config, lockfiles, `.forge/`, `AGENTS.md`, `CLAUDE.md`, `GLOSSARY.md`, `docs/`). If meaningful application code already exists, **STOP**: explain that the blueprint designs a project that does not exist yet, and propose `/forge discovery <question>` to map existing code (its starter spec documents current behavior). Continue only if the user explicitly confirms the project is practically empty (scaffold only).

## Step 1: Nature Grill
Run [../forge-grill/SKILL.md](../forge-grill/SKILL.md) with cap **`blueprint-nature`** (7 questions, one per message, each with a recommendation). Walk this tree, skipping what the pitch already settles: vision / problem solved -> target users & roles -> core value (the one thing it must do well) -> constraints (stack, platform, compliance, budget) -> MVP boundary -> non-goals -> candidate domains.

Choose a kebab-case `<slug>` for the project, create `.forge/blueprint/state.yaml` (`phase: nature`) and write the decision log under `## Nature` in `blueprint.md` (with `Assumptions` if the cap was reached).

## Step 2: Build the Polygon
1. Derive **1 to 10 domains** (kebab-case identifiers, e.g. `auth`, `catalog`, `payment`). If more emerge, merge neighbors until at most 10 remain and state each merge in one line.
2. For each domain: one-line role and its dependencies on other domains.
3. **Order**: foundational domains first (a domain comes after every domain it depends on); break ties by MVP value.
4. Write `## Polygon` as a Mermaid `graph` — central node `core((<nature in a few words>))`, one edge `core --- <domain>` per vertex, and one arrow `<a> --> <b>` per dependency (`a` depends on `b`). For 3+ domains, also chain the vertices in order (`A --- B --- C --- A`) so the drawing reads as a polygon.
5. Write `## Domains` (one row per domain, `Status: todo`, `Spec: —`) and set `state.yaml`: `order`, `phase: gate1`.

## Step 3: 🛑 Gate 1 — Polygon Approval
- Present the nature summary, the Mermaid polygon, and the ordered table.
- The user may add, remove, rename, merge or reorder vertices (keep 1-10); re-render and re-present after each change. Wait for explicit approval.
- On approval: run `git status --porcelain` (outside `.forge/blueprint/` it must be clean, otherwise STOP and ask whether to stash, commit or discard), create and checkout `blueprint/<slug>` from `base_branch`, set `gates.polygon_approved: true`, `branch`, `phase: domains`, `current_domain: <first in order>`, run the **Consistency Check**, then commit `.forge/blueprint/` with `docs(blueprint): polygon <slug>`.

## Step 4: Domain Loop (one vertex after the other)
For each domain of `order` whose status is `todo`, starting at `current_domain`:
1. **Mini-grill**: run [../forge-grill/SKILL.md](../forge-grill/SKILL.md) with cap **`blueprint-domain`** (5 questions): responsibilities, boundaries with neighbor domains, key user flows, edge cases & rules, non-goals. Reuse the nature decisions; never re-ask them. At the start, the user may answer "later": set the domain `deferred` in the table, move on to the next domain.
2. **Target spec**: write `.forge/blueprint/domains/<domain>/spec.md` from [domain-spec.md.tmpl](./resources/domain-spec.md.tmpl): role, boundaries (in/out), dependencies, decision log, then `REQ-<DOMAIN>-001..NNN` (`<DOMAIN>` = identifier upper-cased, `-` kept) — each with a `SHALL`/`MUST` statement, at least one `Given`/`When`/`Then` scenario, `**Status**: planned` and `**Implemented by**: —`. These describe **target** behavior: they are not living specs and never go to `.forge/specs/` until a `feature` change implements and archives them.
3. **🛑 Domain approval**: present the spec (requirements + scenarios). On refinement requests, revise and re-present — no commit, no next domain. On approval: set the domain `specced` with its spec link in the table, advance `current_domain` to the next `todo` domain (or `null`), update `updated_at`, run the **Consistency Check**, and commit `.forge/blueprint/` with `docs(blueprint): spec <domain>`.

## Step 5: Close & PR
When no domain is `todo` (all `specced` or `deferred`):
1. Run the **Consistency Check**; fix any gap before going on.
2. Set `phase: done`, `current_domain: null`, commit `docs(blueprint): close <slug>`.
3. Run [../forge-pr/SKILL.md](../forge-pr/SKILL.md) (blueprint variant).
4. Hand off in one line: the next step is `/forge feature <first specced domain's first requirement>`; it will attach to that domain and reuse its `REQ-*` IDs.

## Mode: `--add-domain <name>` (amendment)
Add one vertex to an existing blueprint — standalone (`/forge-blueprint --add-domain <name>`) or called by `forge-spec` when a `feature` belongs to a domain the polygon does not have yet.
1. `.forge/blueprint/blueprint.md` must exist; otherwise propose create mode and stop.
2. **Max 10 vertices**: if the polygon already has 10 domains, refuse the addition and propose either folding `<name>` into the closest existing domain (amend that domain's spec instead) or merging two existing domains first. Stop until the user chooses.
3. Normalize `<name>` to a unique kebab-case identifier; its dependencies decide its place in `order` (after every domain it depends on).
4. Run the mini-grill (cap `blueprint-domain`, 5 questions) and write `domains/<name>/spec.md` exactly as in Step 4, numbering from `REQ-<NAME>-001`.
5. Update `## Polygon` (vertex, `core` edge, dependency arrows, polygon chain) and `## Domains` (new row), and `state.yaml.order`.
6. **🛑 Approval** of the spec and the updated polygon. On approval, set the row `specced` with its spec link and run the **Consistency Check**.
7. **Commit**:
   - **Standalone**: on the current branch with `docs(blueprint): add domain <name>`; if the current branch is `base_branch`, first check the tree is clean and create `blueprint/add-<name>` (never commit on `base_branch`), then offer `forge-pr` (blueprint variant).
   - **Called by `forge-spec`**: do not commit; the change's Gate 1 spec commit stages `.forge/blueprint/` with the change folder.

## Consistency Check
Before every blueprint commit, verify and fix (never commit an inconsistent tree):
- Every table row has a Mermaid vertex and vice versa; 1-10 domains.
- Every `specced` / `in-progress` / `built` domain has `domains/<domain>/spec.md`, and the table links to it.
- Every `REQ-*` ID is unique across all domain specs and uses its domain's prefix.
- Every `REQ-*` has `**Status**: planned` or `implemented`; a `built` domain has only `implemented` requirements (otherwise it is `in-progress`).
- `state.yaml.order` lists exactly the table's domains in table order; `current_domain` is `null` or a `todo` domain.

## Resume
Read `state.yaml` and `blueprint.md`, summarize (`slug`, `phase`, domains done/remaining, `current_domain`), switch to `state.yaml.branch` if set (clean tree required, otherwise STOP and ask), then continue: `nature` -> Step 1 (keep logged decisions), `gate1` -> Step 3, `domains` -> Step 4 at `current_domain`, `done` -> offer `--add-domain`.
