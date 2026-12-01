# Agent instructions

Read [`HANDOFF.md`](HANDOFF.md) first. It records the current commit and versions,
what is verified versus unverified, release blockers, secret locations, build and
test commands, and the next recommended sequence.

Key rules:

- Do not add ads, telemetry, subscriptions, accounts, or feature paywalls.
- Do not rewrite pushed commits or force-push `main`; use feature branches.
- Keep data licenses and attributions intact (`DATA-LICENSES.md`).
- Run the relevant tests and report observed results, not assumptions.
- Sparkle is intentionally **not** a SwiftPM dependency; use
  `tools/ensure_sparkle.sh` (see the handoff).
- Android database schema changes: `docs/ANDROID_DATABASE_MIGRATIONS.md`.
