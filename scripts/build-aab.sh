#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"

echo "========== RELEASE AAB BUILD =========="
select_project || { pause; exit 1; }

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
echo "[INFO] Release signing must be configured in this project's Gradle build."
export GRADLE_OPTS="-Xmx768m -XX:MaxMetaspaceSize=256m -Dorg.gradle.workers.max=1 -Dorg.gradle.parallel=false"
cd "$PROJECT"
bash ./gradlew --no-daemon --max-workers=1 bundleRelease

AAB="$(find "$PROJECT" -type f -path '*/build/outputs/bundle/release/*.aab' -print 2>/dev/null | head -1)"
[ -s "$AAB" ] || { echo "[ERROR] Gradle finished, but release AAB was not found."; pause; exit 1; }
if ! jarsigner -verify -verbose -certs "$AAB" >/dev/null 2>&1; then
  echo "[ERROR] AAB is not signed/verified."
  echo "Configure release signing in the Android project's Gradle file, then run Build AAB again."
  echo "No unsigned AAB was copied to Downloads."
  pause
  exit 1
fi

mkdir -p "$ROOT/output"
APP_NAME="$(basename "$PROJECT")"
OUTPUT="$ROOT/output/$APP_NAME-release.aab"
if [ -e "$OUTPUT" ]; then OUTPUT="$ROOT/output/$APP_NAME-release-$(date +%Y%m%d-%H%M%S).aab"; fi
cp "$AAB" "$OUTPUT"
if [ -d "$HOME/storage/downloads" ] && mkdir -p "$HOME/storage/downloads/AI-Studio-App-Builder" 2>/dev/null && cp "$OUTPUT" "$HOME/storage/downloads/AI-Studio-App-Builder/"; then
  echo "Phone: Download/AI-Studio-App-Builder/$(basename "$OUTPUT")"
else
  echo "[INFO] Shared Downloads unavailable. Run termux-setup-storage to enable copy."
fi
echo
echo "[SUCCESS] Signed Release AAB created and verified."
echo "Output: $OUTPUT"
[REMINDER] Check package ID, version, app icon, listing, privacy and Play Console requirements."
pause
