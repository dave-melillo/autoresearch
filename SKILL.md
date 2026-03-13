---
name: autoresearch
description: Run autonomous AI research loops inspired by Karpathy's autoresearch pattern. AI agent iterates on research output while human iterates on program.md instructions. Use for PRD research, code analysis, documentation improvements, or any iterative refinement task. Trigger on "start research loop", "autoresearch on X", "iterate autonomously", or when setting up unattended research sessions.
homepage: https://github.com/karpathy/autoresearch
metadata:
  openclaw:
    emoji: "🔬"
    requires:
      bins: ["git", "jq"]
---

# Autoresearch Skill

Run autonomous AI research loops for PRD writing, code analysis, documentation, or any iterative refinement task.

## Concept (from Karpathy)

> "Give an AI agent a task and let it experiment autonomously overnight. It modifies the output, validates the result, checks if it improved, keeps or discards, and repeats. You wake up in the morning to a log of experiments and (hopefully) better research."

**Key insight:** You don't touch the output files directly. Instead, you iterate on `program.md` to guide the agent's research direction.

## Directory Structure

```
project-name/
├── program.md      # Agent instructions (HUMAN edits this)
├── research.md     # Research output (AGENT edits this)
├── validate.sh     # Validation script (returns score 0-100)
├── history/        # Git history of all iterations
└── runs/           # Logs of each run
    └── YYYY-MM-DD-HHMMSS.log
```

## Quick Start

### 1. Initialize a Research Project

```bash
# Create new autoresearch project
SKILL_DIR="$HOME/moltbot/skills/autoresearch"
PROJECT="$HOME/clawd/research/my-prd-research"

mkdir -p "$PROJECT"
cp "$SKILL_DIR/templates/program.md" "$PROJECT/"
cp "$SKILL_DIR/templates/research.md" "$PROJECT/"
cp "$SKILL_DIR/templates/validate.sh" "$PROJECT/"
chmod +x "$PROJECT/validate.sh"

cd "$PROJECT"
git init
git add -A
git commit -m "autoresearch: initial setup"
```

### 2. Configure program.md

Edit `program.md` to define your research goal:

```markdown
# Research Program

## Objective

Research best practices for [topic] and produce comprehensive analysis.

## Constraints

- Focus on [specific area]
- Include practical examples
- Cite sources where applicable

## Iteration Rules

- Each iteration should improve clarity OR add new insights
- Do not remove content without replacing with something better
- Aim for 10-20% improvement per iteration

## Validation Criteria

- Completeness: covers all key aspects
- Accuracy: claims are supported
- Clarity: easy to understand
- Actionability: provides concrete next steps
```

### 3. Run a Single Iteration

```bash
# Agent reads program.md, improves research.md, validates, commits
cd "$PROJECT"

# Read current state
cat program.md
cat research.md

# Make improvements (agent does this)
# ... edit research.md ...

# Validate
SCORE=$(./validate.sh)
echo "Score: $SCORE"

# If improved, commit
git add research.md
git commit -m "autoresearch: iteration $ITERATION - score $SCORE"
```

### 4. Run Autonomous Loop (via cron)

Use OpenClaw cron to run iterations:

```javascript
cron({
  action: "add",
  job: {
    name: "autoresearch-my-project",
    schedule: { kind: "every", everyMs: 300000 }, // 5 minutes
    payload: {
      kind: "agentTurn",
      message:
        "Continue autoresearch at ~/clawd/research/my-project. Read program.md, improve research.md, validate, commit if improved.",
      timeoutSeconds: 240,
    },
    sessionTarget: "isolated",
    enabled: true,
  },
});
```

## Validation Script

The `validate.sh` script scores the current `research.md` from 0-100:

```bash
#!/bin/bash
# validate.sh - Score research quality

RESEARCH="research.md"

# Count quality metrics
WORD_COUNT=$(wc -w < "$RESEARCH")
SECTION_COUNT=$(grep -c '^##' "$RESEARCH")
HAS_EXAMPLES=$(grep -c 'example\|Example' "$RESEARCH")
HAS_CITATIONS=$(grep -c '\[.*\](.*)' "$RESEARCH")

# Calculate score (customize as needed)
SCORE=0
[ "$WORD_COUNT" -gt 500 ] && SCORE=$((SCORE + 25))
[ "$WORD_COUNT" -gt 1000 ] && SCORE=$((SCORE + 15))
[ "$SECTION_COUNT" -gt 3 ] && SCORE=$((SCORE + 20))
[ "$HAS_EXAMPLES" -gt 0 ] && SCORE=$((SCORE + 20))
[ "$HAS_CITATIONS" -gt 0 ] && SCORE=$((SCORE + 20))

echo "$SCORE"
```

## Research Agent Instructions

When running as a research agent (Beast/Nightcrawler):

### Per Iteration:

1. **Read** `program.md` fully - this is your directive
2. **Read** `research.md` current state
3. **Analyze** what can be improved based on program.md criteria
4. **Improve** one aspect meaningfully (don't try to fix everything at once)
5. **Validate** by running `./validate.sh`
6. **Compare** score to previous iteration (from git log)
7. **Commit** if improved, otherwise revert and try different approach
8. **Log** the iteration to `runs/TIMESTAMP.log`

### Commit Message Format:

```
autoresearch: [iteration N] score [X]→[Y]

- [What was changed]
- [Why it should improve score]
```

### Iteration Log Format:

```
=== Autoresearch Iteration ===
Timestamp: 2026-03-13T10:30:00Z
Previous Score: 45
Current Score: 52
Delta: +7
Action: COMMIT

Changes:
- Added section on error handling
- Expanded examples with code snippets

Reasoning:
program.md requested "practical examples" - previous version lacked code.
```

## Integration with X-Men Pipeline

For PRD research tasks assigned through the X-Men pipeline:

1. ORCHESTRATOR assigns research task to WRITER (Beast/Nightcrawler)
2. WRITER initializes autoresearch project
3. WRITER runs N iterations autonomously
4. WRITER posts progress to #blackbird every 5 iterations
5. WRITER delivers final research.md when score threshold reached or max iterations hit
6. ORCHESTRATOR reviews and either accepts or adjusts program.md for another round

## Commands Reference

### Initialize

```bash
$HOME/moltbot/skills/autoresearch/scripts/init.sh <project-name> [template]
```

### Single Iteration

```bash
$HOME/moltbot/skills/autoresearch/scripts/iterate.sh <project-dir>
```

### Check History

```bash
cd <project-dir>
git log --oneline | head -20
git diff HEAD~5 research.md  # Last 5 iterations
```

### Get Best Score

```bash
git log --oneline | grep 'score' | head -1
```

## Best Practices

1. **Small iterations** - Change one thing at a time for clean history
2. **Clear program.md** - Vague instructions = vague results
3. **Meaningful validation** - validate.sh should reflect actual quality
4. **Time-boxed runs** - 5 minutes per iteration is reasonable
5. **Review periodically** - Check git log, adjust program.md as needed

## Example Research Topics

- PRD research for new features
- Competitive analysis
- Documentation improvements
- Code review summaries
- API design exploration
- Architecture decision records

## Troubleshooting

**Score not improving:**

- Check program.md constraints - too restrictive?
- Review recent git commits - is agent stuck in local optimum?
- Add more specific guidance to program.md

**Agent reverting too often:**

- Lower score threshold for committing
- Make validation criteria more granular

**Output too large:**

- Add word count limits to program.md
- Add "conciseness" to validation criteria
