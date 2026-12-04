#!/data/data/com.termux/files/usr/bin/bash
ROOT="${AIAB_HOME:-$HOME/.ai-studio-app-builder}"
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
  printf '\033[1;36mEnter project folder path OR ZIP file path: \033[0m'
  read -r PROJECT
  [ -n "$PROJECT" ] || { echo "[ERROR] No project path entered."; return 1; }
  PROJECT="${PROJECT/#\~/$HOME}"
  if [[ "$PROJECT" != /* ]]; then PROJECT="$PWD/$PROJECT"; fi

  if [[ "$PROJECT" == *.zip || "$PROJECT" == *.ZIP ]]; then
    [ -f "$PROJECT" ] || { echo "[ERROR] ZIP file not found: $PROJECT"; return 1; }
    command -v unzip >/dev/null 2>&1 || { echo "[ERROR] unzip is missing. Install with: pkg install unzip"; return 1; }
    local zip_file="$PROJECT" base dest entry
    base="$(basename "$zip_file")"
    base="${base%.[Zz][Ii][Pp]}"
    base="$(printf '%s' "$base" | tr -cd 'A-Za-z0-9._-')"
    [ -n "$base" ] || base="ImportedProject"
    # Auto-select a unique project folder name; never overwrite existing imports.
    local name="$base" number=2
    dest="$ROOT/projects/$name"
    while [ -e "$dest" ]; do
      name="${base}-${number}"
      dest="$ROOT/projects/$name"
      number=$((number + 1))
    done
    while IFS= read -r entry; do
      case "$entry" in
        /*|../*|*/../*|*/..|..|*\\*) echo "[ERROR] Unsafe ZIP entry rejected: $entry"; return 1 ;;
      esac
    done < <(unzip -Z1 "$zip_file") || { echo "[ERROR] Could not read ZIP contents."; return 1; }
    mkdir -p "$dest"
    if ! unzip -q "$zip_file" -d "$dest"; then
      echo "[ERROR] ZIP extraction failed. Removing only this newly created import folder."
      rm -rf "$dest"
      return 1
    fi
    echo "[SUCCESS] ZIP automatically extracted to: $dest"
    echo "[INFO] Project folder name selected automatically: $(basename "$dest")"
    echo "[INFO] Continuing with the selected build menu..."
    PROJECT="$dest"
  fi
  [ -d "$PROJECT" ] || { echo "[ERROR] Project directory not found: $PROJECT"; return 1; }
  PROJECT="$(cd "$PROJECT" && pwd)"
}
log_file(){ echo "$ROOT/logs/build-$(date +%Y%m%d-%H%M%S).log"; }
