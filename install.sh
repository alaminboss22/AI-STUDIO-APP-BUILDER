#!/data/data/com.termux/files/usr/bin/bash
set -e

# First-run Termux bootstrap. Git is needed before cloning; this installer
# automatically prepares the remaining build/runtime packages.
if ! command -v pkg >/dev/null 2>&1; then
  printf '\033[1;31m[ ERROR ] Run this installer inside the official Termux app.\033[0m\n' >&2
  exit 1
fi

printf '\033[1;36m[SETUP] Updating Termux package lists...\033[0m\n'
pkg update -y

REQUIRED_PACKAGES=(bash git nodejs-lts openjdk-21 unzip zip curl wget termux-api aapt2 apksigner d8 zipalign)
MISSING_PACKAGES=()
for package in "${REQUIRED_PACKAGES[@]}"; do
  if ! dpkg -s "$package" >/dev/null 2>&1; then
    MISSING_PACKAGES+=("$package")
  fi
done

if [ "${#MISSING_PACKAGES[@]}" -gt 0 ]; then
  printf '\033[1;36m[SETUP] Installing required packages: %s\033[0m\n' "${MISSING_PACKAGES[*]}"
  pkg install -y "${MISSING_PACKAGES[@]}"
else
  echo "[SETUP] Required Termux packages are already installed."
fi

# Prepare shared-storage links for APK/Downloads export if not initialized.
if [ ! -d "$HOME/storage/downloads" ] && command -v termux-setup-storage >/dev/null 2>&1; then
  echo "[SETUP] Requesting Android shared-storage permission (tap Allow if prompted)."
  termux-setup-storage || echo "[INFO] Storage permission skipped; output remains available in AIAB."
fi

if ! command -v termux-storage-get >/dev/null 2>&1; then
  echo "[WARNING] termux-storage-get command is still missing after package setup."
fi
echo
echo "[ONE-TIME ANDROID APP] Install the Termux:API companion APK in Android if not installed:"
echo "https://f-droid.org/repo/com.termux.api_1002.apk"
echo "After installing the companion app, close and reopen Termux before using the ZIP picker."
SOURCE_DIR="$(cd "$(dirname "$0")" && pwd)"
INSTALL_DIR="$HOME/.local/share/ai-studio-app-builder"
BIN_DIR="$HOME/.local/bin"

mkdir -p "$INSTALL_DIR" "$BIN_DIR"

# Copy project files while excluding Git metadata at every directory depth.
if ! tar -C "$SOURCE_DIR" --exclude='./.git' --exclude='*/.git' -cf - . | tar -C "$INSTALL_DIR" -xf -; then
  printf '\033[1;31m[ ERROR ] Failed to copy application files.\033[0m\n' >&2
  exit 1
fi

chmod +x "$INSTALL_DIR/app-builder.sh" "$INSTALL_DIR"/scripts/*.sh

cat > "$BIN_DIR/aiab" <<'LAUNCH'
#!/data/data/com.termux/files/usr/bin/bash
exec "$HOME/.local/share/ai-studio-app-builder/app-builder.sh" "$@"
LAUNCH
chmod +x "$BIN_DIR/aiab"

TERMUX_BIN="${PREFIX:-/data/data/com.termux/files/usr}/bin"
mkdir -p "$TERMUX_BIN"
install -m 755 "$BIN_DIR/aiab" "$TERMUX_BIN/aiab"

if ! command -v aiab >/dev/null 2>&1; then
  printf '\033[1;33m[NOTICE] Open a new Termux session, then run: aiab\033[0m\n'
fi

printf '\033[1;36;40m==============================================\033[0m\n'
printf '\033[1;36;40m          AI STUDIO APP BUILDER                \033[0m\n'
printf '\033[1;32;40m       SUCCESS: INSTALLED SUCCESSFULLY         \033[0m\n'
printf '\033[1;36;40m==============================================\033[0m\n'
echo "Installed: AI Studio App Builder"
echo "Launch command: aiab"
echo
printf '\033[1;36mStarting AI Studio App Builder...\033[0m\n'
echo
exec "$INSTALL_DIR/app-builder.sh"
