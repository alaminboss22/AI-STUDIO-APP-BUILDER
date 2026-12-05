#!/data/data/com.termux/files/usr/bin/bash
set -e
source "$(dirname "$0")/common.sh"
mkdir -p "$ROOT/projects"

read -r -p "Enter ZIP path (or project folder path): " INPUT
INPUT="${INPUT/#\\~/$HOME}"
[ -e "$INPUT" ] || { echo "[ERROR] Input path does not exist."; pause; exit 1; }

# Automatically derive the project name from the ZIP or folder name.
if [[ "$INPUT" == *.zip || "$INPUT" == *.ZIP ]]; then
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
elif [[ "$INPUT" == *.zip || "$INPUT" == *.ZIP ]]; then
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
echo "[SUCCESS] Project imported: $DEST"
echo "[INFO] Project folder name was selected automatically: $NAME"
echo "[INFO] Existing project folders and original files were preserved."
pause
