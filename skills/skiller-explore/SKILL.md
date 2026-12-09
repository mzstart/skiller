---
name: skiller-explore
description: >-
  Read-only code exploration for Skiller: trace callers, contracts, data flow and
  test coverage of an area (trace), and explain why code is the way it is from
  Git history (why). Never edits files. Use when invoked by /skiller, by another
  skiller skill, or when the user asks for /skiller-explore, a trace, or a "why".
---

# Skiller Explore

Build an accurate, evidence-backed picture of a code area **before** anyone decides what to change. Strictly read-only.

## Hard Rules
- Leave the workspace untouched: no file edits, creations or deletions, no dependency installs, no commands with side effects (migrations, DB writes, mutating network calls). Callers rely on exploration being free of side effects, so they can run it at any phase. Read-only test/list commands are fine.
- Every claim cites its source: `path:line`, a commit hash, or a command output. Mark anything inferred as **(inferred)**.
- Stop when the question is answered; do not map the whole repository.

## Inputs
- A target (symbol, file, module, endpoint, behavior, or bug symptom) and an optional question.
- If present: `.skiller/config.yaml`, `GLOSSARY.md` (translate domain terms to code identifiers before searching), `.skiller/specs/`, `docs/adr/`.

## Mode 1 — `trace` (what is there)
1. **Locate**: find the entry points for the target (definitions, routes, CLI commands, jobs, event handlers). Use `GLOSSARY.md` to map business words to identifiers.
2. **Callers & dependents**: list who calls it (direct + one level of indirection), and what it calls that has side effects (DB, network, filesystem, queues).
3. **Contracts**: public signatures, types, HTTP/CLI/event shapes, DB tables touched, error codes. Flag anything consumed outside the module.
4. **Coverage**: which tests exercise the target (names + paths); which branches/scenarios have **no** test.
5. **Specs & decisions**: matching `REQ-*` in `.skiller/specs/` and relevant ADRs; note contradictions between spec and code.

## Mode 2 — `why` (how it got here)
1. `git log --follow -p -- <file>` / `git log -S '<symbol>'` / `git log -G '<regex>'` to find the commits that introduced or changed the behavior.
2. `git blame -w -C` on the relevant lines; read the commit messages and any linked PR/issue (`gh pr view` / `gh issue view` only if `gh` is available and authenticated — read-only).
3. Summarize the intent of each decisive change and whether that intent still holds.

Run both modes by default; run only one if the caller asks.

## Output (in `user_language`, in chat — no file is written)

```markdown
## Explore: <target>
**Answer**: <2-3 lines answering the question, if one was asked>

### Entry points
- `path:line` — <role>
### Callers / side effects
- ...
### Contracts at risk
- ...
### Test coverage
- Covered: `test name` (`path`) · Gaps: <scenario without a test>
### History (why)
- `<hash>` <date> — <intent>
### Specs / ADRs
- `REQ-...` — consistent | contradicted by `path:line`
### Open questions
- ...
```

When called by another Skiller skill (`skiller-spec`, `discovery`, `refactor`), return this summary to that flow; the caller decides what to persist (e.g., `design.md`, `report.md`).
