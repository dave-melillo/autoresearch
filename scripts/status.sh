#!/bin/bash
# autoresearch/scripts/status.sh - Check status of an autoresearch project
# Usage: status.sh <project-dir>

set -e

PROJECT_DIR="${1:-.}"
CONFIG_FILE="$PROJECT_DIR/.autoresearch"

cd "$PROJECT_DIR"

# Load config
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
else
    echo "Error: Not an autoresearch project (missing .autoresearch)"
    exit 1
fi

# Get scores from git history
echo "🔬 Autoresearch Status: $PROJECT_NAME"
echo "=================================="
echo ""

# Current state
CURRENT_SCORE=$(./validate.sh research.md 2>/dev/null || echo "0")
echo "Current Score: $CURRENT_SCORE / 100"
echo "Target Score:  $TARGET_SCORE"
echo "Iteration:     $ITERATION / $MAX_ITERATIONS"
echo ""

# Progress bar
PROGRESS=$((CURRENT_SCORE * 50 / 100))
printf "Progress: ["
for ((i=0; i<PROGRESS; i++)); do printf "█"; done
for ((i=PROGRESS; i<50; i++)); do printf "░"; done
printf "] %d%%\n" "$CURRENT_SCORE"
echo ""

# Score breakdown
echo "Score Breakdown:"
VERBOSE=1 ./validate.sh research.md 2>/dev/null || true
echo ""

# Recent history
echo "Recent Iterations (last 10):"
git log --oneline -10 2>/dev/null || echo "(no commits yet)"
echo ""

# File sizes
echo "File Stats:"
echo "  program.md: $(wc -l < program.md 2>/dev/null || echo 0) lines"
echo "  research.md: $(wc -l < research.md 2>/dev/null || echo 0) lines, $(wc -w < research.md 2>/dev/null || echo 0) words"
echo ""

# Runs
RUN_COUNT=$(ls runs/*.log 2>/dev/null | wc -l | tr -d ' ')
echo "Run Logs: $RUN_COUNT"

# Status assessment
echo ""
if [ "$CURRENT_SCORE" -ge "$TARGET_SCORE" ]; then
    echo "✅ TARGET REACHED - Research complete!"
elif [ "$ITERATION" -ge "$MAX_ITERATIONS" ]; then
    echo "⚠️ MAX ITERATIONS - Consider adjusting program.md"
elif [ "$CURRENT_SCORE" -ge 60 ]; then
    echo "📈 GOOD PROGRESS - Continue iterations"
elif [ "$CURRENT_SCORE" -ge 30 ]; then
    echo "🔄 IN PROGRESS - Early stages"
else
    echo "🚀 STARTING - Needs more iterations"
fi
