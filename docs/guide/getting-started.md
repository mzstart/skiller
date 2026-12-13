<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../assets/skiller-logo-dark.svg">
  <img src="../../assets/skiller-logo-light.svg" alt="Skiller" width="160">
</picture>

# Getting started

[← README](../../README.md) · **Getting started** · [Concepts](concepts.md) · [Playbooks](playbooks.md) · [Skills](skills.md) · [Configuration](configuration.md)

This page takes you from a fresh clone to your first archived change.

## 1. Install the skills

Skiller is a set of folders under `skills/`, each with a `SKILL.md`. The install scripts link them into the directories your agents scan, so a `git pull` updates every tool at once.

```bash
git clone https://github.com/mzstart/skiller.git
cd skiller
./install.sh                # links skiller* into ~/.agents/skills, ~/.claude/skills, ~/.gemini/config/skills
./install.sh --gemini-cli   # also links ~/.gemini/skills (Gemini CLI)
./install.sh --uninstall    # removes the links
```

| Target | Read by |
| :--- | :--- |
| `~/.agents/skills/` | Cross-tool standard location |
| `~/.claude/skills/` | Claude Code |
| `~/.gemini/config/skills/` | Antigravity (global discovery) |
| `~/.gemini/skills/` | Gemini CLI (with `--gemini-cli`, or when the folder already exists) |

### Windows

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1              # same targets under %USERPROFILE%
powershell -ExecutionPolicy Bypass -File .\install.ps1 -GeminiCli   # also ~\.gemini\skills
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall
```

The script uses directory junctions, which need neither admin rights nor Developer Mode. Keep the repository on a local NTFS drive: junctions do not work with network shares.

## 2. Initialize a project

Open your agent in the project and run:

```text
/skiller-init
```

`skiller-init` detects the stack, the base branch, your language, the GitHub remote and the real verification commands (from `package.json`, `Cargo.toml`, `pyproject.toml`, `Makefile`...), then stops so you can confirm or correct them. It never overwrites an existing file. On a brownfield repository it does not write specs for the existing code: living specs grow change by change. It then writes:

- `.skiller/config.yaml`: base branch, language, verification commands, limits (see [Configuration](configuration.md)).
- `AGENTS.md`: project rules every agent reads, plus a `CLAUDE.md` containing `@AGENTS.md` so Claude Code picks it up.
- `GLOSSARY.md`: domain term → code identifier.
- `docs/adr/`: architecture decision records.

Before finishing, it runs the configured verification commands once and rejects a vacuous pass (a test command that runs zero tests). On a greenfield repository it suggests `/skiller blueprint` as the next step.

You can skip this step: `/skiller <task>` runs `skiller-init` first when `.skiller/config.yaml` is missing.

## 3. Run your first change

```text
/skiller add a CSV export button to the reports page
```

What happens, in order:

1. **Route.** The router announces the playbook (`feature` here) and the mode (`interactive` or `--auto`, plus `local`). Override it with `/skiller bugfix ...` if it guessed wrong.
2. **Explore.** Read-only tracing of the affected code, the glossary, existing specs and ADRs.
3. **Grill.** A short draft of what Skiller understood, each point tagged with its source (`request`, `found in path:line`, `assumption`), then a few trade-off questions. Answer `ok` to accept every recommendation.
4. **Spec.** Skiller writes `.skiller/changes/<slug>/`: `proposal.md`, delta `specs/`, `design.md`, `tasks.md`, `state.yaml`, `evidence.md`.
5. **🛑 Gate 1.** You approve the spec and the slices. Skiller creates `feat/<slug>` and commits the spec.
6. **Build.** One vertical slice at a time: failing test, minimal code, verification logged in `evidence.md`, one commit.
7. **Review.** Two read-only reviewers (spec compliance, code standards), a bounded fix loop, a full verification run.
8. **🛑 Gate 2.** You approve the result.
9. **Archive.** Delta specs merge into `.skiller/specs/`, the change folder moves to `.skiller/archive/`.
10. **PR.** A scannable title and body. Skiller pushes or opens the PR only if you ask.

## 4. Resume later

Sessions end; changes do not. Run `/skiller` with no argument:

- one active change: Skiller summarizes `slug`, `playbook`, `phase`, `current_slice`, gates and elapsed time against the timebox, checks out the change branch, and continues;
- several active changes: it lists them and asks which one;
- none: it asks what you want to build.

Everything it needs is on disk in `state.yaml`, so a different agent or tool can pick up where the last one stopped.

## 5. Local mode

To try Skiller in a shared repository without committing any of its files:

```text
/skiller --local <task>      # initialize in local mode, then run the task
/skiller-init --local        # or initialize first
```

Local mode sets `local: true` and appends every untracked Skiller path (`/.skiller/`, `/AGENTS.md`, `/CLAUDE.md`, `/GLOSSARY.md`, `/docs/adr/`) to `$(git rev-parse --git-common-dir)/info/exclude`, which is never versioned and is shared by all worktrees. Already-tracked `AGENTS.md` or `CLAUDE.md` files are left alone, and `github.issues` defaults to `false`.

From then on:

- **Gate 1** skips the spec commit and may stay on an existing dedicated branch.
- **Build and review** commit only code and test files, never `.skiller/`.
- **Archive** uses `mv` instead of `git mv` and skips its commit.
- **Discovery, blueprint and retro** keep their artifacts local, with no Skiller-only commits or PRs.

To stop, remove the Skiller lines from the exclude file and delete the local Skiller files.

## Next

- Understand the vocabulary: [Concepts](concepts.md).
- Pick the right workflow: [Playbooks](playbooks.md).
