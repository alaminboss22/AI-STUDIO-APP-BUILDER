#!/data/data/com.termux/files/usr/bin/bash
set -e
source "$(dirname "$0")/common.sh"
mkdir -p "$ROOT/projects"

printf '\n\033[1;35m📦 PROJECT PATH\033[0m\n'
printf '\033[1;37mEnter the full path to a ZIP file or project folder.\033[0m\n'
printf '\033[1;34mExample: /storage/emulated/0/Download/my-project.zip\033[0m\n'
read -r -p "➜ SOURCE PATH: " INPUT
INPUT="$(normalize_user_path "$INPUT")"
[ -e "$INPUT" ] || { echo "[ERROR] Input path does not exist."; pause; exit 1; }

# Automatically derive the project name from the ZIP or folder name.
if [[ "$INPUT" == *.[Zz][Ii][Pp] ]]; then
  BASE="$(basename "$INPUT")"
  BASE="${BASE%.[Zz][Ii][Pp]}"
elif [ -d "$INPUT" ]; then
  BASE="$(basename "$(cd "$INPUT" && pwd)")"
else
  echo "[ERROR] Use a ZIP file or project directory."
  pause
  exit 1
fi
BASE="$(printf '%s' "$BASE" | tr -cd 'A-Za-z0-9._-')"
[ -n "$BASE" ] || BASE="ImportedProject"

# Preflight folder imports too: copying a large directory can fill the phone.
if [ -d "$INPUT" ]; then
  SOURCE_REAL="$(cd "$INPUT" && pwd -P)"
  PROJECTS_REAL="$(cd "$ROOT/projects" && pwd -P)"
  if [ "$SOURCE_REAL" = "$PROJECTS_REAL" ] || [[ "$PROJECTS_REAL" == "$SOURCE_REAL/"* ]]; then
    echo "[ERROR] Import source contains the AIAB projects destination; choose one project folder instead."
    pause
    exit 1
  fi
  SOURCE_KB="$(du -sk "$SOURCE_REAL" 2>/dev/null | awk '{print $1}')"
  AVAILABLE_KB="$(df -Pk "$ROOT/projects" 2>/dev/null | awk 'NR==2 {print $4}')"
  RESERVE_KB=307200
  if [ -z "$SOURCE_KB" ] || [ -z "$AVAILABLE_KB" ] || [ "$AVAILABLE_KB" -le "$RESERVE_KB" ] || [ "$SOURCE_KB" -gt "$((AVAILABLE_KB - RESERVE_KB))" ]; then
    echo "[ERROR] Folder import exceeds safe free storage. Keep at least 300 MiB available."
    pause
    exit 1
  fi
fi

# Avoid overwriting existing projects; create a numbered folder automatically.
NAME="$BASE"
DEST="$ROOT/projects/$NAME"
N=2
while [ -e "$DEST" ]; do
  NAME="${BASE}-$N"
  DEST="$ROOT/projects/$NAME"
  N=$((N + 1))
done

if [ -d "$INPUT" ]; then
  mkdir -p "$DEST" || { echo "[ERROR] Could not create import destination."; pause; exit 1; }
  if ! cp -a "$INPUT"/. "$DEST"/; then
    echo "[ERROR] Folder copy failed. Removing only the new import folder."
    rm -rf "$DEST"; pause; exit 1
  fi
elif [[ "$INPUT" == *.[Zz][Ii][Pp] ]]; then
  command -v unzip >/dev/null 2>&1 || { echo "[ERROR] unzip is missing. Install with: pkg install unzip"; pause; exit 1; }
  LIST="$ROOT/tmp/import-zip-list-$$.txt"
  mkdir -p "$ROOT/tmp"
  if ! validate_zip_archive "$INPUT" "$LIST"; then
    rm -f "$LIST"; pause; exit 1
  fi
  rm -f "$LIST"
  mkdir -p "$DEST" || { echo "[ERROR] Could not create import destination."; pause; exit 1; }
  if ! unzip -q "$INPUT" -d "$DEST"; then
    echo "[ERROR] ZIP extraction failed. Removing only the new import folder."
    rm -rf "$DEST"; pause; exit 1
  fi
else
  echo "[ERROR] Unsupported input."
  pause
  exit 1
fi
echo "[SUCCESS] Project imported successfully."
echo "[SOURCE PATH] $INPUT"
echo "[PROJECT FOLDER] $DEST"
echo "[INFO] Project folder name was selected automatically: $NAME"
echo "[INFO] Existing project folders and original files were preserved."
pause
