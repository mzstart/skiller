# Forge Router Classification Evals

Use these 22 reference prompts to verify that `/forge` routes requests consistently to the right playbook (and respects overrides / resume / `--local`).

| # | User Prompt | Expected Playbook | Notes |
| :--- | :--- | :--- | :--- |
| 1 | `/forge` | Resume active change | Reads `.forge/changes/*/state.yaml`; lists options if >1. |
| 2 | `/forge Fix typo in README and bump eslint patch from 9.1.0 to 9.1.1` | `quickfix` | <= 3 files, no breaking/contract change, patch dep bump. |
| 3 | `/forge Update axios from 0.27 to 1.7 across the API client` | `migration` | Major breaking dependency upgrade. |
| 4 | `/forge Export CSV crashes with KeyError when artist_name is null` | `bugfix` | Crash/regression requiring reproduction + root cause first. |
| 5 | `/forge Add multi-currency payout support with EUR/USD conversion` | `feature` | New capability, domain/spec/slices required. |
| 6 | `/forge Replace the old Python v1 report parser with the new Rust parser module while keeping identical JSON output` | `migration` | Legacy-to-modern replacement requiring parity tests. |
| 7 | `/forge Change button padding on SettingsPage.tsx from 12px to 16px` | `quickfix` | Single isolated UI tweak. |
| 8 | `/forge Webhook signature verification silently accepts empty headers in production` | `bugfix` | Security/behavior bug requiring reproduction + regression test. |
| 9 | `/forge Add role-based access control for label admins vs artists` | `feature` | Cross-cutting permissions, delta specs + vertical slices. |
| 10 | `/forge Migrate authentication from Firebase session cookies to OAuth2 PKCE` | `migration` | Legacy auth system replacement with parity/rollout slices. |
| 11 | `/forge feature Fix the invoice rounding rule` | `feature` (explicit override) | User forced `feature` despite bug-like wording; respect override. |
| 12 | `/forge --auto Add a healthcheck /ready endpoint returning DB status` | `feature` (`--auto` mode) | Still stops at Gate 1 (Spec approval), skips Gate 2 after green Review/Verify. |
| 13 | `/forge Split the 1200-line RoyaltyService into calculation and persistence modules without changing behavior` | `refactor` | Behavior-preserving restructuring, same stack. |
| 14 | `/forge Remove the duplicated currency formatting helpers and use a single one everywhere` | `refactor` | Deduplication, outputs must stay identical. |
| 15 | `/forge Should we use BullMQ or a Postgres-based queue for payout jobs? Compare them` | `discovery` | Question to answer, no production code; report + ADR draft. |
| 16 | `/forge How does the legacy invoice export decide the rounding? Document it` | `discovery` | Investigation; may produce a starter spec of current behavior. |
| 17 | `/forge Rename usr variables to user in auth.ts` | `quickfix` | Single file, mechanical rename: too small for `refactor`. |
| 18 | `/forge Rewrite the PHP mail sender as a Bun/TS service with identical emails` | `migration` | New implementation/technology: not a `refactor`. |
| 19 | `/forge New project: a booking platform for music studios, we don't know all the features yet` (empty repo, no `.forge/blueprint/`) | `blueprint` | Greenfield, features not all known: map domains before the first `feature`. |
| 20 | `/forge blueprint Internal tool for royalty statements` | `blueprint` (explicit override) | Respect the override; resumes instead if `.forge/blueprint/state.yaml` has `phase != done`. |
| 21 | `/forge Add cancellation fees to studio bookings` (`.forge/blueprint/` exists, `booking` domain specced) | `feature` | Blueprint already done: the change attaches to the `booking` domain, not a new blueprint. |
| 22 | `/forge --local Export CSV crashes with KeyError when artist_name is null` (no `.forge/config.yaml` yet) | `forge-init --local` -> `bugfix` (`local`) | Forwards `--local` to `forge-init` (`local: true`, `.git/info/exclude`), then routes the task in local mode. |
