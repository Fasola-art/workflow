#!/usr/bin/env bash

set -euo pipefail

MESSAGE="${1:-Update: $(date '+%Y-%m-%d %H:%M:%S')}"
CURRENT_BRANCH="$(git branch --show-current 2>/dev/null || true)"

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Error: not inside a Git repository."
  exit 1
fi

if ! git remote get-url origin >/dev/null 2>&1; then
  echo "Error: remote 'origin' is not configured."
  exit 1
fi

if [ -z "$CURRENT_BRANCH" ]; then
  echo "Error: could not determine current branch."
  exit 1
fi

echo "--- Sync start ---"
echo "Branch: $CURRENT_BRANCH"

# Default to tracked-file staging for safety. Set STAGE_ALL=1 to include new files.
if [ "${STAGE_ALL:-0}" = "1" ]; then
  git add -A
else
  git add -u
fi

if git diff --cached --quiet; then
  echo "No staged changes to commit."
  UNTRACKED="$(git ls-files --others --exclude-standard)"
  if [ -n "$UNTRACKED" ] && [ "${STAGE_ALL:-0}" != "1" ]; then
    echo "Untracked files exist but were not staged."
    echo "Run with STAGE_ALL=1 to include them."
  fi
  echo "--- Sync complete (no commit) ---"
  exit 0
fi

git commit -m "$MESSAGE"
git push origin "$CURRENT_BRANCH"

echo "--- Sync complete ---"
