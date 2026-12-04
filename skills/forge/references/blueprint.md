# Playbook: `blueprint`

Use on a **greenfield** project whose features are not all known yet: before the first `feature`, map the project as a polygon of domains and write one target spec per domain. Core rule: **no application code — the deliverable is the permanent `.forge/blueprint/` tree (`blueprint > domain > spec > tasks`) that every later `feature` change attaches to**.

Execute [../../forge-blueprint/SKILL.md](../../forge-blueprint/SKILL.md) (create mode, or resume mode when `.forge/blueprint/state.yaml` has `phase != done`). Summary of its phases:

## Guardrails
- Greenfield only: if meaningful application code exists, stop and recommend `discovery` (unless the user confirms the repo is a bare scaffold).
- One blueprint per repository: never recreate `.forge/blueprint/`; extend it with `/forge-blueprint --add-domain <name>`.
- No `.forge/changes/<slug>/`, no slices, no `evidence.md`: the blueprint's proof is its **Consistency Check**, run before every commit.
- `--auto` is ignored: both gates need a human (the polygon and each domain spec are product decisions).

## Phases
1. **Nature grill** (`../forge-grill/SKILL.md`, cap `blueprint-nature` — concise draft of the nature, then high-tension questions) -> `## Nature` decision log in `.forge/blueprint/blueprint.md`.
2. **Polygon**: 1-10 domains, dependency order, Mermaid (`core` node + vertices + dependency arrows) and status table.
3. **🛑 Gate 1 — Polygon approval**: edit vertices until approved -> clean-tree check -> branch `blueprint/<slug>` -> commit `docs(blueprint): polygon <slug>`.
4. **Domain loop**, in batches of 2-3 domains: draft each `domains/<domain>/spec.md` (`REQ-<DOMAIN>-NNN`, `Status: planned`) -> compact summary + batch grill (`../forge-grill/SKILL.md`, cap `blueprint-domain`, focused on **cross-domain seams** and irreversible invariants) -> **🛑 batch approval** -> `specced` -> one commit `docs(blueprint): spec <d1>, <d2>[, <d3>]` (`later <domain>` -> `deferred`).
5. **Close**: Consistency Check -> `phase: done` -> `../../forge-pr/SKILL.md` (blueprint variant) -> hand off to `/forge feature ...` on the first specced domain.
