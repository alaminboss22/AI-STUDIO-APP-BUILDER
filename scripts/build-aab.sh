#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"

echo "========== RELEASE AAB BUILD =========="
select_project || { pause; exit 1; }

LOG="$(log_file)"
mkdir -p "$ROOT/logs"
exec > >(tee "$LOG" | highlight_build_errors) 2>&1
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
GRADLE_ALIAS="$(grep -hE 'keyAlias[[:space:]]*=' "$PROJECT"/app/build.gradle "$PROJECT"/app/build.gradle.kts 2>/dev/null | sed -nE 's/.*keyAlias[[:space:]]*=[[:space:]]*"([^"]+)".*/\1/p' | head -1)"
[ -n "$GRADLE_ALIAS" ] || GRADLE_ALIAS="upload"
prepare_release_signing "$(basename "$PROJECT")" "$GRADLE_ALIAS" || { pause; exit 1; }
echo "[INFO] Build the release bundle; if unsigned, AIAB will sign it with your private release key."
export GRADLE_OPTS="-Xmx768m -XX:MaxMetaspaceSize=256m -Dorg.gradle.workers.max=1 -Dorg.gradle.parallel=false"
AAPT2_BIN="$(command -v aapt2 2>/dev/null || true)"
if [ -z "$AAPT2_BIN" ] || [ ! -x "$AAPT2_BIN" ]; then
  echo "[ERROR] Termux-native AAPT2 is missing or not executable."
  echo "[FIX] Run: pkg install aapt2"
  pause
  exit 1
fi
GRADLE_AAPT2_OVERRIDE="-Pandroid.aapt2FromMavenOverride=$AAPT2_BIN"
echo "[AAPT2 FIX] Using Termux native AAPT2: $AAPT2_BIN"
cd "$PROJECT"
bash ./gradlew --no-daemon --max-workers=1 "$GRADLE_AAPT2_OVERRIDE" bundleRelease

AAB="$(find "$PROJECT" -type f -path '*/build/outputs/bundle/release/*.aab' -print 2>/dev/null | head -1)"
[ -s "$AAB" ] || { echo "[ERROR] Gradle finished, but release AAB was not found."; pause; exit 1; }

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
if printf '%s' "$VERIFY_OUTPUT" | grep -Eqi 'jar verified'; then
  echo "[INFO] AAB already has a valid signature. Keeping the Gradle-signed file."
else
  KEYSTORE="$HOME/.aiab-release.keystore"
  ALIAS="aiab-release"
  if [ ! -f "$KEYSTORE" ]; then
    read -r -p "Release keystore path [$KEYSTORE]: " KEY_PATH
    [ -n "$KEY_PATH" ] && KEYSTORE="$(printf '%s' "$KEY_PATH" | sed "s#^~/#$HOME/#")"
    read -r -p "Key alias [$ALIAS]: " KEY_ALIAS
    [ -n "$KEY_ALIAS" ] && ALIAS="$KEY_ALIAS"
    read -r -s -p "Create keystore password (min 6 characters): " STORE_PASS; printf '\n'
    [ "$(expr length "$STORE_PASS")" -ge 6 ] || { echo "[ERROR] Password too short."; unset STORE_PASS; pause; exit 1; }
    KEY_PASS="$STORE_PASS"
    mkdir -p "$(dirname "$KEYSTORE")"
    keytool -genkeypair -noprompt -keystore "$KEYSTORE" -storepass "$STORE_PASS" -keypass "$KEY_PASS" -alias "$ALIAS" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD" || { echo "[ERROR] Keystore creation failed."; unset STORE_PASS KEY_PASS; pause; exit 1; }
    echo "[IMPORTANT] Back up this keystore and password securely."
  else
    read -r -p "Key alias [$ALIAS]: " KEY_ALIAS
    [ -n "$KEY_ALIAS" ] && ALIAS="$KEY_ALIAS"
    read -r -s -p "Keystore password: " STORE_PASS; printf '\n'
    read -r -s -p "Key password (Enter if same): " KEY_PASS; printf '\n'
    [ -n "$KEY_PASS" ] || KEY_PASS="$STORE_PASS"
  fi
  export AIAB_STORE_PASS="$STORE_PASS" AIAB_KEY_PASS="$KEY_PASS"
  SIGNED_AAB="$ROOT/tmp/aiab-release-$$.aab"
  mkdir -p "$ROOT/tmp"
  if jarsigner -keystore "$KEYSTORE" -storepass:env AIAB_STORE_PASS -keypass:env AIAB_KEY_PASS -sigalg SHA256withRSA -digestalg SHA-256 -signedjar "$SIGNED_AAB" "$AAB" "$ALIAS" && jarsigner -verify "$SIGNED_AAB" >/dev/null 2>&1; then
    AAB="$SIGNED_AAB"
    echo "[SUCCESS] AAB signed and verified with the AIAB release key."
  else
    echo "[ERROR] AAB signing/verification failed."
    rm -f "$SIGNED_AAB"; unset AIAB_STORE_PASS AIAB_KEY_PASS STORE_PASS KEY_PASS; pause; exit 1
  fi
  unset AIAB_STORE_PASS AIAB_KEY_PASS STORE_PASS KEY_PASS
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
  echo "Phone: Download/AI-Studio-App-Builder/$(basename "$OUTPUT")"
else
  echo "[INFO] Shared Downloads unavailable. Run termux-setup-storage to enable copy."
fi
echo
echo "[SUCCESS] Signed Release AAB created and verified."
echo "Output: $OUTPUT"
echo "[REMINDER] Check package ID, version, app icon, listing, privacy and Play Console requirements."
pause
