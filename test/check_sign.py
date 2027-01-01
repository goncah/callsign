#!/usr/bin/env python3
"""Checks one exported sign with print/stl_info.py.  usage: check_sign.py folder width"""
import pathlib, re, subprocess, sys

root = pathlib.Path(__file__).resolve().parent.parent
folder, width = pathlib.Path(sys.argv[1]), float(sys.argv[2])
out = subprocess.run([sys.executable, "-B", root / "print/stl_info.py", folder / "body.stl", folder / "relief.stl"],
                     check=True, capture_output=True, text=True).stdout
print(out, end="")
body, relief = out.splitlines()

def span(line, axis): return [float(x) for x in re.search(axis + r" (-?[\d.]+)\.\.(-?[\d.]+)", line).groups()]
def number(line, name): return int(re.search(name + r" (\d+)", line)[1])

errors = [f"{n}: open edges" for n, l in (("body", body), ("relief", relief)) if number(l, "open edges")]
if number(body, "bodies") != 1: errors.append("the block is not one body")
x = span(body, "x")
if abs(x[1] - x[0] - width) > 0.2: errors.append(f"the block is not {width:g} mm wide")
if span(relief, "z")[0] < span(body, "z")[1] - 0.01: errors.append("white below the top of the block: more than one filament change")
r = span(relief, "x")
if r[0] < x[0] or r[1] > x[1]: errors.append("the white part is wider than the block")
for e in errors: print("ERROR:", e)
sys.exit(bool(errors))
