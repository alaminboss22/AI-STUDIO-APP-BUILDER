#!/data/data/com.termux/files/usr/bin/bash
set -e
source "$(dirname "$0")/common.sh"
mkdir -p "$ROOT/projects"
read -r -p "Enter ZIP path (or project folder path): " INPUT
[ -e "$INPUT" ] || { echo "Input path does not exist."; pause; exit 1; }
read -r -p "Project folder name: " NAME
[ -n "$NAME" ] || { echo "Project name is required."; pause; exit 1; }
DEST="$ROOT/projects/$NAME"
[ ! -e "$DEST" ] || { echo "Destination already exists. Import cancelled to protect files."; pause; exit 1; }
mkdir -p "$DEST"
if [ -d "$INPUT" ]; then cp -a "$INPUT"/. "$DEST"/
elif [[ "$INPUT" == *.zip ]]; then unzip -q "$INPUT" -d "$DEST"
else echo "Use a ZIP file or directory."; rmdir "$DEST"; pause; exit 1
fi
echo "Project imported: $DEST"
echo "Original files were not modified."
pause
