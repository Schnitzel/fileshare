#!/bin/bash
# Lagoon Deployment Script for linx-server

set -e

PROJECT_NAME="fileshare"
GITHUB_USER="schnitzel"
GITHUB_REPO="https://github.com/${GITHUB_USER}/${PROJECT_NAME}.git"
REPO_PATH="/Users/michael/git/amazeeai/fileshare"

echo "=========================================="
echo "Linx-Server Lagoon Deployment Setup"
echo "=========================================="
echo ""

# Step 1: Verify GitHub CLI
echo "[1/7] Checking GitHub CLI..."
if ! command -v gh &> /dev/null; then
    echo "❌ GitHub CLI not found. Install with: brew install gh"
    echo "    Then run: gh auth login"
    exit 1
fi
echo "✅ GitHub CLI found"
echo ""

# Step 2: Check if repo exists on GitHub
echo "[2/7] Checking GitHub repository..."
if gh repo view "${GITHUB_USER}/${PROJECT_NAME}" 2>/dev/null; then
    echo "✅ Repository exists: ${GITHUB_REPO}"
else
    echo "⚠️  Repository not found. Creating..."
    gh repo create "${PROJECT_NAME}" --public --source="${REPO_PATH}" --remote=origin --push
    echo "✅ Repository created and code pushed"
fi
echo ""

# Step 3: Git setup verification
echo "[3/7] Verifying git repository..."
cd "${REPO_PATH}"
REMOTE=$(git remote get-url origin)
if [ "$REMOTE" == "$GITHUB_REPO" ]; then
    echo "✅ Git remote configured: $REMOTE"
else
    echo "⚠️  Updating git remote..."
    git remote set-url origin "$GITHUB_REPO"
    echo "✅ Git remote updated"
fi
echo ""

# Step 4: Push code to GitHub
echo "[4/7] Pushing code to GitHub..."
if git push -u origin main 2>/dev/null; then
    echo "✅ Code pushed to GitHub"
else
    echo "⚠️  Already pushed or no changes. Checking status..."
    git status
fi
echo ""

# Step 5: Verify Lagoon CLI
echo "[5/7] Checking Lagoon CLI..."
if ! command -v lagoon &> /dev/null; then
    echo "❌ Lagoon CLI not found"
    echo "    Install from: https://uselagoon.github.io/lagoon-cli/"
    echo ""
    echo "    Quick install (macOS):"
    echo "    brew tap uselagoon/lagoon-cli"
    echo "    brew install lagoon"
    exit 1
fi
echo "✅ Lagoon CLI found: $(lagoon version 2>/dev/null || echo 'installed')"
echo ""

# Step 6: Display Lagoon project addition instructions
echo "[6/7] Lagoon Project Addition Steps"
echo "========================================"
echo ""
echo "Run the following command to add the project to Lagoon:"
echo ""
echo "  lagoon add project \\"
echo "    -p ${PROJECT_NAME} \\"
echo "    -r ${GITHUB_REPO}"
echo ""
echo "Alternative: Use Lagoon UI"
echo "  1. Go to your Lagoon dashboard"
echo "  2. Click 'Add Project'"
echo "  3. Enter GitHub repository URL: ${GITHUB_REPO}"
echo "  4. Configure environments (dev/production)"
echo "  5. Save and trigger deployment"
echo ""

# Step 7: Local verification
echo "[7/7] Local Deployment Verification"
echo "========================================"
echo ""
echo "Current deployment status:"
echo ""
echo "Git Status:"
git status --short || echo "  ✅ Clean"
echo ""
echo "Git Commits:"
git log --oneline -3
echo ""
echo "Configuration Files:"
echo "  ✅ .lagoon.yml ($(wc -l < .lagoon.yml) lines)"
echo "  ✅ docker-compose.yml ($(wc -l < docker-compose.yml) lines)"
echo "  ✅ README.md ($(wc -l < README.md) lines)"
echo "  ✅ .gitignore"
echo ""

echo "=========================================="
echo "✅ Setup Complete!"
echo "=========================================="
echo ""
echo "Next actions:"
echo "1. Create GitHub repo (if not exists): gh repo create fileshare --public"
echo "2. Push code: git push -u origin main"
echo "3. Add to Lagoon: lagoon add project -p fileshare -r ${GITHUB_REPO}"
echo "4. Monitor deployment: lagoon deployment list -p fileshare"
echo ""
