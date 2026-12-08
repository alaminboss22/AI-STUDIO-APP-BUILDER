#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

# Install/accept only SDK packages explicitly requested by the selected project
# or extracted from Gradle's own missing-package/license error.
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"

# Configure Android SDK paths, Java and sdkmanager PATH for Termux.
bash "$SCRIPT_DIR/setup-android-sdk-env.sh"

SDK_ROOT="${ANDROID_HOME:-$HOME/android-sdk}"
export ANDROID_HOME="$SDK_ROOT" ANDROID_SDK_ROOT="$SDK_ROOT"
export PATH="$SDK_ROOT/cmdline-tools/latest/bin:$PATH"
mkdir -p "$SDK_ROOT" "$ROOT/downloads" "$ROOT/tmp"

if [ "$#" -eq 0 ]; then
  error "No SDK package IDs were supplied. Nothing was installed."
  echo "Example: platforms;android-36.1 build-tools;36.0.0"
  exit 2
fi

for command_name in curl unzip sha256sum java; do
  command -v "$command_name" >/dev/null 2>&1 || {
    error "Required command missing: $command_name"
    echo "[FIX] Install it with: pkg install $command_name"
    exit 1
  }
done

SDKMANAGER="$(command -v sdkmanager 2>/dev/null || true)"
if [ -z "$SDKMANAGER" ] || [ ! -f "$SDKMANAGER" ]; then
  if [ -d "$SDK_ROOT/cmdline-tools" ]; then
    SDKMANAGER="$(find "$SDK_ROOT/cmdline-tools" -type f -name sdkmanager -print 2>/dev/null | sort | tail -1)"
  fi
fi

if [ -z "$SDKMANAGER" ] || [ ! -f "$SDKMANAGER" ]; then
  printf '\n\033[1;33m[SDK AUTO-SETUP] Official Android SDK Command-line Tools are missing.\033[0m\n'
  printf '\033[1;33mAIAB will download the official Google package and configure sdkmanager.\033[0m\n'
  printf '\033[1;33mDownload size is about 182 MB; keep Termux open.\033[0m\n'
  TOOLS_VERSION="15859902"
  TOOLS_SHA256="4e4c464f145a7512b57d088ac6c278c03c9eea610886b35a5e0804e74eedf583"
  TOOLS_ARCHIVE="$ROOT/downloads/commandlinetools-linux-${TOOLS_VERSION}_latest.zip"
  TOOLS_TEMP="$ROOT/tmp/sdkmanager-unpack-$$"
  TOOLS_DIR="$SDK_ROOT/cmdline-tools/latest"
  AVAILABLE_KB="$(df -Pk "$SDK_ROOT" | awk 'NR==2 {print $4}')"
  [ "${AVAILABLE_KB:-0}" -ge 700000 ] || {
    error "At least 700 MB free space is needed for SDK tools and requested packages."
    exit 1
  }
  if [ ! -s "$TOOLS_ARCHIVE" ]; then
    curl -fL --retry 3 --retry-delay 3 \
      "https://dl.google.com/android/repository/commandlinetools-linux-${TOOLS_VERSION}_latest.zip" \
      -o "$TOOLS_ARCHIVE"
  fi
  ACTUAL_SHA256="$(sha256sum "$TOOLS_ARCHIVE" | awk '{print $1}')"
  if [ "$ACTUAL_SHA256" != "$TOOLS_SHA256" ]; then
    error "Command-line tools SHA-256 does not match Google's published checksum."
    echo "Expected: $TOOLS_SHA256"
    echo "Received: $ACTUAL_SHA256"
    echo "The downloaded archive is retained for inspection; it will not be executed."
    exit 1
  fi
  mkdir -p "$TOOLS_TEMP" "$SDK_ROOT/cmdline-tools"
  unzip -q "$TOOLS_ARCHIVE" -d "$TOOLS_TEMP"
  [ -f "$TOOLS_TEMP/cmdline-tools/bin/sdkmanager" ] || {
    error "Official archive did not contain sdkmanager."
    exit 1
  }
  mkdir -p "$TOOLS_DIR"
  cp -an "$TOOLS_TEMP/cmdline-tools/." "$TOOLS_DIR/"
  SDKMANAGER="$TOOLS_DIR/bin/sdkmanager"
  chmod +x "$SDKMANAGER"
  echo "[SUCCESS] Official sdkmanager installed: $SDKMANAGER"
fi

JAVA_HOME="$(java -XshowSettings:properties -version 2>&1 | sed -n 's/^[[:space:]]*java.home = //p' | head -1)"
if [ -z "$JAVA_HOME" ] || [ ! -x "$JAVA_HOME/bin/java" ]; then
  JAVA_BIN="$(command -v java)"
  JAVA_REAL="$(readlink -f "$JAVA_BIN" 2>/dev/null || printf '%s' "$JAVA_BIN")"
  JAVA_HOME="$(dirname "$(dirname "$JAVA_REAL")")"
fi
[ -x "$JAVA_HOME/bin/java" ] || {
  error "Could not locate Java home for sdkmanager. Install OpenJDK 21."
  exit 1
}
export JAVA_HOME PATH="$JAVA_HOME/bin:$PATH"
echo "[SDK AUTO-SETUP] Java runtime: $JAVA_HOME"
bash "$SDKMANAGER" --sdk_root="$SDK_ROOT" --version

# Normalize, validate and deduplicate package IDs before passing them to sdkmanager.
PACKAGES=()
for package_id in "$@"; do
  case "$package_id" in
    platform-tools) ;;
    build-tools\;*|platforms\;*|cmdline-tools\;*)
      package_version="${package_id#*;}"
      [[ "$package_version" =~ ^[A-Za-z0-9._-]+$ ]] || {
        error "Invalid SDK package ID rejected: $package_id"; exit 2;
      }
      ;;
    *)
      error "Unsupported SDK package ID rejected: $package_id"
      exit 2
      ;;
  esac
  duplicate=0
  for existing in "${PACKAGES[@]}"; do [ "$existing" = "$package_id" ] && duplicate=1; done
  [ "$duplicate" -eq 1 ] || PACKAGES+=("$package_id")
done

printf '\n\033[1;33m[SDK AUTO-SETUP] Accepting required Android SDK license agreements...\033[0m\n'
# The user requested automatic setup. Accept SDK terms via the official manager;
# sdkmanager reports failure if its license operation cannot complete.
set +o pipefail
yes | bash "$SDKMANAGER" --sdk_root="$SDK_ROOT" --licenses
LICENSE_STATUS="${PIPESTATUS[1]}"
set -o pipefail
[ "$LICENSE_STATUS" -eq 0 ] || { error "SDK license acceptance failed (sdkmanager exit $LICENSE_STATUS)."; exit 1; }
printf '\n\033[1;33m[SDK AUTO-SETUP] Installing packages required by this project:\033[0m\n'
printf '  • %s\n' "${PACKAGES[@]}"
bash "$SDKMANAGER" --sdk_root="$SDK_ROOT" "${PACKAGES[@]}"

# Confirm package installation from SDK manager's resulting directory structure.
for package_id in "${PACKAGES[@]}"; do
  case "$package_id" in
    build-tools\;*) installed="$SDK_ROOT/build-tools/${package_id#build-tools;}" ;;
    platforms\;*) installed="$SDK_ROOT/platforms/${package_id#platforms;}" ;;
    platform-tools) installed="$SDK_ROOT/platform-tools" ;;
    cmdline-tools\;*) installed="$SDK_ROOT/cmdline-tools/${package_id#cmdline-tools;}" ;;
  esac
  [ -d "$installed" ] || {
    error "sdkmanager returned but package directory is missing: $installed"
    exit 1
  }
done

echo "[SUCCESS] SDK licenses accepted and requested packages installed."
echo "SDK root: $SDK_ROOT"
