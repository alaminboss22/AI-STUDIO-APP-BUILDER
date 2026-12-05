#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

echo "GITHUB PUBLISH HELPER"
echo "Publish the current Git project without replacing its existing origin."
ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || {
  echo "[ERROR] Run this helper from inside an existing Git repository."
  exit 1
}
cd "$ROOT"
read -r -p "Paste repository HTTPS URL: " URL
if [[ ! "$URL" =~ ^https://github\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+(\.git)?$ ]]; then
  echo "[ERROR] Enter a plain GitHub repository URL (no credentials, query, or extra path)."
  exit 1
fi

# Use a dedicated remote. Never remove or silently replace the user's origin.
REMOTE="aiab-publish"
if git remote get-url "$REMOTE" >/dev/null 2>&1; then
  EXISTING="$(git remote get-url "$REMOTE")"
  if [ "$EXISTING" != "$URL" ]; then
    echo "[ERROR] Remote '$REMOTE' already points to a different URL: $EXISTING"
    echo "[INFO] Review and change it manually; no remote was modified."
    exit 1
  fi
else
  git remote add "$REMOTE" "$URL"
fi

if ! git config user.name >/dev/null || ! git config user.email >/dev/null; then
  echo "[ERROR] Git author identity is not configured."
  echo "Set it with: git config user.name and git config user.email"
  exit 1
fi

git add -A
# Refuse to publish common private key, credential, and environment files.
if git diff --cached --name-only | grep -Eiq '(^|/)(\.env([^/]*|$)|credentials?[^/]*|secrets?[^/]*|[^/]*\.(keystore|jks|p12|pfx|pem|key))$'; then
  echo "[ERROR] A potentially sensitive file is staged. Review 'git status' and unstage it before publishing."
  exit 1
fi

if ! git diff --cached --quiet; then
  git commit -m "Initial release"
else
  echo "[INFO] No staged changes; using the existing commit."
fi

git push "$REMOTE" HEAD:main
echo "[SUCCESS] Push completed to $REMOTE (remote main)."
