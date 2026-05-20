# Status — Unshifty

**Last updated:** 2026-05-20 11:00 AEST
**Last session:** fixed the remaining Clean-up UX path, preserved undo after Apply, rebuilt the local app, and smoke-verified the installed bundle.

## Current state
- Active branch is `main`.
- Cleanup UX source changes were committed at `4d9cb64`, followed by inline-preview fix `b0b82fa` and cleanup-undo fix `a879d0f`.
- `TeleprompterScriptFormatter.cleanForReading` now strips: bare clock timestamps, agent status banners (`Worked for…`, `Done.`, `Running…`, `Edited N files`, `Created N files…`), commit lines (`Committed: <sha>`, bare hex SHAs), file paths and bare filenames, diff stats (`+71 -21`, `N files changed`), shell-command lines (`cd`, `git`, `npm`, `./`), UI chrome (`Open`, `Undo`, `Review`, `Show N more`, `Document · MD`), YAML frontmatter (validated by key:value heuristic so demo-script `---` scene breaks still survive), fenced code blocks, and expanded metadata keys (`date`, `author`, `tags`, `slug`, `category`, `description`, `name`, `summary`).
- `ScriptEditorView` and the inline Anchor editor no longer overwrite the script in place. `Clean-up the script` now opens a `CleanupPreviewSheet` with the cleaned text, a "Show original" toggle, a summary line (`N lines → M lines · N words → M words`), and Apply/Cancel buttons. An alert fires in the Scripts editor if the script is already prompter-ready.
- A new `Clean with ChatGPT` button copies `TeleprompterScriptFormatter.prompt(for:)` + script to the pasteboard and opens `https://chatgpt.com/` via `NSWorkspace`. A caption appears below the buttons for ~6s: "Prompt + script copied. Paste in ChatGPT with ⌘V."
- The right-click "AI cleanup" submenu in the editor body now exposes both `Clean with ChatGPT` and `Copy cleanup prompt`.
- Applying cleaned text registers a whole-text undo in both AppKit-backed editor components, so Cmd-Z restores the pre-cleanup script.
- All 140 tests pass (`swift test`), including 9 new tests covering the new patterns and an end-to-end chat-transcript fixture.
- Installed app at `/Users/gaston/Applications/Unshifty.app` was rebuilt from clean `main` with build stamp `main @ a879d0f (2026-05-20 10:58)`.
- Manual smoke verified the installed app opens the preview sheet, Cancel leaves text unchanged, Apply replaces the script, Cmd-Z restores the original script, and Clean with ChatGPT copies the prompt+script and opens `https://chatgpt.com/`.
- LemonSqueezy store approval remains an external launch blocker — store `375001` was `activation_status: in_review`, `test_mode: true`, `live_mode_enabled: false` at the last check on 2026-05-18 20:14 AEST.

## Recently changed
- `Sources/Unshifty/TeleprompterScriptFormatter.swift` adds YAML/code-fence pre-passes, a YAML validator, and detector helpers for bare timestamps, agent banners, commit lines, file paths, diff stats, shell commands, and UI chrome; expands the metadata-key list.
- `Sources/Unshifty/ScriptEditorView.swift` introduces `CleanupPreview` and `CleanupPreviewSheet`, replaces the in-place clean with a sheet presenter, adds the `Clean with ChatGPT` button + inline hint, and wires the `onSendToChatGPT` callback.
- `Sources/Unshifty/ScriptBodyTextEditor.swift` adds the `onSendToChatGPT` parameter and surfaces `Clean with ChatGPT` in the right-click AI submenu.
- `Sources/Unshifty/TeleprompterViewport.swift` now routes the inline Anchor Clean-up button through `CleanupPreviewSheet` instead of mutating immediately.
- `Sources/Unshifty/InlineAnchorTextEditor.swift` and `Sources/Unshifty/ScriptBodyTextEditor.swift` register undo for cleanup apply updates that arrive through SwiftUI bindings.
- `Tests/UnshiftyTests/TeleprompterScriptFormatterTests.swift` adds 9 tests covering each new pattern plus a full agent-transcript fixture.

## Validation
- `swift test` passed: 140/140 tests green.
- `./scripts/build-app.sh --local` passed and installed `/Users/gaston/Applications/Unshifty.app`.
- `/Users/gaston/Projects/_tools/bin/app-build-identity-check --app /Users/gaston/Applications/Unshifty.app --expect-bundle-id com.gaston.unshifty --expect-name Unshifty` passed and reported `main @ a879d0f (2026-05-20 10:58)`.
- Manual smoke launched the installed app and verified preview sheet, Apply, Cancel, Cmd-Z undo, ChatGPT caption, clipboard prompt contents, and Brave active tab URL `https://chatgpt.com/`.

## Known issues / blockers
- LemonSqueezy store still in review (external blocker).
