#!/usr/bin/env bash
# Redraw docs/images. Needs OpenSCAD and ImageMagick 7.
# hero.png and side.png show the STL files in print/stl, examples.png shows
# other callsigns and pictures. The leaning angle and depth are the defaults of callsign.scad.
set -euo pipefail
cd "$(dirname "$0")"; mkdir -p images
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
shot() {  # output, camera, folder with body.stl and relief.stl
    openscad -q -o "$1" --imgsize=2400,1500 --colorscheme=Tomorrow --projection=p \
        --camera="$2" -D "DIR=\"$3/\"" render.scad
}
example() {  # number, callsign, width, left picture, right picture
    mkdir "$work/$1"
    for p in body relief; do
        openscad -q -o "$work/$1/$p.stl" -D "PART=\"$p\"" -D "CALLSIGN=\"$2\"" -D "WIDTH=$3" \
            -D "LEFT=\"$4\"" -D "RIGHT=\"$5\"" ../callsign.scad
    done
    shot "$work/$1.png" 0,16,38,74,0,20,560 "$work/$1"
    magick "$work/$1.png" -gravity center -crop 1900x900+0+0 +repage -resize 800x "$work/$1.png"
}
stl="$PWD/../print/stl"
shot "$work/hero.png" 0,16,38,72,0,24,520 "$stl" &
shot "$work/side.png" 0,16,38,82,0,68,520 "$stl" &
example 1 W1AW 155 station none &
example 2 CT7BUW 200 antenna handheld &
example 3 KØABC 175 none handheld &
example 4 EA8/CT7BUW 250 station none &
wait
for i in hero side; do
    magick "$work/$i.png" -fuzz 2% -trim +repage -bordercolor '#f8f8f8' -border 60 \
        -resize 1200x1200\> "images/$i.png"
done
magick montage "$work"/[1-4].png -tile 2x2 -geometry +0+0 -background '#f8f8f8' images/examples.png
