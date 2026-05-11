# Next — Unshifty

No implementation task is currently queued. Wait for a fresh brief.

## Last closeout
- Moved the top-right inline editor **Clean** button 50pt farther right and changed its label to a dark theme token for contrast.
- Validation passed: full `swift test` with 117 tests.
- Refined the top-right inline editor **Clean** button to follow `DESIGN.md`: text-only primary button, 40px height, rounded-md, theme-token hover/pressed states, and visible press compression.
- Added a short reduced-motion-aware scan overlay across the inline editor while cleanup runs.
- Rebuilt and reinstalled `/Users/gaston/Applications/Unshifty.app` with the refined inline cleanup control.
- Added a top-right **Clean** button to the inline script editor opened by double-clicking the active script inside the main anchor.
- Rebuilt and reinstalled `/Users/gaston/Applications/Unshifty.app` with the inline cleanup control.
- Improved long-transcript cleanup so timestamps, `Video:` / `Source:` metadata, and chunked transcript lines are reformatted into sentence-ready teleprompter copy.
- Rebuilt and reinstalled `/Users/gaston/Applications/Unshifty.app` with the improved transcript formatter.
- Moved the script cleanup actions into visible buttons above the Scripts editor body.
- Rebuilt and reinstalled `/Users/gaston/Applications/Unshifty.app` with the visible cleanup controls.
- Moved the Unshifty signing env-vault schema into `.codex/env-vault/unshifty-signing.json` and removed the misplaced `_tools` copy.
- Added right-click script editor cleanup actions: local **Clean for Teleprompter Reading** and **Copy AI Cleanup Prompt**.
- Added `TeleprompterScriptFormatter` with a brand-agnostic universal cleanup prompt and deterministic local cleanup rules.
- Intelligence: Medium
- Effort: Medium
