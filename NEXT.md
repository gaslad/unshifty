# Next — Unshifty

**Add an Opacity button opposite the Themes button so background opacity can be adjusted in 10% increments.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Codex — the task is a scoped SwiftUI/AppKit UI implementation with clear behavior and validation needs.

## Why
The app already has a Themes control in the chrome. The next product improvement is to add a matching Opacity control on the opposite side so the user can adjust background opacity quickly without digging through deeper settings. The control should change opacity in 10% increments and update the relevant appearance state consistently.

## How to start
- Read `AGENTS.md`, `STATUS.md`, `DESIGN.md`, and the UI files around the current Themes button.
- Locate the existing Themes button implementation with `rg "Themes|Theme"` in `Sources/Unshifty/`.
- Add an opposite-side Opacity button/control that changes background opacity in 10% increments and keeps text readable.
- Run the focused relevant tests, then `swift test`; perform manual visual QA via a rebuilt installed app.

## Done when
- The new Opacity control appears opposite the Themes button and can adjust background opacity in 10% steps.
- The opacity change is persisted or reset according to the app's existing appearance-state conventions.
- Tests pass, the installed app is rebuilt/opened for review, About shows the current clean commit, and git status is clean.
