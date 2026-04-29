# Next — LookLens Teleprompter

**Refresh `README.md` so the documented script workflow and settings match the current app.**

**Intelligence:** Low
**Effort:** Low

## Why

Claude's settings and Scripts overhaul removed the inline controls-panel script editor, removed the Reading Guide Line settings, and promoted the dedicated Scripts window. The implementation and tests are now current, but `README.md` still describes old UI paths, old settings keys, and the older script-management model.

## How to start

- Read `STATUS.md` for the current UI state and `README.md` for stale sections.
- Update the Scripts section to describe the first-class Scripts window, preview-vs-active behavior, search/sort, import/export/duplicate/delete, and Cmd+1…9 switching.
- Remove or correct references to the old inline "Markdown Script" controls disclosure and `appearance.eyeLineOffset` / `appearance.readingGuideEnabled`.
- Run `swift test` after the doc edit as a quick sanity check.

## Done when

- `README.md` no longer mentions the removed inline script editor or Reading Guide Line settings.
- The script-management docs match the current Scripts window behavior.
- `swift test` still passes.
