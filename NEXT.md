# Next — Unshifty

**Review and land `codex/draggable-red-ring` onto `main`, then rebuild the installed app for the final visual pass.**

**Intelligence:** Low
**Effort:** Low
**Best-fit agent:** Codex — this is a narrow branch landing and validation task.

## Why
The draggable Anchor-ring work and the prior editor/tutorial/fullscreen checkpoint are now stacked together on `codex/draggable-red-ring`, but they are not on `main` yet.

## How to start
- Run `git status --short --branch` and confirm the branch is clean.
- Inspect `git log --oneline --decorate -5` and verify the branch includes:
  `5455310`, `9a9da1b`, and `b08ccd7`.
- Merge or fast-forward the reviewed branch to `main` using the repo's normal clean-branch workflow.
- Run `swift test`.
- Run `./scripts/build-app.sh --local` and open `/Users/gaston/Applications/Unshifty.app`.
- Confirm the installed app still opens fullscreen and the red Anchor ring can be dragged and placed around the screen.

## Done when
- `main` contains the draggable-ring and editor/tutorial/fullscreen changes.
- Validation is recorded in `STATUS.md`.
- `git status --short --branch` is clean.
