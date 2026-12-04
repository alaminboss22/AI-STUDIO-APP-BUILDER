#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"
select_project || { pause; exit 1; }
LOG="$(log_file)"
exec > >(tee "$LOG") 2>&1
echo "Starting low-memory web APK build."
RAM="$(get_ram_mb)"
if [ "$RAM" -lt 1800 ]; then echo "[WARNING] Very low available system memory. Close other apps before continuing."; fi
for c in node npm aapt2 javac d8 apksigner; do command -v "$c" >/dev/null || { echo "[ERROR] Missing required command: $c"; pause; exit 1; }; done
SDK="${ANDROID_HOME:-$HOME/android-sdk}"
ANDROID_JAR="$SDK/android.jar"
if [ ! -f "$ANDROID_JAR" ]; then
  ANDROID_JAR="$SDK/platforms/android-35/android.jar"
fi
if [ ! -f "$ANDROID_JAR" ]; then
  echo "[SETUP] Android SDK Platform is missing. Starting setup..."
  "$SCRIPT_DIR/setup-android-sdk.sh" || { pause; exit 1; }
  SDK="${ANDROID_HOME:-$HOME/android-sdk}"
  ANDROID_JAR="$SDK/platforms/android-35/android.jar"
fi
[ -s "$ANDROID_JAR" ] || { echo "[ERROR] Android platform android.jar is still missing."; pause; exit 1; }
[ -f "$PROJECT/package.json" ] || { echo "[ERROR] package.json not found. This option is for web projects."; pause; exit 1; }
echo "[1/4] Install project dependencies (single process)"
cd "$PROJECT"
npm install --no-audit --no-fund --maxsockets=1
echo "[2/4] Build web assets using relative paths"
npm run build -- --base=./
[ -d dist ] || { echo "[ERROR] dist folder was not generated."; pause; exit 1; }
echo "[3/4] Android WebView wrapper"
WRAP="$ROOT/tmp/webview-wrapper"
rm -rf "$WRAP"
mkdir -p "$WRAP"/{src/com/aiab/web,res/values,assets/www,build}
cp -a "$PROJECT/dist"/. "$WRAP/assets/www"/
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
OUT="$WRAP/build"; aapt2 compile --dir "$WRAP/res" -o "$OUT/res.zip"
aapt2 link -I "$ANDROID_JAR" --manifest "$WRAP/AndroidManifest.xml" --min-sdk-version 23 --target-sdk-version 35 --version-code 1 --version-name 1.0 -A "$WRAP/assets" -o "$OUT/app-unsigned.apk" "$OUT/res.zip"
javac -source 8 -target 8 -classpath "$ANDROID_JAR" -d "$OUT/classes" "$WRAP/src/com/aiab/web/MainActivity.java"
d8 --lib "$ANDROID_JAR" --min-api 23 --output "$OUT/dex" "$OUT/classes/com/aiab/web/MainActivity.class"
(cd "$OUT/dex" && zip -q -u "$OUT/app-unsigned.apk" classes.dex)
KEY="$HOME/.debug.keystore"
if [ ! -f "$KEY" ]; then keytool -genkeypair -keystore "$KEY" -storepass android -keypass android -alias debug -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AIAB Debug,O=AIAB,C=US" >/dev/null; fi
apksigner sign --ks "$KEY" --ks-pass pass:android --key-pass pass:android --out "$ROOT/output/AI-Studio-App-debug.apk" "$OUT/app-unsigned.apk"
apksigner verify "$ROOT/output/AI-Studio-App-debug.apk"
echo "[SUCCESS] Debug APK created: $ROOT/output/AI-Studio-App-debug.apk"
echo "[NOTICE] Debug signing is for testing. Use a private release keystore for distribution."
pause
