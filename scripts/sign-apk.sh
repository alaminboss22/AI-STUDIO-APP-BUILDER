#!/data/data/com.termux/files/usr/bin/bash
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"
printf '\033[1;37mChoose Path: APK file\033[0m\n'
printf '\033[1;37mExample: /storage/emulated/0/Download/my-app.apk\033[0m\n\n'
printf '\033[1;33m[0] Back to Dashboard\033[0m\n'
printf '\033[1;36m================================================\033[0m\n\n'
command -v apksigner >/dev/null 2>&1 || { echo "[ERROR] apksigner is missing. Run Check Build Environment."; pause; exit 1; }
command -v keytool >/dev/null 2>&1 || { echo "[ERROR] keytool is missing. Install OpenJDK."; pause; exit 1; }
read -r -p $'\033[1;35m➜ APK FILE PATH: \033[0m' APK
[ "$APK" = "0" ] && exit 0
APK="$(normalize_user_path "$APK")"
[ -s "$APK" ] || { echo "[ERROR] APK file not found: $APK"; pause; exit 1; }
read -r -p "Keystore path (leave blank to create/use default release key): " KEYSTORE
KEYSTORE="$(normalize_user_path "$KEYSTORE")"
if [ -z "$KEYSTORE" ]; then KEYSTORE="$ROOT/keys/aiab-release.jks"; fi
if [ ! -f "$KEYSTORE" ]; then
  echo "[INFO] No keystore found at: $KEYSTORE"
  read -r -p "Create a new private release keystore here? [y/N]: " MAKE_KEY
  case "$MAKE_KEY" in y|Y|yes|YES)
    read -r -p "Key alias [aiab-release]: " ALIAS
    [ -n "$ALIAS" ] || ALIAS="aiab-release"
    read -r -s -p "New keystore password (minimum 6 characters): " STORE_PASS
    printf '\n'
    if [ "${#STORE_PASS}" -lt 6 ]; then echo "[ERROR] Password must contain at least 6 characters."; unset STORE_PASS; pause; exit 1; fi
    mkdir -p "$(dirname "$KEYSTORE")"
    # Keep passwords out of process arguments; keytool reads them from the
    # inherited environment instead of exposing them through process listings.
    export AIAB_SIGN_STORE_PASS="$STORE_PASS" AIAB_SIGN_KEY_PASS="$STORE_PASS"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE" -storepass:env AIAB_SIGN_STORE_PASS -keypass:env AIAB_SIGN_KEY_PASS -alias "$ALIAS" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio App Builder, O=Al Amin, C=BD"; then
      unset AIAB_SIGN_STORE_PASS AIAB_SIGN_KEY_PASS STORE_PASS
      echo "[ERROR] Keystore creation failed."; pause; exit 1
    fi
    unset AIAB_SIGN_STORE_PASS AIAB_SIGN_KEY_PASS
    ;;
  *) echo "[CANCELLED] No keystore created. APK was not changed."; pause; exit 0 ;;
  esac
else
  read -r -p "Key alias: " ALIAS
  read -r -s -p "Keystore password: " STORE_PASS
  printf '\n'
  read -r -s -p "Key password (press Enter if same as keystore password): " KEY_PASS
  printf '\n'
  [ -n "$KEY_PASS" ] || KEY_PASS="$STORE_PASS"
fi
KEY_PASS="${KEY_PASS:-$STORE_PASS}"
mkdir -p "$ROOT/output" "$ROOT/tmp"
RESULT=0
NAME="$(basename "$APK")"
BASE="${NAME%.*}"
SIGNED="$ROOT/output/$BASE-signed.apk"
[ ! -e "$SIGNED" ] || SIGNED="$ROOT/output/$BASE-signed-$(date +%Y%m%d-%H%M%S).apk"
TEMP="$ROOT/tmp/aiab-signed-$$.apk"
echo "[INFO] Signing a copy; the source APK will remain unchanged."
if printf "%s\\n%s\\n" "$STORE_PASS" "$KEY_PASS" | apksigner sign --ks "$KEYSTORE" --ks-key-alias "$ALIAS" --ks-pass stdin --key-pass stdin --out "$TEMP" "$APK" && apksigner verify "$TEMP"; then
  if cp "$TEMP" "$SIGNED" && [ -s "$SIGNED" ]; then
    echo "[SUCCESS] Signed APK saved: $SIGNED"
    DOWNLOAD="$HOME/storage/downloads/AI-Studio-App-Builder"
    if [ -d "$HOME/storage/downloads" ] && mkdir -p "$DOWNLOAD" 2>/dev/null; then
      cp "$SIGNED" "$DOWNLOAD/" 2>/dev/null && echo "[INFO] Also copied to Download/AI-Studio-App-Builder/"
    fi
  else
    echo "[ERROR] Could not save signed APK to output."
  fi
else
  echo "[ERROR] Signing or signature verification failed. Source APK remains unchanged."
  RESULT=1
fi
rm -f "$TEMP"
unset STORE_PASS KEY_PASS
pause
exit "$RESULT"
