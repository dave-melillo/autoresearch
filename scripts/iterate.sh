#!/bin/bash
# autoresearch/scripts/iterate.sh - Run one iteration of autoresearch
# Usage: iterate.sh <project-dir>
#
# This script is typically called by an AI agent or cron job.
# It reads the current state, runs validation, and outputs what to do.

set -e

PROJECT_DIR="${1:-.}"
CONFIG_FILE="$PROJECT_DIR/.autoresearch"

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m'

cd "$PROJECT_DIR"

# Load config
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
else
    echo -e "${RED}Error: Not an autoresearch project (missing .autoresearch)${NC}"
    exit 1
fi

# Get previous score from git log
PREV_SCORE=$(git log -1 --pretty=%B 2>/dev/null | grep -oE 'score [0-9]+' | tail -1 | grep -oE '[0-9]+' || echo "0")
if [ -z "$PREV_SCORE" ]; then
    PREV_SCORE=0
fi

echo -e "${BLUE}🔬 Autoresearch Iteration $((ITERATION + 1))${NC}"
echo "   Project: $PROJECT_NAME"
echo "   Previous Score: $PREV_SCORE"
echo "   Target Score: $TARGET_SCORE"
echo ""

# Check if we've hit target
if [ "$PREV_SCORE" -ge "$TARGET_SCORE" ]; then
    echo -e "${GREEN}✅ Target score reached! ($PREV_SCORE >= $TARGET_SCORE)${NC}"
    echo "Research complete. Review research.md for final output."
    exit 0
fi

# Check max iterations
if [ "$ITERATION" -ge "$MAX_ITERATIONS" ]; then
    echo -e "${YELLOW}⚠️ Max iterations reached ($MAX_ITERATIONS)${NC}"
    echo "Consider adjusting program.md or continuing manually."
    exit 0
fi

# Run validation on current state
CURRENT_SCORE=$(./validate.sh research.md)
echo "Current Score: $CURRENT_SCORE"

# Log this run
TIMESTAMP=$(date -u +%Y-%m-%dT%H:%M:%SZ)
LOG_FILE="runs/$(date +%Y%m%d-%H%M%S).log"
mkdir -p runs

cat > "$LOG_FILE" << EOF
=== Autoresearch Iteration Log ===
Timestamp: $TIMESTAMP
Iteration: $((ITERATION + 1))
Previous Score: $PREV_SCORE
Current Score: $CURRENT_SCORE
Delta: $((CURRENT_SCORE - PREV_SCORE))

Config:
- Target: $TARGET_SCORE
- Max Iterations: $MAX_ITERATIONS

Git Status:
$(git status --short)

Files:
- program.md: $(wc -l < program.md) lines
- research.md: $(wc -l < research.md) lines

EOF

# Output instructions for the agent
echo ""
echo "=== AGENT INSTRUCTIONS ==="
echo ""
echo "1. Read program.md for research directives"
echo "2. Read research.md for current state"
echo "3. Improve research.md based on program.md criteria"
echo "4. Run ./validate.sh to check new score"
echo "5. If score improved, commit with:"
echo "   git add research.md"
echo "   git commit -m 'autoresearch: iteration $((ITERATION + 1)) - score \$NEW_SCORE'"
echo "6. Update .autoresearch ITERATION=$((ITERATION + 1))"
echo ""
echo "Focus on ONE improvement per iteration."
echo "Current weak areas (check VERBOSE=1 ./validate.sh):"
VERBOSE=1 ./validate.sh research.md | head -4
