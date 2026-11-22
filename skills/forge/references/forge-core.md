# Forge Core Rules

These rules apply across every Forge skill and playbook.

## 1. Language Rule
- Skill instructions, templates, and code identifiers (symbols, branches, commit messages, `REQ-*` IDs) remain in **English**.
- All user-facing dialogue, interview questions, proposals, specs, and design explanations are written in the **user's language** (match the user's prompt; French when the user writes in French).
- Use `GLOSSARY.md` (`Domain Term -> Code Identifier`) consistently so business terms in specs map cleanly to code symbols.

## 2. Laziness Protocol (Minimal Diff)
- Make the smallest, simplest change that fully satisfies the spec and acceptance criteria.
- Do not refactor unrelated code, add speculative abstractions, or invent unrequested features.
- Touch only files scoped to the active slice or change.

## 3. Prove It Works (Hard Verification Gate)
- Never claim a slice, fix, or review passes without executing the real verification commands from `.forge/config.yaml` (tests, typecheck, linter, build, or targeted runtime check).
- Record every verification run in `.forge/changes/<slug>/evidence.md` with: timestamp, scope (`SLICE-XX` / `REVIEW`), exact command, exit code, and concise output snippet.
- If a command fails, do not rationalize it away: diagnose, fix, and re-run until green or until the retry bound is hit.

## 4. TDD Discipline & Escape Hatch
- Default for every behavioral slice and bugfix: **Red -> Green -> Refactor** (write/run failing test first, implement minimal code to pass, refactor cleanly).
- **Escape Hatch**: Pure UI styling, infra/IaC, static config, or throwaway glue with no reasonable unit/integration test seam may skip TDD **only if** explicitly justified in `design.md` *and* paired with an alternative concrete proof in `evidence.md` (smoke test, build/lint output, CLI dry-run, or screenshot/DOM check).

## 5. Bounded Loops (Anti-Infinite-Loop Guardrails)
- **Slice build retries**: Maximum **3 attempts** to turn a slice green. On the 3rd failure, STOP, update `state.yaml`, summarize what was tried and the exact error, and escalate to the user.
- **Review -> Fix iterations**: Maximum **2 iterations** (configurable up to 3 in `.forge/config.yaml`). If issues persist after the max iteration, STOP and escalate to the user.

## 6. Git Guardrails
- Never commit directly to the base branch (`main`/`master` or `base_branch` in `.forge/config.yaml`) during `feature`, `bugfix`, or `migration` playbooks.
- Create one dedicated branch per change (`feat/<slug>`, `fix/<slug>`, `migrate/<slug>`) right after Gate 1 approval.
- Create **one commit per validated slice** during `forge-build`.
- **Archive before PR**: Run `/forge-archive` on the change branch *before* `/forge-pr`, so living spec updates and archival travel in the same PR as the code.
- Never `git push`, `git reset --hard`, or rewrite history without explicit user request.

## 7. Multi-Tool Subagent Fallback
- When the host runtime supports isolated subagents (e.g., `invoke_subagent` in Antigravity, `Agent` tool in Claude Code), run each build slice in a fresh subagent with the Slice Brief and run the dual review in 2 parallel subagents.
- **Degraded sequential mode**: If the host runtime has no subagent tool, execute slices sequentially in the current session, explicitly re-reading only `state.yaml`, `design.md`, `specs/`, and the active slice before each step, and execute Reviewer A then Reviewer B as two distinct sequential passes.
