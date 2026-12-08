#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

# Repair the Termux-native AAPT2 binary only when it cannot start.
# Android SDK's Maven AAPT2 is glibc-based and is not suitable for Termux.
AAPT2_BIN="$(command -v aapt2 2>/dev/null || true)"
if [ -n "$AAPT2_BIN" ] && "$AAPT2_BIN" version >/dev/null 2>&1; then
  echo "[AAPT2] Native Termux AAPT2 is working."
  exit 0
fi

echo "[AAPT2 REPAIR] AAPT2 cannot start; updating Termux runtime packages."
echo "[INFO] This can resolve missing C++ runtime symbols after partial package upgrades."
echo "[INFO] Keep Termux open. If repository configuration is prompted, retain the current/default file."

command -v pkg >/dev/null 2>&1 || {
  echo "[ERROR] Termux pkg command is unavailable."
  exit 1
}

pkg update -y
pkg upgrade -y
pkg reinstall libc++ aapt2 -y

AAPT2_BIN="$(command -v aapt2 2>/dev/null || true)"
if [ -z "$AAPT2_BIN" ] || ! "$AAPT2_BIN" version; then
  echo "[ERROR] AAPT2 still cannot start after Termux runtime upgrade."
  echo "[DIAGNOSTIC] Run: ldd \"$AAPT2_BIN\""
  echo "[DIAGNOSTIC] Check: pkg list-installed | grep -E '^(libc\\+\\+|aapt2)'"
  exit 1
fi

echo "[SUCCESS] Termux AAPT2 is working after package repair."
