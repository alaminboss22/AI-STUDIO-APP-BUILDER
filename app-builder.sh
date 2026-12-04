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
  C_RESET='\033[0m'
  C_BORDER='\033[1;36m'
  C_TITLE='\033[1;35m'
  C_BRAND='\033[1;31m'
  C_AUTHOR='\033[1;33m'
  C_INFO='\033[1;32m'
  C_PATH='\033[0;36m'
  C_NUM='\033[1;33m'
  C_MENU='\033[1;37m'
  C_EXIT='\033[1;31m'
  printf "${C_BORDER}==================================================${C_RESET}\n"
  printf "${C_TITLE}           AI STUDIO APP BUILDER${C_RESET}\n"
  printf "${C_BRAND}                 TERMUX TOOL${C_RESET}\n"
  printf "${C_BORDER}==================================================${C_RESET}\n"
  printf "${C_AUTHOR}                 Created by Al Amin${C_RESET}\n"
  printf "${C_INFO}  RAM: %s MB | Build Mode: %s${C_RESET}\n" "$ram" "$mode"
  printf "  Workspace: ${C_PATH}%s${C_RESET}\n" "$ROOT"
  printf "${C_BORDER}--------------------------------------------------${C_RESET}\n"
  printf "  ${C_NUM}[1]${C_RESET} ${C_MENU}Import Google AI Studio ZIP Project${C_RESET}\n"
  printf "  ${C_NUM}[2]${C_RESET} ${C_MENU}Build APK (Web or Android Gradle)${C_RESET}\n"
  printf "  ${C_NUM}[3]${C_RESET} ${C_MENU}Build Play Store AAB (Gradle project)${C_RESET}\n"
  printf "  ${C_NUM}[4]${C_RESET} ${C_MENU}Check Build Requirements${C_RESET}\n"
  printf "  ${C_NUM}[5]${C_RESET} ${C_MENU}Open Workspace / Output${C_RESET}\n"
  printf "  ${C_NUM}[6]${C_RESET} ${C_MENU}Build History / Logs${C_RESET}\n"
  printf "  ${C_NUM}[7]${C_RESET} ${C_MENU}About / GitHub${C_RESET}\n"
  printf "  ${C_NUM}[8]${C_RESET} ${C_MENU}Setup Android SDK Platform${C_RESET}\n"
  printf "  ${C_EXIT}[0] Exit${C_RESET}\n"
  printf "${C_BORDER}==================================================${C_RESET}\n"
  printf '\033[1;35mSelect an option: \033[0m'
  read -r choice
  case "$choice" in
    1) "$SCRIPT_DIR/scripts/import-project.sh" ;;
    2) "$SCRIPT_DIR/scripts/build-web-apk.sh" ;;
    3) "$SCRIPT_DIR/scripts/build-aab.sh" ;;
    4) "$SCRIPT_DIR/scripts/check-requirements.sh" ;;
    5) echo "Workspace: $ROOT"; echo "Output: $ROOT/output"; termux-open "$ROOT" 2>/dev/null || true; pause ;;
    6) ls -lt "$ROOT/logs" 2>/dev/null | head -20; pause ;;
    7) cat "$SCRIPT_DIR/README.md"; pause ;;
    8) "$SCRIPT_DIR/scripts/setup-android-sdk.sh"; pause ;;
    0) show_exit_screen; read -r; exec "$SCRIPT_DIR/app-builder.sh" ;;
    *) echo "Invalid option."; pause ;;
  esac
done
