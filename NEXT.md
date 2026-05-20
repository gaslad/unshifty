# Next — Unshifty

**Fix the Clean-up button so the installed app opens the preview sheet instead of rewriting text in place.**

**Intelligence:** Low
**Effort:** Low
**Best-fit agent:** Codex — narrow SwiftUI/AppKit wiring debug plus installed-app smoke validation.

## Why
Cleanup UX source changes were committed at `4d9cb64` and the local app was rebuilt, but manual smoke showed `Clean-up the script` still changes the editor contents immediately. The preview sheet, Apply, and Cancel behavior are not yet verified in the running app.

## How to start
- Read `Sources/Unshifty/ScriptEditorView.swift` and `Sources/Unshifty/ScriptBodyTextEditor.swift` around the Clean-up button and context-menu wiring.
- Reproduce with the installed app after each fix; do not trust source inspection alone.
- Check whether the button is still bound to an old path, whether sheet presentation is blocked by the custom AppKit editor/reader state, or whether the smoke clicked a stale overlay/control.

## Done when
- `git status --short` is clean on `main`.
- Installed bundle reports a fresh non-dirty build stamp via `app-build-identity-check`.
- Manual smoke confirms: Clean-up opens preview sheet, Cancel leaves text unchanged, Apply replaces text, undo still works, and Clean with ChatGPT copies prompt+script and shows the inline hint.
