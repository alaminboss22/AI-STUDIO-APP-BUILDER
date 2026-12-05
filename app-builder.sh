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
  printf '\033[1;32m      / \  |_ _| | __ ) \033[0m    \033[1;37mOS      : Android\033[0m\n'
  printf '\033[1;32m     / _ \  | |  |  _ \ \033[0m   \033[1;37mDevice  : %s\033[0m\n' "$device"
  printf '\033[1;32m    / ___ \ | |  | |_) |\033[0m   \033[1;37mKernel  : %s\033[0m\n' "$kernel"
  printf '\033[1;32m   /_/   \_\___| |____/ \033[0m   \033[1;37mShell   : Bash %s\033[0m\n' "$shell_version"
  printf '\033[1;32m      AI STUDIO APP BUILDER\033[0m  \033[1;37mRAM     : %s MB\033[0m\n' "$ram"
  printf '\033[1;32m      Created by Al Amin\033[0m     \033[1;37mMode    : %s\033[0m\n' "$mode"
  printf '\n\033[1;36mWORKSPACE\033[0m\n'
  printf '\033[1;37m%s\033[0m\n' "$ROOT"
  printf '\033[1;36m================================================\033[0m\n'
  printf '\033[1;36m  BUILD & SIGNING\033[0m\n'
  printf '\033[1;36m  [1]\033[0m 📦 Build Release APK\n'
  printf '\033[1;36m  [2]\033[0m 🚀 Build AAB\n'
  printf '\033[1;36m  [3]\033[0m 🔐 Sign APK\n'
  printf '\033[1;36m  [4]\033[0m 🛡️ Verify APK Signature\n'
  printf '\n\033[1;36m  SYSTEM TOOLS\033[0m\n'
  printf '\033[1;36m  [5]\033[0m 🧰 Check Build Environment\n'
  printf '\033[1;36m  [6]\033[0m 🔑 Create Signing Key\n'
  printf '\033[1;36m  [0]\033[0m 🚪 Exit\n'
  printf '\033[1;36m================================================\033[0m\n'
  printf '\n\033[1;37mSelect option: \033[0m'
  read -r choice
  launch_dashboard_action() {
    local number="$1" title="$2" icon="$3" script="$4"
    local ram_now mode_now device_now kernel_now shell_now action_status
    ram_now="$(get_ram_mb)"
    mode_now="$(ram_mode "$ram_now")"
    device_now="$(getprop ro.product.model 2>/dev/null || echo Android)"
    kernel_now="$(uname -r 2>/dev/null || echo unknown)"
    shell_now="${BASH_VERSION%%(*}"

    # Redraw the original full Main Dashboard identity/header above the action.
    clear 2>/dev/null || true
    printf '\n\033[1;32m       _    ___   ____  \033[0m     \033[1;32mAIAB SYSTEM\033[0m\n'
    printf '\033[1;32m      / \  |_ _| | __ ) \033[0m    \033[1;37mOS      : Android\033[0m\n'
    printf '\033[1;32m     / _ \  | |  |  _ \ \033[0m   \033[1;37mDevice  : %s\033[0m\n' "$device_now"
    printf '\033[1;32m    / ___ \ | |  | |_) |\033[0m   \033[1;37mKernel  : %s\033[0m\n' "$kernel_now"
    printf '\033[1;32m   /_/   \_\___| |____/ \033[0m   \033[1;37mShell   : Bash %s\033[0m\n' "$shell_now"
    printf '\033[1;32m      AI STUDIO APP BUILDER\033[0m  \033[1;37mRAM     : %s MB\033[0m\n' "$ram_now"
    printf '\033[1;32m      Created by Al Amin\033[0m     \033[1;37mMode    : %s\033[0m\n' "$mode_now"
    printf '\n\033[1;36mWORKSPACE\033[0m\n\033[1;37m%s\033[0m\n' "$ROOT"
    printf '\033[1;36m================================================\033[0m\n\n'

    printf '\033[1;36m╭──────────────────────────────────────────────╮\033[0m\n'
    printf '\033[1;36m│\033[0m \033[1;35m%s  %s\033[0m\n' "$icon" "$title"
    printf '\033[1;36m├──────────────────────────────────────────────┤\033[0m\n'
    printf '\033[1;32m│ AI STUDIO APP BUILDER • ACTION PANEL\033[0m\n'
    printf '\033[1;32m│ Created by Al Amin\033[0m\n'
    printf '\033[1;32m│ RAM: %s MB • Mode: %s\033[0m\n' "$ram_now" "$mode_now"
    printf '\033[1;36m╰──────────────────────────────────────────────╯\033[0m\n'
    printf '\033[1;36m📁 WORKSPACE\033[0m\n\033[1;37m%s\033[0m\n\n' "$ROOT"
    printf '\033[1;33m╭─ ACTION PANEL • OPTION %s ──────────────────╮\033[0m\n' "$number"
    printf '\033[1;37m│ %s\033[0m\n' "$title"
    printf '\033[1;33m╰──────────────────────────────────────────────╯\033[0m\n\n'

    # Preserve the original workflow scripts and their interactive prompts.
    "$SCRIPT_DIR/scripts/$script"
    action_status=$?
    return "$action_status"
  }
  case "$choice" in
    1|01) launch_dashboard_action 1 "BUILD RELEASE APK" "📦" "build-web-apk.sh" ;;
    2|02) launch_dashboard_action 2 "BUILD ANDROID AAB" "🚀" "build-aab.sh" ;;
    3|03) launch_dashboard_action 3 "SIGN APK" "🔐" "sign-apk.sh" ;;
    4|04) launch_dashboard_action 4 "VERIFY APK SIGNATURE" "🛡️" "verify-apk-signature.sh" ;;
    5|05) launch_dashboard_action 5 "BUILD ENVIRONMENT" "🧰" "check-requirements.sh" ;;
    6|06) launch_dashboard_action 6 "RELEASE SIGNING KEY" "🔑" "create-signing-key.sh" ;;
    0|00) show_exit_screen; exit 0 ;;
    *) echo "Invalid option."; pause ;;
  esac
done
