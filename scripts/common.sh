#!/data/data/com.termux/files/usr/bin/bash
ROOT="${AIAB_HOME:-$HOME/.ai-studio-app-builder}"

# Consistent high-visibility terminal errors: bold red text with a red label.
error(){ printf '\033[1;37;41m[ ERROR ]\033[0m \033[1;31m%s\033[0m\n' "$*"; }
pause(){ printf '\033[1;33mPress Enter to continue...\033[0m'; read -r _; }

show_exit_screen(){
  clear 2>/dev/null || true
  printf '\033[1;36m╔══════════════════════════════════╗\033[0m\n'
  printf '\033[1;35m          ✦ AI STUDIO ✦           \033[0m\n'
  printf '\033[1;36m      AI STUDIO APP BUILDER      \033[0m\n'
  printf '\033[1;32m        SESSION COMPLETED        \033[0m\n'
  printf '\033[1;36m╟──────────────────────────────────╢\033[0m\n'
  printf '\033[1;32m  ✓ Build processes stopped       \033[0m\n'
  printf '\033[1;32m  ✓ Workspace preserved           \033[0m\n'
  printf '\033[1;32m  ✓ Exit completed safely         \033[0m\n'
  printf '\033[1;36m╟──────────────────────────────────╢\033[0m\n'
  printf '\033[1;37m   Thanks for building with us!    \033[0m\n'
  printf '\033[1;33m        Created by Al Amin         \033[0m\n'
  printf '\033[1;35m Keep Creating. Keep Innovating.   \033[0m\n'
  printf '\033[1;36m╚══════════════════════════════════╝\033[0m\n'
  printf '\n'
  printf '\033[1;33m  To launch again, type: aiab\033[0m\n'
  printf '\n'
}

get_ram_mb(){ awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0; }
ram_mode(){ local r="${1:-0}"; if [ "$r" -lt 3000 ]; then echo "LOW-RAM SAFE"; elif [ "$r" -lt 6000 ]; then echo "BALANCED"; else echo "STANDARD"; fi; }
select_project(){
  echo "Projects in workspace:"
  find "$ROOT/projects" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null
  printf '\033[1;36mProject folder/ZIP path (or type PICK for Android File Picker): \033[0m'
  read -r PROJECT
  [ -n "$PROJECT" ] || { error "No project path entered."; return 1; }

  # Android's Termux:API picker selects files (ZIP), not directories.
  if [[ "${PROJECT^^}" == "PICK" ]]; then
    command -v termux-storage-get >/dev/null 2>&1 || {
      error "Android File Picker command is missing."
      echo "[FIX] Install Termux:API app from F-Droid, then run: pkg install termux-api -y"
      return 1
    }
    mkdir -p "$ROOT/tmp" || { error "Cannot create AIAB temporary directory: $ROOT/tmp"; return 1; }
    local picker_zip="$ROOT/tmp/selected-project-$(date +%Y%m%d-%H%M%S).zip"
    echo "[INFO] Android File Picker will open. Select your project ZIP file."
    if ! termux-storage-get "$picker_zip"; then
      error "File Picker cancelled or failed. No project was imported."
      rm -f "$picker_zip"
      return 1
    fi
    [ -s "$picker_zip" ] || { error "Picker returned an empty or missing file."; rm -f "$picker_zip"; return 1; }
    PROJECT="$picker_zip"
    echo "[SUCCESS] Selected file copied to AIAB private storage: $PROJECT"
  fi

  PROJECT="${PROJECT/#\~/$HOME}"
  if [[ "$PROJECT" != /* ]]; then PROJECT="$PWD/$PROJECT"; fi

  if [[ "$PROJECT" == *.zip || "$PROJECT" == *.ZIP ]]; then
    [ -f "$PROJECT" ] || { error "ZIP file not found: $PROJECT"; return 1; }
    command -v unzip >/dev/null 2>&1 || { error "unzip is missing. Install with: pkg install unzip"; return 1; }

    local zip_file="$PROJECT" base dest entry zip_list zip_error
    base="$(basename "$zip_file")"
    base="${base%.[Zz][Ii][Pp]}"
    base="$(printf '%s' "$base" | tr -cd 'A-Za-z0-9._-')"
    [ -n "$base" ] || base="ImportedProject"

    # Check Android shared-storage access and ZIP integrity BEFORE creating an import folder.
    mkdir -p "$ROOT/tmp" || { error "Cannot create AIAB temporary directory: $ROOT/tmp"; return 1; }
    zip_list="$ROOT/tmp/zip-list-$$.txt"
    zip_error="$ROOT/tmp/zip-error-$$.txt"
    if [ ! -r "$zip_file" ]; then
      error "ZIP file is not readable by Termux: $zip_file"
      echo "[FIX] Grant storage permission, then retry: termux-setup-storage"
      return 1
    fi
    if [ ! -s "$zip_file" ]; then
      error "ZIP file is empty (0 bytes): $zip_file"
      return 1
    fi
    # unzip may write diagnostics to stdout OR stderr depending on its build.
    # Capture both streams so the user sees the original technical failure.
    if ! unzip -tq "$zip_file" >"$zip_error" 2>&1; then
      error "ZIP integrity/read test failed: $zip_file"
      echo "========== ZIP TECHNICAL OUTPUT =========="
      if [ -s "$zip_error" ]; then cat "$zip_error"; else echo "[No diagnostic text was emitted by unzip.]"; fi
      echo "========== END ZIP TECHNICAL OUTPUT =========="
      if grep -qiE 'permission denied|operation not permitted|cannot open|access denied|failed to open' "$zip_error"; then
        echo "[FIX] This looks like Android shared-storage access. Run:"
        echo "  termux-setup-storage"
        echo "Then tap Allow and retry."
      elif grep -qiE 'end-of-central-directory|not a zipfile|invalid.*zip|unexpected end|short read|corrupt' "$zip_error"; then
        echo "[FIX] ZIP may be incomplete or corrupted. Re-download/export the ZIP and check its size."
      else
        echo "[INFO] Technical output above contains the original unzip error; use it to diagnose the file/path."
      fi
      rm -f "$zip_list" "$zip_error"
      return 1
    fi
    if ! unzip -Z1 "$zip_file" >"$zip_list" 2>"$zip_error"; then
      error "Could not list ZIP contents. No project folder was created."
      sed -n '1,3p' "$zip_error"
      rm -f "$zip_list" "$zip_error"
      return 1
    fi

    # Reject path traversal before extraction.
    while IFS= read -r entry; do
      case "$entry" in
        /*|../*|*/../*|*/..|..|*\\*) error "Unsafe ZIP entry rejected: $entry"; rm -f "$zip_list" "$zip_error"; return 1 ;;
      esac
    done < "$zip_list"
    rm -f "$zip_list" "$zip_error"

    # Auto-select a unique project folder name; never overwrite existing imports.
    local name="$base" number=2
    dest="$ROOT/projects/$name"
    while [ -e "$dest" ]; do
      name="${base}-${number}"
      dest="$ROOT/projects/$name"
      number=$((number + 1))
    done
    mkdir -p "$dest" || { error "Cannot create import folder: $dest"; return 1; }
    if ! unzip -q "$zip_file" -d "$dest"; then
      error "ZIP extraction failed. Removing only this newly created import folder."
      rm -rf "$dest"
      return 1
    fi
    echo "[SUCCESS] ZIP automatically extracted to: $dest"
    echo "[INFO] Project folder name selected automatically: $(basename "$dest")"
    echo "[INFO] Continuing with the selected build menu..."
    PROJECT="$dest"
  fi
  [ -d "$PROJECT" ] || { error "Project directory not found: $PROJECT"; return 1; }
  PROJECT="$(cd "$PROJECT" && pwd)"
}
log_file(){ echo "$ROOT/logs/build-$(date +%Y%m%d-%H%M%S).log"; }

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="$HOME/.aiab-release.keystore" alias="aiab-release" store_pass="" key_pass="" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ -f "$keystore" ]; then
    echo "[SECURITY] Existing private release key: $keystore"
    read -r -p "Key alias [$alias]: " input_alias
    [ -n "$input_alias" ] && alias="$input_alias"
    read -r -s -p "Keystore password: " store_pass; printf '\n'
    read -r -s -p "Key password (Enter if same): " key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
  else
    echo "[SETUP] Create a private release key. Keep its backup and password safe."
    read -r -p "Keystore path [$keystore]: " input_path
    if [ -n "$input_path" ]; then keystore="$(printf '%s' "$input_path" | sed "s#^~/#$HOME/#")"; fi
    read -r -p "Key alias [$alias]: " input_alias
    [ -n "$input_alias" ] && alias="$input_alias"
    read -r -s -p "New password (minimum 6 characters): " store_pass; printf '\n'
    [ "$(expr length "$store_pass")" -ge 6 ] || { error "Password must be at least 6 characters."; unset store_pass; return 1; }
    key_pass="$store_pass"
    mkdir -p "$(dirname "$keystore")"
    keytool -genkeypair -noprompt -keystore "$keystore" -storepass "$store_pass" -keypass "$key_pass" -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD" || { error "Keystore creation failed."; unset store_pass key_pass; return 1; }
    echo "[IMPORTANT] Back up the keystore and password. Losing them may prevent future app updates."
  fi
  mkdir -p "$ROOT/output" "$ROOT/tmp"
  if [ -e "$output" ]; then output="$(dirname "$output")/$(basename "$output" .apk)-$(date +%Y%m%d-%H%M%S).apk"; fi
  temp="$ROOT/tmp/release-signed-$$.apk"
  if printf '%s\n%s\n' "$store_pass" "$key_pass" | apksigner sign --ks "$keystore" --ks-key-alias "$alias" --ks-pass stdin --key-pass stdin --out "$temp" "$source_apk" && apksigner verify --verbose "$temp" >/dev/null && cp "$temp" "$output" && [ -s "$output" ]; then
    echo "[SUCCESS] Release-signed APK: $output"
    if [ -d "$HOME/storage/downloads" ] && mkdir -p "$download_dir" 2>/dev/null && cp "$output" "$download_dir/"; then
      echo "[SUCCESS] Download/AI-Studio-App-Builder/$(basename "$output")"
    else
      echo "[INFO] Shared Downloads unavailable. Run termux-setup-storage to enable copy."
    fi
  else
    error "Signing, verification, or saving failed. Source APK unchanged."
    rm -f "$temp"; unset store_pass key_pass; return 1
  fi
  rm -f "$temp"; unset store_pass key_pass
  RELEASE_APK="$output"
}

