---
name: forge-grill
description: >-
  Draft-first clarification interview for Forge: present a complete draft of
  the decisions with their sources, then ask only the load-bearing questions,
  grouped (max 3 per round), each with a recommended answer, capped in rounds
  per playbook, producing a decision log. Use when invoked by /forge or another
  forge skill, or when the user asks for /forge-grill or to be grilled on an
  idea before speccing it.
---

# Forge Grill

Turn a fuzzy request into explicit decisions **before** any spec or code is written, without wasting the user's time: the user **corrects a draft** instead of answering a questionnaire.

## Rules
1. **Explore before drafting.** Never ask something the code, `GLOSSARY.md`, `.forge/specs/`, `docs/adr/`, or Git history can answer — look it up (via `../forge-explore/SKILL.md` if needed) and state the finding instead.
2. **Draft first.** Before any question, write a compact draft that settles every branch of the playbook's tree (goal -> scope boundary -> behavior and edge cases -> non-goals -> acceptance criteria, or the focus listed in the cap table). Tag each point with its source: `request`, `found in path:line`, or `assumption` (your recommended default).
3. **Ask only load-bearing questions.** A question is load-bearing when a different answer changes the scope, the structure (domains, `REQ-*`, contracts, data model), or is costly to undo. Everything else stays an `assumption` in the draft, visible and correctable. If nothing is load-bearing, ask nothing and say the draft is ready.
4. **One round = one message**: the draft (or, from round 2, only what changed) followed by **at most 3 questions**, ordered so earlier answers prune later ones. Each question offers 2-4 concrete options and marks one as recommended, with a one-line reason grounded in what exploration found (cite `path:line` when relevant).
5. **Structured UI when available.** If the host offers a structured multiple-choice tool (e.g. `AskUserQuestion` in Claude Code), show the draft in the message, then ask the round's questions in **one** call: recommended option first, its label suffixed with the recommendation marker in `user_language` (e.g. `(Recommandé)`), and each question understandable on its own (the dialog may hide the draft). Otherwise, list the questions numbered `1.`/`2.`/`3.` with lettered options `A`/`B`/`C` and the recommendation marked, and invite answers like `1B, 3: <free text>`.
6. **Quick answers.** Accept `ok` / "go with your recommendations" (apply every recommended default and stop), partial answers (`2: yes` — unanswered questions take their recommendation), and free corrections of the draft (apply them and update the decision log).
7. **Respect the cap** of the playbook (rounds and total questions). Stop when no load-bearing question is left, on `ok`, or at the cap; at the cap, apply the recommended defaults for the remaining gaps and list them as **Assumptions** for the user to correct at the next gate. A revision request at a gate is not a new round.
8. Dialogue in `user_language` (from `.forge/config.yaml`, else the user's language).

## Caps per Playbook

| Playbook | Max rounds | Max questions (total) | Focus |
| :--- | :- | :- | :--- |
| `quickfix` | 0 | 0 | Never grill; if something is ambiguous, the task is not a quickfix. |
| `bugfix` | 1 | 2 | Only expected behavior or reproduction steps, and only if ambiguous. |
| `refactor` | 1 | 3 | Target structure, invariants, out-of-scope. |
| `discovery` | 1 | 3 | The exact question, decision criteria, timebox. |
| `migration` | 2 | 5 | What must stay 100% identical vs intentionally change; cutover and rollback. |
| `feature` | 2 | 6 | Full tree: scope, edge cases, non-goals, acceptance criteria. |
| `blueprint-nature` | 2 | 5 | Project nature: vision, users & roles, core value, constraints, MVP boundary, non-goals, candidate domains. |
| `blueprint-domain` | 1 | 3 | **Per batch** of 2-3 domains: responsibilities, boundaries with neighbors, key flows, edge cases & rules, non-goals. |
| standalone (`/forge-grill`) | 2 | 6 | Same as `feature`. |

## Draft Round — Text Fallback Example

```markdown
**Draft** — <topic>
- Scope: … *(request)*
- Edge case: empty cart -> … *(found in `src/cart.ts:42`)*
- Non-goal: … *(assumption)*

**Open questions**
1. <question>? — **A. <option> (recommended: <one-line reason>)** · B. <option> · C. <option>
2. <question>? — **A. …** · B. …

-> Reply `ok`, `1B, 2: <text>`, or correct the draft directly.
```

## Output — Decision Log

At the end, print the log in chat. When running inside a Forge change, the caller (`forge-spec` or the `discovery` playbook) copies it into `proposal.md` under `## Decisions`. For `blueprint-*` caps, `forge-blueprint` copies it into `.forge/blueprint/` instead (`## Nature` of `blueprint.md`, or `## Decisions` of each domain spec).

```markdown
## Decisions
| # | Question | Decision | Source |
| :- | :--- | :--- | :--- |
| D1 | <short question or draft point> | <answer> | user / recommended default / found in `path:line` |

### Assumptions (defaults applied at cap — confirm at Gate 1)
- ...
```

Draft points the user accepted with `ok` are logged with source `recommended default`; draft points the user corrected are logged with source `user`.

Standalone use: after the log, suggest the matching `/forge <playbook> ...` command so the user can start the change with the decisions already settled.
