# Skiller Router Classification Evals

Use these 22 reference prompts to verify that `/skiller` routes requests consistently to the right playbook (and respects overrides / resume / `--local`).

| # | User Prompt | Expected Playbook | Notes |
| :--- | :--- | :--- | :--- |
| 1 | `/skiller` | Resume active change | Reads `.skiller/changes/*/state.yaml`; lists options if >1. |
| 2 | `/skiller Fix typo in README and bump eslint patch from 9.1.0 to 9.1.1` | `quickfix` | <= 3 files, no breaking/contract change, patch dep bump. |
| 3 | `/skiller Update axios from 0.27 to 1.7 across the API client` | `migration` | Major breaking dependency upgrade. |
| 4 | `/skiller Export CSV crashes with KeyError when artist_name is null` | `bugfix` | Crash/regression requiring reproduction + root cause first. |
| 5 | `/skiller Add multi-currency payout support with EUR/USD conversion` | `feature` | New capability, domain/spec/slices required. |
| 6 | `/skiller Replace the old Python v1 report parser with the new Rust parser module while keeping identical JSON output` | `migration` | Legacy-to-modern replacement requiring parity tests. |
| 7 | `/skiller Change button padding on SettingsPage.tsx from 12px to 16px` | `quickfix` | Single isolated UI tweak. |
| 8 | `/skiller Webhook signature verification silently accepts empty headers in production` | `bugfix` | Security/behavior bug requiring reproduction + regression test. |
| 9 | `/skiller Add role-based access control for label admins vs artists` | `feature` | Cross-cutting permissions, delta specs + vertical slices. |
| 10 | `/skiller Migrate authentication from Firebase session cookies to OAuth2 PKCE` | `migration` | Legacy auth system replacement with parity/rollout slices. |
| 11 | `/skiller feature Fix the invoice rounding rule` | `feature` (explicit override) | User forced `feature` despite bug-like wording; respect override. |
| 12 | `/skiller --auto Add a healthcheck /ready endpoint returning DB status` | `feature` (`--auto` mode) | Still stops at Gate 1 (Spec approval), skips Gate 2 after green Review/Verify. |
| 13 | `/skiller Split the 1200-line RoyaltyService into calculation and persistence modules without changing behavior` | `refactor` | Behavior-preserving restructuring, same stack. |
| 14 | `/skiller Remove the duplicated currency formatting helpers and use a single one everywhere` | `refactor` | Deduplication, outputs must stay identical. |
| 15 | `/skiller Should we use BullMQ or a Postgres-based queue for payout jobs? Compare them` | `discovery` | Question to answer, no production code; report + ADR draft. |
| 16 | `/skiller How does the legacy invoice export decide the rounding? Document it` | `discovery` | Investigation; may produce a starter spec of current behavior. |
| 17 | `/skiller Rename usr variables to user in auth.ts` | `quickfix` | Single file, mechanical rename: too small for `refactor`. |
| 18 | `/skiller Rewrite the PHP mail sender as a Bun/TS service with identical emails` | `migration` | New implementation/technology: not a `refactor`. |
| 19 | `/skiller New project: a booking platform for music studios, we don't know all the features yet` (empty repo, no `.skiller/blueprint/`) | `blueprint` | Greenfield, features not all known: map domains before the first `feature`. |
| 20 | `/skiller blueprint Internal tool for royalty statements` | `blueprint` (explicit override) | Respect the override; resumes instead if `.skiller/blueprint/state.yaml` has `phase != done`. |
| 21 | `/skiller Add cancellation fees to studio bookings` (`.skiller/blueprint/` exists, `booking` domain specced) | `feature` | Blueprint already done: the change attaches to the `booking` domain, not a new blueprint. |
| 22 | `/skiller --local Export CSV crashes with KeyError when artist_name is null` (no `.skiller/config.yaml` yet) | `skiller-init --local` -> `bugfix` (`local`) | Forwards `--local` to `skiller-init` (`local: true`, `.git/info/exclude`), then routes the task in local mode. |
