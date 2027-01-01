<h1 align="center">Callsign Desk Sign</h1>

<p align="center">
  A bold black and white 3D-printed sign with <b>your amateur radio callsign</b>, 20 × 8 cm,<br>
  with an antenna, a radio and the callsign in Morse code. Change one word, and the whole sign follows.
</p>

<p align="center"><img src="docs/images/hero.png" width="720" alt="Black block with rounded corners that leans back slightly, with raised white pictures of a Yagi antenna on a tower and a transceiver, the callsign CT7BUW in large letters, and a line of Morse code below it"></p>

<p align="center">
  <a href="print/callsign_A1_PLA.3mf"><b>Bambu Studio project</b></a> ·
  <a href="print/stl"><b>STL files</b></a> ·
  <a href="callsign.scad"><b>OpenSCAD source</b></a>
</p>

> [!NOTE]
> **Project status: printed.** The CT7BUW sign has been printed and came out very well: see the [front](docs/images/print/printed-front.png) and [on the desk](docs/images/print/printed-desk.png). Other callsigns and pictures have only been checked in software.

## Highlights

- **Any callsign.** The letters always fill their space exactly, from `W1AW` to `EA8/CT7BUW`.
- **The callsign in Morse code** below the letters, worked out from the text.
- **Radio pictures to choose from:** a Yagi on a tower, a transceiver and a handheld, on the left, on the right or on both sides.
- **One filament change in the whole print.** All the white is above one height, so there is no prime tower and hardly any waste. It works with or without an AMS.
- **One piece, no supports, no glue.** The sign prints lying on its back.
- **Clean surfaces.** 0.12 mm layers, ironed front, solid white parts, and the seam of the block hidden on the bottom edge.
- **Stands by itself** and leans back 10°, so you can read it from your chair.
- **Nothing to install but OpenSCAD.** The [Anton](https://github.com/googlefonts/AntonFont) font is included.

| | |
|---|---|
| Front | 200 × 80 mm |
| On the desk | 200 mm wide, 79 mm high, 48 mm deep |
| Letters | About 60 mm high. Everything white is raised 2.4 mm. |
| Filament | About 115 g black and 20 g white PLA |
| Printing time | About 7 h 30 min on a Bambu Lab A1 |

Time and weight are estimates from Bambu Studio.

## Make it yours

<p align="center"><img src="docs/images/examples.png" width="720" alt="Four signs: W1AW with antenna and transceiver, CT7BUW with a tall tower and a handheld radio, KØABC with only the handheld, and a wide EA8/CT7BUW"></p>

**In OpenSCAD:** open [`callsign.scad`](callsign.scad), type your callsign in the Customizer (*Window → Customizer*) and press F5. Then export two files with F6 and F7: one with `PART` set to `body`, one with `relief` (everything white).

**With one command:** this rebuilds the STL files and the Bambu Studio project:

```bash
print/build.sh N0CALL
```

You can add any [parameter](#parameters):

```bash
print/build.sh W1AW -D WIDTH=155
```

> [!NOTE]
> `print/build.sh` overwrites the files in `print/`, including any changes you saved in the `.3mf`. Keep a copy first.

### Choosing the pictures

| Picture | `LEFT` or `RIGHT` |
|---|---|
| Yagi antenna on a tower, above a desktop transceiver | `"station"` |
| Yagi antenna on a tall tower | `"antenna"` |
| Handheld radio | `"handheld"` |
| No picture | `"none"` |

The Morse code follows `CALLSIGN` by itself. `MORSE=false` leaves it out and makes the letters taller. For example, the sign at the top right of the picture above:

```bash
print/build.sh CT7BUW -D 'LEFT="antenna"' -D 'RIGHT="handheld"'
```

### Choosing the width

The letters are stretched to fill the space beside the pictures. These widths look good with the default picture:

| Characters | Example | `WIDTH` |
|---|---|---|
| 4 | `W1AW` | 155 |
| 5 | `KØABC` | 175 |
| 6 | `CT7BUW` | 200 |
| 7 | `CT1ABCD` | 225 |
| 8 or more | `EA8/CT7BUW` | 250, the most that fits on a 256 mm bed. The letters get narrower. |

For a slashed zero, type `Ø` instead of `0`. Its stroke is taller than the other characters, so they become a little smaller.

### Parameters

| Parameter | Default | What it does |
|---|---|---|
| `CALLSIGN` | `"CT7BUW"` | The text on the sign, in capitals |
| `LEFT`, `RIGHT` | `"station"`, `"none"` | [Pictures](#choosing-the-pictures) beside the letters |
| `MORSE` | `true` | The callsign in Morse code, below the letters |
| `WIDTH`, `HEIGHT` | `200`, `80` | Size of the front |
| `DEPTH` | `32` | Thickness of the block. A thinner sign tips over more easily. |
| `RAISE` | `2.4` | How far the white parts stand out |
| `BORDER` | `6` | Black border around the front |
| `CORNER`, `BEVEL` | `6`, `1` | Rounded corners, and the bevel around the front |
| `LEAN` | `10` | Degrees that the sign leans back |
| `FONT` | `"Anton"` | Any font that OpenSCAD can find, for example `"Liberation Sans:style=Bold"` |
| `SPACING` | `1.12` | Space between the letters |
| `LAYER`, `FIRST_LAYER` | `0.12`, `0.2` | Layer heights of your slicer profile. The colour change is rounded to them. |

**Black on white?** Keep the files and swap the two filaments.

## Printing

Open [`print/callsign_A1_PLA.3mf`](print/callsign_A1_PLA.3mf) in Bambu Studio. It is set up for a Bambu Lab A1 with a 0.4 mm nozzle, PLA Basic and the textured PEI plate. Filament 1 is black, filament 2 is white.

The sign lies on its back with the text **upside down** as seen from the front of the printer. Leave it like that: the seam goes to the rear, which is the bottom edge of the sign.

### With an AMS

Match the two filaments to your AMS slots and print.

### Without an AMS

Load black, and have the white spool ready. The change comes after about nine tenths of the height, at **layer 267 (32.12 mm)**.

1. Slice the plate and press **Print**.
2. Tick **External Multi-color Printing** in the window that sends the job. This needs Bambu Studio 2.5.2.65 or later and recent printer firmware.
3. When the printer pauses, change to white, let it purge until no grey is left, and resume.

If you don't have that option, use a pause instead:

1. Set both parts of the sign to filament 1 and slice.
2. In the preview, drag the layer slider to layer 267, right-click it and add a pause.
3. Print, and change the filament when the printer stops.

<details>
<summary><b>Using another printer or slicer</b></summary>

Load [`body.stl`](print/stl/body.stl) and [`relief.stl`](print/stl/relief.stl) **together, as one object with two parts**. They share the same origin, so they line up. Or add a filament change at 32.12 mm.

| Setting | Value |
|---|---|
| Layer height | 0.12 mm, first layer 0.2 mm |
| Walls | 3, order inner-outer-inner |
| Top and bottom layers | 8 and 5 |
| Infill | 10 % gyroid for the block, 100 % for the white part |
| Solid layers between the two parts ("interface shells") | On |
| Ironing | All top surfaces |
| Outer wall speed | 60 mm/s |
| Seam | Rear |
| Supports, brim and prime tower | None |

If you use other layer heights, set `LAYER` and `FIRST_LAYER` to match and export the files again.

</details>

### Tips for the best finish

- **Use dry filament** and a clean plate. Stringing shows most where white meets black.
- **Purge well** when you change to white. The project purges 800 mm³ because black tints white easily.
- **Let the plate cool** before you take the sign off.
- **Try matte PLA** if you want the layers to show even less. Choose its own filament profile.
- **Add thin rubber feet** if your desk is slippery.

<p align="center"><img src="docs/images/side.png" width="480" alt="The sign from the right, showing its thickness, the sloping underside and the raised letters and pictures"></p>

> [!WARNING]
> **PLA softens at about 55–60 °C.** Don't put the sign on top of a hot amplifier or power supply, or behind a sunny window.

## Troubleshooting

| Problem | Try this |
|---|---|
| The white looks grey | Purge more. In Bambu Studio, raise the black to white flushing volume. |
| The colour changes one layer too early or too late | Your layer heights differ from `LAYER` and `FIRST_LAYER`. Make them equal and export again. |
| Neighbouring letters touch | Raise `SPACING` or `WIDTH` |
| OpenSCAD says "No Morse code for ..." | Type the callsign in capitals, or set `MORSE` to `false` |
| "The Morse code is very fine" | Raise `WIDTH`, use fewer pictures, or set `MORSE` to `false` |
| The letters have the wrong shape | OpenSCAD did not find the font. Keep the `fonts` folder next to `callsign.scad`. |
| Rough or scratched front | Turn ironing off, or lower its flow a little |
| A corner lifts off the plate | Wash the plate, and add a 5 mm brim |

## Build it yourself

You need [OpenSCAD](https://openscad.org) (tested with 2021.01), Python 3 and Bambu Studio, started at least once. No libraries are required.

```bash
print/build.sh     # STL files and the Bambu Studio project
print/check.sh     # check the STL files, slice the project, find the colour change
docs/render.sh     # the pictures in this README (needs ImageMagick 7)
```

`print/check.sh` should report 0 open edges, one body for the block, and a single change to filament 2.

### Tests

The tests need only [Docker](https://docs.docker.com/get-started/get-docker/) or [Podman](https://podman.io):

```bash
test/run.sh              # all tests
test/run.sh model docs   # only these
```

| Test | What it does |
|---|---|
| `model` | Exports five signs with short and long callsigns and every picture. Checks that they are watertight and that all the white is above the block. |
| `stl` | Checks that the files in `print/stl` match `callsign.scad` |
| `docs` | Looks for broken links in the documents |

The first run builds the image, which takes a few minutes. The container has no network and can't change your files. It has no Bambu Studio, so run `print/check.sh` as well to slice the project.

## Contributing

Photos and [print reports](../../issues/new?template=print_report.md) are very welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Credits and licence

- Design: Hugo Gonçalves, CT7BUW.
- Font: [Anton](https://github.com/googlefonts/AntonFont) by the Anton Project Authors, [SIL Open Font License 1.1](fonts/OFL.txt).
- Model, STL files, pictures and documentation: [CC BY-SA 4.0](LICENSE).
- Scripts: [MIT](LICENSE-CODE.md).

This is an independent project. It is not affiliated with Bambu Lab.
