"""Summarize per-container warm-up refusals without treating unsupported stages as textures."""
import argparse
import collections
import json
import re
from pathlib import Path


def summarize(path):
    text = path.read_text(encoding="utf-8-sig", errors="replace")
    entries = {}
    for match in re.finditer(r"warm-up failed hash=([0-9a-f]{16}) error=([^\r\n]+)", text):
        shader_hash, reason = match.groups()
        if ("without a vertex, pixel, compute or mesh program" in reason
                or "without a vertex, pixel, compute, mesh or geometry program" in reason):
            category = "unsupported_stage_container"
        elif "no wave32 lowering" in reason:
            category = "wave32_lowering"
        elif "descriptor read only as data" in reason:
            category = "descriptor_data"
        else:
            category = "other"
        entries[shader_hash] = {"hash": shader_hash, "category": category, "error": reason}
    summary = re.findall(r"(\d+) do not translate;", text)
    reported = int(summary[-1]) if summary else None
    return {
        "log": str(path.resolve()),
        "reported_failed_containers": reported,
        "identified_failed_containers": len(entries),
        "complete_hash_inventory": reported is not None and reported == len(entries),
        "categories": dict(collections.Counter(e["category"] for e in entries.values())),
        "failures": sorted(entries.values(), key=lambda e: e["hash"]),
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("log", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    result = summarize(args.log)
    args.output.write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(json.dumps({k: v for k, v in result.items() if k != "failures"}, ensure_ascii=False))
