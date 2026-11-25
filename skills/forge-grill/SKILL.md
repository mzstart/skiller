---
name: forge-grill
description: >-
  Decision-tree clarification interview for Forge: one question at a time,
  each with a recommended answer, capped per playbook, producing a decision
  log. Use when invoked by /forge or another forge skill, or when the user asks
  for /forge-grill or to be grilled on an idea before speccing it.
---

# Forge Grill

Turn a fuzzy request into explicit decisions **before** any spec or code is written, without wasting the user's time.

## Rules
1. **One question per message.** Never batch questions.
2. **Always recommend.** Each question offers 2-4 concrete options and marks one as recommended, with a one-line reason grounded in what exploration found (cite `path:line` when relevant).
3. **Explore before asking.** Never ask something the code, `GLOSSARY.md`, `.forge/specs/`, `docs/adr/`, or Git history can answer — look it up (via `../forge-explore/SKILL.md` if needed) and state the finding instead.
4. **Walk the tree.** Order questions so each answer prunes the next ones: goal -> scope boundary -> behavior and edge cases -> non-goals -> acceptance criteria. Skip branches already settled.
5. **Respect the cap** for the playbook. When the cap is reached with gaps left, stop asking, apply the recommended defaults, and list them as **Assumptions** for the user to correct at Gate 1.
6. **Accept "go with your recommendations"**: if the user says so at any point, apply all remaining recommended defaults and stop.
7. Dialogue in `user_language` (from `.forge/config.yaml`, else the user's language).

## Caps per Playbook

| Playbook | Max questions | Focus |
| :--- | :--- | :--- |
| `quickfix` | 0 | Never grill; if something is ambiguous, the task is not a quickfix. |
| `bugfix` | 0-2 | Only expected behavior or reproduction steps, and only if ambiguous. |
| `refactor` | 3 | Target structure, invariants, out-of-scope. |
| `discovery` | 3 | The exact question, decision criteria, timebox. |
| `migration` | 5 | What must stay 100% identical vs intentionally change; cutover and rollback. |
| `feature` | 10 | Full tree: scope, edge cases, non-goals, acceptance criteria. |
| `blueprint-nature` | 7 | Project nature: vision, users & roles, core value, constraints, MVP boundary, non-goals, candidate domains. |
| `blueprint-domain` | 5 | One domain: responsibilities, boundaries with neighbors, key flows, edge cases & rules, non-goals. |
| standalone (`/forge-grill`) | 10 | Same as `feature`. |

## Output — Decision Log

At the end, print the log in chat. When running inside a Forge change, the caller (`forge-spec` or the `discovery` playbook) copies it into `proposal.md` under `## Decisions`. For `blueprint-*` caps, `forge-blueprint` copies it into `.forge/blueprint/` instead (`## Nature` of `blueprint.md`, or `## Decisions` of the domain spec).

```markdown
## Decisions
| # | Question | Decision | Source |
| :- | :--- | :--- | :--- |
| D1 | <short question> | <answer> | user / recommended default / found in `path:line` |

### Assumptions (defaults applied at cap — confirm at Gate 1)
- ...
```

Standalone use: after the log, suggest the matching `/forge <playbook> ...` command so the user can start the change with the decisions already settled.
