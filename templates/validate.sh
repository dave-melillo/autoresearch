#!/bin/bash
# validate.sh - Score research quality (0-100)
# Customize this script for your specific research criteria

set -e

RESEARCH="${1:-research.md}"

if [ ! -f "$RESEARCH" ]; then
    echo "0"
    exit 0
fi

# Initialize score components
COMPLETENESS=0
ACCURACY=0
CLARITY=0
ACTIONABILITY=0

# === COMPLETENESS (0-25) ===
# Measures coverage of topic

WORD_COUNT=$(wc -w < "$RESEARCH" | tr -d ' ')
SECTION_COUNT=$(grep -c '^## ' "$RESEARCH" 2>/dev/null || echo 0)

# Word count scoring
if [ "$WORD_COUNT" -gt 1500 ]; then
    COMPLETENESS=$((COMPLETENESS + 15))
elif [ "$WORD_COUNT" -gt 1000 ]; then
    COMPLETENESS=$((COMPLETENESS + 12))
elif [ "$WORD_COUNT" -gt 500 ]; then
    COMPLETENESS=$((COMPLETENESS + 8))
elif [ "$WORD_COUNT" -gt 200 ]; then
    COMPLETENESS=$((COMPLETENESS + 4))
fi

# Section coverage
if [ "$SECTION_COUNT" -ge 5 ]; then
    COMPLETENESS=$((COMPLETENESS + 10))
elif [ "$SECTION_COUNT" -ge 3 ]; then
    COMPLETENESS=$((COMPLETENESS + 6))
elif [ "$SECTION_COUNT" -ge 1 ]; then
    COMPLETENESS=$((COMPLETENESS + 3))
fi

# Cap at 25
[ "$COMPLETENESS" -gt 25 ] && COMPLETENESS=25


# === ACCURACY (0-25) ===
# Measures sourcing and evidence

# Check for citations/links
CITATION_COUNT=$(grep -cE '\[.*\]\(http' "$RESEARCH" 2>/dev/null || echo 0)
SOURCE_SECTION=$(grep -c '^## Sources\|^## References' "$RESEARCH" 2>/dev/null || echo 0)

if [ "$CITATION_COUNT" -ge 5 ]; then
    ACCURACY=$((ACCURACY + 15))
elif [ "$CITATION_COUNT" -ge 3 ]; then
    ACCURACY=$((ACCURACY + 10))
elif [ "$CITATION_COUNT" -ge 1 ]; then
    ACCURACY=$((ACCURACY + 5))
fi

if [ "$SOURCE_SECTION" -ge 1 ]; then
    ACCURACY=$((ACCURACY + 10))
fi

# Cap at 25
[ "$ACCURACY" -gt 25 ] && ACCURACY=25


# === CLARITY (0-25) ===
# Measures structure and readability

# Has executive summary
HAS_SUMMARY=$(grep -c '^## Executive Summary\|^## Summary' "$RESEARCH" 2>/dev/null || echo 0)
# Has bullet points (structured)
BULLET_COUNT=$(grep -c '^- \|^* \|^[0-9]\.' "$RESEARCH" 2>/dev/null || echo 0)
# Has code examples
CODE_BLOCKS=$(grep -c '```' "$RESEARCH" 2>/dev/null || echo 0)

if [ "$HAS_SUMMARY" -ge 1 ]; then
    CLARITY=$((CLARITY + 10))
fi

if [ "$BULLET_COUNT" -ge 10 ]; then
    CLARITY=$((CLARITY + 10))
elif [ "$BULLET_COUNT" -ge 5 ]; then
    CLARITY=$((CLARITY + 6))
elif [ "$BULLET_COUNT" -ge 2 ]; then
    CLARITY=$((CLARITY + 3))
fi

if [ "$CODE_BLOCKS" -ge 2 ]; then
    CLARITY=$((CLARITY + 5))
elif [ "$CODE_BLOCKS" -ge 1 ]; then
    CLARITY=$((CLARITY + 3))
fi

# Cap at 25
[ "$CLARITY" -gt 25 ] && CLARITY=25


# === ACTIONABILITY (0-25) ===
# Measures practical value

# Has recommendations section
HAS_RECS=$(grep -c '^## Recommendations\|^## Next Steps\|^## Action Items' "$RESEARCH" 2>/dev/null || echo 0)
# Contains action words
ACTION_WORDS=$(grep -ciE 'should|must|recommend|suggest|implement|create|build|consider' "$RESEARCH" 2>/dev/null || echo 0)
# Has key findings
HAS_FINDINGS=$(grep -c '^## Key Findings\|^## Findings' "$RESEARCH" 2>/dev/null || echo 0)

if [ "$HAS_RECS" -ge 1 ]; then
    ACTIONABILITY=$((ACTIONABILITY + 12))
fi

if [ "$ACTION_WORDS" -ge 10 ]; then
    ACTIONABILITY=$((ACTIONABILITY + 8))
elif [ "$ACTION_WORDS" -ge 5 ]; then
    ACTIONABILITY=$((ACTIONABILITY + 5))
elif [ "$ACTION_WORDS" -ge 2 ]; then
    ACTIONABILITY=$((ACTIONABILITY + 2))
fi

if [ "$HAS_FINDINGS" -ge 1 ]; then
    ACTIONABILITY=$((ACTIONABILITY + 5))
fi

# Cap at 25
[ "$ACTIONABILITY" -gt 25 ] && ACTIONABILITY=25


# === TOTAL SCORE ===
TOTAL=$((COMPLETENESS + ACCURACY + CLARITY + ACTIONABILITY))

# Output score and optionally breakdown
if [ "${VERBOSE:-0}" = "1" ]; then
    echo "Completeness: $COMPLETENESS/25"
    echo "Accuracy: $ACCURACY/25"
    echo "Clarity: $CLARITY/25"
    echo "Actionability: $ACTIONABILITY/25"
    echo "---"
    echo "Total: $TOTAL/100"
else
    echo "$TOTAL"
fi
