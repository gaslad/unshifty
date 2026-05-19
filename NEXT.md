# Next — Unshifty

**Review the checkpointed context-menu branch and decide whether to merge it or leave it parked.**

**Intelligence:** Medium
**Effort:** Low
**Best-fit agent:** Any

## Why
Before the Settings-tabs task started, the worktree contained 16 dirty paths from
the prior context-menu/control-fix work. Those changes were checkpointed safely
to `codex/dirty-checkpoint-2026-05-19-1210` before starting from clean `main`.
Current `main` and the installed app include the expanded Settings tabs and
settings controls but not that checkpointed context-menu work.

## How to start
- Read `AGENTS.md`, `STATUS.md`, and this file, then run `git status --short`.
- Inspect `codex/dirty-checkpoint-2026-05-19-1210` with `git diff main...codex/dirty-checkpoint-2026-05-19-1210 --stat` and targeted diffs only.
- Decide whether the checkpoint branch should be merged into `main`, kept parked for human QA, or replaced by a narrower follow-up task.

## Done when
- The checkpoint branch has an explicit disposition: merged and validated, or intentionally left parked with the reason recorded in `STATUS.md`.
- If merged, `swift test`, `git diff --check`, `./scripts/build-app.sh --local`, installed-app identity check, and relevant visual/menu QA are recorded.
