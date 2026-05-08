# Status — Unshifty

**Last updated:** 2026-05-08 21:25 AEST
**Last session:** Fixed duplicate Window menu bug, added stamped About panel + canonical install path so stale binaries are no longer indistinguishable from fresh ones.

## Current state
- Active branch: `main` at `ee38339`; repo is `/Users/gaston/Projects/unshifty-app`. Working tree clean.
- `swift test` green: 65 tests, 0 failures (2026-05-08).
- `~/Applications/Unshifty.app` is now the canonical install target. `./scripts/build-app.sh` quits any running instance, builds, signs (if creds set), and `ditto`s into that path. Per-checkout `dist/Unshifty.app` is still produced for signing/notarization but is no longer the launcher target.
- Build is self-identifying: About Unshifty shows `branch @ shorthash (timestamp)` with a `-dirty` suffix when uncommitted changes are in the build. `BuildInfo.swift` is auto-generated at build start and restored to its `dev` placeholder via EXIT trap, so `git status` stays clean and `swift run` keeps working.
- Anchor scroll/rewind geometry remains verified (2026-05-06) per `docs/VIEWPORT_GEOMETRY.md`. Anchor visual layers, fade/optic effects, drag/pinch resize all confirmed.
- Distribution still unsigned: `DEVELOPER_ID_APPLICATION` and `NOTARYTOOL_PROFILE` not configured.

## Recently changed
- `Sources/Unshifty/TeleprompterCommands.swift` — replaced `CommandMenu("Window")` with `CommandGroup(after: .windowArrangement)` to stop SwiftUI rendering two Window menus; replaced `.appInfo` to surface `BuildInfo.version` in the About panel.
- `Sources/Unshifty/BuildInfo.swift` — new file, holds `BuildInfo.version` (placeholder `"dev"` for `swift run`, overwritten at build time).
- `scripts/build-app.sh` — stamps `BuildInfo.swift` from git before `swift build`, restores via EXIT trap, then `ditto`s the bundle to `~/Applications/Unshifty.app` and quits the running app.
- Worktree cleanup: removed `~/.codex/worktrees/87a6/` and `~/.codex/worktrees/b15b/` (detached HEADs whose commits are already on main).

## Known issues / blockers
- **First-run UX is bare.** With no scripts present, the hero is a black void with a faint anchor and no copy or affordance — see `NEXT.md`. The 7-item coachmark modal and invisible chrome compound the problem.
- Distribution remains unsigned until Developer ID + notarytool credentials are configured.
- Older Dock launchers may still point at a per-checkout `dist/Unshifty.app`. Drag `~/Applications/Unshifty.app` into the Dock and remove the stale entry.

## Worktrees and branches
- Active worktrees: `/Users/gaston/Projects/unshifty-app` (main) and `.claude/worktrees/priceless-cray-a642c5` (this session's branch, fully merged into main — safe to remove from outside the worktree).
- Stale Codex worktrees and branches (`add-agents-md`, `docs-geometry-solved`, `tribal-ux`, plus 5 detached/orphan worktree directories under `~/.codex/worktrees/`) were pruned on 2026-05-08 after confirming their content was fully superseded by main.
