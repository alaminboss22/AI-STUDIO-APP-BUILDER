#!/data/data/com.termux/files/usr/bin/bash
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"

clear 2>/dev/null || true
RAM_MB="$(get_ram_mb)"
MODE="$(ram_mode "$RAM_MB")"
printf '\\033[1;36m╭──────────────────────────────────────────────────╮\\033[0m\\n'
printf '\\033[1;36m│\\033[0m  \\033[1;35m🔐  RELEASE SIGNING KEY\\033[0m                       \\033[1;36m│\\033[0m\\n'
printf '\\033[1;36m├──────────────────────────────────────────────────┤\\033[0m\\n'
printf '\\033[1;32m│  AI STUDIO APP BUILDER  •  SECURITY SETUP       │\\033[0m\\n'
printf '\\033[1;36m╰──────────────────────────────────────────────────╯\\033[0m\\n'
printf '\\033[1;32m  Created by Al Amin\\033[0m\\n'
printf '\\033[1;32m  RAM: %s MB  •  Mode: %s\\033[0m\\n' "$RAM_MB" "$MODE"
printf '\\033[0;36m  Workspace: %s\\033[0m\\n\\n' "$ROOT"
printf '\\033[1;33m  ┌─ KEY MANAGER ────────────────────────────────┐\\033[0m\\n'
printf '\\033[1;37m  │  Reusable private key for APK / AAB signing │\\033[0m\\n'
printf '\\033[1;37m  │  Your keystore and password stay private.   │\\033[0m\\n'
printf '\\033[1;33m  └─────────────────────────────────────────────┘\\033[0m\\n\\n'

prepare_release_signing "AIAB" "upload"
status=$?
if [ "$status" -eq 0 ]; then
  printf '\\n\\033[1;32m╭────────────── KEY READY ──────────────╮\\033[0m\\n'
  printf '\\033[1;32m│  ✓ Signing key validated / created   │\\033[0m\\n'
  printf '\\033[1;32m│  ✓ Available for future APK and AAB  │\\033[0m\\n'
  printf '\\033[1;32m╰──────────────────────────────────────╯\\033[0m\\n'
  printf '\\033[1;36m  Key: %s/keys/aiab-release.jks\\033[0m\\n' "$ROOT"
  printf '\\033[1;33m  Keep a secure backup of key + password.\\033[0m\\n'
fi
pause
exit "$status"
