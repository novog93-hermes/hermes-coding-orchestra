#!/usr/bin/env bash
# little-coder wrapper for the Coding Orchestra.
# Invokes little-coder with the right model, agent prompt, and task.
#
# Usage:
#   ./wrapper.sh <role> <project-dir> <agent-prompt-file> "task description"
#
# Roles: planner, torvalds, implementer-hard, implementer-easy, reviewer
#   (uses models-bridge.json to resolve role → model ID)

set -euo pipefail

ROLE="${1:-}"
PROJECT_DIR="${2:-}"
AGENT_PROMPT="${3:-}"
TASK="${4:-}"

if [ -z "$ROLE" ] || [ -z "$PROJECT_DIR" ] || [ -z "$AGENT_PROMPT" ] || [ -z "$TASK" ]; then
    echo "Usage: $0 <role> <project-dir> <agent-prompt-file> 'task description'"
    echo ""
    echo "Roles: planner, torvalds, implementer-hard, implementer-medium, implementer-easy, reviewer"
    echo ""
    echo "Example:"
    echo "  $0 planner ~/git/my-project agents/planner.md 'Research this codebase for JWT auth'"
    exit 1
fi

# Resolve role → model ID
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODEL=$(python3 -c "
import json, sys
with open('$SCRIPT_DIR/models-bridge.json') as f:
    bridge = json.load(f)
role_map = bridge.get('role_to_model', {})
print(role_map.get('$ROLE', role_map.get('implementer-medium', 'deepseek/deepseek-v4-flash')))
")

if [ -z "$MODEL" ]; then
    echo "Error: could not resolve model for role '$ROLE'"
    exit 1
fi

# Set permission mode for automation
export LITTLE_CODER_PERMISSION_MODE="${LITTLE_CODER_PERMISSION_MODE:-accept-all}"

# Build the prompt from agent file + task
FULL_PROMPT="You are acting as the \`$ROLE\` agent in a multi-agent coding orchestra.

$(cat "$AGENT_PROMPT")

## Task
$TASK

Work autonomously. When done, report your completion status clearly."

echo "=== Orchestra: $ROLE ==="
echo "Model: $MODEL"
echo "Project: $PROJECT_DIR"
echo "Agent prompt: $AGENT_PROMPT"
echo "---"

cd "$PROJECT_DIR"

# Invoke little-coder
# --no-splash suppresses the branding header for cleaner output
little-coder \
    --model "$MODEL" \
    --agent-import-path "$AGENT_PROMPT" \
    "$FULL_PROMPT" 2>&1

EXIT_CODE=$?
echo "---"
echo "little-coder exited with code $EXIT_CODE"
exit $EXIT_CODE
