# Download Delivery

## Current production path

- Marketing site: `https://unshifty.com`
- Live DMG target in the site: `https://raw.githubusercontent.com/gaslad/unshifty-downloads/main/Unshifty.dmg`
- Historical Hostinger path that still helps diagnose edge behavior:
  `https://unshifty.com/downloads/Unshifty.dmg`

## Why the raw GitHub URL exists

Hostinger's edge/browser challenge continued to interfere with shell-visible
download checks even after the file itself was reachable in a normal browser
session. The raw GitHub DMG URL became the true non-Hostinger origin because it
returns a direct `HTTP/2 200` from shell and avoids the Hostinger challenge
layer entirely.

## Global helper

Reusable HTTP/download-surface tooling lives in `_tools`:

```text
/Users/gaston/Projects/_tools/bin/http-surface-check
```

Use it when you need a shell-visible snapshot of what a URL returns and whether
the body looks like a browser challenge page instead of the expected file.

### Common probe

```sh
/Users/gaston/Projects/_tools/bin/http-surface-check \
  https://unshifty.com/downloads/Unshifty.dmg \
  https://download.unshifty.com/Unshifty.dmg \
  https://raw.githubusercontent.com/gaslad/unshifty-downloads/main/Unshifty.dmg
```

## Interpretation notes

- If the Hostinger URL shows markers like `browser-challenge` or
  `hostinger-jschallenge`, the shell probe is seeing the edge gate rather than
  proving the DMG is missing.
- If the raw GitHub URL returns `status_code=200` with binary-like output and
  no challenge markers, that is the current trusted shell-side download path.
- If the raw GitHub URL returns `404: Not Found`, first verify that
  `gaslad/unshifty-downloads` is public. A private downloads repo makes the
  public raw URL return 404 even when authenticated GitHub can see
  `Unshifty.dmg`. After restoring public visibility, the `/main/Unshifty.dmg`
  raw edge can keep a cached 404 for a few minutes; the equivalent
  `https://raw.githubusercontent.com/gaslad/unshifty-downloads/refs/heads/main/Unshifty.dmg`
  path is a useful immediate probe.
- Browser-visible proof still matters. This helper explains shell/browser
  mismatches; it does not replace a real browser check when the human-facing
  outcome matters.

## Shared-hosting SSH diagnostic

When the issue shifts from HTTP behavior to "can this environment even reach
the Hostinger SSH endpoint and receive a banner?", use the global helper:

```text
/Users/gaston/Projects/_tools/bin/hostinger-ssh-check
```

Current shared-hosting tuple used in these sessions:

```sh
/Users/gaston/Projects/_tools/bin/hostinger-ssh-check \
  --host 82.197.83.159 \
  --port 65002 \
  --user u951967435 \
  --agent-sock "$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
```
