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

# Metadata must agree with the actual license file.
grep -Fq 'PolyForm Noncommercial License 1.0.0' "$REPO_ROOT/README.md" || {
  echo "[FAIL] README license declaration does not match LICENSE." >&2; exit 1;
}
if grep -Fq '**License:** Proprietary' "$REPO_ROOT/README.md"; then
  echo "[FAIL] README still declares a conflicting proprietary license." >&2; exit 1;
fi
echo "[PASS] README license metadata matches the repository LICENSE"

# Publishing must preserve origin, use an explicit remote, and reject private files.
PUBLISH_SCRIPT="$REPO_ROOT/scripts/github-publish.sh"
grep -Fq 'REMOTE="aiab-publish"' "$PUBLISH_SCRIPT" || {
  echo "[FAIL] Publisher must use a dedicated remote, not replace origin." >&2; exit 1;
}
if grep -Eq 'git remote remove origin|git init' "$PUBLISH_SCRIPT"; then
  echo "[FAIL] Publisher must not remove origin or initialize an arbitrary folder." >&2; exit 1;
fi
grep -Fq 'git diff --cached --name-only' "$PUBLISH_SCRIPT" || {
  echo "[FAIL] Publisher must check staged files for sensitive material." >&2; exit 1;
}
echo "[PASS] GitHub publisher safeguards existing repository and secret files"

# Signing-key creation must not expose passwords in keytool argv.
SIGN_SCRIPT="$REPO_ROOT/scripts/sign-apk.sh"
grep -Fq ' -storepass:env AIAB_SIGN_STORE_PASS -keypass:env AIAB_SIGN_KEY_PASS ' "$SIGN_SCRIPT" || {
  echo "[FAIL] Keytool must receive signing passwords through environment references." >&2; exit 1;
}
if grep -Fq ' -storepass "$STORE_PASS" -keypass "$STORE_PASS" ' "$SIGN_SCRIPT"; then
  echo "[FAIL] Keystore passwords are exposed in keytool process arguments." >&2; exit 1;
fi
echo "[PASS] Signing-key creation keeps passwords out of process arguments"

# Common fallback signing must also keep keytool passwords out of argv.
COMMON_SCRIPT="$REPO_ROOT/scripts/common.sh"
grep -Fq ' -storepass:env AIAB_FALLBACK_STORE_PASS -keypass:env AIAB_FALLBACK_KEY_PASS ' "$COMMON_SCRIPT" || {
  echo "[FAIL] Fallback key generation must use environment password references." >&2; exit 1;
}
if grep -Fq ' -storepass "$store_pass" -keypass "$key_pass" ' "$COMMON_SCRIPT"; then
  echo "[FAIL] Fallback keystore passwords are exposed in keytool argv." >&2; exit 1;
fi
echo "[PASS] Fallback signing keeps passwords out of process arguments"

# ZIP import must check live free storage and retain a 300 MiB reserve.
grep -Fq 'reserve_kb=307200' "$COMMON_SCRIPT" || {
  echo "[FAIL] ZIP import must retain the defined free-storage reserve." >&2; exit 1;
}
grep -Fq 'available_kb - reserve_kb' "$COMMON_SCRIPT" || {
  echo "[FAIL] ZIP import must compare expanded archive size with available storage." >&2; exit 1;
}
echo "[PASS] ZIP import prevents storage exhaustion"

# Directory imports need the same storage guard and must not recursively copy
# the projects destination into itself.
IMPORT_SCRIPT="$REPO_ROOT/scripts/import-project.sh"
grep -Fq 'du -sk "$SOURCE_REAL"' "$IMPORT_SCRIPT" || {
  echo "[FAIL] Folder import must measure source size before copying." >&2; exit 1;
}
grep -Fq 'SOURCE_REAL" = "$PROJECTS_REAL' "$IMPORT_SCRIPT" || {
  echo "[FAIL] Import must reject the projects root as its own source." >&2; exit 1;
}
echo "[PASS] Folder import storage and recursive-copy guards"

# ZIP extraction must fail closed if symlink metadata tooling is absent or broken.
grep -Fq 'zipinfo is required to safely inspect ZIP entry types.' "$COMMON_SCRIPT" || {
  echo "[FAIL] ZIP import must require metadata inspection before extraction." >&2; exit 1;
}
grep -Fq 'Cannot inspect ZIP entry metadata.' "$COMMON_SCRIPT" || {
  echo "[FAIL] ZIP import must reject unreadable ZIP metadata." >&2; exit 1;
}
echo "[PASS] ZIP import fails closed when entry-type inspection is unavailable"
