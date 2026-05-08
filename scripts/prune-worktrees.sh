#!/usr/bin/env bash
# Audit and prune git worktrees for this repo across the locations Claude
# Code and Codex create them. Default mode is dry-run (audit only). Pass
# --apply to remove the worktrees classified SAFE. WIP and UNMERGED
# worktrees are never removed automatically; the script tells you what to
# look at and exits non-zero.
#
# Classification:
#   SAFE       Branch fully merged into base, OR detached HEAD whose
#              commit is an ancestor of base, AND working tree clean.
#   WIP        Working tree has uncommitted changes. User-owned per
#              AGENTS.md — left alone.
#   UNMERGED   Branch has commits not in base. Possible unfinished work.
#   ACTIVE     The script's own worktree, or the main checkout. Skipped.
#
# Usage:
#   scripts/prune-worktrees.sh                # dry-run audit
#   scripts/prune-worktrees.sh --apply        # remove SAFE worktrees
#   scripts/prune-worktrees.sh --apply --delete-merged-branches
#                                             # also delete branches that
#                                             # are fully merged into base
#   BASE=master scripts/prune-worktrees.sh    # override base branch (default: main)

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BASE="${BASE:-main}"
APPLY=0
DELETE_MERGED_BRANCHES=0

for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=1 ;;
    --delete-merged-branches) DELETE_MERGED_BRANCHES=1 ;;
    -h|--help)
      sed -n '1,/^set -euo/p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//;1d;$d'
      exit 0
      ;;
    *)
      echo "unknown arg: $arg" >&2
      exit 2
      ;;
  esac
done

# This script must run from inside the repo so `git -C "$ROOT"` resolves.
git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1 || {
  echo "error: $ROOT is not a git repo" >&2
  exit 2
}

REPO_NAME="$(basename "$ROOT")"
SCRIPT_WT="$(git -C "$(pwd)" rev-parse --show-toplevel 2>/dev/null || true)"

# `git worktree list --porcelain` is canonical; it includes every worktree
# git knows about regardless of where it lives on disk. We don't enumerate
# ~/.codex/worktrees/ or .claude/worktrees/ separately because that would
# miss worktrees in other locations and could double-count.
declare -a WT_PATHS WT_HEADS WT_BRANCHES

while IFS= read -r line; do
  case "$line" in
    "worktree "*) WT_PATHS+=("${line#worktree }") ;;
    "HEAD "*)     WT_HEADS+=("${line#HEAD }") ;;
    "branch "*)   WT_BRANCHES+=("${line#branch refs/heads/}") ;;
    "detached")   WT_BRANCHES+=("(detached)") ;;
    "")           ;;
  esac
done < <(git -C "$ROOT" worktree list --porcelain)

# Pad WT_BRANCHES if a worktree didn't emit a branch line before the next
# worktree block.
while [[ ${#WT_BRANCHES[@]} -lt ${#WT_PATHS[@]} ]]; do
  WT_BRANCHES+=("(unknown)")
done

# Resolve base ref once.
if ! git -C "$ROOT" rev-parse --verify "$BASE" >/dev/null 2>&1; then
  echo "error: base branch '$BASE' does not exist" >&2
  exit 2
fi

declare -a SAFE_PATHS SAFE_BRANCHES WIP_PATHS WIP_REASONS UNMERGED_PATHS UNMERGED_BRANCHES

# The main checkout is the worktree whose .git is a real directory.
# Linked worktrees have a .git *file* pointing into <common-dir>/worktrees/.
main_path=""
for p in "${WT_PATHS[@]}"; do
  if [[ -d "$p/.git" ]]; then
    main_path="$p"
    break
  fi
done

for i in "${!WT_PATHS[@]}"; do
  p="${WT_PATHS[$i]}"
  head="${WT_HEADS[$i]}"
  branch="${WT_BRANCHES[$i]}"

  # Skip the main checkout and the worktree this script is executing in.
  if [[ -n "$main_path" && "$p" == "$main_path" ]]; then
    printf "[ACTIVE]   %s — main checkout (branch: %s)\n" "$p" "$branch"
    continue
  fi
  if [[ -n "$SCRIPT_WT" && "$p" == "$SCRIPT_WT" ]]; then
    printf "[ACTIVE]   %s — current worktree (branch: %s)\n" "$p" "$branch"
    continue
  fi

  # Working-tree dirty?
  if [[ -d "$p" ]]; then
    dirty="$(git -C "$p" status --porcelain 2>/dev/null | head -3 | tr '\n' ';')"
  else
    dirty=""
    printf "[MISSING]  %s — directory not on disk; will prune metadata\n" "$p"
    continue
  fi

  if [[ -n "$dirty" ]]; then
    WIP_PATHS+=("$p")
    WIP_REASONS+=("uncommitted: $dirty")
    printf "[WIP]      %s — branch: %s — %s\n" "$p" "$branch" "uncommitted changes"
    continue
  fi

  # Is the head an ancestor of base?
  if git -C "$ROOT" merge-base --is-ancestor "$head" "$BASE" 2>/dev/null; then
    SAFE_PATHS+=("$p")
    SAFE_BRANCHES+=("$branch")
    printf "[SAFE]     %s — branch: %s — fully in %s\n" "$p" "$branch" "$BASE"
    continue
  fi

  UNMERGED_PATHS+=("$p")
  UNMERGED_BRANCHES+=("$branch")
  ahead="$(git -C "$ROOT" rev-list --count "$BASE".."$head" 2>/dev/null || echo "?")"
  printf "[UNMERGED] %s — branch: %s — %s commits not in %s\n" "$p" "$branch" "$ahead" "$BASE"
done

echo
printf "Summary: %d SAFE, %d WIP, %d UNMERGED\n" \
  "${#SAFE_PATHS[@]}" "${#WIP_PATHS[@]}" "${#UNMERGED_PATHS[@]}"

if [[ ${#SAFE_PATHS[@]} -eq 0 ]]; then
  echo "Nothing safe to prune."
  exit 0
fi

if [[ "$APPLY" -eq 0 ]]; then
  echo
  echo "Dry-run. Re-run with --apply to remove the SAFE worktrees:"
  for p in "${SAFE_PATHS[@]}"; do
    echo "  git worktree remove $p"
  done
  if [[ "$DELETE_MERGED_BRANCHES" -eq 0 ]]; then
    echo
    echo "Pass --delete-merged-branches to also delete branches that are merged."
  fi
  exit 1
fi

# --apply mode
for i in "${!SAFE_PATHS[@]}"; do
  p="${SAFE_PATHS[$i]}"
  b="${SAFE_BRANCHES[$i]}"
  printf "Removing %s ... " "$p"
  if git -C "$ROOT" worktree remove "$p" 2>&1; then
    echo "ok"
  else
    echo "failed"
    continue
  fi

  # Clean up the empty parent if it's left behind (e.g. ~/.codex/worktrees/<hash>/).
  parent="$(dirname "$p")"
  case "$parent" in
    "$HOME"/.codex/worktrees/*|"$ROOT"/.claude/worktrees)
      rmdir "$parent" 2>/dev/null && printf "  (removed empty parent: %s)\n" "$parent"
      ;;
  esac

  if [[ "$DELETE_MERGED_BRANCHES" -eq 1 && "$b" != "(detached)" && "$b" != "(unknown)" ]]; then
    if git -C "$ROOT" branch -d "$b" 2>/dev/null; then
      printf "  Deleted merged branch: %s\n" "$b"
    fi
  fi
done

git -C "$ROOT" worktree prune
echo
echo "Done. Final state:"
git -C "$ROOT" worktree list
