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
  printf "${C_BORDER}╔══════════════════════════════════════════════════╗${C_RESET}\n"
  printf "${C_TITLE}       Android Build & Signer Toolkit${C_RESET}\n"
  printf "${C_BORDER}╟──────────────────────────────────────────────────╢${C_RESET}\n"
  # Menu layout: icon first, option number second, bold label last.
  printf "\\033[1;36m║  \\033[1;37m🚀  [1]  𝗕𝗨𝗜𝗟𝗗 𝗥𝗘𝗟𝗘𝗔𝗦𝗘 𝗔𝗣𝗞\\033[1;36m  ║\\033[0m\\n"
  printf "\\033[1;32m║  \\033[1;37m📦  [2]  𝗕𝗨𝗜𝗟𝗗 𝗔𝗔𝗕\\033[1;32m                     ║\\033[0m\\n"
  printf "\\033[1;35m║  \\033[1;37m🛡️  [3]  𝗦𝗜𝗚𝗡 𝗔𝗣𝗞\\033[1;35m                       ║\\033[0m\\n"
  printf "\\033[1;33m║  \\033[1;37m🔍  [4]  𝗩𝗘𝗥𝗜𝗙𝗬 𝗔𝗣𝗞 𝗦𝗜𝗚𝗡𝗔𝗧𝗨𝗥𝗘\\033[1;33m      ║\\033[0m\\n"
  printf "\\033[1;32m║  \\033[1;37m⚙️  [5]  𝗖𝗛𝗘𝗖𝗞 𝗕𝗨𝗜𝗟𝗗 𝗘𝗡𝗩𝗜𝗥𝗢𝗡𝗠𝗘𝗡𝗧\\033[1;32m║\\033[0m\\n"
  printf "\\033[1;34m║  \\033[1;37m🔐  [6]  𝗖𝗥𝗘𝗔𝗧𝗘 𝗦𝗜𝗚𝗡𝗜𝗡𝗚 𝗞𝗘𝗬\\033[1;34m          ║\\033[0m\\n"
  printf "\\033[1;31m║  \\033[1;37m🚪  [0]  𝗘𝗫𝗜𝗧\\033[1;31m                               ║\\033[0m\\n"
  printf "[1;36m╚══════════════════════════════════════════════════╝[0m\n"
  printf "${C_BORDER}==================================================${C_RESET}\n"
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
