#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

# Repair only AIAB's declared Termux package prerequisites. This does not
# upgrade the whole Termux environment or touch user project/data files.
command -v pkg >/dev/null 2>&1 || {
  echo "[ERROR] AIAB package setup must run inside Termux." >&2
  exit 1
}

declare -A PACKAGE_COMMANDS=(
  [bash]="bash"
  [git]="git"
  [nodejs-lts]="node npm"
  [openjdk-21]="java javac keytool jarsigner"
  [unzip]="unzip"
  [zip]="zip"
  [curl]="curl"
  [wget]="wget"
  [aapt2]="aapt2"
  [apksigner]="apksigner"
  [d8]="d8"
)
INSTALL=()
REINSTALL=()

for package in "${!PACKAGE_COMMANDS[@]}"; do
  if ! dpkg -s "$package" >/dev/null 2>&1; then
    INSTALL+=("$package")
    continue
  fi
  for command_name in ${PACKAGE_COMMANDS[$package]}; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
      # Do not reinstall the active shell while this script is running.
      [ "$package" = "bash" ] && continue
      REINSTALL+=("$package")
      break
    fi
  done
done

if [ "${#INSTALL[@]}" -gt 0 ] || [ "${#REINSTALL[@]}" -gt 0 ]; then
  echo "[TERMUX AUTO-SETUP] Refreshing package indexes before dependency repair..."
  pkg update -y
fi

if [ "${#INSTALL[@]}" -gt 0 ]; then
  echo "[TERMUX AUTO-SETUP] Installing required packages: ${INSTALL[*]}"
  pkg install -y "${INSTALL[@]}"
fi

if [ "${#REINSTALL[@]}" -gt 0 ]; then
  echo "[TERMUX AUTO-REPAIR] Reinstalling packages with missing commands: ${REINSTALL[*]}"
  pkg reinstall -y "${REINSTALL[@]}"
fi

MISSING=()
for package in "${!PACKAGE_COMMANDS[@]}"; do
  for command_name in ${PACKAGE_COMMANDS[$package]}; do
    command -v "$command_name" >/dev/null 2>&1 || MISSING+=("$command_name")
  done
done
if [ "${#MISSING[@]}" -gt 0 ]; then
  echo "[ERROR] Required Termux commands remain unavailable: ${MISSING[*]}" >&2
  echo "[INFO] Check Termux repository/network and retry package setup." >&2
  exit 1
fi

echo "[SUCCESS] Required Termux packages and commands are ready."
