#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"

SDK_ROOT="${ANDROID_HOME:-$HOME/android-sdk}"
API_LEVEL=35
PLATFORM_DIR="$SDK_ROOT/platforms/android-$API_LEVEL"
ANDROID_JAR="$PLATFORM_DIR/android.jar"
ARCHIVE="$ROOT/downloads/android-platform-$API_LEVEL.zip"
TEMP_DIR="$ROOT/tmp/android-platform-$API_LEVEL"
URL="https://dl.google.com/android/repository/platform-35_r02.zip"

if [ -f "$ANDROID_JAR" ]; then
  echo "[OK] Android SDK Platform $API_LEVEL already installed: $ANDROID_JAR"
  exit 0
fi

for command_name in curl unzip; do
  command -v "$command_name" >/dev/null 2>&1 || {
    echo "[ERROR] Required command missing: $command_name"
    exit 1
  }
done

mkdir -p "$SDK_ROOT/platforms" "$ROOT/downloads" "$ROOT/tmp"
AVAILABLE_KB="$(df -Pk "$SDK_ROOT" | awk 'NR==2 {print $4}')"
if [ "${AVAILABLE_KB:-0}" -lt 250000 ]; then
  echo "[ERROR] At least 250 MB free storage is recommended for SDK setup."
  exit 1
fi

printf "\n\033[1;33m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m\n"
printf "\033[1;33m  IMPORTANT: ANDROID SDK PLATFORM %s IS REQUIRED\033[0m\n" "$API_LEVEL"
printf "\033[1;33m  To continue APK build, press ENTER or type Y.\033[0m\n"
printf "\033[1;33m  Type N only if you want to cancel SDK setup.\033[0m\n"
printf "\033[1;33m  Official Google download: about 60-70 MB.\033[0m\n"
printf "\033[1;33m  Wait until download and installation finish; keep Termux open.\033[0m\n"
printf "\033[1;33m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m\n\n"
read -r -p $'
