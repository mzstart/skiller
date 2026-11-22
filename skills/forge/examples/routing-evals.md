# Forge Router Classification Evals

Use these 12 reference prompts to verify that `/forge` routes requests consistently to the right playbook (and respects overrides / resume).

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
