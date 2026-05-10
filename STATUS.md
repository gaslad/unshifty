# Status — Unshifty

**Last updated:** 2026-05-10 18:18 AEST
**Last session:** Settled the `gaslad` GitHub visibility policy for every public repo and flipped the accidental/high-risk ones private.

## Current state
- Working branch: `repo/github-visibility-review`.
- Repo hygiene: prior dirty handoff edits were checkpointed to `codex/dirty-checkpoint-2026-05-10-1813`; `main` was returned clean before starting this branch.
- Public/private boundary under `gaslad` is now explicit:
  - Keep public: `gaslad/unshifty`, `gaslad/ground-os`
  - Keep private: `gaslad/hyperbot`, `gaslad/markdownToGoogleDocs`, plus the existing 9 private repos
- Live GitHub check now shows 2 public repos and 11 private repos under `gaslad`.
- `gaslad/unshifty` remains intentionally public: release `v0.1` is live, `main` is the default branch, and the README/recent history clearly support public distribution.
- `gaslad/ground-os` remains intentionally public: the repo is a public-facing system/template drop with an onboarding README and a single initial commit that matches the description.
- `gaslad/hyperbot` is now private: it is an active trading-automation repo with tracked operational/reporting artifacts and a public installer/README that pointed at live trading flows.
- `gaslad/markdownToGoogleDocs` is now private: it was an empty dormant repo with no branch content and no evidence of intentional public distribution.

## Recently changed
- Ran `gh repo list gaslad --limit 200 --json name,nameWithOwner,visibility,isPrivate,defaultBranchRef,url` to verify the live account state before and after edits.
- Reviewed the four public repos against README/docs/commit/release signals.
- Executed:
  - `gh repo edit gaslad/hyperbot --visibility private --accept-visibility-change-consequences`
  - `gh repo edit gaslad/markdownToGoogleDocs --visibility private --accept-visibility-change-consequences`
- Updated this repo's handoff files so the visibility policy is recorded as a settled decision, not an open audit.

## Known issues / blockers
- No blocker remains on the repo-visibility audit itself.
- `repo/github-visibility-review` now contains the handoff-file updates from this session and should be committed or merged deliberately.
