# Next — Unshifty

**What is our current Loops.so situation, and are we actually collecting emails from the live site?**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Codex or Claude Code — browser + site-flow + integration-audit pass.

## Goal

Confirm whether the live `unshifty.com` site is still wired to Loops.so as
expected, what exact signup path a visitor currently hits, and whether email
submissions are likely being captured or are blocked/misconfigured.

## What to do next

1. Inspect the live site flow around the email-gated download/signup path.
2. Identify where Loops.so is integrated in the site code or live page.
3. Verify whether the current form action/embed/API path looks live and
   whether a real submission would plausibly reach Loops.
4. Record the answer plainly in `STATUS.md`: collecting, not collecting, or
   still unverified.

## Important context

- The DMG target routing and helper-tooling cleanup are no longer the next
  question.
- Reuse the new `_tools` helpers when useful, but keep the next session scoped
  to Loops/email capture rather than widening back into download/SSH work.
