#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"
select_project || { pause; exit 1; }
LOG="$(log_file)"
exec > >(tee "$LOG") 2>&1
echo "Starting low-memory APK build."
RAM="$(get_ram_mb)"
if [ "$RAM" -lt 1800 ]; then echo "[WARNING] Very low available system memory. Close other apps before continuing."; fi

publish_apk() {
  local source_apk="$1"
  local output_apk="$2"
  local download_dir="$HOME/storage/downloads/AI-Studio-App-Builder"
  local download_apk=""
  mkdir -p "$ROOT/output"
  cp -f "$source_apk" "$output_apk"
  if [ -d "$HOME/storage/downloads" ] && mkdir -p "$download_dir" 2>/dev/null; then
    download_apk="$download_dir/$(basename "$output_apk")"
    if cp -f "$output_apk" "$download_apk"; then
      echo "[SUCCESS] APK copied to phone Downloads:"
      echo "  Download/AI-Studio-App-Builder/$(basename "$output_apk")"
    else
      echo "[WARNING] Could not copy APK to shared Downloads. Enable storage with termux-setup-storage."
    fi
  else
    echo "[WARNING] Shared Downloads is unavailable. Run termux-setup-storage, then build again."
  fi
  echo
  echo "APK BUILD COMPLETE"
  echo "Private output: $output_apk"
  echo
  echo "[1] Install APK"
  echo "[2] Save APK to Download Folder"
  echo "[0] Return"
  read -r -p "Select an option: " choice
  case "$choice" in
    1)
      if [ -n "$download_apk" ] && [ -s "$download_apk" ]; then
        termux-open "$download_apk" || echo "[INFO] Open this APK from your Downloads folder."
      else
        termux-open "$output_apk" || echo "[INFO] APK is saved in the Builder output folder."
      fi
      ;;
    2)
      mkdir -p "$download_dir" || { echo "[ERROR] Could not create Download folder."; pause; return 1; }
      download_apk="$download_dir/$(basename "$output_apk")"
      if cp -f "$output_apk" "$download_apk" && [ -s "$download_apk" ]; then
        echo
        printf "\033[1;32m========== SUCCESS: APK SAVED ==========\033[0m\n"
        printf "\033[1;32mAPK saved to phone Downloads:\033[0m\n"
        printf "  \033[1;36mDownload/AI-Studio-App-Builder/$(basename "$output_apk")\033[0m\n"
        printf "\033[1;32m=======================================\033[0m\n"
        if command -v termux-notification >/dev/null 2>&1; then
          termux-notification --title "SUCCESS: APK Saved" --content "$(basename "$output_apk") saved to Download/AI-Studio-App-Builder" --id 6102 --priority high 2>/dev/null || true
        fi
      else
        echo "[ERROR] APK copy failed. Check shared-storage permission."
      fi
      pause
      ;;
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
  command -v java >/dev/null || { echo "[ERROR] Java is missing. Install OpenJDK 21."; pause; exit 1; }
  # Shared Android storage may not preserve executable bits; invoke Gradle wrapper through Bash.
  export ANDROID_HOME="${ANDROID_HOME:-$HOME/android-sdk}"
  export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"
  export GRADLE_OPTS="${GRADLE_OPTS:-} -Xmx768m -XX:MaxMetaspaceSize=256m -Dorg.gradle.workers.max=1 -Dorg.gradle.parallel=false"
  cd "$ANDROID_DIR"
  echo "[1/2] Run Gradle assembleDebug (single worker)"
  BUILD_LOG="$ROOT/logs/native-build-$(date +%Y%m%d-%H%M%S).log"
  mkdir -p "$ROOT/logs"
  set +e
  bash ./gradlew --no-daemon --max-workers=1 assembleDebug 2>&1 | tee "$BUILD_LOG"
  BUILD_STATUS=${PIPESTATUS[0]}
  set -e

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
    mapfile -t SDK_PACKAGES < <(grep -oE '(build-tools|platforms|platform-tools|cmdline-tools);[A-Za-z0-9._-]+' "$BUILD_LOG" | sort -u)
    if [ "${#SDK_PACKAGES[@]}" -eq 0 ]; then
      echo "[ERROR] SDK license/package failure detected, but no package IDs could be extracted."
      echo "Review build log: $BUILD_LOG"
      pause
      exit 1
    fi
    echo "[SDK FIX] Accepting Android SDK licenses..."
    yes | "$SDKMANAGER" --sdk_root="$ANDROID_HOME" --licenses || true
    echo "[SDK FIX] Installing packages requested by this project:"
    printf '  - %s\n' "${SDK_PACKAGES[@]}"
    "$SDKMANAGER" --sdk_root="$ANDROID_HOME" "${SDK_PACKAGES[@]}"
    echo "[2/2] Retry Gradle assembleDebug after SDK setup"
    bash ./gradlew --no-daemon --max-workers=1 assembleDebug 2>&1 | tee -a "$BUILD_LOG"
  elif [ "$BUILD_STATUS" -ne 0 ] && ! grep -Eqi "Keystore file .* not found for signing config .debugConfig." "$BUILD_LOG"; then
    echo "[ERROR] Gradle build failed. Full log: $BUILD_LOG"
    pause
    exit "$BUILD_STATUS"
  fi

  # Auto-create the project debug key when Gradle reports the missing standard debug keystore.
  if grep -Eqi "Keystore file .* not found for signing config .debugConfig." "$BUILD_LOG"; then
    KEYSTORE_PATH="$(grep -F "Keystore file '" "$BUILD_LOG" | sed "s/.*Keystore file '//; s/' not found for signing config 'debugConfig'.*//" | tail -1)"
    case "$KEYSTORE_PATH" in
      "$ANDROID_DIR"/*)
        if [ ! -e "$KEYSTORE_PATH" ]; then
          if ! command -v keytool >/dev/null 2>&1; then echo "[ERROR] keytool is missing. Install OpenJDK."; pause; exit 1; fi
          echo "[SIGNING FIX] Creating Android standard debug keystore automatically..."
          mkdir -p "$(dirname "$KEYSTORE_PATH")"
          keytool -genkeypair -v -keystore "$KEYSTORE_PATH" -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Android Debug,O=Android,C=US"
        fi
        echo "[SIGNING FIX] Retrying Gradle build with generated debug key..."
        set +e
        bash ./gradlew --no-daemon --max-workers=1 assembleDebug 2>&1 | tee -a "$BUILD_LOG"
        BUILD_STATUS=${PIPESTATUS[0]}
        set -e
        if [ "$BUILD_STATUS" -ne 0 ]; then echo "[ERROR] Gradle retry failed. Full log: $BUILD_LOG"; pause; exit "$BUILD_STATUS"; fi
        ;;
      *) echo "[ERROR] Missing keystore path is outside the selected imported project; refusing to write there: $KEYSTORE_PATH"; pause; exit 1 ;;
    esac
  fi

  APK="$(find "$ANDROID_DIR" -type f -path '*/build/outputs/apk/*/*.apk' -name '*debug*.apk' -print 2>/dev/null | head -1)"
  [ -n "$APK" ] && [ -s "$APK" ] || { echo "[ERROR] Gradle finished but no debug APK was found."; pause; exit 1; }
  NAME="$(basename "$PROJECT")"
  publish_apk "$APK" "$ROOT/output/$NAME-debug.apk"
  echo "[NOTICE] Debug APK is for testing. Configure release signing before distribution."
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
for c in node npm aapt2 javac d8 apksigner; do command -v "$c" >/dev/null || { echo "[ERROR] Missing required command: $c"; pause; exit 1; }; done
SDK="${ANDROID_HOME:-$HOME/android-sdk}"
ANDROID_JAR="$SDK/android.jar"
if [ ! -f "$ANDROID_JAR" ]; then ANDROID_JAR="$SDK/platforms/android-35/android.jar"; fi
if [ ! -f "$ANDROID_JAR" ]; then
  echo "[SETUP] Android SDK Platform is missing. Starting setup..."
  "$SCRIPT_DIR/setup-android-sdk.sh" || { pause; exit 1; }
  SDK="${ANDROID_HOME:-$HOME/android-sdk}"
  ANDROID_JAR="$SDK/platforms/android-35/android.jar"
fi
[ -s "$ANDROID_JAR" ] || { echo "[ERROR] Android platform android.jar is still missing."; pause; exit 1; }
cd "$WEB_DIR"
node -e 'const p=require("./package.json"); if(!p.scripts||!p.scripts.build) { console.error("[ERROR] package.json has no build script."); process.exit(2); }' || { echo "This web project needs a valid npm build script."; pause; exit 1; }
echo "[1/4] Install project dependencies (single process)"
npm install --no-audit --no-fund --maxsockets=1
echo "[2/4] Build web assets using relative paths"
npm run build -- --base=./
[ -d dist ] || { echo "[ERROR] dist folder was not generated."; pause; exit 1; }
echo "[3/4] Android WebView wrapper"
WRAP="$ROOT/tmp/webview-wrapper"
rm -rf "$WRAP"
mkdir -p "$WRAP"/{src/com/aiab/web,res/values,assets/www,build}
cp -a "$WEB_DIR/dist"/. "$WRAP/assets/www"/
cat > "$WRAP/AndroidManifest.xml" <<'MAN'
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="com.aiab.generated">
 <uses-permission android:name="android.permission.INTERNET"/>
 <application android:label="AI Studio App" android:theme="@style/AppTheme" android:usesCleartextTraffic="true">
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
aapt2 link -I "$ANDROID_JAR" --manifest "$WRAP/AndroidManifest.xml" --min-sdk-version 23 --target-sdk-version 35 --version-code 1 --version-name 1.0 -A "$WRAP/assets" -o "$OUT/app-unsigned.apk" "$OUT/res.zip"
javac -source 8 -target 8 -classpath "$ANDROID_JAR" -d "$OUT/classes" "$WRAP/src/com/aiab/web/MainActivity.java"
d8 --lib "$ANDROID_JAR" --min-api 23 --output "$OUT/dex" "$OUT/classes/com/aiab/web/MainActivity.class"
(cd "$OUT/dex" && zip -q -u "$OUT/app-unsigned.apk" classes.dex)
KEY="$HOME/.debug.keystore"
if [ ! -f "$KEY" ]; then keytool -genkeypair -keystore "$KEY" -storepass android -keypass android -alias debug -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AIAB Debug,O=AIAB,C=US" >/dev/null; fi
apksigner sign --ks "$KEY" --ks-pass pass:android --key-pass pass:android --out "$OUT/app-signed.apk" "$OUT/app-unsigned.apk"
apksigner verify "$OUT/app-signed.apk"
publish_apk "$OUT/app-signed.apk" "$ROOT/output/AI-Studio-App-debug.apk"
echo "[NOTICE] Debug signing is for testing. Use a private release keystore for distribution."
