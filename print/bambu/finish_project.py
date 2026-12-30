#!/usr/bin/env python3
"""Finish the CLI-built project: textured PEI plate, filament colours, purge
volumes, object name and place, and the list of changed settings that Bambu
Studio shows as modified.

usage: finish_project.py <in.3mf> <process.json> <colour,colour> <out.3mf>
"""
import json
import re
import sys
import zipfile

src, proc, colours, out = sys.argv[1:5]
colours = colours.split(",")
META = {"type", "name", "inherits", "from", "instantiation",
        "compatible_printers", "setting_id"}
changed = ";".join(sorted(k for k in json.load(open(proc)) if k not in META))

with zipfile.ZipFile(src) as zin, \
        zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as zout:
    for item in zin.infolist():
        data = zin.read(item.filename)
        if item.filename == "Metadata/project_settings.config":
            cfg = json.loads(data)
            cfg["curr_bed_type"] = "Textured PEI Plate"
            cfg["filament_colour"] = colours
            # The CLI sizes these for 4 filaments, which then fails to slice.
            # There is one change, from black to white: a generous purge costs
            # about 1 g and keeps the white clean.
            n = len(colours)
            cfg["flush_volumes_matrix"] = ["0" if i == j else "800"
                                           for i in range(n) for j in range(n)]
            cfg["flush_volumes_vector"] = ["140"] * (2 * n)
            for k in ("filament_map", "filament_map_2"):
                if k in cfg:
                    cfg[k] = ["1"] * n
            cfg["different_settings_to_system"] = [changed] + [""] * (len(colours) + 1)
            data = json.dumps(cfg, indent=4).encode()
        elif item.filename == "Metadata/model_settings.config":
            text = data.decode()
            if 'key="curr_bed_type"' not in text:
                text = re.sub(
                    r'(<metadata key="plater_name" value="[^"]*"/>)',
                    r'\1\n    <metadata key="curr_bed_type" value="Textured PEI Plate"/>',
                    text)
            text = text.replace('value="assemble_1"', 'value="Callsign sign"')
            data = text.encode()
        elif item.filename == "3D/3dmodel.model":
            # Middle of the 256 mm bed. The first component is the block, and its
            # mesh is centred, so the component's offset is the block's centre.
            text = data.decode()
            x, y = re.search(r'<component [^>]*transform="1 0 0 0 1 0 0 0 1 (\S+) (\S+) ', text).groups()
            text, n = re.subn(r'(<item [^>]*transform=")[^"]*"',
                              rf'\g<1>1 0 0 0 1 0 0 0 1 {128 - float(x):.4f} {128 - float(y):.4f} 0"', text)
            assert n == 1, "expected one object"
            data = text.encode()
        zout.writestr(item, data)
print(f"wrote {out}")
