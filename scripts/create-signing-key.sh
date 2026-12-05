#!/data/data/com.termux/files/usr/bin/bash
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"

echo "Create or validate a reusable AIAB Release Signing Key."
echo "This key can be selected automatically during future APK/AAB builds."
prepare_release_signing "AIAB" "upload"
status=$?
if [ "$status" -eq 0 ]; then
  echo
  echo "[SUCCESS] Signing key is ready for later builds."
  echo "Key location: $ROOT/keys/aiab-release.jks"
  echo "Keep a secure backup of the keystore and password."
fi
pause
exit "$status"
