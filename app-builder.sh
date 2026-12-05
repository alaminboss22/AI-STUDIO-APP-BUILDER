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
  printf '\n'
  printf '################################\n'
  printf '# AI STUDIO APP BUILDER        #\n'
  printf '################################\n'
  printf '# Created by Al Amin           #\n'
  printf '# RAM: %-5s MB | %-11s #\n' "$ram" "$mode"
  printf '# Workspace:                  #\n'
  printf '# %s\n' "$ROOT"
  printf '################################\n'
  printf '\n'
  printf '  1 > Build Release APK\n'
  printf '  2 > Build AAB\n'
  printf '  3 > Sign APK\n'
  printf '  4 > Verify APK Signature\n'
  printf '  5 > Check Build Environment\n'
  printf '  6 > Create Signing Key\n'
  printf '  0 > Exit\n'
  printf '\n  COMMAND: '
  read -r choice
  case "$choice" in
    1) "$SCRIPT_DIR/scripts/build-web-apk.sh" ;;
    2) "$SCRIPT_DIR/scripts/build-aab.sh" ;;
    3) "$SCRIPT_DIR/scripts/sign-apk.sh" ;;
    4) "$SCRIPT_DIR/scripts/verify-apk-signature.sh" ;;
    5) "$SCRIPT_DIR/scripts/check-requirements.sh" ;;
    6) "$SCRIPT_DIR/scripts/create-signing-key.sh" ;;
    0) show_exit_screen; exit 0 ;;
    *) echo "Invalid option."; pause ;;
  esac
done
