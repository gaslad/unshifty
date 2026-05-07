# Unshifty Agent Guide

## Project

Unshifty is an active pre-launch native macOS app built with SwiftPM, SwiftUI,
and AppKit.

## Working rules

- Keep changes focused and conservative; the app is visual and pre-launch.
- Treat existing uncommitted work as user-owned.
- Do not launch GUI apps or interact with live app windows unless explicitly
  asked.
- Use `/Users/gaston/Projects/Skills/` as the canonical directory for reusable
  user skills. Do not copy skill files into this repo.

## Validation

- Run `swift test` for non-GUI validation.
- Run `./scripts/build-app.sh` when changing bundle resources, scripts, signing,
  icons, or packaging.
- Use manual visual QA for Anchor geometry, window behavior, and other
  SwiftUI/AppKit rendering changes.
