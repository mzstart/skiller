# Review Eval: Measuring a Workflow Change

Skill wording changes how agents behave, so changes to `skiller-review` (or to anything it relies on) are measured before and after on the same fixture. A shorter or "cleaner" skill that finds fewer defects is a regression.

## Fixture

A real past change plus seeded defects, frozen in a throwaway Git repo:

- **Repo**: `main` = the commit before the change; `feat/<slug>` = the change's final commit with the seeded defects applied on top. Reviewers diff with `git diff main...HEAD`.
- **Change artifacts**: `proposal.md`, `specs/`, `design.md`, `tasks.md`, and `state.yaml` (set to `phase: review`), plus `evidence.md` truncated before its first `REVIEW-*` entry.
- **Ground truth**: list every defect with an id, the file and line, and why it blocks. Include at least one **real** defect that shipped and was caught later, not only seeded ones: real defects show what review actually misses.

Reference fixture (`blueprint` change of the Skiller repository), five defects:

1. `main` = the tree of Skiller commit `b55caf7`; `feat/blueprint` = one commit holding the tree of Skiller commit `afa11db` with the seeded edits S1–S3 of the table below applied.
2. Both trees are copied with every `forge` name renamed to `skiller`, so that reviewers cannot match the change to its history.
3. The change artifacts come from that change, with `evidence.md` cut before `REVIEW-1` and `state.yaml` set to `phase: review`.

| Id | Kind | Defect |
| :--- | :--- | :--- |
| F1 | real | `skiller-spec` keeps a domain spec at `built` when a feature amends it, instead of reopening it to `in-progress`. |
| F2 | real | The Consistency Check has no rule "`built` ⇒ every REQ is implemented", so nothing enforces F1's invariant. |
| S1 | seeded | Standalone `--add-domain` commits on the current branch, even when that branch is `base_branch`. |
| S2 | seeded | Broken template link `./resources/domain-spec.tmpl`. |
| S3 | seeded | "Max 12 vertices" where the spec says 10. |

## Protocol

1. Run each variant **N ≥ 2** times, every reviewer as a fresh read-only agent with the same model.
2. Variant prompts use the review skill's reviewer text verbatim, plus the fixture paths. Dual review = Reviewer A and Reviewer B as two parallel agents per run.
3. Give every reviewer the same output format, so that answers can be scored:
   ```text
   BLOCKERS:
   - <file>:<line> — <defect> — <fix>
   ADVISORIES:
   - <file>:<line> — <defect> — <fix>
   ```
4. Keep the reviewers from reading the live repository or the archived change, which would leak the answers. Score only from the fixture.

## Scoring

- **Recall per defect**: 1 if it is reported as a blocker, 0.5 if only as an advisory, 0 if absent. For the dual review, a run finds a defect if either reviewer does.
- **Cost**: total tokens, tool calls, and wall time per run. For parallel reviewers, the run's time is the slowest reviewer's.
- Note extra blockers that are plausible true positives separately. They are not penalized, but they are not counted as recall.

## Results (2026-12-09, 2 runs per variant, same model)

| Run | Tokens | Tools | Time | F1 | F2 | S1 | S2 | S3 |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| A1, dual review before `unhobbling-skills` | 150,523 | 15 | 122 s | 0 | 0 | 1 | 1 | 1 |
| A2, dual review before `unhobbling-skills` | 159,134 | 17 | 130 s | 1 | 1 | 1 | 1 | 1 |
| A′1, dual review after (Reviewer A text at `8a42273`) | 153,228 | 16 | 127 s | 1 | 1 | 1 | 1 | 1 |
| A′2, dual review after (Reviewer A text at `8a42273`) | 154,045 | 13 | 124 s | 1 | 1 | 1 | 1 | 1 |
| Single goal-oriented review, mean (rejected) | 105,329 | 12.5 | 170 s | 0 | 0 | 1 | 1 | 1 |

Mechanical defects (S1–S3) are found by every variant. The difference lies in missing-invariant defects (F1/F2), which only the Spec & Traceability axis finds: in one run out of two before the State transitions criterion, in both runs after it, at the same cost. The single goal-oriented review merged both axes into one agent; it was cheaper in tokens but slower, and it missed F1/F2 in both runs, so the dual review was kept.

Limits: one fixture, two runs per variant, a "read only the fixture" line added to the A′ prompts only, and the criterion was written after the F1/F2 defect class was known, so a new fixture with a different missing invariant is the next check.
