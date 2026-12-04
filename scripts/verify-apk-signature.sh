#!/data/data/com.termux/files/usr/bin/bash
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"
printf '\033[1;33m========== VERIFY APK SIGNATURE ==========\033[0m\n'
command -v apksigner >/dev/null 2>&1 || { echo "[ERROR] apksigner is missing. Run Check Build Environment."; pause; exit 1; }
read -r -p "APK file path to verify: " APK
APK="${APK/#\~/$HOME}"
[ -s "$APK" ] || { echo "[ERROR] APK file not found: $APK"; pause; exit 1; }
echo "[INFO] Checking APK signature and certificate details..."
if apksigner verify --verbose --print-certs "$APK"; then
  echo "[SUCCESS] APK signature verified."
else
  echo "[ERROR] APK signature is invalid, missing, or incompatible."
fi
pause
