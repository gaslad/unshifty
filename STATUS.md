# Status — Unshifty

**Last updated:** 2026-05-20 10:51 AEST
**Last session:** committed the cleanup-UX changes, rebuilt the local app, and found the installed app still performs in-place cleanup instead of showing the preview sheet.

## Current state
- Active branch is `main`.
- Cleanup UX source changes were committed at `4d9cb64`.
- `TeleprompterScriptFormatter.cleanForReading` now strips: bare clock timestamps, agent status banners (`Worked for…`, `Done.`, `Running…`, `Edited N files`, `Created N files…`), commit lines (`Committed: <sha>`, bare hex SHAs), file paths and bare filenames, diff stats (`+71 -21`, `N files changed`), shell-command lines (`cd`, `git`, `npm`, `./`), UI chrome (`Open`, `Undo`, `Review`, `Show N more`, `Document · MD`), YAML frontmatter (validated by key:value heuristic so demo-script `---` scene breaks still survive), fenced code blocks, and expanded metadata keys (`date`, `author`, `tags`, `slug`, `category`, `description`, `name`, `summary`).
- `ScriptEditorView` no longer overwrites the script in place. `Clean-up the script` now opens a `CleanupPreviewSheet` with the cleaned text, a "Show original" toggle, a summary line (`N lines → M lines · N words → M words`), and Apply/Cancel buttons. An alert fires if the script is already prompter-ready.
- A new `Clean with ChatGPT` button copies `TeleprompterScriptFormatter.prompt(for:)` + script to the pasteboard and opens `https://chatgpt.com/` via `NSWorkspace`. A caption appears below the buttons for ~6s: "Prompt + script copied. Paste in ChatGPT with ⌘V."
- The right-click "AI cleanup" submenu in the editor body now exposes both `Clean with ChatGPT` and `Copy cleanup prompt`.
- All 140 tests pass (`swift test`), including 9 new tests covering the new patterns and an end-to-end chat-transcript fixture.
- Installed app at `/Users/gaston/Applications/Unshifty.app` was rebuilt from `4d9cb64`, but the build stamp included `-dirty` because handoff files were still modified.
- Manual smoke found the visible `Clean-up the script` button still rewrites the script in place instead of showing `CleanupPreviewSheet`. Treat the preview-sheet path as not verified in the running bundle.
- LemonSqueezy store approval remains an external launch blocker — store `375001` was `activation_status: in_review`, `test_mode: true`, `live_mode_enabled: false` at the last check on 2026-05-18 20:14 AEST.

## Recently changed
- `Sources/Unshifty/TeleprompterScriptFormatter.swift` adds YAML/code-fence pre-passes, a YAML validator, and detector helpers for bare timestamps, agent banners, commit lines, file paths, diff stats, shell commands, and UI chrome; expands the metadata-key list.
- `Sources/Unshifty/ScriptEditorView.swift` introduces `CleanupPreview` and `CleanupPreviewSheet`, replaces the in-place clean with a sheet presenter, adds the `Clean with ChatGPT` button + inline hint, and wires the `onSendToChatGPT` callback.
- `Sources/Unshifty/ScriptBodyTextEditor.swift` adds the `onSendToChatGPT` parameter and surfaces `Clean with ChatGPT` in the right-click AI submenu.
- `Tests/UnshiftyTests/TeleprompterScriptFormatterTests.swift` adds 9 tests covering each new pattern plus a full agent-transcript fixture.

## Validation
- `swift test` passed: 140/140 tests green.
- `./scripts/build-app.sh --local` passed and installed `/Users/gaston/Applications/Unshifty.app`.
- `/Users/gaston/Projects/_tools/bin/app-build-identity-check --app /Users/gaston/Applications/Unshifty.app --expect-bundle-id com.gaston.unshifty --expect-name Unshifty` passed and reported `main @ 4d9cb64-dirty (2026-05-20 10:30)`.
- Manual smoke launched the installed app and reproduced the in-place cleanup behavior.

## Known issues / blockers
- LemonSqueezy store still in review (external blocker).
- 2026-05-20 smoke failure after commit `4d9cb64`: in installed `/Users/gaston/Applications/Unshifty.app`, clicking `Clean-up the script` still rewrites the editor text in place (observed text changed directly to cleaned output) instead of presenting `CleanupPreviewSheet` with Apply/Cancel. Stop condition hit; no further commits made in this session.
