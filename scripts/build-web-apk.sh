#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"
if ! select_project; then
  if [ "${PROJECT_SELECTION_BACK:-0}" = "1" ]; then exit 0; fi
  pause
  exit 1
fi
LOG="$(log_file)"
exec > >(tee "$LOG" | highlight_build_errors) 2>&1
trap 'handle_build_error "$?" "$LINENO" "$BASH_COMMAND"' ERR
echo "Starting low-memory APK build."
RAM="$(get_ram_mb)"
if [ "$RAM" -lt 1800 ]; then echo "[WARNING] Very low available system memory. Close other apps before continuing."; fi

publish_apk() {
  local source_apk="$1"
  local output_apk="$2"
  release_sign_apk "$source_apk" "$output_apk" || { echo "[ERROR] Release signing failed."; pause; return 1; }
  local final_apk="$RELEASE_APK"
  echo
  echo "RELEASE APK BUILD COMPLETE"
  echo "Signed APK: $final_apk"
  echo "Saved in phone Downloads when shared storage is enabled."
  echo
  echo "[1] Install Release APK"
  echo "[0] Return"
  read -r -p "Select an option: " choice
  case "$choice" in
    1) termux-open "$final_apk" || echo "[INFO] Install it from Download/AI-Studio-App-Builder." ;;
    *) ;;
  esac
}
 
# Detect a project root without modifying the imported source.
WEB_DIR=""
ANDROID_DIR=""
if [ -f "$PROJECT/package.json" ]; then
  WEB_DIR="$PROJECT"
elif [ -f "$PROJECT/gradlew" ] && { [ -f "$PROJECT/build.gradle" ] || [ -f "$PROJECT/build.gradle.kts" ]; }; then
  ANDROID_DIR="$PROJECT"
else
  while IFS= read -r file; do
    candidate="$(dirname "$file")"
    if [ -z "$WEB_DIR" ] && [ -f "$candidate/package.json" ]; then WEB_DIR="$candidate"; fi
  done < <(find "$PROJECT" -mindepth 2 -maxdepth 4 -type f -name package.json -not -path '*/node_modules/*' -print 2>/dev/null | head -20)
  while IFS= read -r file; do
    candidate="$(dirname "$file")"
    if [ -z "$ANDROID_DIR" ] && [ -f "$candidate/gradlew" ] && { [ -f "$candidate/build.gradle" ] || [ -f "$candidate/build.gradle.kts" ]; }; then ANDROID_DIR="$candidate"; fi
  done < <(find "$PROJECT" -mindepth 2 -maxdepth 4 -type f -name gradlew -print 2>/dev/null | head -20)
fi

if [ -n "$ANDROID_DIR" ]; then
  echo "[DETECTED] Native Android Gradle project: $ANDROID_DIR"
  # Read only Gradle files that actually exist; projects may use Groovy OR Kotlin DSL.
  GRADLE_FILES=()
  for gradle_file in "$ANDROID_DIR/app/build.gradle" "$ANDROID_DIR/app/build.gradle.kts"; do
    [ -f "$gradle_file" ] && GRADLE_FILES+=("$gradle_file")
  done
  GRADLE_ALIAS=""
  if [ "${#GRADLE_FILES[@]}" -gt 0 ]; then
    GRADLE_ALIAS="$(grep -hE 'keyAlias[[:space:]]*=' "${GRADLE_FILES[@]}" 2>/dev/null | sed -nE 's/.*keyAlias[[:space:]]*=[[:space:]]*"([^"]+)".*/\1/p' | head -1 || true)"
  fi
  [ -n "$GRADLE_ALIAS" ] || GRADLE_ALIAS="upload"
  prepare_release_signing "$(basename "$PROJECT")" "$GRADLE_ALIAS" || { pause; exit 1; }
  command -v java >/dev/null || { echo "[ERROR] Java is missing. Install OpenJDK 21."; pause; exit 1; }
  # Shared Android storage may not preserve executable bits; invoke Gradle wrapper through Bash.
  export ANDROID_HOME="${ANDROID_HOME:-$HOME/android-sdk}"
  export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"
  # Use Termux's ARM64-native AAPT2 instead of the incompatible Linux Maven binary.
  AAPT2_BIN="$(command -v aapt2 2>/dev/null || true)"
  if [ -z "$AAPT2_BIN" ] || [ ! -x "$AAPT2_BIN" ]; then
    echo "[ERROR] Termux-native AAPT2 is missing or not executable."
    echo "[FIX] Run: pkg install aapt2"
    pause
    exit 1
  fi
  GRADLE_AAPT2_OVERRIDE="-Pandroid.aapt2FromMavenOverride=$AAPT2_BIN"
  echo "[AAPT2 FIX] Using Termux native AAPT2: $AAPT2_BIN"
  # Gradle needs a real SDK directory and platform android.jar, not only sdk.dir.
  if [ ! -s "$ANDROID_HOME/platforms/android-35/android.jar" ]; then
    echo "[SDK SETUP] Android SDK Platform 35 is missing. Starting the project SDK setup..."
    bash "$SCRIPT_DIR/setup-android-sdk.sh" || { echo "[ERROR] Android SDK setup did not complete."; pause; exit 1; }
  fi
  [ -s "$ANDROID_HOME/platforms/android-35/android.jar" ] || {
    echo "[ERROR] SDK location is set but android.jar is missing: $ANDROID_HOME/platforms/android-35/android.jar"
    echo "[FIX] Run menu [5] Check Build Environment and install Android SDK Platform 35."
    pause
    exit 1
  }
  export GRADLE_OPTS="${GRADLE_OPTS:-} -Xmx768m -XX:MaxMetaspaceSize=256m -Dorg.gradle.workers.max=1 -Dorg.gradle.parallel=false"
  cd "$ANDROID_DIR"
  echo "[1/2] Run Gradle assembleRelease (single worker)"
  BUILD_LOG="$ROOT/logs/native-build-$(date +%Y%m%d-%H%M%S).log"
  mkdir -p "$ROOT/logs"
  LOCAL_PROPERTIES="$ANDROID_DIR/local.properties"
  LOCAL_PROPERTIES_BACKUP="$ROOT/tmp/local-properties-$$.backup"
  LOCAL_PROPERTIES_CREATED=0
  if [ -f "$LOCAL_PROPERTIES" ]; then
    cp -p "$LOCAL_PROPERTIES" "$LOCAL_PROPERTIES_BACKUP"
    grep -v '^sdk.dir=' "$LOCAL_PROPERTIES" > "$ROOT/tmp/local-properties-$$.tmp" || true
    mv "$ROOT/tmp/local-properties-$$.tmp" "$LOCAL_PROPERTIES"
  else
    LOCAL_PROPERTIES_CREATED=1
  fi
  printf 'sdk.dir=%s\n' "$ANDROID_HOME" >> "$LOCAL_PROPERTIES"

  WRAPPER_PROPERTIES="$ANDROID_DIR/gradle/wrapper/gradle-wrapper.properties"
  WRAPPER_BACKUP="$ROOT/tmp/gradle-wrapper-properties-$$.backup"
  WRAPPER_CHANGED=0
  if [ -f "$WRAPPER_PROPERTIES" ]; then
    cp -p "$WRAPPER_PROPERTIES" "$WRAPPER_BACKUP"
    if grep -q '^networkTimeout=' "$WRAPPER_PROPERTIES"; then
      sed -i 's/^networkTimeout=.*/networkTimeout=120000/' "$WRAPPER_PROPERTIES"
    else
      printf '\nnetworkTimeout=120000\n' >> "$WRAPPER_PROPERTIES"
    fi
    WRAPPER_CHANGED=1
  fi
  restore_wrapper_properties() {
    if [ "$WRAPPER_CHANGED" -eq 1 ] && [ -f "$WRAPPER_BACKUP" ]; then
      cp -p "$WRAPPER_BACKUP" "$WRAPPER_PROPERTIES"
      rm -f "$WRAPPER_BACKUP"
      WRAPPER_CHANGED=0
    fi
    if [ -f "$LOCAL_PROPERTIES_BACKUP" ]; then
      cp -p "$LOCAL_PROPERTIES_BACKUP" "$LOCAL_PROPERTIES"
      rm -f "$LOCAL_PROPERTIES_BACKUP"
    elif [ "$LOCAL_PROPERTIES_CREATED" -eq 1 ]; then
      rm -f "$LOCAL_PROPERTIES"
    fi
  }
  trap restore_wrapper_properties EXIT INT TERM

  BUILD_STATUS=1
  for attempt in 1 2 3; do
    echo "[Gradle] Build attempt $attempt/3 (wrapper download timeout: 120 seconds)"
    set +e
    bash ./gradlew --no-daemon --max-workers=1 "$GRADLE_AAPT2_OVERRIDE" assembleRelease 2>&1 | tee -a "$BUILD_LOG"
    BUILD_STATUS=${PIPESTATUS[0]}
    set -e
    if [ "$BUILD_STATUS" -eq 0 ]; then break; fi
    if ! grep -Eqi 'SocketTimeoutException|Connect timed out|Downloading .*gradle.*zip|network.*timeout' "$BUILD_LOG"; then break; fi
    if [ "$attempt" -lt 3 ]; then
      echo "[RETRY] Gradle distribution/network timed out. Waiting 5 seconds before retry..."
      sleep 5
    fi
  done
  restore_wrapper_properties
  trap - EXIT INT TERM

  # Gradle may report SDK packages whose licenses are not accepted or which are missing.
  # Read package IDs from its own error output, accept SDK licenses, install only those
  # requested packages, then retry the build once. This keeps arbitrary project SDK
  # requirements supported without hard-coding a particular API level.
  if [ "$BUILD_STATUS" -ne 0 ] && grep -Eqi 'licen[cs]es have not been accepted|Failed to install the following Android SDK packages|SDK packages.*missing' "$BUILD_LOG"; then
    SDKMANAGER="$(command -v sdkmanager 2>/dev/null || true)"
    if [ -z "$SDKMANAGER" ] && [ -d "$ANDROID_HOME/cmdline-tools" ]; then
      SDKMANAGER="$(find "$ANDROID_HOME/cmdline-tools" -type f -name sdkmanager -print 2>/dev/null | sort | tail -1)"
    fi
    if [ -z "$SDKMANAGER" ] || [ ! -f "$SDKMANAGER" ]; then
      echo "[SDK FIX] sdkmanager is missing. Installing official Android Command-line Tools..."
      for required in curl unzip; do
        command -v "$required" >/dev/null 2>&1 || {
          echo "[ERROR] Missing command: $required. Install it with: pkg install $required"
          pause
          exit 1
        }
      done
      TOOLS_VERSION="15859902"
      TOOLS_ARCHIVE="$ROOT/downloads/commandlinetools-linux-${TOOLS_VERSION}_latest.zip"
      TOOLS_TEMP="$ROOT/tmp/android-commandline-tools"
      TOOLS_DIR="$ANDROID_HOME/cmdline-tools/latest"
      mkdir -p "$ROOT/downloads" "$ROOT/tmp" "$ANDROID_HOME/cmdline-tools"
      if [ ! -s "$TOOLS_ARCHIVE" ]; then
        curl -fL --retry 3 --retry-delay 3 \
          "https://dl.google.com/android/repository/commandlinetools-linux-${TOOLS_VERSION}_latest.zip" \
          -o "$TOOLS_ARCHIVE" || {
            echo "[ERROR] Android Command-line Tools download failed."
            pause
            exit 1
          }
      fi
      rm -rf "$TOOLS_TEMP"
      mkdir -p "$TOOLS_TEMP" "$TOOLS_DIR"
      unzip -q "$TOOLS_ARCHIVE" -d "$TOOLS_TEMP" || {
        echo "[ERROR] Could not extract Android Command-line Tools archive."
        pause
        exit 1
      }
      [ -f "$TOOLS_TEMP/cmdline-tools/bin/sdkmanager" ] || {
        echo "[ERROR] Downloaded archive does not contain sdkmanager."
        pause
        exit 1
      }
      cp -a "$TOOLS_TEMP/cmdline-tools/." "$TOOLS_DIR/"
      SDKMANAGER="$TOOLS_DIR/bin/sdkmanager"
      chmod +x "$SDKMANAGER"
      echo "[SDK FIX] sdkmanager installed: $SDKMANAGER"
    fi
    # sdkmanager on Android/Termux requires JAVA_HOME even when java is on PATH.
    JAVA_BIN="$(command -v java 2>/dev/null || true)"
    if [ -z "$JAVA_BIN" ]; then
      echo "[ERROR] Java runtime is not available. Install it with: pkg install openjdk-21"
      pause
      exit 1
    fi
    # Ask the installed JVM for its own home directory. Termux Java may be
    # exposed through wrapper/symlink paths, so dirname(readlink(java)) is unsafe.
    JAVA_HOME="$(java -XshowSettings:properties -version 2>&1 | sed -n 's/^[[:space:]]*java.home = //p' | head -1)"
    if [ -z "$JAVA_HOME" ] || [ ! -x "$JAVA_HOME/bin/java" ]; then
      JAVA_REAL="$(readlink -f "$JAVA_BIN" 2>/dev/null || printf '%s' "$JAVA_BIN")"
      JAVA_HOME="$(dirname "$(dirname "$JAVA_REAL")")"
    fi
    if [ -z "$JAVA_HOME" ] || [ ! -x "$JAVA_HOME/bin/java" ]; then
      echo "[ERROR] Could not resolve a valid JDK home for sdkmanager."
      echo "[DIAGNOSTIC] java command: $JAVA_BIN"
      java -version 2>&1 || true
      echo "[FIX] Run: pkg install openjdk-21"
      pause
      exit 1
    fi
    export JAVA_HOME
    export PATH="$JAVA_HOME/bin:$PATH"
    echo "[SDK FIX] Verified JAVA_HOME=$JAVA_HOME"
    "$JAVA_HOME/bin/java" -version
    bash "$SDKMANAGER" --sdk_root="$ANDROID_HOME" --version || {
      echo "[ERROR] sdkmanager cannot start with the detected Java runtime."
      pause
      exit 1
    }
    mapfile -t SDK_PACKAGES < <(grep -oE '(build-tools|platforms|platform-tools|cmdline-tools);[A-Za-z0-9._-]+' "$BUILD_LOG" | sort -u)
    if [ "${#SDK_PACKAGES[@]}" -eq 0 ]; then
      echo "[ERROR] SDK license/package failure detected, but no package IDs could be extracted."
      echo "Review build log: $BUILD_LOG"
      pause
      exit 1
    fi
    echo "[SDK FIX] Accepting Android SDK licenses..."
    yes | bash "$SDKMANAGER" --sdk_root="$ANDROID_HOME" --licenses || true
    echo "[SDK FIX] Installing packages requested by this project:"
    printf '  - %s\n' "${SDK_PACKAGES[@]}"
    bash "$SDKMANAGER" --sdk_root="$ANDROID_HOME" "${SDK_PACKAGES[@]}"
    echo "[2/2] Retry Gradle assembleRelease after SDK setup"
    bash ./gradlew --no-daemon --max-workers=1 "$GRADLE_AAPT2_OVERRIDE" assembleRelease 2>&1 | tee -a "$BUILD_LOG"
  elif [ "$BUILD_STATUS" -ne 0 ]; then
    if grep -Eqi "Keystore file .* not found for signing config .releaseConfig." "$BUILD_LOG"; then
      echo "[ERROR] This project requires a Gradle release keystore that is not configured/found."
      echo "Configure its release signing, or remove the broken release signingConfig."
      echo "AIAB will then apply its private release key to the generated APK."
    fi
    echo "[ERROR] Gradle release build failed. Full log: $BUILD_LOG"
    pause
    exit "$BUILD_STATUS"
  fi

  APK="$(select_gradle_release_artifact apk "$ANDROID_DIR")" || { pause; exit 1; }
  [ -s "$APK" ] || { echo "[ERROR] Selected release APK is missing or empty: $APK"; pause; exit 1; }
  NAME="$(basename "$PROJECT")"
  publish_apk "$APK" "$ROOT/output/$NAME-release.apk"
  echo "[NOTICE] APK is release-signed. Review app ID, icon, version, permissions and store policies before publishing."
  exit 0
fi

if [ -z "$WEB_DIR" ]; then
  echo "[ERROR] Unsupported or incomplete project structure."
  echo "This build supports:"
  echo "  - Web projects with package.json and a build script"
  echo "  - Android Gradle projects with gradlew and build.gradle(.kts)"
  echo "The selected folder: $PROJECT"
  echo "Detected files (first 40):"
  find "$PROJECT" -maxdepth 4 -type f -not -path '*/node_modules/*' -print | head -40
  echo "If the project is a ZIP, import its extracted project root (not an outer wrapper folder)."
  pause
  exit 1
fi

echo "[DETECTED] Web project: $WEB_DIR"
prepare_release_signing "$(basename "$PROJECT")" "upload" || { pause; exit 1; }
for c in node npm aapt2 javac d8 apksigner; do command -v "$c" >/dev/null || { echo "[ERROR] Missing required command: $c"; pause; exit 1; }; done
SDK="${ANDROID_HOME:-$HOME/android-sdk}"
ANDROID_JAR="$SDK/android.jar"
if [ ! -f "$ANDROID_JAR" ]; then ANDROID_JAR="$SDK/platforms/android-35/android.jar"; fi
if [ ! -f "$ANDROID_JAR" ]; then
  echo "[SETUP] Android SDK Platform is missing. Starting setup..."
  bash "$SCRIPT_DIR/setup-android-sdk.sh" || { pause; exit 1; }
  SDK="${ANDROID_HOME:-$HOME/android-sdk}"
  ANDROID_JAR="$SDK/platforms/android-35/android.jar"
fi
[ -s "$ANDROID_JAR" ] || { echo "[ERROR] Android platform android.jar is still missing."; pause; exit 1; }
cd "$WEB_DIR"
node -e 'const p=require("./package.json"); if(!p.scripts||!p.scripts.build) { console.error("[ERROR] package.json has no build script."); process.exit(2); }' || { echo "This web project needs a valid npm build script."; pause; exit 1; }
echo "[1/4] Install project dependencies (single process)"
if [ -f package-lock.json ] || [ -f npm-shrinkwrap.json ]; then
  echo "[INFO] Lockfile detected; installing exact locked dependencies with npm ci."
  npm ci --no-audit --no-fund --maxsockets=1
else
  echo "[INFO] No npm lockfile found; resolving dependencies with npm install."
  npm install --no-audit --no-fund --maxsockets=1
fi
echo "[2/4] Build web assets"
# Vite accepts --base=./; many other web frameworks reject this argument.
IS_VITE="$(node -e 'const p=require("./package.json"); const d={...(p.dependencies||{}),...(p.devDependencies||{})}; process.stdout.write(Boolean(d.vite || /(^|[ &])vite([ &]|$)/.test(p.scripts?.build||"")) ? "yes" : "no")')"
if [ "$IS_VITE" = "yes" ]; then
  npm run build -- --base=./
else
  npm run build
fi
# Detect common static export directories, including Angular's nested browser output.
WEB_OUTPUT=""
for candidate in dist build out; do
  [ -d "$candidate" ] || continue
  WEB_INDEX="$(find "$candidate" -maxdepth 5 -type f -name index.html -print -quit 2>/dev/null)"
  if [ -n "$WEB_INDEX" ]; then WEB_OUTPUT="$(dirname "$WEB_INDEX")"; break; fi
done
[ -n "$WEB_OUTPUT" ] || { echo "[ERROR] Build succeeded but no static index.html was found in dist/, build/, or out/."; echo "[INFO] This framework may require a static-export configuration."; pause; exit 1; }
echo "[INFO] Static web output: $WEB_OUTPUT"
echo "[3/4] Android WebView wrapper"
WRAP="$ROOT/tmp/webview-wrapper"
rm -rf "$WRAP"
mkdir -p "$WRAP"/{src/com/aiab/web,res/values,assets/www,build}
cp -a "$WEB_OUTPUT"/. "$WRAP/assets/www"/

# Give each generated web APK its own package ID and release version.
APP_BASE="$(basename "$PROJECT")"
APP_SLUG="$(printf '%s' "$APP_BASE" | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9')"
[ -n "$APP_SLUG" ] || APP_SLUG="app"
APP_ID="com.aiab.$APP_SLUG"
read -r -p "App display name [$APP_BASE]: " APP_LABEL_INPUT
APP_LABEL="$APP_LABEL_INPUT"; [ -n "$APP_LABEL" ] || APP_LABEL="$APP_BASE"
read -r -p "Android package ID [$APP_ID]: " APP_ID_INPUT
APP_ID="$APP_ID_INPUT"; [ -n "$APP_ID" ] || APP_ID="com.aiab.$APP_SLUG"
if [[ ! "$APP_ID" =~ ^[a-z][a-z0-9_]*\.[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)*$ ]]; then
  echo "[ERROR] Invalid package ID. Use lowercase segments, e.g. com.company.myapp."
  pause
  exit 1
fi
read -r -p "Version name [1.0.0]: " VERSION_INPUT
VERSION_NAME="$VERSION_INPUT"; [ -n "$VERSION_NAME" ] || VERSION_NAME="1.0.0"
if [[ ! "$VERSION_NAME" =~ ^[A-Za-z0-9][A-Za-z0-9._+-]{0,49}$ ]]; then
  echo "[ERROR] Version name must be 1-50 characters using letters, numbers, dot, underscore, plus or hyphen."
  pause; exit 1
fi
read -r -p "Version code [1; increase for every update]: " CODE_INPUT
VERSION_CODE="$CODE_INPUT"; [ -n "$VERSION_CODE" ] || VERSION_CODE="1"
if [[ ! "$VERSION_CODE" =~ ^[1-9][0-9]*$ ]]; then
  echo "[ERROR] Version code must be a positive integer."
  pause
  exit 1
fi
APP_LABEL_XML="$(printf '%s' "$APP_LABEL" | sed 's/\&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/"/\&quot;/g')"
VERSION_XML="$(printf '%s' "$VERSION_NAME" | sed 's/\&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/"/\&quot;/g')"
cat > "$WRAP/AndroidManifest.xml" <<MAN
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="$APP_ID">
 <uses-permission android:name="android.permission.INTERNET"/>
 <application android:label="$APP_LABEL_XML" android:theme="@style/AppTheme" android:usesCleartextTraffic="true">
  <activity android:name="com.aiab.web.MainActivity" android:exported="true">
   <intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter>
  </activity>
 </application>
</manifest>
MAN
cat > "$WRAP/res/values/styles.xml" <<'ST'
<resources><style name="AppTheme" parent="@android:style/Theme.Material.Light.NoActionBar"><item name="android:fontFamily">sans</item></style></resources>
ST
cat > "$WRAP/src/com/aiab/web/MainActivity.java" <<'JAVA'
package com.aiab.web;
import android.app.Activity; import android.os.Bundle; import android.webkit.WebView; import android.webkit.WebSettings; import android.webkit.WebViewClient;
public class MainActivity extends Activity {
 public void onCreate(Bundle b){super.onCreate(b); WebView w=new WebView(this); WebSettings s=w.getSettings(); s.setJavaScriptEnabled(true); s.setDomStorageEnabled(true); s.setAllowFileAccess(true); s.setAllowContentAccess(true); w.setWebViewClient(new WebViewClient()); setContentView(w); w.loadUrl("file:///android_asset/www/index.html");}
}
JAVA
echo "[4/4] Compile, package and sign"
OUT="$WRAP/build"
mkdir -p "$OUT/classes" "$OUT/dex"
aapt2 compile --dir "$WRAP/res" -o "$OUT/res.zip"
aapt2 link -I "$ANDROID_JAR" --manifest "$WRAP/AndroidManifest.xml" --min-sdk-version 23 --target-sdk-version 35 --version-code "$VERSION_CODE" --version-name "$VERSION_NAME" -A "$WRAP/assets" -o "$OUT/app-unsigned.apk" "$OUT/res.zip"
javac -source 8 -target 8 -classpath "$ANDROID_JAR" -d "$OUT/classes" "$WRAP/src/com/aiab/web/MainActivity.java"
d8 --lib "$ANDROID_JAR" --min-api 23 --output "$OUT/dex" "$OUT/classes/com/aiab/web/MainActivity.class"
(cd "$OUT/dex" && zip -q -u "$OUT/app-unsigned.apk" classes.dex)
publish_apk "$OUT/app-unsigned.apk" "$ROOT/output/AI-Studio-App-release.apk"
echo "[NOTICE] Release signature is applied after the temporary build signature. Verify app branding and store requirements before publishing."
