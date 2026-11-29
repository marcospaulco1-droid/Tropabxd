"""Relate first shader binds in a run to the original names in the shader pack."""
import csv
import json
import mmap
import os
import re
import sys
import tempfile
from pathlib import Path

import blake3

from extract_container import packed_containers


def record_world_targets(run):
    # The boat capture contains this mesh/material draw at both camera angles.
    # Measure its bound color targets separately from the presentation surface.
    draw = re.compile(r'\[mesh 8a1dba33b00fc298, pixel 428832e0a62f137f\] targets \[([^\]]+)\]')
    frames = sorted((run / "capture").glob("frame-*-ops.txt"), key=lambda p: int(p.name.split("-")[1]))
    rows = []
    for path in frames:
        with path.open(encoding="utf-8", errors="replace") as source:
            for line in source:
                match = draw.search(line)
                if match:
                    sizes = re.findall(r'\b(\d+x\d+) f\d+', match[1])
                    if sizes:
                        rows.append([path.name.split("-")[1], " | ".join(sizes)])
                        break
    if rows:
        with (run / "world-targets.csv").open("w", newline="", encoding="utf-8-sig") as file:
            writer = csv.writer(file)
            writer.writerow(["frame", "bound_color_target_sizes"])
            writer.writerows(rows)


def shader_names(pack, cache):
    stat = pack.stat()
    key = [str(pack.resolve()), stat.st_size, stat.st_mtime_ns, 1]
    if cache.exists():
        try:
            index = json.loads(cache.read_bytes())
            if index["key"] == key:
                return index["names"]
        except (ValueError, KeyError):
            pass
    names = {}
    with pack.open("rb") as file, mmap.mmap(file.fileno(), 0, access=mmap.ACCESS_READ) as data:
        for offset, shader in packed_containers(data):
            # SGD5 ends the length-prefixed name six bytes before the marker.
            end = offset - 6
            if end < 1 or data[end] != 0:
                continue
            start = end
            while start and end - start < 255 and 33 <= data[start - 1] <= 126:
                start -= 1
            for pos in range(max(0, start - 1), end):
                if data[pos] == end - pos:
                    name = data[pos + 1:end].decode("ascii")
                    names.setdefault(blake3.blake3(shader).hexdigest()[:16], set()).add(name)
                    break
    names = {k: sorted(v) for k, v in names.items()}
    if not names:
        raise ValueError(f"nenhum nome de shader em {pack}")
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=cache.parent, delete=False) as f:
        json.dump({"key": key, "names": names}, f, separators=(",", ":"))
    os.replace(f.name, cache)
    return names


def main():
    pack, run, cache = map(Path, sys.argv[1:])
    evidence = json.loads((run / "shader-evidence.json").read_text(encoding="utf-8-sig"))
    names = shader_names(pack, cache)
    record_world_targets(run)
    binds = evidence["first_bound_frame_by_stage_hash"]
    named = 0
    with (run / "scene-shaders.csv").open("w", newline="", encoding="utf-8-sig") as file:
        writer = csv.writer(file)
        writer.writerow(["first_bind_frame", "stage", "hash", "names_in_pack"])
        for key, frame in sorted(binds.items(), key=lambda item: (item[1], item[0])):
            stage, shader_hash = key.rsplit(" ", 1)
            labels = names.get(shader_hash, [])
            named += bool(labels)
            writer.writerow([frame, stage, shader_hash, " | ".join(labels)])
    print(f"{named}/{len(binds)} shaders ligados identificados pelo nome em {pack.name}")


if __name__ == "__main__":
    main()
