"""Accept a full offline translation audit without requiring D3D12 PSO creation."""
import argparse
import hashlib
import json
import re
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("run", type=Path)
parser.add_argument("--executable", type=Path)
args = parser.parse_args()

status = json.loads((args.run / "shader-probe-status.json").read_text(encoding="utf-8-sig"))
manifest = json.loads((args.run / "shader-probe.json").read_text(encoding="utf-8-sig"))
log = (args.run / "shader-probe.log").read_text(encoding="utf-8-sig")
problems = []
if status.get("status") != "finished":
    problems.append("Audit did not reach a terminal status.")
if manifest.get("scope") != "full-game-inventory":
    problems.append("Selected corpus only; not the full inventory.")
if manifest.get("exit_code") != 0:
    problems.append("Translator process failed.")

inventory = re.search(r"^containers\s+(\d+) \((\d+) duplicates skipped\)", log, re.M)
programs = re.search(r"^programs\s+(\d+) translated of (\d+)", log, re.M)
if not inventory or int(inventory[1]) <= int(inventory[2]):
    problems.append("Missing or empty container inventory.")
if not programs or int(programs[1]) != int(programs[2]) or int(programs[2]) == 0:
    problems.append("Missing or incomplete program translation totals.")

stages = {}
for match in re.finditer(
    r"(\d+) emitted of (\d+) (vertex and pixel|compute|mesh|geometry) programs; (\d+) validated, (\d+) pipelines",
    log,
):
    emitted, total, stage, validated, pipelines = match.groups()
    stages[stage] = dict(zip(("emitted", "total", "validated", "pipelines"), map(int, (emitted, total, validated, pipelines))))
expected = {"vertex and pixel", "compute", "mesh", "geometry"}
if set(stages) != expected:
    problems.append("Missing stage summaries.")
for stage, counts in stages.items():
    if counts["emitted"] != counts["total"] or counts["validated"] != counts["total"]:
        problems.append(f"{stage}: incomplete emission or DXIL validation: {counts}")

failures = [line.strip() for line in log.splitlines() if re.match(r"^\s+\d+\s+.+\(e\.g\.", line)]
if failures:
    problems.append("Translator reported failures; inspect failure_summary.")
if args.executable:
    actual = hashlib.file_digest(args.executable.open("rb"), "sha256").hexdigest()
    if actual != manifest.get("executable_sha256"):
        problems.append("Executable does not match the audited binary.")

result = {
    "accepted": not problems,
    "scope": manifest.get("scope"),
    "commit": manifest.get("commit"),
    "executable_sha256": manifest.get("executable_sha256"),
    "stages": stages,
    "containers": int(inventory[1]) if inventory else None,
    "duplicate_containers": int(inventory[2]) if inventory else None,
    "failure_summary": failures,
    "problems": problems,
    "validation": "all emitted DXIL modules validated; D3D12 PSO creation is a separate gate",
    "runtime_visual_correctness": "not established by offline validation",
}
(args.run / "translation-audit-acceptance.json").write_text(json.dumps(result, indent=2) + "\n")
print(json.dumps({key: result[key] for key in ("accepted", "stages", "problems")}, indent=2))
raise SystemExit(0 if result["accepted"] else 1)
