<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../assets/skiller-logo-dark.svg">
  <img src="../../assets/skiller-logo-light.svg" alt="Skiller" width="160">
</picture>

# Configuration

[← README](../../README.md) · [Getting started](getting-started.md) · [Concepts](concepts.md) · [Playbooks](playbooks.md) · [Skills](skills.md) · **Configuration**

`/skiller-init` writes `.skiller/config.yaml`. Every skill reads it; edit it by hand at any time.

## `config.yaml`

```yaml
version: 1
project: "my-app"
base_branch: "main"
local: false
user_language: "en"

commands:
  test: "npm test"
  lint: "npm run lint"
  typecheck: "npx tsc --noEmit"
  build: ""

limits:
  max_slice_attempts: 3
  max_review_iterations: 2
  quickfix_max_files: 3

github:
  enabled: true
  repo: "owner/my-app"
  issues: true
```

## Keys

| Key | Default | Effect |
| :--- | :--- | :--- |
| `version` | `1` | Config format version. |
| `project` | repository name | Display name. |
| `base_branch` | detected, confirmed at init | Branch changes start from and merge back into. Skiller never commits feature work to it, and `skiller-archive` merges it into the change branch before the PR. |
| `local` | `false` | Local mode: Skiller files stay out of Git (see [Getting started](getting-started.md#5-local-mode)). Omitted counts as `false`. |
| `user_language` | the user's language | Language of dialogue, grill questions and spec prose. Code, identifiers, branches, commits and structural spec keywords stay in English. |
| `commands` | detected from project files | Verification commands used by *Prove It Works* and review: `test`, `lint`, `typecheck`, `build`. Set one to `""` or `null` to skip it cleanly. |
| `limits` | see below | Bounded-loop guardrails. |
| ↳ `max_slice_attempts` | `3` | Attempts to turn a slice green before handing over. |
| ↳ `max_review_iterations` | `2` | Review passes (1 review + 1 fix-and-re-review). Set `3` to allow two fix cycles. |
| ↳ `quickfix_max_files` | `3` | Most files a `quickfix` may touch before it is promoted. |
| `github` | | Optional GitHub integration. |
| ↳ `enabled` | `true` when a GitHub remote is found | Turns on GitHub features. |
| ↳ `repo` | | `owner/name` of the repository. |
| ↳ `issues` | value of `enabled` | Issue sync: `/skiller-spec` opens or updates one issue per change at Gate 1, `/skiller-pr` closes it with `Closes #N`. Defaults to `false` in local mode. |

Fast, targetable commands make the verification loop cheap: prefer a test command that accepts a file or test name, and quiet output (see `STD-15` and `STD-16` below).

## Project layout

```text
<project>/
├── AGENTS.md                  # project rules for every agent
├── CLAUDE.md                  # @AGENTS.md
├── GLOSSARY.md                # domain term → code identifier
├── docs/
│   └── adr/                   # architecture decision records
└── .skiller/
    ├── config.yaml
    ├── design-system.md       # optional, UI projects: /skiller-ui visual contract (adopt | create)
    ├── specs/                 # living specs: source of truth for what is built
    ├── blueprint/             # optional, greenfield: /skiller blueprint
    │   ├── blueprint.md       # nature, Mermaid polygon, domain table
    │   ├── state.yaml
    │   └── domains/<domain>/spec.md
    ├── changes/
    │   └── <slug>/
    │       ├── state.yaml
    │       ├── proposal.md
    │       ├── specs/         # delta specs
    │       ├── design.md
    │       ├── tasks.md
    │       ├── evidence.md
    │       └── report.md      # discovery only
    └── archive/               # YYYY-MM-DD-<slug>/ after archive
```

## `AGENTS.md` and `GLOSSARY.md`

- `AGENTS.md` holds project rules every agent reads: stack, conventions, commands, things never to do. `/skiller-retro` proposes additions here when a change showed a recurring project-specific friction.
- `GLOSSARY.md` maps business terms to code identifiers, so specs written in the domain language map cleanly to symbols. Reviewers check new names against it, and `/skiller-archive` suggests entries when the vocabulary moves.

## Codebase standards

`skills/skiller/references/codebase-standards.md` defines 18 stack-agnostic rules for agent-friendly code. Placement is decided in `design.md`, every slice worker is briefed on them, and Reviewer B applies them to the **changed lines only**. `MUST` and `AVOID` findings block; `SHOULD` findings are advisory.

| Area | Rules |
| :--- | :--- |
| Architecture and locality | `STD-01` colocate by feature · `STD-02` locality over size extremes · `STD-03` separate bulky data from logic · `STD-04` shallow indirection · `STD-05` local duplication over premature coupling |
| Types and contracts | `STD-06` explicit types at public boundaries · `STD-07` no silent type escape · `STD-08` simple, readable types · `STD-09` single source of truth for data contracts |
| Readability and search | `STD-10` domain, grep-friendly names · `STD-11` no implicit magic · `STD-12` uniform conventions · `STD-13` small, pure, isolated functions · `STD-14` avoid comments that restate the code |
| Verification loop | `STD-15` fast, targetable verification commands · `STD-16` concise tool output · `STD-17` isolated, colocated unit tests |
| Repository hygiene | `STD-18` keep noise out of search tools |

## Next

- Start a change: [Getting started](getting-started.md).
- Choose a workflow: [Playbooks](playbooks.md).
- Look up a skill: [Skills](skills.md).
- Vocabulary: [Concepts](concepts.md).
