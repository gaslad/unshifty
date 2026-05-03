# Rename To Unshifty — Completed

This pre-launch rename has been applied.

## Completed Scope

- Product name: Unshifty.
- Main bundle identifier: `com.gaston.unshifty`.
- SwiftPM package, executable target, test target, source directory, tests directory, app entry point, launcher, icon assets, build script, and user-facing docs use the new product name.
- The resizable circular reading area is now called the Anchor in source identifiers, UI strings, tests, and feature-scoped settings keys.
- Saved scripts now persist under `~/Library/Application Support/Unshifty/scripts.json`.

## Follow-up

Copy any developer-only saved scripts into the new Application Support folder manually if they should be retained. No runtime migration shim was added.
