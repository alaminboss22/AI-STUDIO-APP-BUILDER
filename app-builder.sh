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
  C_RESET='\\033[0m'
  C_BORDER='\\033[1;36m'
  C_TITLE='\\033[1;35m'
  C_INFO='\\033[1;32m'
  C_PATH='\\033[0;36m'
  C_MENU='\\033[0;37m'
  C_EXIT='\\033[1;31m'
  printf "\\n%b\\n" "${C_BORDER}┌──────────────────────────────────────────┐${C_RESET}"
  printf "%b\\n" "${C_TITLE}│          AI STUDIO APP BUILDER          │${C_RESET}"
  printf "%b\\n" "${C_BORDER}└──────────────────────────────────────────┘${C_RESET}"
  printf "\\n"
  printf "%b\\n" "${C_INFO}  Created by Al Amin${C_RESET}"
  printf "%b\\n" "${C_INFO}  RAM: ${ram} MB  •  Mode: ${mode}${C_RESET}"
  printf "%b\\n" "  Workspace: ${C_PATH}${ROOT}${C_RESET}"
  printf "\\n%b\\n" "${C_BORDER}┌──────────────────────────────────────────┐${C_RESET}"
  printf "%b\\n" "${C_TITLE}│             MAIN MENU                   │${C_RESET}"
  printf "%b\\n" "${C_BORDER}├──────────────────────────────────────────┤${C_RESET}"
  printf "%b\\n" "${C_BORDER}│${C_RESET}  ${C_INFO}🚀  [1]${C_RESET}  ${C_MENU}Build Release APK${C_RESET}             ${C_BORDER}│${C_RESET}"
  printf "%b\\n" "${C_BORDER}│${C_RESET}  ${C_INFO}📦  [2]${C_RESET}  ${C_MENU}Build AAB${C_RESET}                     ${C_BORDER}│${C_RESET}"
  printf "%b\\n" "${C_BORDER}│${C_RESET}  ${C_TITLE}🛡️  [3]${C_RESET}  ${C_MENU}Sign APK${C_RESET}                       ${C_BORDER}│${C_RESET}"
  printf "%b\\n" "${C_BORDER}│${C_RESET}  ${C_INFO}🔍  [4]${C_RESET}  ${C_MENU}Verify APK Signature${C_RESET}            ${C_BORDER}│${C_RESET}"
  printf "%b\\n" "${C_BORDER}│${C_RESET}  ${C_INFO}⚙️  [5]${C_RESET}  ${C_MENU}Check Build Environment${C_RESET}        ${C_BORDER}│${C_RESET}"
  printf "%b\\n" "${C_BORDER}│${C_RESET}  ${C_PATH}🔐  [6]${C_RESET}  ${C_MENU}Create Signing Key${C_RESET}              ${C_BORDER}│${C_RESET}"
  printf "%b\\n" "${C_BORDER}│${C_RESET}  ${C_EXIT}🚪  [0]${C_RESET}  ${C_MENU}Exit${C_RESET}                            ${C_BORDER}│${C_RESET}"
  printf "%b\\n" "${C_BORDER}└──────────────────────────────────────────┘${C_RESET}"
  printf "\\n"
  printf '\033[1;35mSelect an option: \033[0m'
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
