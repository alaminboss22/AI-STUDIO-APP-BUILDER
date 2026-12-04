#!/data/data/com.termux/files/usr/bin/bash
set -u
ROOT="${AIAB_HOME:-$HOME/.ai-studio-app-builder}"
mkdir -p "$ROOT"/{projects,output,logs,tmp}
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/scripts/common.sh"
while true; do
  clear 2>/dev/null || true
  ram="$(get_ram_mb)"
  mode="$(ram_mode "$ram")"
  echo "=================================================="
  echo "           AI STUDIO APP BUILDER"
  echo "                 TERMUX TOOL"
  echo "=================================================="
  echo "                 Created by Al Amin"
  echo "  RAM: ${ram} MB | Build Mode: $mode"
  echo "  Workspace: $ROOT"
  echo "--------------------------------------------------"
  echo "  [1] Import Google AI Studio ZIP Project"
  echo "  [2] Build APK (Web or Android Gradle)"
  echo "  [3] Build Play Store AAB (Gradle project)"
  echo "  [4] Check Build Requirements"
  echo "  [5] Open Workspace / Output"
  echo "  [6] Build History / Logs"
  echo "  [7] About / GitHub"
  echo "  [8] Setup Android SDK Platform"
  echo "  [0] Exit"
  echo "=================================================="
  read -r -p "Select an option: " choice
  case "$choice" in
    1) "$SCRIPT_DIR/scripts/import-project.sh" ;;
    2) "$SCRIPT_DIR/scripts/build-web-apk.sh" ;;
    3) "$SCRIPT_DIR/scripts/build-aab.sh" ;;
    4) "$SCRIPT_DIR/scripts/check-requirements.sh" ;;
    5) echo "Workspace: $ROOT"; echo "Output: $ROOT/output"; termux-open "$ROOT" 2>/dev/null || true; pause ;;
    6) ls -lt "$ROOT/logs" 2>/dev/null | head -20; pause ;;
    7) cat "$SCRIPT_DIR/README.md"; pause ;;
    8) "$SCRIPT_DIR/scripts/setup-android-sdk.sh"; pause ;;
    0) exit 0 ;;
    *) echo "Invalid option."; pause ;;
  esac
done
