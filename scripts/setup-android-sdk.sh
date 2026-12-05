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
read -r -p 
case "${answer:-Y}" in
  n|N|no|NO) echo "[CANCELLED] SDK setup skipped."; exit 1 ;;
esac

rm -rf "$TEMP_DIR"
mkdir -p "$TEMP_DIR"
if [ ! -s "$ARCHIVE" ]; then
  printf "\033[1;33m[1/3] Downloading official Android SDK Platform %s...\033[0m\n" "$API_LEVEL"
  printf "\033[1;33mPlease wait. Keep Termux open until setup completes.\033[0m\n"
  curl -fL --retry 3 --retry-delay 2 "$URL" -o "$ARCHIVE"
fi

printf "\033[1;33m[2/3] Extracting platform files...\033[0m\n"
unzip -q "$ARCHIVE" -d "$TEMP_DIR"
FOUND_JAR="$(find "$TEMP_DIR" -type f -name android.jar -print -quit)"
[ -n "$FOUND_JAR" ] || {
  echo "[ERROR] Download archive did not contain android.jar. Archive retained for inspection."
  exit 1
}
FOUND_DIR="$(dirname "$FOUND_JAR")"
mkdir -p "$PLATFORM_DIR"
cp -a "$FOUND_DIR"/. "$PLATFORM_DIR"/
[ -s "$ANDROID_JAR" ] || {
  echo "[ERROR] SDK verification failed: android.jar missing after extraction."
  exit 1
}

# Persist SDK_HOME only when the user's shell has no explicit setting.
# Never append the default path over a custom ANDROID_HOME configuration.
if ! grep -Eq '^[[:space:]]*(export[[:space:]]+)?ANDROID_HOME=' "$HOME/.bashrc" 2>/dev/null; then
  printf -v SDK_ROOT_QUOTED '%q' "$SDK_ROOT"
  printf '\n# AI Studio App Builder Android SDK\nexport ANDROID_HOME=%s\n' "$SDK_ROOT_QUOTED" >> "$HOME/.bashrc"
fi
export ANDROID_HOME="$SDK_ROOT"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"

printf "\033[1;33m[3/3] Verifying installation...\033[0m\n"
echo "[SUCCESS] Android SDK Platform $API_LEVEL installed."
echo "android.jar: $ANDROID_JAR"
echo "ANDROID_HOME: $ANDROID_HOME"
echo "Run 'source ~/.bashrc' to refresh the environment in other Termux sessions."
\033[1;33mDownload and install now? [Y/n] (ENTER = YES): \033[0m' answer
case "${answer:-Y}" in
  n|N|no|NO) echo "[CANCELLED] SDK setup skipped."; exit 1 ;;
esac

rm -rf "$TEMP_DIR"
mkdir -p "$TEMP_DIR"
if [ ! -s "$ARCHIVE" ]; then
  echo "[1/3] Downloading official Android SDK Platform $API_LEVEL..."
  curl -fL --retry 3 --retry-delay 2 "$URL" -o "$ARCHIVE"
fi

echo "[2/3] Extracting platform files..."
unzip -q "$ARCHIVE" -d "$TEMP_DIR"
FOUND_JAR="$(find "$TEMP_DIR" -type f -name android.jar -print -quit)"
[ -n "$FOUND_JAR" ] || {
  echo "[ERROR] Download archive did not contain android.jar. Archive retained for inspection."
  exit 1
}
FOUND_DIR="$(dirname "$FOUND_JAR")"
mkdir -p "$PLATFORM_DIR"
cp -a "$FOUND_DIR"/. "$PLATFORM_DIR"/
[ -s "$ANDROID_JAR" ] || {
  echo "[ERROR] SDK verification failed: android.jar missing after extraction."
  exit 1
}

# Persist SDK_HOME only when the user's shell has no explicit setting.
# Never append the default path over a custom ANDROID_HOME configuration.
if ! grep -Eq '^[[:space:]]*(export[[:space:]]+)?ANDROID_HOME=' "$HOME/.bashrc" 2>/dev/null; then
  printf -v SDK_ROOT_QUOTED '%q' "$SDK_ROOT"
  printf '\n# AI Studio App Builder Android SDK\nexport ANDROID_HOME=%s\n' "$SDK_ROOT_QUOTED" >> "$HOME/.bashrc"
fi
export ANDROID_HOME="$SDK_ROOT"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"

echo "[3/3] Verifying installation..."
echo "[SUCCESS] Android SDK Platform $API_LEVEL installed."
echo "android.jar: $ANDROID_JAR"
echo "ANDROID_HOME: $ANDROID_HOME"
echo "Run 'source ~/.bashrc' to refresh the environment in other Termux sessions."
