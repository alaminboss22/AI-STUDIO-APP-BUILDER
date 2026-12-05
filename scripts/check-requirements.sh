#!/data/data/com.termux/files/usr/bin/bash
source "$(dirname "$0")/common.sh"

# Attempt a non-destructive package repair before reporting the environment.
if ! bash "$(dirname "$0")/ensure-termux-packages.sh"; then
  printf "\\033[1;33m  !  Automatic package repair could not complete; continuing diagnostics.\\033[0m\\n"
fi

RAM="$(get_ram_mb)"
MODE="$(ram_mode "$RAM")"
printf '\033[1;36m╭────────────── 🧰 SYSTEM CHECK ──────────────╮\033[0m\n'
printf '\033[1;36m│\033[0m \033[1;35mAI STUDIO APP BUILDER\033[0m                    \033[1;36m│\033[0m\n'
printf '\033[1;36m╰─────────────────────────────────────────────╯\033[0m\n'
printf '\033[1;32m  👤 Created by Al Amin\033[0m\n'
printf '\033[1;32m  🧠 RAM: %s MB  •  Mode: %s\033[0m\n' "$RAM" "$MODE"
printf '\033[1;36m  📁 Workspace:\033[0m\n  %s\n\n' "$ROOT"

printf '\033[1;33m╭────────────── DEVICE STATUS ────────────────╮\033[0m\n'
printf '\033[1;37m  💾 STORAGE AVAILABLE\033[0m\n'
df -h "$HOME" | tail -1
printf '\n\033[1;33m╭────────────── BUILD TOOLS ─────────────────╮\033[0m\n'
missing=0
sdk_pending=0
for c in bash git curl unzip zip node npm java javac keytool jarsigner aapt2 d8 apksigner; do
  if command -v "$c" >/dev/null 2>&1; then
    printf '\033[1;32m  ✓  %-20s\033[0m \033[0;37m%s\033[0m\n' "$c" "$(command -v "$c")"
  else
    printf '\033[1;31m  ✗  MISSING: %s\033[0m\n' "$c"
    missing=$((missing + 1))
  fi
done
if command -v zipalign >/dev/null 2>&1; then
  printf '\033[1;32m  ✓  %-20s\033[0m \033[0;37m%s\033[0m\n' "zipalign (optional)" "$(command -v zipalign)"
else
  printf '\033[1;34m  ℹ  zipalign is optional and not used by current AIAB signing flow.\033[0m\n'
fi

SDK="${ANDROID_HOME:-$HOME/android-sdk}"
printf '\n\033[1;33m╭────────────── ANDROID SDK ──────────────────╮\033[0m\n'
printf '\033[1;36m  📦 SDK PATH\033[0m\n  %s\n' "$SDK"
if [ -s "$SDK/platforms/android-35/android.jar" ]; then
  printf '\033[1;32m  ✓  Android Platform 35 detected\033[0m\n'
elif [ -s "$SDK/android.jar" ]; then
  printf '\033[1;32m  ✓  Legacy android.jar detected\033[0m\n'
else
  printf '\033[1;31m  ✗  Android SDK Platform missing\033[0m\n'
  printf '\033[1;37m  ℹ  Select Build APK or Build AAB to start SDK setup.\033[0m\n'
  missing=$((missing + 1))
fi

printf "\\n\\033[1;33m╭──────────── SDK PACKAGE READINESS ────────╮\\033[0m\\n"
SDK_MANAGER_FOUND=0
if command -v sdkmanager >/dev/null 2>&1 || [ -x "$SDK/cmdline-tools/latest/bin/sdkmanager" ]; then SDK_MANAGER_FOUND=1; fi
if [ "$SDK_MANAGER_FOUND" -eq 1 ]; then
  printf "\\033[1;32m  ✓  sdkmanager available\\033[0m\\n"
else
  printf "\\033[1;33m  !  sdkmanager not installed yet\\033[0m\\n"
  printf "\\033[1;37m  AIAB can download official tools automatically\\033[0m\\n"
sdk_pending=$((sdk_pending + 1))
  printf "\\033[1;37m  if Gradle reports missing SDK packages/licenses.\\033[0m\\n"
fi
for sdk_package in "build-tools/36.0.0" "platforms/android-36.1"; do
  if [ -d "$SDK/$sdk_package" ]; then
    printf "\\033[1;32m  ✓  Installed: %s\\033[0m\\n" "$sdk_package"
  else
    printf "\\033[1;33m  !  Project SDK package pending: %s\\033[0m\\n" "$sdk_package"
    printf "\\033[1;37m     Gradle will trigger automatic install/license setup.\\033[0m\\n"
sdk_pending=$((sdk_pending + 1))
  fi
done
printf '\n\033[1;33m╭────────────── PROJECT ACCESS ──────────────╮\033[0m\n'
printf '\033[1;37m  ✓  Enter a folder or ZIP path in the builder.\033[0m\n'
printf '\033[1;37m  ✓  Termux:API / Android File Picker is not required.\033[0m\n'
printf '\033[1;34m  For Android shared storage, run termux-setup-storage.\033[0m\n'
printf '\n\033[1;34m  Note: Requirements depend on the project\033[0m\n'
printf '\033[1;34m  and the selected Android build method.\033[0m\n'
printf '\n'
if [ "$missing" -gt 0 ]; then
  printf '\033[1;33m  ⚠  Missing command / SDK item count: %s\033[0m\n' "$missing"
elif [ "$sdk_pending" -gt 0 ]; then
  printf '\033[1;33m  !  Some project SDK packages/tools are pending (%s).\033[0m\n' "$sdk_pending"
  printf '\033[1;37m     AIAB will attempt automatic SDK setup during build.\033[0m\n'
else
  printf '\033[1;32m  ✓  All listed build requirements found.\033[0m\n'
fi
printf '\n'
pause
[ "$missing" -eq 0 ] || exit 1
