"""Check a completed pipeline shader audit; exit zero only for complete coverage."""
import argparse
import hashlib
import json
import re
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument('run', type=Path)
parser.add_argument('--executable', type=Path)
args = parser.parse_args()
status_path = args.run / 'shader-probe-status.json'
status = json.loads(status_path.read_text(encoding='utf-8-sig'))
if status.get('status') != 'finished':
    raise SystemExit('Audit is still running; no acceptance.')
manifest = json.loads((args.run / 'shader-probe.json').read_text(encoding='utf-8-sig'))
log = (args.run / 'shader-probe.log').read_text(encoding='utf-8-sig')
stages = {}
for match in re.finditer(r'(\d+) emitted of (\d+) (vertex and pixel|compute|mesh|geometry) programs; (\d+) validated, (\d+) pipelines', log):
    emitted, total, stage, validated, pipelines = match.groups()
    stages[stage] = dict(zip(['emitted', 'total', 'validated', 'pipelines'], map(int, [emitted, total, validated, pipelines])))
problems = []
inventory = re.search(r'^containers\s+(\d+) \((\d+) duplicates skipped\)', log, re.M)
programs = re.search(r'^programs\s+(\d+) translated of (\d+)', log, re.M)
auxiliary = re.search(r'^auxiliary\s+(\d+) geometry export programs', log, re.M)
auxiliary_count = int(auxiliary[1]) if auxiliary else 0
companion_path = args.run / 'auxiliary-inventory.json'
companion_count = 0
if companion_path.exists():
    companions = json.loads(companion_path.read_text())['entries']
    seen_companions = set()
    for entry in companions:
        digest = entry['hash']
        if entry['stages'] != ['ES', 'VS'] or digest in seen_companions:
            problems.append('Invalid or duplicate auxiliary ES/VS inventory entry.')
            continue
        seen_companions.add(digest)
        if not all(re.search(r'#' + re.escape(digest) + r' .*? Vs  ' + outcome + r'\b', log)
                   for outcome in ['emitted', 'validated', 'pipeline created']):
            problems.append(f'Auxiliary export lacks a validated VS companion: {digest}')
            continue
        companion_count += 1
linked_mesh = re.search(r'^linked-mesh\s+(\d+) checked for depth-only', log, re.M)
if not inventory or int(inventory[1]) <= int(inventory[2]):
    problems.append('Missing or empty container inventory.')
if not programs or int(programs[1]) != int(programs[2]) or int(programs[2]) == 0:
    problems.append('Missing or incomplete program translation totals.')
elif sum(counts['total'] for counts in stages.values()) + auxiliary_count + companion_count != int(programs[2]):
    problems.append('Stage totals do not account for every native program.')
if auxiliary_count > stages.get('geometry', {}).get('validated', 0):
    problems.append('Auxiliary geometry exports exceed validated geometry stages.')
if manifest.get('scope') != 'full-game-inventory':
    problems.append('Selected corpus only; not the full inventory.')
if manifest.get('exit_code') != 0:
    problems.append('Translator process failed.')
if set(stages) != {'vertex and pixel', 'compute', 'mesh', 'geometry'}:
    problems.append('Missing stage summaries.')
for stage, counts in stages.items():
    if len(set(counts.values())) != 1:
        problems.append(f'{stage}: incomplete emission, validation or PSOs: {counts}')
failures = [line.strip() for line in log.splitlines() if re.match(r'^\s+\d+\s+.+\(e\.g\.', line)]
if failures:
    problems.append('Translator reported failures; inspect failure_summary.')
if args.executable:
    actual = hashlib.file_digest(args.executable.open('rb'), 'sha256').hexdigest()
    if actual != manifest.get('executable_sha256'):
        problems.append('Executable does not match the audited binary.')
result = {
    'accepted': not problems,
    'scope': manifest.get('scope'),
    'commit': manifest.get('commit'),
    'executable_sha256': manifest.get('executable_sha256'),
    'effective_environment': manifest.get('effective_environment'),
    'stages': stages,
    'containers': int(inventory[1]) if inventory else None,
    'duplicate_containers': int(inventory[2]) if inventory else None,
    'auxiliary_geometry_exports': auxiliary_count,
    'auxiliary_es_with_validated_vs': companion_count,
    'mesh_depth_only_variants': int(linked_mesh[1]) if linked_mesh else 0,
    'material_pair_coverage': 'separate pair audit required; not established by depth-only variants',
    'failure_summary': failures,
    'problems': problems,
    'runtime_visual_correctness': 'not established by offline validation',
    'cache_warm': 'must be checked separately',
}
(args.run / 'shader-audit-acceptance.json').write_text(json.dumps(result, indent=2) + '\n')
print(json.dumps({k: result[k] for k in ['accepted', 'stages', 'problems']}, indent=2))
raise SystemExit(0 if result['accepted'] else 1)
