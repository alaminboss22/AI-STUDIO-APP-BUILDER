#!/data/data/com.termux/files/usr/bin/bash
set -e

SOURCE_DIR="$(cd "$(dirname "$0")" && pwd)"
INSTALL_DIR="$HOME/.local/share/ai-studio-app-builder"
BIN_DIR="$HOME/.local/bin"

mkdir -p "$INSTALL_DIR" "$BIN_DIR"

# Copy project files while excluding Git metadata at every directory depth.
# This avoids permission errors from nested/leftover .git pack files.
if ! tar -C "$SOURCE_DIR" --exclude='./.git' --exclude='*/.git' -cf - . | tar -C "$INSTALL_DIR" -xf -; then
  printf '\\033[1;31mERROR: Failed to copy application files.\\033[0m\\n' >&2
  exit 1
fi

chmod +x "$INSTALL_DIR/app-builder.sh" "$INSTALL_DIR"/scripts/*.sh

cat > "$BIN_DIR/aiab" <<'LAUNCH'
#!/data/data/com.termux/files/usr/bin/bash
exec "$HOME/.local/share/ai-studio-app-builder/app-builder.sh" "$@"
LAUNCH

chmod +x "$BIN_DIR/aiab"

# Install directly into Termux's standard PATH for every new session.
TERMUX_BIN="${PREFIX:-/data/data/com.termux/files/usr}/bin"
mkdir -p "$TERMUX_BIN"
install -m 755 "$BIN_DIR/aiab" "$TERMUX_BIN/aiab"

# Verify that the launcher is discoverable without a PATH workaround.
if ! command -v aiab >/dev/null 2>&1; then
  printf '\\033[1;33mNOTICE: Open a new Termux session, then run: aiab\\033[0m\\n'
fi

printf '\033[1;36;40m==============================================\033[0m\n'
printf '\033[1;36;40m          AI STUDIO APP BUILDER                \033[0m\n'
printf '\033[1;32;40m       SUCCESS: INSTALLED SUCCESSFULLY         \033[0m\n'
printf '\033[1;36;40m==============================================\033[0m\n'
printf '\033[1;32mInstalled: AI Studio App Builder\033[0m\n'
echo "If command is not found, run:"
echo '  export PATH="$HOME/.local/bin:$PATH"'
echo
printf '\033[1;36mStarting AI Studio App Builder...\033[0m\n'
echo

# Automatically launch the app after installation.
exec "$INSTALL_DIR/app-builder.sh"
