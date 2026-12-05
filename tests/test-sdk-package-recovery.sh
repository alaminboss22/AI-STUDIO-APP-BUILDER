#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
LOG="$TMP/gradle-sdk-failure.log"

# Regression fixture matching Gradle's actual SDK license failure format.
cat > "$LOG" <<'LOG_EOF'
Checking the license for package Android SDK Build-Tools 36
Warning: License for package Android SDK Build-Tools 36 not accepted.
Checking the license for package Android SDK Platform 36.1
Warning: License for package Android SDK Platform 36.1 not accepted.
Could not determine the dependencies of task ':app:compileReleaseJavaWithJavac'.
Failed to install the following Android SDK packages as some licences have not been accepted.
     build-tools;36.0.0 Android SDK Build-Tools 36
     platforms;android-36.1 Android SDK Platform 36.1
LOG_EOF

if ! grep -Eqi "Failed to install the following Android SDK packages|license|licence|not accepted|not been accepted|SDK packages" "$LOG"; then
  echo "[FAIL] Gradle SDK/license failure was not detected." >&2
  exit 1
fi
mapfile -t PACKAGES < <(grep -oE "(build-tools|platforms|platform-tools|cmdline-tools);[A-Za-z0-9._-]+" "$LOG" | sort -u)
[[ "${PACKAGES[*]}" == "build-tools;36.0.0 platforms;android-36.1" ]] || {
  echo "[FAIL] Expected SDK package IDs were not extracted: ${PACKAGES[*]}" >&2
  exit 1
}
echo "[PASS] Gradle SDK license failure detection and exact package extraction"

# Guard against the historical APK workflow checking the outer terminal log
# instead of its synchronous Gradle-specific log.
APK_SCRIPT="$REPO_ROOT/scripts/build-web-apk.sh"
AAB_SCRIPT="$REPO_ROOT/scripts/build-aab.sh"
grep -Fq 'grep -Eqi "Failed to install the following Android SDK packages|license|licence|not accepted|not been accepted|SDK packages" "$BUILD_LOG"' "$APK_SCRIPT" || {
  echo "[FAIL] APK SDK recovery must inspect BUILD_LOG." >&2; exit 1;
}
grep -Fq 'grep -Eqi "Failed to install the following Android SDK packages|license|licence|not accepted|not been accepted|SDK packages" "$BUILD_LOG"' "$AAB_SCRIPT" || {
  echo "[FAIL] AAB SDK recovery must inspect BUILD_LOG." >&2; exit 1;
}
echo "[PASS] APK and AAB recovery inspect their authoritative Gradle logs"

# AAPT2 repair must not upgrade every installed Termux package. Only refresh
# indexes and reinstall the affected package, preserving the user environment.
for script in "$APK_SCRIPT" "$AAB_SCRIPT"; do
  if grep -Eq "pkg[[:space:]]+upgrade" "$script"; then
    echo "[FAIL] AAPT2 repair must not run a full Termux package upgrade: $script" >&2
    exit 1
  fi
done
echo "[PASS] AAPT2 recovery avoids full-environment package upgrades"
