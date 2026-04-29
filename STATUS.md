# Status — LookLens Teleprompter

**Last updated:** 2026-04-29 14:30
**Last session:** Completed the `ScriptLibrary` persistence testability task from `NEXT.md`.

## Current state

- Swift Package executable, macOS 14+, arm64 native.
- `swift test` is clean: 31/31 tests passing.
- `ScriptLibrary` can now be initialized with an injected scripts JSON URL for isolated tests while `ScriptLibrary()` still uses the real Application Support path.
- The Scripts editor remains the first-class script-management surface; empty libraries stay empty instead of auto-seeding a Demo Script.

## Recently changed

- `Sources/LookLensTeleprompter/ScriptLibrary.swift` — `init(scriptsURL: URL? = nil)` added, preserving the default app initializer.
- `Tests/LookLensTeleprompterTests/ScriptLibraryTests.swift` — new regression suite for `updateScript`, `duplicateScript`, `deleteScript`, `selectScript`, `importMarkdown`, and persistence round trip.
- `.task-scoper-map.md` — refreshed to include script storage/editor and tests.

## Known issues / blockers

- README is now stale around script management and removed Reading Guide Line settings; see `NEXT.md`.
- Manual UX verification is still needed for hover timing, `DisclosureGroup` animation, `.searchable` sidebar rendering, preview-vs-active flow, and Cmd+1…9 shortcut conflicts.
- `Appearance.estimatedLineHeight` still ignores text wrapping, so heading nav and progress can drift on long-form scripts.
