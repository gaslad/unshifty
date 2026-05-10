# Next — Unshifty

**Cut v0.1 — commit the chrome polish, land all uncommitted theme work on `main`, and pick the first share channel.**

**Intelligence:** Medium
**Effort:** Low
**Best-fit agent:** Claude Code — branch-strategy decision + a few git operations + light release-notes drafting; no judgment-heavy implementation, but enough nuance to warrant a collaborator over pure mechanical execution.

## Why
Gatekeeper just passed on a notarized + stapled build (`spctl --assess` returns "accepted, source=Notarized Developer ID" even with a simulated Safari quarantine attribute). Per project memory, this was the **last gap** before the v0.1 share. The launch is no longer blocked by anything technical — only by deciding how/where to share and getting the work merged. Two unmerged branches (`claude/focused-northcutt-63459d` with the preset system + redesign at `03238fb`, and `claude/zealous-antonelli-f59f90` with this session's chrome polish, uncommitted) currently keep `main` behind. Cutting v0.1 means picking a branch strategy, committing the polish, merging to main, tagging, and choosing a share channel — none of which require code, all of which unlock everything downstream (feedback, TestFlight, marketing, etc.).

## How to start
- Read `STATUS.md` to confirm current branch state, dirty files, and what's already been verified.
- `cd /Users/gaston/Projects/unshifty-app/.claude/worktrees/zealous-antonelli-f59f90 && git diff` to review the chrome-polish diff (KeycapButton.swift +14/-3, EdgeChromeOverlay.swift +55/-3). Decide: single commit on this branch, or split into two (icon-tint API + EdgeChromeOverlay wiring).
- Decide branch strategy with the user:
  - **Option A (cleanest history)**: 3 commits on main — preset system, palette redesign, chrome polish. Cherry-pick or rebase.
  - **Option B (single PR)**: Squash everything into one "v0.1 theme system" commit on main.
  - **Option C (current state)**: Keep `03238fb` as-is, add chrome-polish commit on top, merge the whole branch.
- Commit the dirty files (do NOT skip hooks). Suggested message stub: `feat: theme-aware orbital chrome icons + cycle button`.
- Merge to main, tag `v0.1`, push.
- Pick a share channel with the user. Candidates: direct DM zip to friends, GitHub release page, simple landing page on hyperbot-site or similar, TestFlight (not applicable for non-App-Store builds — Developer ID only).
- For the share asset: ditto `~/Applications/Unshifty.app` to a `.zip`, or use the existing `dist/Unshifty.app` (already signed/notarized/stapled).

## Done when
- `main` contains all preset-system + palette-redesign + chrome-polish work; tag `v0.1` exists and points to that commit.
- A share channel is picked AND a v0.1 distributable asset has been published or sent (URL, GitHub release link, or DM thread).
- Working tree clean across both worktrees.
- Project memory updated: `feedback_unshifty` or similar memory notes the v0.1 share has shipped (so future sessions know we're post-launch, not pre-launch).
