# Next — Unshifty

**Commit or merge the handoff-only visibility-policy update, then return to normal Unshifty product work.**

**Intelligence:** Low
**Effort:** Low
**Best-fit agent:** Codex or Claude Code — this is a narrow repo-state follow-through, not product implementation.

## Why
The account-level visibility decision is finished. `hyperbot` and `markdownToGoogleDocs` are private, while `unshifty` and `ground-os` remain public by explicit choice. The only remaining work in this repo is to land the handoff-file update cleanly so future sessions do not reopen the same privacy question from stale notes.

## How to start
- Review `git status --short` in `/Users/gaston/Projects/unshifty-app`.
- Commit the handoff-only changes on `repo/github-visibility-review`.
- Merge or cherry-pick that commit wherever you want the durable repo history to live.
- After that, resume the next real Unshifty product task from a clean branch.

## Done when
- The handoff files in `unshifty-app` record the settled GitHub visibility policy with no ambiguity.
- The current branch is either merged or intentionally parked with a clean explanation.
