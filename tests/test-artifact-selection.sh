#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export AIAB_HOME="$TMP/aiab"
mkdir -p "$AIAB_HOME"/{logs,tmp,output,projects}

# The conventional app module wins over feature/library module release outputs.
mkdir -p "$TMP/project/app/build/outputs/apk/release" "$TMP/project/feature/build/outputs/apk/release"
touch "$TMP/project/app/build/outputs/apk/release/app-release.apk"
touch "$TMP/project/feature/build/outputs/apk/release/feature-release.apk"
source "$REPO_ROOT/scripts/common.sh"
picked="$(select_gradle_release_artifact apk "$TMP/project")"
[[ "$picked" == "$TMP/project/app/build/outputs/apk/release/app-release.apk" ]] || {
  echo "[FAIL] App module APK was not selected: $picked" >&2; exit 1;
}
echo "[PASS] Conventional app module APK selection"

# When no app module exists, never silently take the first variant.
mkdir -p "$TMP/multiple/alpha/build/outputs/bundle/release" "$TMP/multiple/beta/build/outputs/bundle/release"
touch "$TMP/multiple/alpha/build/outputs/bundle/release/alpha-release.aab"
touch "$TMP/multiple/beta/build/outputs/bundle/release/beta-release.aab"
picked="$(printf '2\n' | select_gradle_release_artifact aab "$TMP/multiple")"
[[ "$picked" == "$TMP/multiple/beta/build/outputs/bundle/release/beta-release.aab" ]] || {
  echo "[FAIL] Interactive AAB selection returned: $picked" >&2; exit 1;
}
echo "[PASS] Explicit AAB variant selection"

if select_gradle_release_artifact apk "$TMP/empty" >/dev/null 2>&1; then
  echo "[FAIL] Missing artifact was accepted." >&2; exit 1
fi
echo "[PASS] Missing artifact rejected"

# Path prompts accept documented Android paths and quoted filenames.
mapped="$(normalize_user_path '/storage/emulated/0/Download/My App.apk')"
[[ "$mapped" == "$HOME/storage/shared/Download/My App.apk" ]] || {
  echo "[FAIL] Android storage path mapping: $mapped" >&2; exit 1;
}
quoted="$(normalize_user_path '"$HOME/storage/shared/Download/My App.apk"')"
[[ "$quoted" == "$HOME/storage/shared/Download/My App.apk" ]] || {
  echo "[FAIL] Quoted path normalization: $quoted" >&2; exit 1;
}
echo "[PASS] Android and quoted path normalization"
