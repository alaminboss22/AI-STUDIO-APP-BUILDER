#!/data/data/com.termux/files/usr/bin/bash
ROOT="${AIAB_HOME:-$HOME/.ai-studio-app-builder}"
pause(){ printf '\033[1;33mPress Enter to continue...\033[0m'; read -r _; }
get_ram_mb(){ awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0; }
ram_mode(){ local r="${1:-0}"; if [ "$r" -lt 3000 ]; then echo "LOW-RAM SAFE"; elif [ "$r" -lt 6000 ]; then echo "BALANCED"; else echo "STANDARD"; fi; }
select_project(){
  echo "Projects in workspace:"
  find "$ROOT/projects" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null
  read -r -p "Enter project directory path: " PROJECT
  [ -d "$PROJECT" ] || { echo "Project directory not found."; return 1; }
  PROJECT="$(cd "$PROJECT" && pwd)"
}
log_file(){ echo "$ROOT/logs/build-$(date +%Y%m%d-%H%M%S).log"; }
