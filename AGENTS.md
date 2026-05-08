# Unshifty Agent Guide

## Project

Unshifty is an active pre-launch native macOS app built with SwiftPM, SwiftUI,
and AppKit.

## Working rules

- Keep changes focused and conservative; the app is visual and pre-launch.
- Treat existing uncommitted work as user-owned.
- Do not launch GUI apps or interact with live app windows unless explicitly
  asked, or as a side effect of running `./scripts/build-app.sh` (the script
  quits any running Unshifty instance and `ditto`s into
  `~/Applications/Unshifty.app`).
- Use `/Users/gaston/Projects/Skills/` as the canonical directory for reusable
  user skills. Do not copy skill files into this repo.
- Retire worktrees same-session once their branch is merged. Run
  `./scripts/prune-worktrees.sh` (dry-run) to audit, then `--apply` to remove
  the worktrees classified `SAFE`. WIP and UNMERGED worktrees are left for
  human review. Don't accumulate worktrees across sessions — they encode
  stale state.

## Validation

- Run `swift test` for non-GUI validation.
- Run `./scripts/build-app.sh` when changing bundle resources, scripts, signing,
  icons, or packaging.
- Use manual visual QA for Anchor geometry, window behavior, and other
  SwiftUI/AppKit rendering changes.
- Verify which build is running by opening **Unshifty → About Unshifty**.
  The About panel shows `branch @ shorthash (timestamp)` (with a `-dirty`
  suffix when uncommitted changes were in the build). If it shows `dev`,
  you launched a stale or unstamped binary — rebuild via
  `./scripts/build-app.sh` before drawing conclusions from the running app.
