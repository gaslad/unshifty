# Next — Unshifty

**Get the real Loops form endpoint, wire it into `unshifty-site`, deploy the static-safe patch, and verify one real signup reaches Loops.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Codex or Claude Code — focused site-config + deploy verification pass.

## Goal

Promote the static-safe Loops patch in `/Users/gaston/Projects/unshifty-site`
by replacing the live API-key flow with a Loops form endpoint that works with
the repo's static Hostinger export, then confirm one real submission succeeds.

## What to do next

1. In Loops, open Forms → Settings and copy the real account form endpoint URL.
2. In `/Users/gaston/Projects/unshifty-site`, set
   `NEXT_PUBLIC_LOOPS_FORM_ENDPOINT` for the build environment and verify the
   local bundle resolves it instead of the old API-key path.
3. Promote branch `codex/loops-server-capture` commit `31fdb53` onto `main`,
   build, and deploy.
4. Run one real signup through the deployed site and confirm in Loops that the
   contact was created or updated; then record the result plainly in
   `STATUS.md`.

## Important context

- The attempted server-route fix was intentionally not shipped because
  `unshifty-site` is a static export (`next.config.ts` → `output: "export"`,
  `.hostinger.json` → deploy `out/`), so production cannot serve `/api/*`.
- The local static-safe patch already removes the client API key and only needs
  the real Loops form endpoint plus deployment/verification.
