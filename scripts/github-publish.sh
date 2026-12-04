#!/data/data/com.termux/files/usr/bin/bash
set -e
echo "GITHUB PUBLISH HELPER"
echo "Create an empty repository on GitHub.com first."
read -r -p "Paste repository HTTPS URL: " URL
if [[ "$URL" != https://github.com/* ]]; then
  echo "[ERROR] Expected a GitHub HTTPS repository URL."
  exit 1
fi
git init
git add .
git commit -m "Initial release"
git branch -M main
git remote remove origin 2>/dev/null || true
git remote add origin "$URL"
git push -u origin main
echo "[SUCCESS] Push completed."
