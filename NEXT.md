# Next — Unshifty

**Run the installed-app build/open/About verification for the nine-preset `main` commit.**

**Intelligence:** Low
**Effort:** Low
**Best-fit agent:** Codex or human operator with an unrestricted Terminal context.

## Why
The three requested preset colors have been implemented and validated, but the final installed-app closeout could not run inside the sandbox. The build script needs normal local permissions because it writes SwiftPM caches and can sign/notarize/install `~/Applications/Unshifty.app`.

## How to start
- From an unrestricted Terminal context in `/Users/gaston/Projects/unshifty-app`, run `./scripts/build-app.sh`.
- Open `~/Applications/Unshifty.app`.
- Open **Unshifty → About Unshifty** and verify the stamp shows the current clean `main` commit without a `-dirty` suffix.

## Done when
- `./scripts/build-app.sh` passes, the installed app opens, About shows the clean current `main` commit, and `git status --short` is empty.
