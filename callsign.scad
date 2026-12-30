// Desk sign for an amateur radio callsign
// SPDX-License-Identifier: CC-BY-SA-4.0
//
// Bold white letters, radio pictures and the callsign in Morse code, on a black
// block that leans back a little. The sign prints lying on its back, in one
// piece and without supports. All the white is above one height, so the whole
// print needs a single filament change.
//
// Print axes: x along the text, y from the bottom to the top of the sign, z
// from its back to its front. The origin is the middle of the front bottom edge,
// at the height of the bed.

/* [Your sign] */
// Your callsign: letters, digits, / and - (type Ø for a slashed zero)
CALLSIGN = "CT7BUW";
// Size of the front. The README lists the best width for your callsign.
WIDTH = 200;   // [80:1:250]
HEIGHT = 80;   // [40:1:200]

/* [Pictures] */
// station = Yagi on a tower above a transceiver
LEFT = "station";   // [station, antenna, handheld, none]
RIGHT = "none";     // [station, antenna, handheld, none]
// The callsign in Morse code, below the letters
MORSE = true;

/* [Shape] */
// Thickness of the black block, front to back
DEPTH = 32;    // [15:1:60]
// How far the white parts stand out
RAISE = 2.4;   // [0.8:0.2:5]
// Black border around the front
BORDER = 6;    // [3:0.5:20]
// Rounded corners of the block
CORNER = 6;    // [1:0.5:20]
// Bevel around the front
BEVEL = 1;     // [0:0.1:2]
// Degrees that the sign leans back
LEAN = 10;     // [0:1:15]

/* [Lettering] */
// The font in fonts/. Installed fonts work too: "Liberation Sans:style=Bold"
FONT = "Anton";
// Space between the letters, 1 = as designed by the font maker
SPACING = 1.12; // [1:0.01:1.5]

/* [Printing] */
// The colour change must fall between two layers, so heights are rounded to
// these. Keep them equal to the slicer settings.
LAYER = 0.12;
FIRST_LAYER = 0.2;

/* [What to show] */
PART = "assembly"; // [assembly, body, relief]

/* [Hidden] */
use <fonts/Anton-Regular.ttf>
$fa = 3; $fs = 0.3;

function snap(z) = FIRST_LAYER + round((z - FIRST_LAYER) / LAYER) * LAYER;
FACE = snap(DEPTH);          // front of the block: here the colour changes
TOP = snap(FACE + RAISE);    // front of the white parts
echo(colour_change_at = FACE, total_height = TOP);

GAP = 5;                     // between pictures, letters and Morse code
MORSE_H = 3.4;
LINE = 1.7;                  // thinnest white line: four passes of a 0.4 mm nozzle

// Everything white fits in this frame. Pictures are drawn 68 mm high.
FRAME_W = WIDTH - 2*BORDER;
FRAME_H = HEIGHT - 2*BORDER;
SCALE = FRAME_H / 68;
function picture_w(name) = name == "none" ? 0 : name == "handheld" ? 22 : 44;
function room(name) = name == "none" ? 0 : picture_w(name) * SCALE + GAP;
TEXT_X = room(LEFT);
TEXT_W = FRAME_W - room(LEFT) - room(RIGHT);
TEXT_Y = MORSE ? MORSE_H + GAP : 0;

assert(len(CALLSIGN) > 0, "CALLSIGN is empty");
assert(BEVEL < CORNER && BEVEL < BORDER, "BEVEL must be smaller than CORNER and BORDER");
assert(TEXT_W >= 40, "No room for the letters: raise WIDTH or leave out a picture");
assert(min(WIDTH, HEIGHT) > 2*max(BORDER, CORNER), "BORDER or CORNER is too large");

module front(inset = 0) translate([0, HEIGHT/2])
    offset(r = CORNER - inset) square([WIDTH - 2*CORNER, HEIGHT - 2*CORNER], center = true);

module body() difference() {
    hull() {
        linear_extrude(FACE - BEVEL) front();
        linear_extrude(FACE) front(BEVEL);
    }
    // The underside slopes, so that the sign leans back when it stands on it
    rotate([90, 0, 90]) linear_extrude(2*WIDTH, center = true)
        polygon([[0, FACE], [0, FACE + 1], [-HEIGHT, FACE + 1], [-HEIGHT, -1],
                 [(FACE + 1) * tan(LEAN), -1]]);
}

// Everything white
module relief()
    translate([0, 0, FACE]) linear_extrude(TOP - FACE) translate([-FRAME_W/2, BORDER]) {
        scale(SCALE) picture(LEFT);
        translate([FRAME_W - picture_w(RIGHT) * SCALE, 0]) scale(SCALE) picture(RIGHT);
        translate([TEXT_X, TEXT_Y]) lettering(TEXT_W, FRAME_H - TEXT_Y);
        if (MORSE) translate([TEXT_X, 0]) morse(TEXT_W, MORSE_H);
    }

// The letters always fill their place, whatever the callsign and the font
module lettering(w, h)
    translate([w, h]) resize([w, h]) corner_at_origin()
        text(CALLSIGN, size = 50, font = FONT, spacing = SPACING, $fn = 200);

// Moves the top right corner of a 2D shape of unknown size to the origin, and
// stretches the shape. OpenSCAD 2021.01 cannot measure text, but resize() can:
// with a marker at the origin, the far corner ends at a known place.
module corner_at_origin() translate([-1000, -1000]) difference() {
    resize([1000, 1000]) { square(1); translate([200, 200]) children(); }
    square(20);     // the marker
}

// ---- Morse code ----
CODES = [["A", ".-"], ["B", "-..."], ["C", "-.-."], ["D", "-.."], ["E", "."], ["F", "..-."],
    ["G", "--."], ["H", "...."], ["I", ".."], ["J", ".---"], ["K", "-.-"], ["L", ".-.."],
    ["M", "--"], ["N", "-."], ["O", "---"], ["P", ".--."], ["Q", "--.-"], ["R", ".-."],
    ["S", "..."], ["T", "-"], ["U", "..-"], ["V", "...-"], ["W", ".--"], ["X", "-..-"],
    ["Y", "-.--"], ["Z", "--.."], ["0", "-----"], ["Ø", "-----"], ["1", ".----"],
    ["2", "..---"], ["3", "...--"], ["4", "....-"], ["5", "....."], ["6", "-...."],
    ["7", "--..."], ["8", "---.."], ["9", "----."], ["/", "-..-."], ["-", "-....-"]];
function code(c) = [for (k = CODES) if (k[0] == c) k[1]][0];
// Lengths in dots: a dash is 3, the gap in a character 1, between characters 3.
// Positive numbers are signals, negative ones are gaps.
SIGNALS = [for (i = [0 : len(CALLSIGN) - 1]) let (m = code(CALLSIGN[i]))
    for (j = [0 : 1 : len(m) - 1]) each [m[j] == "-" ? 3 : 1,
        j < len(m) - 1 ? -1 : i < len(CALLSIGN) - 1 ? -3 : 0]];
for (c = CALLSIGN) assert(!MORSE || !is_undef(code(c)),
    str("No Morse code for \"", c, "\": use capitals, or set MORSE to false"));
function total(v, n) = n <= 0 ? 0 : abs(v[n - 1]) + total(v, n - 1);

module morse(w, h) {
    dot = w / total(SIGNALS, len(SIGNALS));
    if (dot < 1.2) echo("WARNING: the Morse code is very fine. Raise WIDTH or set MORSE to false.");
    for (i = [0 : len(SIGNALS) - 1]) if (SIGNALS[i] > 0)
        translate([total(SIGNALS, i) * dot, 0]) rounded(SIGNALS[i] * dot, h, dot * 0.35);
}

// ---- Pictures, 68 mm high ----
module picture(name) {
    if (name == "station") { transceiver(); translate([0, 22]) antenna(46); }
    else if (name == "antenna") antenna(68);
    else if (name == "handheld") handheld();
    else assert(name == "none", str("Unknown picture: ", name));
}

module rounded(w, h, r) translate([r, r]) offset(r = r) square([w - 2*r, h - 2*r]);
module line(a, b, w = LINE) hull() { translate(a) circle(d = w); translate(b) circle(d = w); }

// Yagi on a lattice tower, 44 wide
module antenna(h) {
    boom = h - 11.5; foot = 8; head = 2; n = h > 60 ? 5 : 3;
    function half(y) = foot + (head - foot) * y / boom;
    // elements from the reflector to the directors
    for (e = [[1, 23], [12, 20], [32, 17], [43, 14]])
        translate([e[0], boom]) rounded_centre(2, e[1]);
    translate([22, boom]) rounded_centre(44, 2.2);
    intersection() {
        square([44, boom]);
        for (s = [-1, 1]) {
            line([22 + s*half(0), -1], [22 + s*half(boom), boom]);
            for (i = [0 : n - 1]) let (y0 = LINE/2 + i*(boom - 4)/n, y1 = LINE/2 + (i + 1)*(boom - 4)/n)
                if ((i % 2 == 0) == (s > 0)) line([22 - half(y0), y0], [22 + half(y1), y1]);
                else line([22 + half(y0), y0], [22 - half(y1), y1]);
        }
    }
}
module rounded_centre(w, h) translate([-w/2, -h/2]) rounded(w, h, 0.9);

// Desktop transceiver, 44 x 19
module transceiver() {
    for (x = [5, 33]) translate([x, 0]) square([6, 3]);
    difference() {
        translate([0, 1.8]) rounded(44, 17.4, 2.5);
        translate([3.5, 9.3]) rounded(20, 6.7, 1);              // display
        for (i = [0 : 3]) translate([5 + i*5.7, 5.7]) circle(1.3); // buttons
        translate([34, 10.5]) difference() {                      // tuning knob
            circle(7);
            difference() { circle(5.4); translate([2.4, 2]) circle(1.2); }
        }
    }
    // signal meter in the display
    for (i = [0 : 4]) translate([5.6 + i*3.4, 10.5]) square([1.7, 1.7 + i*0.7]);
}

// Handheld radio with waves from its antenna, 22 wide
module handheld() {
    translate([3, 38]) rounded(5, 30, 2.4);
    translate([13, 38]) rounded(6, 7, 1);
    for (r = [8, 12.5]) translate([5.5, 59]) intersection() {
        difference() { circle(r + LINE); circle(r); }
        polygon([[0, 0], [40, 30], [40, -30]]);
    }
    difference() {
        rounded(22, 41.5, 3);
        for (i = [0 : 2]) translate([5, 36 - i*3.2]) rounded(12, 1.5, 0.7); // loudspeaker
        translate([4, 17.5]) rounded(14, 8.5, 1);                             // display
        for (x = [0 : 2], y = [0 : 2]) translate([6 + x*5, 4 + y*4.4]) circle(1.3);
    }
}

// Stand the sign on the desk: x to the right, y away from the viewer, z up
module standing()
    rotate([90 - LEAN, 0, 0]) translate([0, 0, -FACE]) children();

// Parts are exported top edge first. The slicer puts the seam at the rear of
// the printer, which is then the underside of the sign, where nobody sees it.
if (PART == "body") rotate(180) body();
else if (PART == "relief") rotate(180) relief();
else if (PART == "assembly") standing() {
    color([0.12, 0.12, 0.13]) render() body();
    color([0.97, 0.97, 0.95]) relief();
}
