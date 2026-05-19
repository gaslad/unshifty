# Next — Unshifty

**Rethink and redesign the current right-click/context-menu options across the app.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Claude Code — this needs product judgment, UI inventory, and likely multi-file menu cleanup rather than a mechanical patch.

## Why
Recent development work has made the existing right-click options stale. Before adding more commands, the next session should inventory every context menu, decide which actions still belong there, remove outdated choices, and align the menus with the current Unshifty workflows.

## How to start
- Read `AGENTS.md`, `STATUS.md`, and this file, then run `git status --short`.
- Load the menu/shortcut domain files from `AGENTS.md`: `Sources/Unshifty/TeleprompterCommands.swift`, `GlobalHotkeys.swift`, `RemoteControl.swift`, `MenuBarController.swift`, and `WindowConfigurator.swift`.
- Search for context menu surfaces with `rg -n "contextMenu|ContextMenu|right-click|right click|menu" Sources/Unshifty Tests/UnshiftyTests`.
- Produce a short inventory of current right-click options before editing, then propose the new menu model and implement the agreed cleanup.

## Done when
- Every right-click/context-menu surface has been reviewed against current product behavior.
- Outdated options are removed or replaced with current actions and labels.
- Normal menu/shortcut behavior still works, with `swift test` passing and any visual/menu QA recorded in `STATUS.md`.
