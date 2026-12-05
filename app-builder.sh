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
  device="$(getprop ro.product.model 2>/dev/null || echo Android)"
  kernel="$(uname -r 2>/dev/null || echo unknown)"
  shell_version="${BASH_VERSION%%(*}"
  printf '\n\033[1;32m       _    ___   ____  \033[0m     \033[1;32mAIAB SYSTEM\033[0m\n'
  printf '\033[1;32m      / \\  |_ _| | __ ) \033[0m    \033[1;37mOS      : Android\033[0m\n'
  printf '\033[1;32m     / _ \\  | |  |  _ \\ \033[0m   \033[1;37mDevice  : %s\033[0m\n' "$device"
  printf '\033[1;32m    / ___ \\ | |  | |_) |\033[0m   \033[1;37mKernel  : %s\033[0m\n' "$kernel"
  printf '\033[1;32m   /_/   \\_\\___| |____/ \033[0m   \033[1;37mShell   : Bash %s\033[0m\n' "$shell_version"
  printf '\033[1;32m      AI STUDIO APP BUILDER\033[0m  \033[1;37mRAM     : %s MB\033[0m\n' "$ram"
  printf '\033[1;32m      Created by Al Amin\033[0m     \033[1;37mMode    : %s\033[0m\n' "$mode"
  printf '\n\033[1;36mWORKSPACE\033[0m\n'
  printf '\033[1;37m%s\033[0m\n' "$ROOT"
  printf '\033[1;36m================================================\033[0m\n'
  printf '\033[1;36m  BUILD & SIGNING\033[0m\n'
  printf '\033[1;36m  [01]\033[0m Build Release APK\n'
  printf '\033[1;36m  [02]\033[0m Build AAB\n'
  printf '\033[1;36m  [03]\033[0m Sign APK\n'
  printf '\033[1;36m  [04]\033[0m Verify APK Signature\n'
  printf '\n\033[1;36m  SYSTEM TOOLS\033[0m\n'
  printf '\033[1;36m  [05]\033[0m Check Build Environment\n'
  printf '\033[1;36m  [06]\033[0m Create Signing Key\n'
  printf '\033[1;36m  [00]\033[0m Exit\n'
  printf '\033[1;36m================================================\033[0m\n'
  printf '\n\033[1;37mSelect option: \033[0m'
  read -r choice
  case "$choice" in
    1|01) "$SCRIPT_DIR/scripts/build-web-apk.sh" ;;
    2|02) "$SCRIPT_DIR/scripts/build-aab.sh" ;;
    3|03) "$SCRIPT_DIR/scripts/sign-apk.sh" ;;
    4|04) "$SCRIPT_DIR/scripts/verify-apk-signature.sh" ;;
    5|05) "$SCRIPT_DIR/scripts/check-requirements.sh" ;;
    6|06) "$SCRIPT_DIR/scripts/create-signing-key.sh" ;;
    0|00) show_exit_screen; exit 0 ;;
    *) echo "Invalid option."; pause ;;
  esac
done
