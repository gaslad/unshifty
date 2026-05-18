# Status — Unshifty

**Last updated:** 2026-05-18 22:01 AEST
**Last session:** updated the editor cleanup/save flow and made the installed app enter true macOS fullscreen on launch.

## Current state
- Active branch is `codex/default-transcript`.
- The worktree has uncommitted changes in `README.md`, `NEXT.md`, `STATUS.md`,
  `Sources/Unshifty/ScriptEditorView.swift`,
  `Sources/Unshifty/ScriptLibrary.swift`,
  `Sources/Unshifty/TeleprompterViewport.swift`,
  `Sources/Unshifty/WindowConfigurator.swift`,
  `Tests/UnshiftyTests/ScriptLibraryTests.swift`, and `_ACTIVITY.log`.
- The default tutorial script is titled `Unshifty Tutorial Transcript`.
- The first lines are clean reading copy: `Welcome to Unshifty.`,
  `Double-click this text to edit it.`, then the cleanup-button instruction.
- The tutorial now names the cleanup action `Clean-up the script` everywhere it
  appears in the seeded script.
- The seeded cleanup demo is intentionally transcript-like: metadata,
  timestamps, `VO:` labels, Markdown, symbols, and bracketed production notes
  clean into plain reading copy.

## Recently changed
- `Sources/Unshifty/ScriptEditorView.swift` renames the dedicated editor cleanup
  action to `Clean-up the script`, adds a padded footer `Save` button, persists
  the selected script through the existing library save path, and dismisses the
  editor window back to reader mode.
- `Sources/Unshifty/TeleprompterViewport.swift` renames the inline editor cleanup
  button to `Clean-up the script` and adds an inline `Save` button that saves
  the current script and exits inline editing.
- `Sources/Unshifty/WindowConfigurator.swift` now requests initial fullscreen
  once after launch while preserving the existing overlay-window behavior.
- `Sources/Unshifty/ScriptLibrary.swift`, `README.md`, and
  `Tests/UnshiftyTests/ScriptLibraryTests.swift` were updated to match the new
  cleanup label and current tutorial copy.

## Validation
- `swift test --filter testDemoScriptOnboardsThroughEditorCleanupAndPlayback`
  passed.
- `swift test` passed with 121/121 tests green.
- `./scripts/build-app.sh --local` completed and installed
  `/Users/gaston/Applications/Unshifty.app`.
- Installed app runtime QA confirmed the Scripts editor shows
  `Clean-up the script` and a visible footer `Save` button with spacing.
- Clicking the Scripts editor `Save` button closed the editor window and
  returned focus to the reader app.
- Installed app relaunch verified true macOS fullscreen via accessibility:
  window position `0, 33`, size `1728, 1084`, `AXFullScreen=true`.

## Known issues / blockers
- LemonSqueezy store approval remains an external launch blocker from the prior
  session: store `375001` was still `activation_status: in_review`,
  `test_mode: true`, and `live_mode_enabled: false` at the last check on
  2026-05-18 20:14 AEST.
