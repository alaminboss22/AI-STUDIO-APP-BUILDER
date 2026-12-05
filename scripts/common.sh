#!/data/data/com.termux/files/usr/bin/bash
ROOT="${AIAB_HOME:-$HOME/.ai-studio-app-builder}"

# Consistent high-visibility terminal errors: bold red text with a red label.
error(){ printf '\033[1;37;41m[ ERROR ]\033[0m \033[1;31m%s\033[0m\n' "$*"; }
pause(){
  printf '\n\033[1;36m╭────────── ACTION PANEL • RETURN ──────────╮\033[0m\n'
  printf '\033[1;37m│  Press Enter to return to Main Dashboard │\033[0m\n'
  printf '\033[1;36m╰──────────────────────────────────────────╯\033[0m\n'
  printf '\033[1;33m↵ Press Enter...\033[0m'
  read -r _
}

show_exit_screen(){
  clear 2>/dev/null || true
  printf '\033[1;36m┌──────────────────────────────┐\033[0m\n'
  printf '\033[1;35m│      AI STUDIO BUILDER      │\033[0m\n'
  printf '\033[1;36m├──────────────────────────────┤\033[0m\n'
  printf '\033[1;32m│  ✓  Session finished         │\033[0m\n'
  printf '\033[1;32m│  ✓  Project files preserved  │\033[0m\n'
  printf '\033[1;36m├──────────────────────────────┤\033[0m\n'
  printf '\033[1;37m│  Run again: aiab             │\033[0m\n'
  printf '\033[1;36m└──────────────────────────────┘\033[0m\n'
  printf '\n'
}

get_ram_mb(){ awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0; }
ram_mode(){ local r="${1:-0}"; if [ "$r" -lt 3000 ]; then echo "LOW-RAM SAFE"; elif [ "$r" -lt 6000 ]; then echo "BALANCED"; else echo "STANDARD"; fi; }

# Shared main-screen identity/status block. Every main-menu layout should call
# this helper so creator, live RAM/mode, and workspace stay visible.
show_main_header(){
  local ram="${1:-0}" mode="${2:-UNKNOWN}" workspace="${3:-$ROOT}"
  printf '\n\033[1;36m┌──────────────────────────────────────────┐\033[0m\n'
  printf '\033[1;35m│          AI STUDIO APP BUILDER          │\033[0m\n'
  printf '\033[1;36m└──────────────────────────────────────────┘\033[0m\n'
  printf '\033[1;32m  Created by Al Amin\033[0m\n'
  printf '\033[1;32m  RAM: %s MB  •  Mode: %s\033[0m\n' "$ram" "$mode"
  printf '\033[0;36m  Workspace: %s\033[0m\n' "$workspace"
}

validate_zip_archive(){
  local archive="$1" listing="$2" entry part total count
  [ -f "$archive" ] && [ -r "$archive" ] && [ -s "$archive" ] || { error "ZIP is missing, unreadable, or empty."; return 1; }
  unzip -tq "$archive" >/dev/null 2>&1 || { error "ZIP integrity test failed."; return 1; }
  unzip -Z1 "$archive" >"$listing" 2>/dev/null || { error "Cannot read ZIP entry list."; return 1; }
  count="$(wc -l < "$listing")"
  [ "$count" -le 50000 ] || { error "ZIP contains too many entries (limit 50000)."; return 1; }
  while IFS= read -r entry || [ -n "$entry" ]; do
    case "$entry" in ""|/*|\\*|[A-Za-z]:*|*\\*) error "Unsafe ZIP path rejected: $entry"; return 1 ;; esac
    entry="${entry%/}"
    IFS='/' read -r -a parts <<< "$entry"
    for part in "${parts[@]}"; do
      case "$part" in ..|.) error "Unsafe ZIP path component rejected: $entry"; return 1 ;; esac
    done
  done < "$listing"
  if command -v zipinfo >/dev/null 2>&1 && zipinfo -l "$archive" 2>/dev/null | awk 'substr($1,1,1)=="l"{found=1} END{exit !found}'; then
    error "ZIP contains symbolic links; extraction blocked."; return 1
  fi
  total="$(unzip -l "$archive" 2>/dev/null | awk '/^[[:space:]]*[0-9]+[[:space:]]/{sum+=$1} END{printf "%.0f",sum}')"
  [ -n "$total" ] || total=0
  [ "$total" -le 2147483648 ] || { error "ZIP expands beyond 2 GiB safety limit."; return 1; }
  return 0
}


# Normalize paths typed into prompts so README's Android paths work in every
# workflow, including APK signing, verification, and project import.
normalize_user_path(){
  local path="${1:-}"
  path="${path#"${path%%[![:space:]]*}"}"
  path="${path%"${path##*[![:space:]]}"}"
  if [[ "$path" == \"*\" ]]; then path="${path:1:${#path}-2}"; fi
  if [[ "$path" == \'*\' ]]; then path="${path:1:${#path}-2}"; fi
  case "$path" in
    "~") path="$HOME" ;;
    "~/"*) path="$HOME/${path:2}" ;;
    "\$HOME") path="$HOME" ;;
    "\$HOME/"*) path="$HOME/${path:6}" ;;
    "/storage/emulated/0/"*) path="$HOME/storage/shared/${path#"/storage/emulated/0/"}" ;;
    "/sdcard/"*) path="$HOME/storage/shared/${path#"/sdcard/"}" ;;
  esac
  printf '%s' "$path"
}

select_project(){
  PROJECT_SELECTION_BACK=0
  printf '\n\033[1;37mChoose Path: ZIP file / Folder\033[0m\n'
  printf '\033[1;37mExample: /storage/emulated/0/Download/my-project\033[0m\n\n'
  printf '\033[1;33m[0] Back to Dashboard\033[0m\n'
  printf '\033[1;36m================================================\033[0m\n\n'
  local project_path
  read -r -p $'\033[1;35m➜ ZIP / FOLDER PATH: \033[0m' project_path
  if [ "$project_path" = "0" ]; then
    PROJECT_SELECTION_BACK=1
    return 2
  fi
  project_path="${project_path#\"}"; project_path="${project_path%\"}"
  project_path="${project_path#\'}"; project_path="${project_path%\'}"
  project_path="${project_path#"${project_path%%[![:space:]]*}"}"
  project_path="${project_path%"${project_path##*[![:space:]]}"}"
  [ -n "$project_path" ] || { error "No project path entered."; return 1; }
  case "$project_path" in
    "~/"*) project_path="$HOME/${project_path#~/}" ;;
    "\$HOME/"*) project_path="$HOME/${project_path#\$HOME/}" ;;
    "/storage/emulated/0/"*) project_path="$HOME/storage/shared/${project_path#/storage/emulated/0/}" ;;
    "/sdcard/"*) project_path="$HOME/storage/shared/${project_path#/sdcard/}" ;;
  esac
  [ -e "$project_path" ] || { error "Path does not exist: $project_path"; return 1; }
  if [ -d "$project_path" ]; then
    PROJECT="$(cd "$project_path" 2>/dev/null && pwd)" || { error "Cannot access project folder."; return 1; }
    echo "[SUCCESS] Using existing project folder: $PROJECT"
    echo "[INFO] Folder is used in place; no files are copied, moved, or deleted."
    return 0
  fi
  [ -f "$project_path" ] || { error "Path is neither a project folder nor a regular file."; return 1; }
  case "$project_path" in *.[Zz][Ii][Pp]) ;; *) error "File path must point to a .zip archive."; return 1 ;; esac
  command -v unzip >/dev/null 2>&1 || { error "unzip is missing. Install with: pkg install unzip"; return 1; }
  mkdir -p "$ROOT/tmp" "$ROOT/projects" || { error "Cannot create AIAB workspace directories."; return 1; }
  local zip_file="$project_path" base dest entry zip_list zip_error
  base="$(basename "$zip_file")"; base="${base%.[Zz][Ii][Pp]}"
  base="$(printf '%s' "$base" | tr -cd 'A-Za-z0-9._-')"; [ -n "$base" ] || base="ImportedProject"
  zip_list="$ROOT/tmp/zip-list-$$.txt"; zip_error="$ROOT/tmp/zip-error-$$.txt"
  [ -r "$zip_file" ] || { error "ZIP is not readable: $zip_file"; return 1; }
  [ -s "$zip_file" ] || { error "ZIP is empty (0 bytes): $zip_file"; return 1; }
  if ! validate_zip_archive "$zip_file" "$zip_list"; then
    rm -f "$zip_list" "$zip_error"; return 1
  fi
  rm -f "$zip_list" "$zip_error"
  local name="$base" number=2
  dest="$ROOT/projects/$name"
  while [ -e "$dest" ]; do name="${base}-${number}"; dest="$ROOT/projects/$name"; number=$((number + 1)); done
  mkdir -p "$dest" || { error "Cannot create import folder: $dest"; return 1; }
  if ! unzip -q "$zip_file" -d "$dest"; then
    error "ZIP extraction failed. Removing only this newly created import folder."
    rm -rf "$dest"; return 1
  fi
  printf '\033[1;32m[SUCCESS] Project imported: %s\033[0m\n' "$dest"
  printf '\033[1;37m[INFO] Original ZIP and previous projects kept.\033[0m\n'
  PROJECT="$dest"
  PROJECT="$(cd "$PROJECT" && pwd)" || { error "Imported project folder is unavailable."; return 1; }
}
# Stream build output unchanged to log files, while highlighting diagnostic lines
# in the terminal. The original message text is never rewritten.
# Pause on unexpected build-script failures so the error stays visible before
# the launcher returns to its menu. The full terminal output is already logged.
handle_build_error(){
  local status="${1:-1}" line="${2:-unknown}" command_text="${3:-unknown}"
  trap - ERR
  printf "\033[1;37;41m[ BUILD FAILED ]\033[0m \033[1;31mExit code: %s\033[0m\n" "$status"
  printf "\033[1;31mAt line %s: %s\033[0m\n" "$line" "$command_text"
  [ -n "${LOG:-}" ] && printf 'Full log: %s\n' "$LOG"
  pause
  exit "$status"
}

highlight_build_errors(){
  awk '{
    line=$0
    lower=tolower(line)
    if (lower ~ /error|failed|failure|exception|fatal|traceback|could not|permission denied|no such file|not found|undefined reference|cannot find symbol/)
      printf "%s\n", line
    else
      print line
    fflush()
  }'
}


# Select a release artifact deterministically. Prefer the conventional app module;
# when multiple variants remain, ask rather than silently exporting the wrong app.
select_gradle_release_artifact(){
  local kind="$1" project_dir="$2" file choice i
  local -a files=() preferred=() candidates=()
  mapfile -t files < <(find "$project_dir" -type f \
    -path "*/build/outputs/*/release/*.$kind" -print 2>/dev/null | sort)
  [ "${#files[@]}" -gt 0 ] || { error "No release .$kind artifact was found."; return 1; }
  for file in "${files[@]}"; do
    case "$file" in */app/build/outputs/*/release/*) preferred+=("$file") ;; esac
  done
  if [ "${#preferred[@]}" -gt 0 ]; then candidates=("${preferred[@]}"); else candidates=("${files[@]}"); fi
  if [ "${#candidates[@]}" -eq 1 ]; then printf '%s' "${candidates[0]}"; return 0; fi
  printf '\n[SELECT] Multiple release %s artifacts detected; choose the intended output:\n' "$kind" >&2
  for i in "${!candidates[@]}"; do printf '  [%s] %s\n' "$((i+1))" "${candidates[$i]}" >&2; done
  read -r -p "Artifact number [1-${#candidates[@]}]: " choice
  [[ "$choice" =~ ^[1-9][0-9]*$ ]] && [ "$choice" -le "${#candidates[@]}" ] || {
    error "Invalid artifact selection. Nothing was exported."; return 1;
  }
  printf '%s' "${candidates[$((choice-1))]}"
}

log_file(){ echo "$ROOT/logs/build-$(date +%Y%m%d-%H%M%S).log"; }

# Collect/create a release keystore BEFORE any APK/AAB build starts.
# Secrets remain in the current shell environment and are never written to project files.
prepare_release_signing(){
  local project_label="${1:-app}" requested_alias="${2:-upload}" default_keystore input_path alias store_pass key_pass safe_name custom_path=0
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  safe_name="$(printf '%s' "$project_label" | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9._-')"
  [ -n "$safe_name" ] || safe_name="app"
  default_keystore="$ROOT/keys/aiab-release.jks"
  mkdir -p "$ROOT/keys" || { error "Cannot create private signing-key folder: $ROOT/keys"; return 1; }
  printf '\n\033[1;36m╭────────────── 🔐 SIGNING SETUP ──────────────╮\033[0m\n'
  printf '\033[1;36m│ [1] 🔑 Use my own signing key                │\033[0m\n'
  printf '\033[1;36m│     Enter the full path to your .jks file    │\033[0m\n'
  printf '\033[1;36m│ [2] 🛡️ Use AIAB default signing key            │\033[0m\n'
  printf '\033[1;36m│     Press ENTER to select the default        │\033[0m\n'
  printf '\033[1;36m╰──────────────────────────────────────────────╯\033[0m\n'
  printf '\033[1;33m  📍 DEFAULT SIGNING KEY LOCATION\033[0m\n'
  printf '\033[1;37m  %s\033[0m\n' "$default_keystore"
  printf '\033[1;33m  FIRST TIME / USE AIAB KEY: Press ENTER at the key-path prompt below.\033[0m\n'
  printf '\033[1;33m  Do not type your password into the key-path or alias prompts.\033[0m\n\n'
  printf '\033[1;35m  ➜ KEY FILE PATH (ENTER = use AIAB default .jks): \033[0m'
  read -r input_path
  if [ -n "$input_path" ]; then
    input_path="${input_path#\"}"; input_path="${input_path%\"}"
    input_path="${input_path#\'}"; input_path="${input_path%\'}"
    input_path="${input_path/#\~/$HOME}"
    case "$input_path" in /storage/emulated/0/*) input_path="$HOME/storage/shared/${input_path#/storage/emulated/0/}" ;; /sdcard/*) input_path="$HOME/storage/shared/${input_path#/sdcard/}" ;; esac
    KEYSTORE_PATH="$input_path"
    custom_path=1
  else
    KEYSTORE_PATH="$default_keystore"
  fi
  alias="$requested_alias"
  printf '\033[1;33m  NEXT: Key alias is the key name, NOT your password.\033[0m\n'
  printf '\033[1;33m  For AIAB default key, press ENTER to keep alias [upload].\033[0m\n'
  read -r -p 
  [ -n "$input_path" ] && alias="$input_path"
  if [ -f "$KEYSTORE_PATH" ]; then
    echo "[INFO] Existing keystore selected. It will not be overwritten."
    read -r -s -p 
    read -r -s -p 
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p 
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;35mKey alias [upload] (ENTER = keep): \033[0m' input_path
  [ -n "$input_path" ] && alias="$input_path"
  if [ -f "$KEYSTORE_PATH" ]; then
    echo "[INFO] Existing keystore selected. It will not be overwritten."
    read -r -s -p "Keystore password: " store_pass; printf '\n'
    read -r -s -p "Key password (Enter if same): " key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;33mKeystore password (type your saved key password; hidden): \033[0m' store_pass; printf '\n'
    read -r -s -p "Key password (Enter if same): " key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;35mKey alias [upload] (ENTER = keep): \033[0m' input_path
  [ -n "$input_path" ] && alias="$input_path"
  if [ -f "$KEYSTORE_PATH" ]; then
    echo "[INFO] Existing keystore selected. It will not be overwritten."
    read -r -s -p "Keystore password: " store_pass; printf '\n'
    read -r -s -p "Key password (Enter if same): " key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;33mKey password (ENTER if same as keystore password): \033[0m' key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;35mKey alias [upload] (ENTER = keep): \033[0m' input_path
  [ -n "$input_path" ] && alias="$input_path"
  if [ -f "$KEYSTORE_PATH" ]; then
    echo "[INFO] Existing keystore selected. It will not be overwritten."
    read -r -s -p "Keystore password: " store_pass; printf '\n'
    read -r -s -p "Key password (Enter if same): " key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;33mKeystore password (type your saved key password; hidden): \033[0m' store_pass; printf '\n'
    read -r -s -p "Key password (Enter if same): " key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;35mKey alias [upload] (ENTER = keep): \033[0m' input_path
  [ -n "$input_path" ] && alias="$input_path"
  if [ -f "$KEYSTORE_PATH" ]; then
    echo "[INFO] Existing keystore selected. It will not be overwritten."
    read -r -s -p "Keystore password: " store_pass; printf '\n'
    read -r -s -p "Key password (Enter if same): " key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;33mCREATE a new password (6+ characters; hidden): \033[0m' store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;35mKey alias [upload] (ENTER = keep): \033[0m' input_path
  [ -n "$input_path" ] && alias="$input_path"
  if [ -f "$KEYSTORE_PATH" ]; then
    echo "[INFO] Existing keystore selected. It will not be overwritten."
    read -r -s -p "Keystore password: " store_pass; printf '\n'
    read -r -s -p "Key password (Enter if same): " key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;33mKeystore password (type your saved key password; hidden): \033[0m' store_pass; printf '\n'
    read -r -s -p "Key password (Enter if same): " key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;35mKey alias [upload] (ENTER = keep): \033[0m' input_path
  [ -n "$input_path" ] && alias="$input_path"
  if [ -f "$KEYSTORE_PATH" ]; then
    echo "[INFO] Existing keystore selected. It will not be overwritten."
    read -r -s -p "Keystore password: " store_pass; printf '\n'
    read -r -s -p "Key password (Enter if same): " key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;33mKey password (ENTER if same as keystore password): \033[0m' key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;35mKey alias [upload] (ENTER = keep): \033[0m' input_path
  [ -n "$input_path" ] && alias="$input_path"
  if [ -f "$KEYSTORE_PATH" ]; then
    echo "[INFO] Existing keystore selected. It will not be overwritten."
    read -r -s -p "Keystore password: " store_pass; printf '\n'
    read -r -s -p "Key password (Enter if same): " key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;33mKeystore password (type your saved key password; hidden): \033[0m' store_pass; printf '\n'
    read -r -s -p "Key password (Enter if same): " key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

\033[1;35mKey alias [upload] (ENTER = keep): \033[0m' input_path
  [ -n "$input_path" ] && alias="$input_path"
  if [ -f "$KEYSTORE_PATH" ]; then
    echo "[INFO] Existing keystore selected. It will not be overwritten."
    read -r -s -p "Keystore password: " store_pass; printf '\n'
    read -r -s -p "Key password (Enter if same): " key_pass; printf '\n'
    [ -n "$key_pass" ] || key_pass="$store_pass"
    export AIAB_CHECK_STORE="$store_pass"
    if ! keytool -list -keystore "$KEYSTORE_PATH" -storepass:env AIAB_CHECK_STORE -alias "$alias" >/dev/null 2>&1; then
      unset AIAB_CHECK_STORE store_pass key_pass
      error "Cannot open keystore or alias '$alias' is missing. Check path/password/alias."
      return 1
    fi
    unset AIAB_CHECK_STORE
  else
    if [ "$custom_path" -eq 1 ]; then
      error "The supplied keystore path does not exist. Restart setup and press Enter at the first prompt to use the AIAB default key."
      return 1
    fi
    [ -n "$KEYSTORE_PATH" ] || { error "Keystore path is empty."; return 1; }
    while :; do
      read -r -s -p "Create keystore password (minimum 6 characters; input hidden): " store_pass; printf '\n'
      if [ "$(expr length "$store_pass")" -ge 6 ]; then break; fi
      error "Password must be at least 6 characters. Try again; setup has not been cancelled."
      unset store_pass
    done
    key_pass="$store_pass"
    mkdir -p "$(dirname "$KEYSTORE_PATH")" || { error "Cannot create keystore directory."; unset store_pass key_pass; return 1; }
    export AIAB_NEW_STORE_PASS="$store_pass" AIAB_NEW_KEY_PASS="$key_pass"
    if ! keytool -genkeypair -noprompt -keystore "$KEYSTORE_PATH" -storepass:env AIAB_NEW_STORE_PASS -keypass:env AIAB_NEW_KEY_PASS -alias "$alias" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AI Studio Release, O=AIAB, C=BD"; then
      unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS store_pass key_pass
      error "Keystore creation failed. Existing files were not overwritten."
      return 1
    fi
    unset AIAB_NEW_STORE_PASS AIAB_NEW_KEY_PASS
    echo "[SUCCESS] Release keystore created before build: $KEYSTORE_PATH"
    echo "[IMPORTANT] Back up this key and password securely. Keep them out of GitHub."
  fi
  export KEYSTORE_PATH STORE_PASSWORD="$store_pass" KEY_PASSWORD="$key_pass"
  export AIAB_SIGNING_ALIAS="$alias" AIAB_SIGNING_READY=1
  unset store_pass key_pass
  echo "[SUCCESS] Signing credentials are ready. Starting build."
  echo
}

# Sign an APK with a private release key; never modify the source APK.
release_sign_apk(){
  local source_apk="$1" requested_output="$2"
  local keystore="${KEYSTORE_PATH:-$HOME/.aiab-release.keystore}" alias="${AIAB_SIGNING_ALIAS:-aiab-release}" store_pass="${STORE_PASSWORD:-}" key_pass="${KEY_PASSWORD:-}" temp="" output="$requested_output" download_dir="$HOME/storage/downloads/AI-Studio-App-Builder" input_alias="" input_path=""
  command -v apksigner >/dev/null 2>&1 || { error "apksigner missing. Run Check Build Environment."; return 1; }
  command -v keytool >/dev/null 2>&1 || { error "keytool missing. Install OpenJDK 21."; return 1; }
  [ -s "$source_apk" ] || { error "APK not found: $source_apk"; return 1; }
  if [ "${AIAB_SIGNING_READY:-0}" = "1" ]; then
    echo "[SECURITY] Using the keystore collected before build: $keystore"
  elif [ -f "$keystore" ]; then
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

