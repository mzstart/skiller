# Review Eval: Measuring a Workflow Change

Skill wording changes how agents behave, so changes to `skiller-review` (or to anything it relies on) are measured before and after on the same fixture. A shorter or "cleaner" skill that finds fewer defects is a regression.

## Fixture

A real past change plus seeded defects, frozen in a throwaway Git repo:

- **Repo**: `main` = the commit before the change; `feat/<slug>` = the change's final commit with the seeded defects applied on top. Reviewers diff with `git diff main...HEAD`.
- **Change artifacts**: `proposal.md`, `specs/`, `design.md`, `tasks.md`, and `state.yaml` (set to `phase: review`), plus `evidence.md` truncated before its first `REVIEW-*` entry.
- **Ground truth**: list every defect with an id, the file and line, and why it blocks. Include at least one **real** defect that shipped and was caught later, not only seeded ones: real defects show what review actually misses.

Reference fixture (`blueprint` change), five defects:

| Id | Kind | Defect |
|---|---|---|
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

## Baseline (dual review before `unhobbling-skills`, 2 runs)

| Run | Tokens | Tools | Time | F1 | F2 | S1 | S2 | S3 |
|---|---|---|---|---|---|---|---|---|
| A1 (Rev A + Rev B) | 150 523 | 15 | 122 s | 0 | 0 | 1 | 1 | 1 |
| A2 (Rev A + Rev B) | 159 134 | 17 | 130 s | 1 | 1 | 1 | 1 | 1 |
| Single goal-oriented review (rejected), mean | 105 329 | 12.5 | 170 s | 0 | 0 | 1 | 1 | 1 |

Mechanical defects (S1–S3) are found by every variant. The difference lies in missing-invariant defects (F1/F2), which only the Spec & Traceability axis found, and only in one run out of two.
