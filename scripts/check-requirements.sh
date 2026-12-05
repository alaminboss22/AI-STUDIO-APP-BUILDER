#!/data/data/com.termux/files/usr/bin/bash
source "$(dirname "$0")/common.sh"
echo "========== REQUIREMENT CHECK =========="
echo "RAM: $(get_ram_mb) MB ($(ram_mode "$(get_ram_mb)"))"
echo "Free storage:"
df -h "$HOME" | tail -1
for c in bash git curl unzip zip node npm java javac keytool jarsigner aapt2 d8 apksigner zipalign termux-storage-get; do
  if command -v "$c" >/dev/null 2>&1; then echo "[OK] $c: $(command -v "$c")"; else echo "[MISSING] $c"; fi
done
SDK="${ANDROID_HOME:-$HOME/android-sdk}"
echo "Android SDK: $SDK"
if [ -s "$SDK/platforms/android-35/android.jar" ]; then
  echo "[OK] Android SDK Platform 35: $SDK/platforms/android-35/android.jar"
elif [ -s "$SDK/android.jar" ]; then
  echo "[OK] Legacy android.jar: $SDK/android.jar"
else
  echo "[MISSING] Android SDK Platform (android.jar)"
  echo "Select Build APK; SDK setup starts automatically if needed."
fi
echo "Termux:API Android companion app must also be installed separately for the File Picker."\necho "Direct APK: https://f-droid.org/repo/com.termux.api_1002.apk"\necho "Note: Requirements vary by project and Android build method."
pause
