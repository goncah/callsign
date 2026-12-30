#!/usr/bin/env python3
"""Time, weight, warnings and filament changes of a sliced 3MF; fails if the
sign does not have exactly one colour change.  usage: slice_info.py sliced.3mf"""
import re
import sys
import zipfile

z = zipfile.ZipFile(sys.argv[1])
info = z.read("Metadata/slice_info.config").decode()
m = dict(re.findall(r'<metadata key="(\w+)" value="([^"]*)"', info))
t = int(m["prediction"])
grams = [float(g) for g in re.findall(r'used_g="([^"]+)"', info)]
print(f"{t // 3600} h {t % 3600 // 60:02d} min, black {grams[0]:.0f} g, "
      f"white {sum(grams[1:]):.0f} g, support {m.get('support_used')}")
for w in re.findall(r'<warning msg="([^"]*)"', info):
    if "timelapse" not in w:
        print("warning:", w)

height = layer = 0
tool, changes = None, []
for line in z.read("Metadata/plate_1.gcode").decode().splitlines():
    if line.startswith("; CHANGE_LAYER"):
        layer += 1
    elif line.startswith("; Z_HEIGHT:"):
        height = float(line.split(":")[1])
    elif layer and re.match(r"T\d+\b", line):
        n = int(re.match(r"T(\d+)", line)[1])
        if n < 16 and n != tool:            # higher numbers are printer commands
            changes.append((layer, height, n + 1))
            tool = n
for la, h, n in changes:
    print(f"layer {la} (z = {h:g} mm): filament {n}")
sys.exit(0 if [c[2] for c in changes if c[0] > 1] == [2] else "expected one colour change")
