"""Summarize raw 33-cube RGBA16F captures without PNG normalization."""
import argparse
import json
from pathlib import Path

import numpy as np


def audit(folder):
    results = []
    for path in sorted(folder.glob("*volume.txt")):
        layout = dict(line.split("=", 1) for line in path.read_text().splitlines())
        d = {key: int(value) for key, value in layout.items()}
        if (d["width"], d["height"], d["depth"], d["format"]) != (33, 33, 33, 10):
            continue
        raw = path.with_suffix(".bin").read_bytes()
        values = np.ndarray(
            (33, 33, 33, 4), dtype="<f2", buffer=raw, offset=d["offset"],
            strides=(d["slice_pitch"], d["row_pitch"], 8, 2),
        ).astype(np.float32)[..., :3]
        finite = values[np.isfinite(values)]
        results.append({
            "file": path.name,
            "finite": int(finite.size),
            "nonfinite": int(values.size - finite.size),
            "minimum": float(finite.min()) if finite.size else None,
            "maximum": float(finite.max()) if finite.size else None,
            "unique": [len(np.unique(values[..., i])) for i in range(3)],
            "zero_fraction": float((values == 0).mean()),
            "axis_neighbor_equal": [
                float(np.all(np.diff(values, axis=i) == 0, axis=3).mean())
                for i in range(3)
            ],
        })
    return results


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("capture", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    results = audit(args.capture)
    args.output.write_text(json.dumps(results, indent=2, allow_nan=False), encoding="utf-8")
    print(f"{len(results)} LUT volumes inspected; {args.output}")
    if not results:
        raise SystemExit(2)
