#!/usr/bin/env bash
# Create a git branch for a coding orchestra task.
# Usage: ./create-branch.sh "Add JWT authentication to API"

set -euo pipefail

TASK_DESC="${1:-}"
if [ -z "$TASK_DESC" ]; then
    echo "Usage: $0 'task description'"
    exit 1
fi

# Generate a URL-safe slug from the task description
TASK_SLUG=$(echo "$TASK_DESC" | head -c 50 | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/--*/-/g' | sed 's/^-//' | sed 's/-$//')
DATE=$(date +%Y%m%d)
BRANCH="feat/${TASK_SLUG}-${DATE}"

# Check if we're in a git repo
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "Error: not in a git repository"
    exit 1
fi

# Check for uncommitted changes
if ! git diff-index --quiet HEAD -- 2>/dev/null; then
    echo "Warning: you have uncommitted changes. Commit or stash them first."
    echo "Uncommitted files:"
    git status --short
    echo ""
    read -rp "Create branch anyway? [y/N] " answer
    if [[ ! "$answer" =~ ^[Yy] ]]; then
        exit 1
    fi
fi

# Create plans directory if it doesn't exist
mkdir -p plans

# Create the branch
git checkout -b "$BRANCH"

echo ""
echo "Branch created: $BRANCH"
echo "Plans directory: plans/"
echo "Ready for orchestra planning."
echo ""
echo "Suggested Conductor prompt:"
echo "  Load the coding-orchestra skill and tell it: '$TASK_DESC'"
