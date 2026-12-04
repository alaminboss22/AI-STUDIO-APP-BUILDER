#!/data/data/com.termux/files/usr/bin/bash
source "$(dirname "$0")/common.sh"
echo "========== REQUIREMENT CHECK =========="
echo "RAM: $(get_ram_mb) MB ($(ram_mode "$(get_ram_mb)"))"
echo "Free storage:"
df -h "$HOME" | tail -1
for c in bash git curl unzip zip node npm java javac aapt2 d8 apksigner; do
  if command -v "$c" >/dev/null 2>&1; then echo "[OK] $c: $(command -v "$c")"; else echo "[MISSING] $c"; fi
done
echo "Android SDK: ${ANDROID_HOME:-$HOME/android-sdk}"
[ -f "${ANDROID_HOME:-$HOME/android-sdk}/android.jar" ] && echo "[OK] android.jar" || echo "[MISSING] android.jar"
echo "Note: Requirements vary by project and Android build method."
pause
