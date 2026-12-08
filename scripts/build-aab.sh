#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"

echo "========== RELEASE AAB BUILD =========="
if ! select_project; then
  if [ "${PROJECT_SELECTION_BACK:-0}" = "1" ]; then exit 0; fi
  pause
  exit 1
fi

# Repair required Termux packages before Gradle/npm work begins.
bash "$SCRIPT_DIR/ensure-termux-packages.sh"
# Configure SDK/JDK environment and expose sdkmanager on PATH.
bash "$SCRIPT_DIR/setup-android-sdk-env.sh"
# Recover broken Termux-native AAPT2 runtime before Gradle configuration.
bash "$SCRIPT_DIR/repair-termux-aapt2.sh"

LOG="$(log_file)"
mkdir -p "$ROOT/logs"
exec > >(tee "$LOG" | highlight_build_errors) 2>&1
BUILD_LOG="$ROOT/logs/aab-gradle-$(date +%Y%m%d-%H%M%S).log"
trap 'handle_build_error "$?" "$LINENO" "$BASH_COMMAND"' ERR

# Find an Android Gradle project inside the selected folder if needed.
if ! { [ -f "$PROJECT/gradlew" ] && { [ -f "$PROJECT/build.gradle" ] || [ -f "$PROJECT/build.gradle.kts" ]; }; }; then
  while IFS= read -r wrapper; do
    candidate="$(dirname "$wrapper")"
    if { [ -f "$candidate/build.gradle" ] || [ -f "$candidate/build.gradle.kts" ]; }; then PROJECT="$candidate"; break; fi
  done < <(find "$PROJECT" -mindepth 2 -maxdepth 5 -type f -name gradlew -print 2>/dev/null | head -30)
fi

if ! { [ -f "$PROJECT/gradlew" ] && { [ -f "$PROJECT/build.gradle" ] || [ -f "$PROJECT/build.gradle.kts" ]; }; }; then
  echo "[NOT SUPPORTED] A web-only ZIP cannot directly produce a valid Android App Bundle."
  echo "Use Build APK for the WebView APK, or first create an Android Gradle project."
  pause
  exit 1
fi

command -v jarsigner >/dev/null 2>&1 || { echo "[ERROR] jarsigner is missing. Install OpenJDK 21."; pause; exit 1; }
echo "[INFO] Android Gradle project: $PROJECT"
# Read only Gradle files that exist (Groovy or Kotlin DSL).
GRADLE_FILES=()
for gradle_file in "$PROJECT/app/build.gradle" "$PROJECT/app/build.gradle.kts"; do
  [ -f "$gradle_file" ] && GRADLE_FILES+=("$gradle_file")
done
GRADLE_ALIAS=""
if [ "${#GRADLE_FILES[@]}" -gt 0 ]; then
  GRADLE_ALIAS="$(grep -hE 'keyAlias[[:space:]]*=' "${GRADLE_FILES[@]}" 2>/dev/null | sed -nE 's/.*keyAlias[[:space:]]*=[[:space:]]*"([^"]+)".*/\1/p' | head -1 || true)"
fi
[ -n "$GRADLE_ALIAS" ] || GRADLE_ALIAS="upload"
prepare_release_signing "$(basename "$PROJECT")" "$GRADLE_ALIAS" || { pause; exit 1; }
echo "[INFO] Build the release bundle; if unsigned, AIAB will sign it with your private release key."
export GRADLE_OPTS="-Xmx768m -XX:MaxMetaspaceSize=256m -Dorg.gradle.workers.max=1 -Dorg.gradle.parallel=false"
# Google Maven AAPT2 is Linux/glibc; use Android-native Termux ARM64 AAPT2.
AAPT2_BIN="$(command -v aapt2 2>/dev/null || true)"
if [ -z "$AAPT2_BIN" ] || [ ! -x "$AAPT2_BIN" ]; then
  echo "[ERROR] Termux ARM64 aapt2 is missing or not executable."
  echo "[FIX] Run: pkg install aapt2"
  pause
  exit 1
fi
if ! "$AAPT2_BIN" version >/dev/null 2>&1; then
  echo "[AAPT2 AUTO-FIX] Native AAPT2 failed. Updating Termux packages automatically..."
  if ! command -v pkg >/dev/null 2>&1; then
    echo "[ERROR] Termux pkg command is unavailable; cannot repair AAPT2."
    pause
    exit 1
  fi
printf "\n╔════════════ 📲 YOUR ACTION ════════════╗\n"
printf "║ 📦 STEP 1: Termux is updating packages.\n"
printf "║ ⚠️ If a sources.list question appears:\n"
printf "║ 👀 Keep the DEFAULT/current file option.\n"
printf "║ ↵ STEP 2: Press ENTER (do not type).\n"
printf "║ 🛡️ This keeps your current repository file.\n"
printf "║ ⏳ STEP 3: Wait; do not close Termux.\n"
printf "╚════════════════════════════════════════╝\n\n"
  pkg update -y && pkg reinstall aapt2 -y || {
    echo "[ERROR] Automatic AAPT2 package repair failed. Check network/repository and retry."
    pause
    exit 1
  }
  AAPT2_BIN="$(command -v aapt2 2>/dev/null || true)"
  if [ -z "$AAPT2_BIN" ] || ! "$AAPT2_BIN" version >/dev/null 2>&1; then
    echo "[ERROR] AAPT2 still cannot start after automatic package repair."
    echo "[INFO] Review Termux package output above."
    pause
    exit 1
  fi
  echo "[SUCCESS] AAPT2 repaired and verified. Continuing build..."
fi
GRADLE_AAPT2_OVERRIDE="-Pandroid.aapt2FromMavenOverride=$AAPT2_BIN"
echo "[AAPT2 FIX] Using verified Termux ARM64 AAPT2: $AAPT2_BIN"
# Establish the SDK root consistently and ensure a platform is present before
# Gradle runs. AAB builds must not depend on the APK workflow having run first.
export ANDROID_HOME="${ANDROID_HOME:-$HOME/android-sdk}"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"
if [ ! -s "$ANDROID_HOME/platforms/android-35/android.jar" ]; then
  echo "[SDK SETUP] Android SDK Platform 35 is missing. Starting setup..."
  bash "$SCRIPT_DIR/setup-android-sdk.sh" || {
    echo "[ERROR] Android SDK Platform setup did not complete."
    pause
    exit 1
  }
fi
[ -s "$ANDROID_HOME/platforms/android-35/android.jar" ] || {
  echo "[ERROR] Android SDK Platform 35 is still missing: $ANDROID_HOME/platforms/android-35/android.jar"
  pause
  exit 1
}
cd "$PROJECT"
BUILD_STATUS=0
set +e
bash ./gradlew --no-daemon --max-workers=1 "$GRADLE_AAPT2_OVERRIDE" bundleRelease 2>&1 | tee -a "$BUILD_LOG"
BUILD_STATUS=${PIPESTATUS[0]}
set -e

# Automatically install SDK packages/licenses reported by Gradle, then retry once.
  if [ "$BUILD_STATUS" -ne 0 ] && grep -Eqi "Failed to install the following Android SDK packages|license|licence|not accepted|not been accepted|SDK packages" "$BUILD_LOG"; then
  mapfile -t SDK_PACKAGES < <(grep -oE "(build-tools|platforms|platform-tools|cmdline-tools);[A-Za-z0-9._-]+" "$BUILD_LOG" | sort -u)
  if [ "${#SDK_PACKAGES[@]}" -eq 0 ]; then
    echo "[SDK AUTO-FIX] Gradle reported an SDK license/package issue, but no package IDs were read from its log."
    echo "[INFO] Full log: $LOG"
  else
    echo "[SDK AUTO-FIX] Gradle requested SDK packages not ready on this device:"
    printf "  • %s\n" "${SDK_PACKAGES[@]}"
    if bash "$SCRIPT_DIR/ensure-sdk-packages.sh" "${SDK_PACKAGES[@]}"; then
      echo "[SDK AUTO-FIX] Packages installed and licenses accepted. Retrying AAB build once..."
      set +e
      bash ./gradlew --no-daemon --max-workers=1 "$GRADLE_AAPT2_OVERRIDE" bundleRelease 2>&1 | tee -a "$BUILD_LOG"
      BUILD_STATUS=${PIPESTATUS[0]}
      set -e
    else
      echo "[SDK AUTO-FIX] Automatic SDK setup failed; see the messages above and full build log."
    fi
  fi
fi

if [ "$BUILD_STATUS" -ne 0 ]; then
  echo "[ERROR] Gradle AAB build failed after SDK auto-fix/retry."
  echo "[INFO] Full log: $LOG"
  pause
  exit "$BUILD_STATUS"
fi

AAB="$(select_gradle_release_artifact aab "$PROJECT")" || { pause; exit 1; }
[ -s "$AAB" ] || { echo "[ERROR] Selected release AAB is missing or empty: $AAB"; pause; exit 1; }

# Keep a valid Gradle-signed bundle; sign unsigned bundles using the key collected before build.
VERIFY_OUTPUT="$(jarsigner -verify -verbose "$AAB" 2>&1 || true)"
if printf '%s' "$VERIFY_OUTPUT" | grep -Eqi 'jar verified'; then
  echo "[INFO] AAB already has a valid signature. Keeping the Gradle-signed file."
else
  export AIAB_AAB_STORE_PASS="$STORE_PASSWORD" AIAB_AAB_KEY_PASS="$KEY_PASSWORD"
  SIGNED_AAB="$ROOT/tmp/aiab-release-$$.aab"
  mkdir -p "$ROOT/tmp"
  if jarsigner -keystore "$KEYSTORE_PATH" -storepass:env AIAB_AAB_STORE_PASS -keypass:env AIAB_AAB_KEY_PASS -sigalg SHA256withRSA -digestalg SHA-256 -signedjar "$SIGNED_AAB" "$AAB" "$AIAB_SIGNING_ALIAS" && jarsigner -verify "$SIGNED_AAB" >/dev/null 2>&1; then
    AAB="$SIGNED_AAB"
    echo "[SUCCESS] AAB signed and verified with the preselected release key."
  else
    echo "[ERROR] AAB signing/verification failed."
    rm -f "$SIGNED_AAB"; unset AIAB_AAB_STORE_PASS AIAB_AAB_KEY_PASS; pause; exit 1
  fi
  unset AIAB_AAB_STORE_PASS AIAB_AAB_KEY_PASS
fi
VERIFY_OUTPUT="$(jarsigner -verify -verbose "$AAB" 2>&1 || true)"
if ! printf '%s' "$VERIFY_OUTPUT" | grep -Eqi 'jar verified'; then
  echo "[ERROR] AAB signature verification failed. Not exporting."
  pause
  exit 1
fi

mkdir -p "$ROOT/output"
APP_NAME="$(basename "$PROJECT")"
OUTPUT="$ROOT/output/$APP_NAME-release.aab"
if [ -e "$OUTPUT" ]; then OUTPUT="$ROOT/output/$APP_NAME-release-$(date +%Y%m%d-%H%M%S).aab"; fi
cp "$AAB" "$OUTPUT"
case "$AAB" in "$ROOT/tmp/aiab-release-"*.aab) rm -f "$AAB" ;; esac
if [ -d "$HOME/storage/downloads" ] && mkdir -p "$HOME/storage/downloads/AI-Studio-App-Builder" 2>/dev/null && cp "$OUTPUT" "$HOME/storage/downloads/AI-Studio-App-Builder/"; then
  PHONE_OUTPUT="$HOME/storage/downloads/AI-Studio-App-Builder/$(basename "$OUTPUT")"
else
  PHONE_OUTPUT=""
fi

printf "\\n\\033[1;32m╔══════════════════════════════════════════════╗\\033[0m\\n"
printf "\\033[1;32m║           ✅ BUILD SUCCESSFUL               ║\\033[0m\\n"
printf "\\033[1;32m║       ✅ SIGNED RELEASE AAB VERIFIED        ║\\033[0m\\n"
printf "\\033[1;32m╚══════════════════════════════════════════════╝\\033[0m\\n"
printf "\\n\\033[1;36m📦 AAB FILE NAME\\033[0m\\n"
printf "\\033[1;37m%s\\033[0m\\n" "$(basename "$OUTPUT")"
printf "\\n\\033[1;36m📍 INTERNAL OUTPUT LOCATION\\033[0m\\n"
printf "\\033[1;33m%s\\033[0m\\n" "$OUTPUT"
if [ -n "$PHONE_OUTPUT" ]; then
  printf "\\n\\033[1;36m📱 SAVED IN PHONE DOWNLOADS\\033[0m\\n"
  printf "\\033[1;32m%s\\033[0m\\n" "$PHONE_OUTPUT"
else
  printf "\\n\\033[1;33m⚠️ PHONE DOWNLOAD COPY NOT AVAILABLE\\033[0m\\n"
  printf "\\033[1;37mEnable shared storage with termux-setup-storage, then export the file.\\033[0m\\n"
fi
printf "\\n\\033[1;33m⚠️ REMINDER\\033[0m\\n"
printf "Check package ID, version, app icon, listing, privacy and Play Console requirements.\\n"
printf "\\n\\033[1;36m↵ Press Enter to return to Main Dashboard\\033[0m\\n"
pause
