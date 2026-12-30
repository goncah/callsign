// Pictures for the README, drawn from exported STL files (see render.sh)
// SPDX-License-Identifier: CC-BY-SA-4.0
DIR = "../print/stl/";
FACE = 32;    // z of the colour change, as printed by callsign.scad
LEAN = 10;
rotate([90 - LEAN, 0, 0]) translate([0, 0, -FACE]) rotate(180) {
    color([0.13, 0.13, 0.14]) import(str(DIR, "body.stl"), convexity = 6);
    color([0.97, 0.97, 0.95]) import(str(DIR, "relief.stl"), convexity = 6);
}
