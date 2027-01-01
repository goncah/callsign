#!/usr/bin/env bash
# Runs inside the container, see run.sh. The repository is in /repo, read-only.
set -uo pipefail
cd /repo
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

export_sign() {  # folder, then parameters for OpenSCAD: exports both parts, warnings are errors
    local dir=$1 p; shift; mkdir -p "$dir"
    for p in body relief; do
        openscad --hardwarnings -o "$dir/$p.stl" -D "PART=\"$p\"" "$@" callsign.scad >"$dir/log" 2>&1 \
            || { cat "$dir/log"; return 1; }
    done; }

model() {  # the signs of the README: watertight, one block, and all the white above it
    local n=0 call width left right
    while read -r call width left right; do
        n=$((n + 1)); echo "-- $call, $width mm, left $left, right $right"
        export_sign "$tmp/$n" -D "CALLSIGN=\"$call\"" -D "WIDTH=$width" -D "LEFT=\"$left\"" -D "RIGHT=\"$right\"" \
            && python3 -B test/check_sign.py "$tmp/$n" "$width" || return 1
    done <<'LIST'
W1AW 155 station none
CT7BUW 200 station none
CT7BUW 200 antenna handheld
KØABC 175 none handheld
EA8/CT7BUW 250 station none
LIST
}

stl() {  # the files in print/stl are up to date with callsign.scad
    export_sign "$tmp/stl" && python3 -B test/compare_stl.py print/stl "$tmp/stl"; }

docs() { python3 -B test/check_links.py; }

[ $# -gt 0 ] || set -- model stl docs
fail=0; sum=""
for t in "$@"; do
    case $t in model|stl|docs) ;; *) echo "unknown test: $t (model, stl, docs)"; exit 2;; esac
    echo "=== $t"
    if "$t"; then sum+="  $t: ok"$'\n'; else sum+="  $t: FAILED"$'\n'; fail=1; fi
done
printf '=== result\n%s' "$sum"; exit $fail
