# Codebase Standards

Rules that keep the code produced under Skiller easy for humans and agents to read, search, and modify. This file is the **single source** of these rules: other skills cite `STD-NN` IDs and this path, never copy the text.

## Scope
- Apply only to lines **added or modified** by the current change (the diff against `base_branch`). Pre-existing violations are never a finding and never fixed in passing (Laziness Protocol, `skiller-core.md` Section 3); cleaning them up is a dedicated `/skiller refactor`.
- Code **moved unchanged** (e.g., a `refactor` extraction) is not new code: judge only the target structure, not the moved content.
- Rules are stack-agnostic; examples are illustrative.

## Severity
- **`MUST`** / **`AVOID`** violation -> **blocker**: it enters the bounded review fix loop.
- **`SHOULD`** violation -> **advisory**: listed in the review summary, never triggers a fix iteration.
- **Applied at** values: `design` (decided in `design.md`), `review` (checked on the diff by Reviewer B), `reference` (guidance only, no skill checks it). Every `MUST`/`AVOID` rule checked in review also binds the build worker.

| ID | Level | Rule | Applied at |
| :--- | :--- | :--- | :--- |
| STD-01 | MUST | Colocate by feature | design, review |
| STD-02 | MUST | Locality over size extremes | review |
| STD-03 | MUST | Separate bulky data from logic | design, review |
| STD-04 | SHOULD | Shallow indirection | review |
| STD-05 | SHOULD | Local duplication over premature coupling | review |
| STD-06 | MUST | Explicit types at public boundaries | review |
| STD-07 | MUST | No silent type escape | review |
| STD-08 | SHOULD | Simple, readable types | review |
| STD-09 | SHOULD | Single source of truth for data contracts | design, review |
| STD-10 | MUST | Domain, grep-friendly names | review |
| STD-11 | MUST | No implicit magic | review |
| STD-12 | SHOULD | Uniform conventions | review |
| STD-13 | SHOULD | Small, pure, isolated functions | review |
| STD-14 | AVOID | Comments that restate the code | review |
| STD-15 | MUST | Fast, targetable verification commands | reference |
| STD-16 | MUST | Concise tool output | reference |
| STD-17 | MUST | Isolated, colocated unit tests | review |
| STD-18 | MUST | Keep noise out of search tools | review |

## 1. Architecture & Locality

### STD-01 [MUST] Colocate by feature
- **Rule**: Logic, types, schemas, and tests that change together live in the same feature folder (vertical slice), not spread across technical layers (`controllers/`, `services/`, `types/`, `tests/`).
- **Check**: a standard change to one feature touches mostly one folder. If `design.md` spreads it over several technical folders, it states why in one line.
- **Applied at**: design, review

### STD-02 [MUST] Locality over size extremes
- **Rule**: Avoid both multi-responsibility monolith files and scatter into micro-files that force multi-hop reading.
- **Check**: each new or modified file holds one coherent functional unit; a file is split only when it mixes independent responsibilities.
- **Applied at**: review

### STD-03 [MUST] Separate bulky data from logic
- **Rule**: Fixtures, large JSON objects, dictionaries, snapshots, long prompts, and static data go in dedicated files.
- **Check**: no business-logic file gains a static data block longer than ~50 lines.
- **Applied at**: design, review

### STD-04 [SHOULD] Shallow indirection
- **Rule**: Keep call chains flat and direct; no pass-through wrappers, no barrel-file chains (an `index.ts` re-exporting another `index.ts`).
- **Check**: following a main flow crosses at most 2-3 file levels.
- **Applied at**: review

### STD-05 [SHOULD] Local duplication over premature coupling
- **Rule**: Share code only when its contract is stable and truly shared; extends the Laziness Protocol's ban on speculative abstractions.
- **Check**: changing one feature's behavior does not require reading or retesting unrelated features.
- **Applied at**: review

## 2. Types & Explicit Contracts

### STD-06 [MUST] Explicit types at public boundaries
- **Rule**: In typed or type-annotated code, exported functions, endpoints, events, and shared data structures declare explicit input/output types checked statically.
- **Check**: when the language has static types or `commands.typecheck` is configured, every exported symbol added in the diff has an explicit signature and `commands.typecheck` passes (already part of *Prove It Works*). Untyped code (plain JS, shell, Python without annotations and no typecheck) is out of scope.
- **Applied at**: review

### STD-07 [MUST] No silent type escape
- **Rule**: No `any`, `@ts-ignore`, `# type: ignore`, unchecked casts, or equivalent escape hatches without an inline comment stating why.
- **Check**: every escape hatch added in the diff carries its justification on the same or previous line.
- **Applied at**: review

### STD-08 [SHOULD] Simple, readable types
- **Rule**: Prefer flat structures, discriminated unions, and plain interfaces over deeply nested conditional or generic types.
- **Check**: a type is understandable without mentally executing a type-level program.
- **Applied at**: review

### STD-09 [SHOULD] Single source of truth for data contracts
- **Rule**: Shared schemas (Zod, Pydantic, OpenAPI, Protobuf, SQL migrations) are defined once and types are derived from them, not duplicated.
- **Check**: `design.md` names the source of truth for any shared contract; the diff adds no hand-written copy of a type derivable from it.
- **Applied at**: design, review

## 3. Readability, Search & Modifiability

### STD-10 [MUST] Domain, grep-friendly names
- **Rule**: Exported symbols use explicit domain names (from `GLOSSARY.md` when the term exists), never generic ones (`process`, `handle`, `data`, `utils`, `helper`, `manager`).
- **Check**: searching the name of a key operation returns mainly its real definition and call sites, not unrelated hits.
- **Applied at**: review

### STD-11 [MUST] No implicit magic
- **Rule**: No hidden metaprogramming, untraceable dynamic registration, monkey-patching, or implicit global side effects.
- **Check**: a module's dependencies and wiring are visible by statically reading its imports and calls.
- **Applied at**: review

### STD-12 [SHOULD] Uniform conventions
- **Rule**: One pattern per concern across the repository (error handling, validation, HTTP client, test layout).
- **Check**: new code follows the pattern of an existing neighboring module for the same concern; reading one module is enough to know how to write another.
- **Applied at**: review

### STD-13 [SHOULD] Small, pure, isolated functions
- **Rule**: Separate pure logic from I/O (network, database, filesystem) so edits stay short and testable in isolation; complements the Test Seams of `design.md`.
- **Check**: new decision logic is testable without mocking I/O.
- **Applied at**: review

### STD-14 [AVOID] Comments that restate the code
- **Rule**: Do not paraphrase code in comments; keep short comments for business invariants, non-obvious pitfalls, or external constraints (the "why").
- **Check**: no comment added in the diff only restates what the next line does.
- **Applied at**: review

## 4. Verification Loop & Output Noise

### STD-15 [MUST] Fast, targetable verification commands
- **Rule**: The repository exposes distinct, fast commands for typecheck, lint/format, and unit tests on a single file or module (see `commands` in `.skiller/config.yaml`).
- **Check**: typecheck + lint + one targeted test runs in seconds (ideally < 5 s on a module).
- **Applied at**: reference

### STD-16 [MUST] Concise tool output
- **Rule**: Tests and tools default to concise output (e.g., `pytest -q --tb=short`, a minimal JS/TS reporter) with DEBUG logs off during tests.
- **Check**: a passing test prints a few lines; a failure shows file, line, and cause without hundreds of stack-trace lines.
- **Applied at**: reference

### STD-17 [MUST] Isolated, colocated unit tests
- **Rule**: Each testable module has unit tests next to it that run without heavy infrastructure (database, external network); integration tests are explicitly separated.
- **Check**: new unit tests in the diff live beside their module and need no external service; tests that do are in a clearly named integration location. If the repository's established layout is a parallel test tree (`tests/`, `src/test/`, `spec/`), new tests follow that layout instead (STD-12) and are not a finding.
- **Applied at**: review

## 5. Repository Hygiene

### STD-18 [MUST] Keep noise out of search tools
- **Rule**: Generated code, builds, bundles, heavy snapshots, and exports live in dedicated, clearly named folders (`generated/`, `dist/`, ...) excluded from search: uncommitted build output by `.gitignore`, committed generated code or snapshots by `.ignore` (honored by ripgrep).
- **Check**: if the diff adds generated files or build artifacts, read `.gitignore` and `.ignore` and confirm none of them is searchable from the repository root.
- **Applied at**: review
