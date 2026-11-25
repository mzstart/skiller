# Playbook: `blueprint`

Use on a **greenfield** project whose features are not all known yet: before the first `feature`, map the project as a polygon of domains and write one target spec per domain. Core rule: **no application code — the deliverable is the permanent `.forge/blueprint/` tree (`blueprint > domain > spec > tasks`) that every later `feature` change attaches to**.

Execute [../../forge-blueprint/SKILL.md](../../forge-blueprint/SKILL.md) (create mode, or resume mode when `.forge/blueprint/state.yaml` has `phase != done`). Summary of its phases:

## Guardrails
- Greenfield only: if meaningful application code exists, stop and recommend `discovery` (unless the user confirms the repo is a bare scaffold).
- One blueprint per repository: never recreate `.forge/blueprint/`; extend it with `/forge-blueprint --add-domain <name>`.
- No `.forge/changes/<slug>/`, no slices, no `evidence.md`: the blueprint's proof is its **Consistency Check**, run before every commit.
- `--auto` is ignored: both gates need a human (the polygon and each domain spec are product decisions).

## Phases
1. **Nature grill** (`../forge-grill/SKILL.md`, cap `blueprint-nature` = 7) -> `## Nature` decision log in `.forge/blueprint/blueprint.md`.
2. **Polygon**: 1-10 domains, dependency order, Mermaid (`core` node + vertices + dependency arrows) and status table.
3. **🛑 Gate 1 — Polygon approval**: edit vertices until approved -> clean-tree check -> branch `blueprint/<slug>` -> commit `docs(blueprint): polygon <slug>`.
4. **Domain loop**, one vertex after the other: mini-grill (cap `blueprint-domain` = 5) -> `domains/<domain>/spec.md` (`REQ-<DOMAIN>-NNN`, `Status: planned`) -> **🛑 domain approval** -> `specced` -> commit `docs(blueprint): spec <domain>` (or `deferred`).
5. **Close**: Consistency Check -> `phase: done` -> `../../forge-pr/SKILL.md` (blueprint variant) -> hand off to `/forge feature ...` on the first specced domain.
