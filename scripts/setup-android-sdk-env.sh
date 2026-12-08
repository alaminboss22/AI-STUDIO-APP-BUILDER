#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

# Set a consistent Android SDK/Java environment for AIAB builds and Termux shells.
SDK_ROOT="${ANDROID_HOME:-$HOME/android-sdk}"
export ANDROID_HOME="$SDK_ROOT"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"

if [ -z "${JAVA_HOME:-}" ] || [ ! -x "$JAVA_HOME/bin/java" ]; then
  for candidate in "$PREFIX/lib/jvm/java-17-openjdk" "$PREFIX/lib/jvm/java-21-openjdk"; do
    if [ -x "$candidate/bin/java" ]; then JAVA_HOME="$candidate"; break; fi
  done
fi
if [ -n "${JAVA_HOME:-}" ] && [ -x "$JAVA_HOME/bin/java" ]; then
  export JAVA_HOME
  export PATH="$JAVA_HOME/bin:$PATH"
fi

SDK_TOOLS="$SDK_ROOT/cmdline-tools/latest/bin"
if [ -d "$SDK_TOOLS" ]; then
  export PATH="$SDK_TOOLS:$PATH"
fi

# Persist the standard SDK paths once. Existing custom values are not replaced.
BASHRC="$HOME/.bashrc"
if ! grep -Fq '# AIAB Android SDK environment' "$BASHRC" 2>/dev/null; then
  cat >> "$BASHRC" <<'ENV_BLOCK'

# AIAB Android SDK environment
export ANDROID_HOME="$HOME/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export JAVA_HOME="${JAVA_HOME:-$PREFIX/lib/jvm/java-17-openjdk}"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
ENV_BLOCK
fi

echo "[SDK ENV] ANDROID_HOME=$ANDROID_HOME"
echo "[SDK ENV] ANDROID_SDK_ROOT=$ANDROID_SDK_ROOT"
[ -n "${JAVA_HOME:-}" ] && echo "[SDK ENV] JAVA_HOME=$JAVA_HOME"
[ -x "$SDK_TOOLS/sdkmanager" ] && echo "[SDK ENV] sdkmanager=$SDK_TOOLS/sdkmanager"
