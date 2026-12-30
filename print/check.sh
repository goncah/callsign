#!/usr/bin/env bash
# Check the STL files, then slice the Bambu Studio project to prove that it
# works. Leaves the project as it is. Run one at a time: two copies of Bambu
# Studio overwrite each other's temporary G-code.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "$here/.work.XXXXXX"); trap 'rm -rf "$work"' EXIT
if command -v bambu-studio >/dev/null; then bambu=(bambu-studio)
else bambu=(flatpak run --filesystem="$here" com.bambulab.BambuStudio); fi
python3 "$here/stl_info.py" "$here"/stl/*.stl
cp "$here/callsign_A1_PLA.3mf" "$work/in.3mf"
(cd "$work" && "${bambu[@]}" --slice 0 --export-3mf out.3mf in.3mf) > "$work/log" 2>&1 || { tail -20 "$work/log"; exit 1; }
[ -z "${KEEP:-}" ] || cp "$work/out.3mf" "$KEEP"
python3 "$here/slice_info.py" "$work/out.3mf"
