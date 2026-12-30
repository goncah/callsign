# Changelog

Notable changes to this project are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

Nothing has been released. The first release follows once a real print has been checked.

### Added

- Parametric OpenSCAD model of a 200 × 80 mm desk sign: white letters on a black block that leans back 10°. `CALLSIGN` changes the text, and the letters always fill their space.
- Pictures beside the letters: a Yagi on a tower, a transceiver and a handheld radio. `LEFT` and `RIGHT` choose them.
- The callsign in Morse code, worked out from `CALLSIGN`.
- The Anton font, so that nothing has to be installed.
- STL files and a two-colour Bambu Studio project for the A1 in PLA, with 0.12 mm layers and a single filament change.
- Scripts that rebuild the print files for any callsign, check them, and redraw the pictures.

### Known limitations

- Not printed yet. Time, weight and the look of the ironed front come from the slicer only.
