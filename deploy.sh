#!/usr/bin/env bash
# One-shot deploy of the MetaControl human-eval site to GitHub Pages.
# Usage:  bash gh_pages/deploy.sh  [repo-name]
#
# Idempotent: re-running just pushes new commits if anything changed.

set -euo pipefail

SRC_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
REPO_NAME="${1:-metacontrol-human-eval}"
TARGET="$HOME/$REPO_NAME"

# 1. Verify gh is installed
if ! command -v gh >/dev/null 2>&1; then
  echo "[deploy] gh CLI is not installed."
  echo "  Install:  brew install gh"
  echo "  Then:     gh auth login"
  exit 2
fi
if ! gh auth status >/dev/null 2>&1; then
  echo "[deploy] You need to authenticate gh first:"
  echo "  gh auth login"
  exit 2
fi

# 2. Stage repo content
if [ -d "$TARGET" ]; then
  echo "[deploy] $TARGET exists; refreshing files only."
  cp -R "$SRC_DIR"/. "$TARGET/"
else
  echo "[deploy] Copying $SRC_DIR -> $TARGET"
  cp -R "$SRC_DIR" "$TARGET"
fi
cd "$TARGET"

# 3. Init git if needed
if [ ! -d ".git" ]; then
  git init -b main
fi

# 4. Commit current state
git add -A
if git diff --cached --quiet; then
  echo "[deploy] No changes to commit."
else
  git commit -m "MetaControl human-eval interface"
fi

# 5. Create remote (or push to existing)
if ! gh repo view "$REPO_NAME" >/dev/null 2>&1; then
  echo "[deploy] Creating public repo $REPO_NAME"
  gh repo create "$REPO_NAME" --public --source=. --push
else
  echo "[deploy] Repo $REPO_NAME already exists; pushing."
  if ! git remote get-url origin >/dev/null 2>&1; then
    OWNER=$(gh api user --jq .login)
    git remote add origin "https://github.com/$OWNER/$REPO_NAME.git"
  fi
  git branch -M main
  git push -u origin main
fi

# 6. Enable GitHub Pages on /  on main
echo "[deploy] Enabling GitHub Pages..."
OWNER=$(gh api user --jq .login)
# 'gh repo edit --enable-pages' isn't always available; use API directly
gh api -X POST \
  "repos/$OWNER/$REPO_NAME/pages" \
  -f "source[branch]=main" \
  -f "source[path]=/" 2>/dev/null \
  || echo "[deploy] Pages may already be enabled (or your gh version doesn't expose this; enable manually under Settings > Pages)."

# 7. Print the URL
echo ""
echo "============================================================"
echo "Deployed.  Pages URL (live in ~30s):"
echo "  https://$OWNER.github.io/$REPO_NAME/"
echo ""
echo "Share with annotators (replace NAME):"
echo "  https://$OWNER.github.io/$REPO_NAME/?annotator=NAME"
echo "============================================================"
