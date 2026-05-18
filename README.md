# Unshifty

Native macOS teleprompter built with SwiftUI and AppKit.

## Run

```sh
swift run
```

The window opens full-screen on first launch. Toggle **Float Above Other Apps** to switch to a translucent floating window that stays on top of other apps — useful for reading copy over a video call or recording app. Lower **Background Opacity** to make the background see-through while the text stays fully opaque.

## Build a macOS app bundle

```sh
./scripts/build-app.sh
open ~/Applications/Unshifty.app
```

The script builds `dist/Unshifty.app`, installs it to
`~/Applications/Unshifty.app`, and keeps that installed app as the canonical
Dock/review app.

The app bundle is built as a native Apple silicon `arm64` executable.

### Hardened Runtime + notarization

The default build is unsigned and local-only. Signing and notarization require
an explicit flag:

```sh
./scripts/build-app.sh --signed    # sign and install, no notarization
./scripts/build-app.sh --release   # sign, notarize, staple, and install
```

Set these environment variables before using `--signed` or `--release`:

```sh
export DEVELOPER_ID_APPLICATION="Developer ID Application: Your Name (TEAMID)"
export NOTARYTOOL_PROFILE="UnshiftyNotary"   # created via `xcrun notarytool store-credentials`

./scripts/build-app.sh --release
```

`--signed` requires only `DEVELOPER_ID_APPLICATION`. `--release` requires both
`DEVELOPER_ID_APPLICATION` and `NOTARYTOOL_PROFILE`.

Entitlements live at `Resources/Unshifty.entitlements` (currently empty — the app needs no special permissions).

## License gate debugging

The canonical Unshifty license-gate reference is [docs/LICENSE_GATE.md](docs/LICENSE_GATE.md).

Reusable defaults-state tooling lives outside this repo at:

```text
/Users/gaston/Projects/_tools/bin/app-license-state
```

Example:

```sh
/Users/gaston/Projects/_tools/bin/app-license-state \
  --bundle-id com.gaston.unshifty \
  --trial-key license.trialStartDate \
  --license-key license.key \
  expired-trial
```

Relaunch Unshifty after changing license/trial defaults.

## Download delivery debugging

The canonical download-delivery reference is [docs/DOWNLOAD_DELIVERY.md](docs/DOWNLOAD_DELIVERY.md).

Reusable HTTP/download-surface tooling lives outside this repo at:

```text
/Users/gaston/Projects/_tools/bin/http-surface-check
```

Example:

```sh
/Users/gaston/Projects/_tools/bin/http-surface-check \
  https://unshifty.com/downloads/Unshifty.dmg \
  https://raw.githubusercontent.com/gaslad/unshifty-downloads/main/Unshifty.dmg
```

If the problem looks SSH-side instead of HTTP-side, use:

```text
/Users/gaston/Projects/_tools/bin/hostinger-ssh-check
```

If the question is "which installed Unshifty build am I actually looking at?",
use:

```text
/Users/gaston/Projects/_tools/bin/app-build-identity-check
```

## Keyboard shortcuts

### Playback
- `Space` — play / pause (works as long as you're not typing in the editor)
- `⌘P` — play / pause (menu equivalent)
- `⌘R` — reset scroll
- `[` / `]` — slower / faster
- `↓` / `↑` — nudge forward / back one line
- `Page Down` / `Page Up` — page forward / back
- `Shift+↓` / `Shift+↑` — jump to next / previous heading

### Appearance
- `⌘+` / `⌘-` — larger / smaller text
- `F` — toggle edge fade
- `H` — toggle controls

### Mirroring
- `M` — horizontal flip (for beamsplitter rigs)
- `Shift+M` — vertical flip (for overhead reflector setups)

### Window
- `Shift+O` — toggle floating overlay mode
- `Window > Move to Display` — pick which screen the prompter renders on

### Scripts
- `⌘N` — new script
- `⌘O` — import a Markdown file
- `⌘S` — save current script
- `⌘E` — open the Scripts window
- `⌘1` … `⌘9` — switch to one of the first nine scripts

### Global hotkeys (when enabled in controls)

These fire even when Unshifty isn't focused — useful during a take where another app is on top.

- `⌘⌥Space` — play / pause
- `⌘⌥R` — reset scroll

## Menu bar item

Enable **Menu Bar Item** in the controls to add a small icon to the macOS menu bar. The icon reflects play state; click it for quick access to play/pause, reset, slower/faster, and a "Show Controls & Bring Forward" command.

## Game controllers and presenter remotes

Most off-the-shelf presenter remotes (Logitech R400, Kensington Wireless Presenter, etc.) and many USB foot pedals emulate a keyboard and trigger the existing shortcuts without any extra setup. For Bluetooth game controllers (Xbox Wireless, DualShock, DualSense) and HID gamepads that don't emulate a keyboard, enable **Game Controller** in the controls. Mapping:

- `A` button — play / pause
- `B` button — reset
- `D-pad up` / `D-pad down` — nudge back / forward

When a controller connects the toggle label updates to show its name.

## Scripts

The script editor accepts Markdown:

- headings with `#`
- bold with `**text**`
- italics with `_text_`
- ordered and unordered lists with `1.` / `-` / `*` / `+`
- blockquotes with `> `
- horizontal rules with `---`, `***`, or `___`
- pause cues with `[pause:3]`, `[pause:3s]`, or `[pause:3sec]`

Open the dedicated Scripts window with `⌘E`, the book icon in the controls, or **Open Scripts…** from the script chip. The window has a searchable sidebar, Recent / A–Z sorting, hover-revealed Duplicate / Export / Delete buttons, and a Markdown editor pane.

Use the visible editor actions above the script body to run **Clean-up the script** or **Copy AI Cleanup Prompt**. The cleanup action strips production notation, Markdown markers, labels, and direction lines into plain reading copy. The prompt action copies the same universal cleanup instruction with the current script for testing in an external AI tool or future API integration.

When editing directly in the main teleprompter, double-click the script inside the anchor and use the inline **Clean-up the script** button in the top-right of the editor.

Single-clicking a sidebar row previews and edits that script without changing teleprompter playback. Double-click a row, use the **Use in Teleprompter** toolbar button, choose a script from the controls chip, or press `⌘1` … `⌘9` to make a script active for playback. The active script is marked in the sidebar and switching scripts resets playback to the top.

Drag a Markdown file into the editor or use `⌘O` / **Import** to import. Use **Export** from the Scripts window or row actions to write a script back out as Markdown. Deleting the last script leaves the library empty and shows the empty-state card. On genuine first launch, Unshifty auto-creates a demo script so coachmark gestures have content to act on; deleting it (or all scripts) shows the empty-state card and the demo is never auto-recreated.

Saved scripts persist at:

```text
~/Library/Application Support/Unshifty/scripts.json
```

This pre-launch rename does not include an automatic migration; copy any developer-only saved scripts into that folder manually if needed.

All other settings (font, anchor size, fade, mirror mode, section expansion state, hotkey toggles, etc.) persist via `UserDefaults` under the `appearance.*`, `anchor.*`, `playback.*`, `settings.section.*`, `globalHotkeys.*`, `menuBar.*`, and `remoteControl.*` keys.

## Chrome

The reading box frame and resize handles stay subtle while the pointer is active, then fade after 5 seconds of pointer inactivity. Move the pointer over the reading box to show them again. Toggle **Lock Anchor** to disable the resize handles entirely during a take.
