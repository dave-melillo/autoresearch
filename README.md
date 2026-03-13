# Autoresearch 🔬

Autonomous AI research loops for X-Men agents, inspired by [Karpathy's autoresearch](https://github.com/karpathy/autoresearch).

> "Give an AI agent a task and let it experiment autonomously overnight. It modifies the output, validates the result, checks if it improved, keeps or discards, and repeats. You wake up in the morning to a log of experiments and better research."

## Concept

The original autoresearch trains LLMs overnight on a single GPU. This adaptation applies the same pattern to **research and document generation**:

| Original (GPU) | This Implementation |
|----------------|---------------------|
| AI iterates on `train.py` | AI iterates on `research.md` |
| Human iterates on `program.md` | Human iterates on `program.md` |
| Metric: val_loss | Metric: quality score (0-100) |
| Output: trained model | Output: refined document |

**Key insight:** You don't touch the research output directly. You iterate on `program.md` to guide the agent's direction.

## Quick Start

### 1. Initialize a Research Project

```bash
# Clone and set up
git clone https://github.com/dave-melillo/autoresearch.git
cd autoresearch

# Initialize a new research project
./scripts/init.sh "my-feature-research"

# This creates: ~/clawd/research/my-feature-research/
```

### 2. Configure Your Research Goal

Edit `program.md` in your project:

```markdown
# Research Program

## Objective
Research best practices for implementing WebSocket authentication in Node.js.

## Scope
- In scope: JWT tokens, session management, reconnection handling
- Out of scope: OAuth providers, SSO integration

## Constraints
- Maximum length: 2000 words
- Must include code examples
- Cite official documentation

## Validation Criteria
- Completeness: covers all key aspects
- Accuracy: claims are verifiable  
- Clarity: easy to understand
- Actionability: provides implementation steps

## Success Threshold
Target score: 80/100
```

### 3. Run Iterations

**Single iteration (manual):**
```bash
cd ~/clawd/research/my-feature-research
../scripts/iterate.sh .
```

**Continuous loop (via OpenClaw cron):**
```javascript
cron({
  action: "add",
  job: {
    name: "autoresearch-websocket-auth",
    schedule: { kind: "every", everyMs: 300000 }, // 5 minutes
    payload: { 
      kind: "agentTurn", 
      message: "Continue autoresearch at ~/clawd/research/my-feature-research. Read program.md, improve research.md, validate, commit if improved.",
      timeoutSeconds: 240
    },
    sessionTarget: "isolated",
    enabled: true
  }
})
```

### 4. Monitor Progress

```bash
# Check status
./scripts/status.sh ~/clawd/research/my-feature-research

# View iteration history
cd ~/clawd/research/my-feature-research
git log --oneline

# Compare versions
git diff HEAD~5 research.md
```

## Directory Structure

```
project-name/
├── program.md      # Your research directives (YOU edit this)
├── research.md     # Research output (AGENT edits this)
├── validate.sh     # Quality scoring script
├── .autoresearch   # Project config
├── runs/           # Iteration logs
└── .git/           # Version history
```

## How Validation Works

The `validate.sh` script scores `research.md` on four dimensions:

| Dimension | Points | Criteria |
|-----------|--------|----------|
| Completeness | 0-25 | Word count, section coverage |
| Accuracy | 0-25 | Citations, source references |
| Clarity | 0-25 | Structure, bullet points, examples |
| Actionability | 0-25 | Recommendations, action words |

Customize `validate.sh` for your specific needs:

```bash
# View score breakdown
VERBOSE=1 ./validate.sh research.md
```

## Integration with X-Men Pipeline

For PRD research tasks:

1. **ORCHESTRATOR** assigns research task to **WRITER** (Beast/Nightcrawler)
2. **WRITER** runs: `./scripts/init.sh "PRD-FEATURE-NAME"`
3. **WRITER** configures `program.md` based on requirements
4. **WRITER** runs iterations until target score reached
5. **WRITER** posts progress to #blackbird every 5 iterations
6. **WRITER** delivers final `research.md` to orchestrator

### Agent Instructions

When running as a research agent:

```markdown
## Per Iteration:
1. Read `program.md` - your directive
2. Read `research.md` - current state
3. Identify ONE thing to improve based on program.md
4. Make the improvement
5. Run `./validate.sh` to check score
6. If score improved: `git add research.md && git commit -m "autoresearch: iteration N - score X"`
7. If score didn't improve: revert and try different approach

## Commit Format:
autoresearch: [iteration N] score [X→Y]

- [What changed]
- [Why it should improve]
```

## Examples

### PRD Research

```markdown
# Research Program

## Objective
Research and document requirements for a CLI tool that manages Kubernetes secrets.

## Deliverable
A comprehensive PRD covering:
- User personas and use cases
- Feature requirements (must have, should have, nice to have)
- Technical constraints
- Acceptance criteria

## Validation Criteria
- Completeness: all sections filled
- Accuracy: claims match industry standards
- Clarity: non-technical stakeholders can understand
- Actionability: developer could implement from this doc
```

### Competitive Analysis

```markdown
# Research Program

## Objective
Analyze top 5 competitors in the API monitoring space.

## Deliverable
Comparison matrix with:
- Pricing tiers
- Key features
- Integration options
- Market positioning

## Success Threshold
Target score: 85/100 (need high accuracy for business decisions)
```

### Architecture Decision Record

```markdown
# Research Program

## Objective
Evaluate database options for a high-throughput event logging system.

## Deliverable
ADR document covering:
- Context and requirements
- Options considered (PostgreSQL, ClickHouse, TimescaleDB)
- Pros/cons analysis
- Recommendation with rationale

## Constraints
- Must cite official benchmarks
- Must include cost analysis
```

## Tips

1. **Small iterations** - Change one thing at a time for clean history
2. **Clear program.md** - Vague instructions = vague results  
3. **Meaningful validation** - Tune `validate.sh` to reflect actual quality
4. **Time-boxed runs** - 5 minutes per iteration is reasonable
5. **Review periodically** - Check git log, adjust program.md

## Troubleshooting

**Score not improving:**
- Check program.md - too restrictive?
- Review git log - stuck in local optimum?
- Add more specific guidance

**Agent reverting too often:**
- Lower commit threshold score delta
- Make validation criteria more granular

**Output too verbose:**
- Add word count limits to program.md
- Add "conciseness" to validation criteria

## License

MIT - Use freely, attribute kindly.

---

*Inspired by [Karpathy's autoresearch](https://github.com/karpathy/autoresearch). Adapted for document generation by the X-Men agent team.*
