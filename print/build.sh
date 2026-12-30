#!/usr/bin/env bash
# Rebuild print/stl/*.stl and the Bambu Studio project from callsign.scad
#   print/build.sh                         the callsign set in callsign.scad
#   print/build.sh N0CALL                  another callsign
#   print/build.sh N0CALL -D WIDTH=180     more parameters go to OpenSCAD
# Needs openscad, python3 and Bambu Studio (flatpak, started once).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
scad="$here/../callsign.scad"
if [ $# -gt 0 ] && [ "${1#-}" = "$1" ]; then
    call=$1; shift; set -- -D "CALLSIGN=\"$call\"" "$@"
fi
sysdir="${BBL_SYSTEM_DIR:-}"
for d in "$HOME/.config/BambuStudio/system/BBL" \
         "$HOME/.var/app/com.bambulab.BambuStudio/config/BambuStudio/system/BBL"; do
    [ -z "$sysdir" ] && [ -d "$d" ] && sysdir="$d"
done
[ -n "$sysdir" ] || { echo "Bambu Studio profiles not found; start Bambu Studio once" >&2; exit 1; }
# Inside the project: the flatpak cannot read the host's /tmp
work=$(mktemp -d "$here/.work.XXXXXX"); trap 'rm -rf "$work"' EXIT
if command -v bambu-studio >/dev/null; then bambu=(bambu-studio)
else bambu=(flatpak run --filesystem="$here" com.bambulab.BambuStudio); fi

echo "== STL export"
stl="$here/stl"; mkdir -p "$stl"
pids=()
for p in body relief; do
    openscad -q -o "$work/$p.stl" "$@" -D "PART=\"$p\"" "$scad" & pids+=($!)
done
for i in "${pids[@]}"; do wait "$i"; done
mv "$work/body.stl" "$work/relief.stl" "$stl/"

echo "== Presets"
flat() { python3 "$here/bambu/flatten_preset.py" "$1" "$sysdir" "$2"; }
flat "$sysdir/machine/Bambu Lab A1 0.4 nozzle.json" "$work/machine.json"
flat "$here/bambu/process.json" "$work/process.json"
flat "$sysdir/filament/Bambu PLA Basic @BBL A1.json" "$work/pla.json"

echo "== Project"
# One object with two parts: filament 1 (black) and filament 2 (white). No
# arranging: it would turn the sign and move the seam. finish_project.py puts it
# in the middle of the bed.
python3 - "$stl" > "$work/plates.json" <<'PY'
import json, sys
for axis in range(2):
    v = [float(l.split()[1 + axis]) for l in open(f"{sys.argv[1]}/body.stl") if "vertex" in l]
    if max(v) - min(v) > 250:
        sys.exit("The sign is too large for the bed")
def part(name, filament, **params):
    return {"path": f"{sys.argv[1]}/{name}.stl", "count": 1, "filaments": [filament],
            "assemble_index": [1], "print_params": params}
json.dump({"plates": [{
    "plate_name": "Callsign sign", "need_arrange": False,
    "plate_params": {"curr_bed_type": "Textured PEI Plate"},
    "objects": [part("body", 1),
                # solid, so that the black does not show through
                part("relief", 2, sparse_infill_density="100%", sparse_infill_pattern="zig-zag")],
}]}, sys.stdout)
PY
(cd "$work" && "${bambu[@]}" \
    --load-settings "$work/machine.json;$work/process.json" \
    --load-filaments "$work/pla.json;$work/pla.json" \
    --load-assemble-list "$work/plates.json" \
    --arrange 0 --export-3mf "$work/project.3mf")
python3 "$here/bambu/finish_project.py" "$work/project.3mf" "$here/bambu/process.json" \
    "#000000,#FFFFFF" "$here/callsign_A1_PLA.3mf"
