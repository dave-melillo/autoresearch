#!/bin/bash
# autoresearch/scripts/init.sh - Initialize a new autoresearch project
# Usage: init.sh <project-name> [template]

set -e

SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT_NAME="${1:-autoresearch-$(date +%Y%m%d-%H%M%S)}"
TEMPLATE="${2:-default}"
BASE_DIR="${AUTORESEARCH_DIR:-$HOME/clawd/research}"
PROJECT_DIR="$BASE_DIR/$PROJECT_NAME"

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🔬 Autoresearch: Initializing project${NC}"
echo "   Project: $PROJECT_NAME"
echo "   Location: $PROJECT_DIR"

# Create project directory
if [ -d "$PROJECT_DIR" ]; then
    echo -e "${RED}Error: Project directory already exists${NC}"
    exit 1
fi

mkdir -p "$PROJECT_DIR"
mkdir -p "$PROJECT_DIR/runs"
mkdir -p "$PROJECT_DIR/history"

# Copy templates
cp "$SKILL_DIR/templates/program.md" "$PROJECT_DIR/"
cp "$SKILL_DIR/templates/research.md" "$PROJECT_DIR/"
cp "$SKILL_DIR/templates/validate.sh" "$PROJECT_DIR/"
chmod +x "$PROJECT_DIR/validate.sh"

# Create .gitignore
cat > "$PROJECT_DIR/.gitignore" << 'EOF'
runs/
*.log
.DS_Store
EOF

# Create iteration tracker
cat > "$PROJECT_DIR/.autoresearch" << EOF
# Autoresearch Project Config
PROJECT_NAME="$PROJECT_NAME"
CREATED_AT="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
ITERATION=0
BEST_SCORE=0
TARGET_SCORE=80
MAX_ITERATIONS=50
ITERATION_TIMEOUT_SEC=300
EOF

# Initialize git repo
cd "$PROJECT_DIR"
git init --quiet
git add -A
git commit -m "autoresearch: initial setup for $PROJECT_NAME" --quiet

echo -e "${GREEN}✅ Project initialized${NC}"
echo ""
echo "Next steps:"
echo "  1. Edit program.md to define your research goal"
echo "  2. Run iterations with: $SKILL_DIR/scripts/iterate.sh $PROJECT_DIR"
echo "  3. Check progress with: git log --oneline"
echo ""
echo "Project path: $PROJECT_DIR"
