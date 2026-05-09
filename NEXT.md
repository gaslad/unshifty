# Next — Unshifty

**Visual-QA the anchor chrome implementation in `~/Applications/Unshifty.app`, then merge `claude/heuristic-swirles-5a22ba` into main.**

**Intelligence:** Low
**Effort:** Low
**Best-fit agent:** Claude Code — the QA itself is human-eyes work, but Claude Code can run the build, the merge, the worktree prune, and any small fix-ups the QA surfaces.

## Why
The anchor chrome handoff (12 items from `docs/anchor-buttons-uxui-handoff.md`) is implemented and committed on `claude/heuristic-swirles-5a22ba` as `86e7f8b`. The release build is installed at `~/Applications/Unshifty.app`. Until a quick visual pass confirms the new components look and feel right (segmented Font ± pair, demoted Lock/Float, focus ring on Tab, slider popovers for Speed and Font long-press), the branch sits unmerged and any further chrome work risks conflicts. After merge, the next priorities open up — distribution signing or whatever's next on the roadmap.

## How to start
- `cd /Users/gaston/Projects/unshifty-app` (or stay in `.claude/worktrees/heuristic-swirles-5a22ba` if continuing the same branch). `git status --short` should be clean.
- Quit any running Unshifty instance, then launch `~/Applications/Unshifty.app` from the Dock. About panel must read `claude/heuristic-swirles-5a22ba @ 86e7f8b ...` — if it shows `dev` or an older hash, rebuild via `./scripts/build-app.sh` first.
- Run the visual checklist (next 6 bullets) inside the live app:
  1. Anchor orbit shows exactly 5 controls + transport pair (Lock and Float top, Speed lower-left, Font segmented capsule lower-right, Reset + Play hero at the bottom). No Mirror H/V or `?` button.
  2. Lock and Float read as visually demoted (icon at ~60 % opacity when inactive); both pop to full red glow when toggled active.
  3. Font segmented pair animates each half independently; tapping decreases/increases by 2 pt; long-pressing either half opens the new slider popover (range 18–120 pt).
  4. Speed: tap opens the slider popover directly (no readout flash, no long-press needed).
  5. Right-click anywhere inside the anchor → "Camera" submenu has Mirror Horizontally / Mirror Vertically toggles. macOS Help menu has "Show Gesture Hints".
  6. Tab through the orbit — each button shows a 2-pt accent focus ring; Space/Return activates the focused button.
- If anything looks wrong, fix on this branch and re-build. If it all passes, merge: `git checkout main && git merge --no-ff claude/heuristic-swirles-5a22ba && git push` (or open a PR via `gh pr create` if a review trail is desired). Then `./scripts/prune-worktrees.sh` to clean up.

## Done when
- Visual checklist above all passes in `~/Applications/Unshifty.app`.
- `claude/heuristic-swirles-5a22ba` is merged into main; the worktree at `.claude/worktrees/heuristic-swirles-5a22ba` is pruned.
- `swift test` still passes (65 tests, 0 failures); `./scripts/build-app.sh` from main produces a clean build whose About panel stamps `main @ <new-shorthash>`.

## Cold-start brief (paste verbatim to begin)

```
Visual-QA the anchor chrome implementation in ~/Applications/Unshifty.app, then merge claude/heuristic-swirles-5a22ba into main.

Intelligence: Low
Effort: Low
Best-fit agent: Claude Code — visual checklist is human-eyes; Claude Code drives the merge, prune, and any fix-ups.

Context:
- Repo: /Users/gaston/Projects/unshifty-app
- Worktree: branch `claude/heuristic-swirles-5a22ba` at 86e7f8b lives in .claude/worktrees/heuristic-swirles-5a22ba and is clean. Main is at b2f7b76. Run `git status --short` first; if anything is dirty, invoke repo-clean-workflow before editing.
- Relevant prior state: All 12 items from docs/anchor-buttons-uxui-handoff.md are implemented in commit 86e7f8b (5 files, +326/-164). One deliberate deviation: Mirror H/V was NOT duplicated into Settings → Anchor because PreferencesSheet.swift:5 says the anchor itself owns mirror. Release build is installed at ~/Applications/Unshifty.app — About should read `claude/heuristic-swirles-5a22ba @ 86e7f8b`. If it shows `dev` or an older hash, run ./scripts/build-app.sh before testing.
- Current blocker: Branch is unmerged. Until visual QA confirms the new components look right, main can't move forward.
- References: STATUS.md, NEXT.md, docs/anchor-buttons-uxui-handoff.md (the source design doc), Sources/Unshifty/EdgeChromeOverlay.swift, Sources/Unshifty/KeycapButton.swift, Sources/Unshifty/AnchorContextMenu.swift, Sources/Unshifty/TeleprompterCommands.swift.

Task:
1. Run `git status --short`. Resolve anything dirty before continuing.
2. Quit Unshifty, relaunch ~/Applications/Unshifty.app. Confirm About panel reads `claude/heuristic-swirles-5a22ba @ 86e7f8b`. If not, ./scripts/build-app.sh and relaunch.
3. Walk the 6-item visual checklist in NEXT.md (orbit count + layout, demoted Lock/Float opacity, Font segmented pair tap + long-press, Speed tap-opens-slider, right-click Camera + Help → Show Gesture Hints, Tab focus ring + Space/Return activation).
4. If any item fails, fix on this branch and rebuild. If all pass, merge: `git checkout main && git merge --no-ff claude/heuristic-swirles-5a22ba && git push` (or `gh pr create` if a PR trail is wanted).
5. After merge, ./scripts/prune-worktrees.sh and confirm main builds clean (./scripts/build-app.sh; About should stamp `main @ <new-shorthash>`).

Acceptance criteria:
- All 6 visual-checklist items pass without regressions to scroll, fade, optic, or anchor geometry.
- claude/heuristic-swirles-5a22ba merged into main; worktree pruned.
- `swift test` green (65 tests, 0 failures); rebuilt main app launches with stamped About panel.

Constraints:
- Do not change Anchor scroll/rewind math, fade/optic layers, or persistence — those are verified.
- Keep any QA-driven fix-ups scoped to EdgeChromeOverlay/KeycapButton/AnchorContextMenu; no broader refactors.
- Do not commit or merge without confirmation if the QA surfaces anything beyond a trivial cosmetic tweak.
- Do not duplicate Mirror H/V into Settings — PreferencesSheet.swift:5 explicitly reserves anchor controls for the anchor surface itself.
```
