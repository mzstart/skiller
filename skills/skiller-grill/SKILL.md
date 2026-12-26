---
name: skiller-grill
description: >-
  Draft-first clarification interview for Skiller: present a concise draft with
  sourced assumptions, stress-test its riskiest tensions against playbook
  blind-spot lenses, then ask only high-signal trade-off questions (4-5 per
  round in native UI with multi-select, 3-4 in text fallback) plus an optional
  +1 targeted bonus round, producing a decision log. Use when invoked by /skiller
  or another skiller skill, or when the user asks for /skiller-grill or to be
  grilled on an idea before speccing it.
---

# Skiller Grill

Turn a fuzzy request into explicit, high-signal decisions **before** any spec or code is written: the user **corrects a concise draft** and resolves only real trade-offs and blind spots. This file is the **single source of truth** for grill rules, caps, and blind-spot lenses.

## Rules
1. **Explore before drafting.** Never ask what code, `GLOSSARY.md`, `.skiller/specs/`, `docs/adr/`, or Git history can answer — look it up (via `../skiller-explore/SKILL.md` if needed) and state the finding (`found in path:line`).
2. **Concise draft first (<= 10 short bullets).** Before any question, write a compact draft covering every branch of the playbook's tree. Tag each point with its source: `request`, `found in path:line`, or `assumption` (recommended default).
3. **Stress-test your draft before asking.** Check every `assumption` against the playbook's **Blind-Spot Lenses** below and rank by *blast radius* (changes scope, domain seams, `REQ-*`, data model, or public contract; costly to undo) x *genuine tension* (two strong engineers could reasonably disagree). Promote only the highest-risk tensions to questions; if none exist, ask nothing and say the draft is ready.
4. **Craft sharp, one-line trade-off questions.**
   - **Trade-off options (one line max each)**: 2-4 concrete options formatted `<choice> — <gain / cost>`, never bare `Yes`/`No`. Mark one recommended with a grounded reason (`path:line` when relevant).
   - **Use `multi-select` when additive**: In native UI, use `multi-select` for non-exclusive choices (v1 edge cases, non-goals, roles, constraints, invariants) to settle multiple decisions in one slot.
   - **Anti-patterns (never ask)**:
     - *Rubber-stamp (~95% obvious)* -> keep as a visible `assumption` in the draft.
     - *Vague open-ended* -> rewrite into a concrete failure scenario or scope cut-line.
     - *Cosmetic / cheaply reversible* (internal names, colors, minor copy) -> keep as an `assumption`.
     - *Obvious admin/routing* (e.g., unambiguous blueprint domain in `skiller-spec` Step 1b) -> keep as `assumption`; only spend a slot when 2+ domains genuinely compete or cross-cutting scope is ambiguous.
   - **Bad -> Good examples**:
     - *Bad*: "Should we handle errors?" -> *Good*: "On upstream 5s timeout: **A. Retry once then fail fast — simple, user retries** · B. Queue async — resilient, adds job state."
     - *Bad*: "Which domain for refunds?" (only `billing` fits) -> *Good*: list `Domain: billing *(assumption)*` in the draft; spend 0 slots.
     - *Bad*: "What about edge cases?" -> *Good*: `[multi]` "Which v1 edge cases block save? A. Concurrent edit — prevents overwrite · B. Empty payload — strict schema · C. Offline draft — adds local sync."
5. **One round = one message**: the draft (or, from round 2, only what changed) plus grouped questions within the playbook's per-round limit (**up to 4-5 in native structured UI**, **up to 3-4 in plain-text fallback**), ordered so earlier answers prune later ones.
6. **Structured UI when available.** If the host offers a structured multiple-choice tool (`AskUserQuestion`, `ask_question`), show the concise draft in the message and emit the round's questions in **one** tool call **in the same turn** — omit trailing teaser lines like `"Here are N decisions:"` without the attached call (after a long draft, models sometimes close the turn with `tools=[]`, leaving the user waiting with no questions). Keep the recommended option first with the marker in `user_language` (e.g. `(Recommandé)`), use `multi-select` when additive, and make each question self-contained (the dialog may hide the draft). If no structured tool is available — or if you cannot attach the tool call in this turn — list numbered `1.`..`4.` with lettered options `A`/`B`/`C` (marking `[multi]` when multiple picks apply) and invite replies like `1B, 2A+C, 3: <free text>`.
7. **Quick answers.** Accept `ok` / "go with your recommendations" (apply every default and stop), partial answers (unanswered questions take their recommendation), and direct corrections of the draft.
8. **Respect caps + adaptive depth (+1 opt-in bonus round).** Stop early when no high-risk tension remains or on `ok`. At the nominal cap:
   - If **no high-risk assumptions remain**, apply defaults, list remaining `Assumptions`, and stop.
   - If **fragile / high-risk assumptions remain** and the playbook allows `(+1)`, name them explicitly in 1-2 lines and let the user choose: accept them as `Assumptions` (`ok`) **or** unlock **at most 1 opt-in bonus round** (max 4 targeted questions, strictly limited to those named blind spots; never open another round). A revision request at a gate is not a grill round.
9. Dialogue in `user_language` (from `.skiller/config.yaml`, else the user's language).

## Caps & Blind-Spot Lenses per Playbook

| Playbook | Nominal rounds (+opt-in) | Max q / round (UI / text) | Total nominal | Blind-Spot Lenses (where real traps hide) |
| :--- | :- | :- | :- | :--- |
| `quickfix` | 0 | 0 | 0 | Never grill; if ambiguous, reclassify. |
| `bugfix` | 1 (+0) | 3 / 2 | 3 | Exact edge-case expected behavior; callers relying on buggy behavior; fix scope vs root contract. |
| `refactor` | 1 (+1) | 4 / 3 | 4 | External contract boundaries; hidden side-effects/order coupling; uncovered invariants; strict out-of-scope. |
| `discovery` | 1 (+1) | 4 / 3 | 4 | Killer decision criterion (what flips A to B); non-negotiable constraints; proof threshold (trace vs prototype); timebox. |
| `migration` | 2 (+1) | 5 / 4 | 8 | Legacy quirks to preserve vs drop; cohabitation/strangler seam; cutover & rollback trigger; backfill/dual-write consistency. |
| `feature` | 2 (+1) | 5 / 4 | 8 | Scope cut-line (v1 vs later); failure/partial-state/concurrency edge cases; permissions & data ownership; existing-code friction (`path:line`); irreversible contracts/schema. |
| `blueprint-nature` | 2 (+1) | 5 / 4 | 8 | Core differentiator; killer constraint (offline, multi-tenant, real-time, compliance, auth); hard MVP vs v2 cut-line; ambiguous domain boundaries. |
| `blueprint-domain` | 1 (+1) | 5 / 4 | 5 | **Per batch of 2-3 domains** (3-4 for single `--add-domain`): **cross-domain seams** (source of truth, sync vs async handoff, neighbor failure); invariants & forbidden states; irreversible contracts. |
| `retro` | 1 (+0) | 3 / 3 | 3 | Top friction root cause; gate usefulness; workflow vs project-rule boundary. |
| standalone (`/skiller-grill`) | 2 (+1) | 5 / 4 | 8 | Same as `feature`. |

## Draft Round — Text Fallback Example

```markdown
**Draft** — <topic>
- Scope: … *(request)*
- Existing constraint: … *(found in `src/cart.ts:42`)*
- Failure mode: … *(assumption — high risk)*

**Open questions**
1. <trade-off question>? — **A. <choice — gain/cost> (recommended: <grounded reason>)** · B. <choice — gain/cost> · C. <choice — gain/cost>
2. [multi] <additive selection>? — **A. <case — impact> (recommended)** · B. <case — impact> · C. <case — impact>

-> Reply `ok`, `1B, 2A+C`, or correct the draft directly.
```

## Output — Decision Log

Print the log in chat. Inside a Skiller change, the caller (`skiller-spec` or `discovery`) copies it into `proposal.md` (`## Decisions`); for `blueprint-*`, `skiller-blueprint` copies it into `.skiller/blueprint/` (`## Nature` or domain `## Decisions`).

```markdown
## Decisions
| # | Question | Decision | Source |
| :- | :--- | :--- | :--- |
| D1 | <short question or draft point> | <answer> | user / recommended default / found in `path:line` |

### Assumptions (defaults applied — confirm at Gate 1)
- ...
```

Draft points accepted with `ok` log source `recommended default`; corrected ones log `user`. Standalone use: suggest the matching `/skiller <playbook> ...` command afterward.
