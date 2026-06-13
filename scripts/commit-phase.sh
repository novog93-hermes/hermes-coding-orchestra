#!/usr/bin/env bash
# Commit a completed phase with a conventional commit message.
# Usage: ./commit-phase.sh <phase-number> <type> <short-description> [bullet-points...]
#
# Example:
#   ./commit-phase.sh 1 feat "Add User model with password hashing" \
#     "Create User schema with email and password fields" \
#     "Implement bcrypt password hashing on save"

set -euo pipefail

PHASE="${1:-}"
TYPE="${2:-}"
SHORT="${3:-}"
shift 3 || true

if [ -z "$PHASE" ] || [ -z "$TYPE" ] || [ -z "$SHORT" ]; then
    echo "Usage: $0 <phase-number> <type> 'short description' ['bullet 1' 'bullet 2' ...]"
    echo ""
    echo "Types: feat, fix, refactor, test, chore, docs"
    echo ""
    echo "Example:"
    echo "  $0 1 feat 'Add User model with password hashing' \\"
    echo "    'Create User schema with email and password fields' \\"
    echo "    'Implement bcrypt password hashing on save'"
    exit 1
fi

# Validate type
VALID_TYPES="feat fix refactor test chore docs"
if ! echo "$VALID_TYPES" | grep -qw "$TYPE"; then
    echo "Error: invalid type '$TYPE'. Must be one of: $VALID_TYPES"
    exit 1
fi

# Check we're in a git repo
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "Error: not in a git repository"
    exit 1
fi

# Build commit message
COMMIT_MSG="${TYPE}: ${SHORT}"

# Add bullet points if provided
if [ $# -gt 0 ]; then
    COMMIT_MSG="${COMMIT_MSG}\n"
    for bullet in "$@"; do
        COMMIT_MSG="${COMMIT_MSG}\n- ${bullet}"
    done
fi

# Show what will be committed
echo "=== Files to be committed ==="
git status --short
echo ""

echo "=== Commit Message ==="
echo -e "$COMMIT_MSG"
echo ""

# Stage and commit
read -rp "Stage all and commit? [y/N] " answer
if [[ "$answer" =~ ^[Yy] ]]; then
    git add -A
    git commit -m "$(echo -e "$COMMIT_MSG")"
    echo ""
    echo "Committed Phase $PHASE."
    echo "Branch: $(git branch --show-current)"
    echo "Ready for next phase or review."
else
    echo "Commit aborted. Stage manually and re-run, or use:"
    echo "  git add -A && git commit -m \"\$(echo -e '$COMMIT_MSG')\""
fi
