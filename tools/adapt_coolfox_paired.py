from pathlib import Path
import json

root = Path(__file__).resolve().parents[1]
path = root / 'wt-coolfox-rtx/crates/victory-shader/src/emit/lower.rs'
s = path.read_text()
assert "static PAIRED:" not in s, "One-shot partial adaptation; do not rerun on an adapted tree."
ref = (root / 'runs/state/paired-lower-reference.rs').read_text()
hunks = (root / 'runs/state/paired-reference.patch').read_text().split('diff --git ')[1].split('\n@@ ')[1:]

def fn(text, name):
    start = text.index('fn ' + name + '(')
    start = text.rfind('\n', 0, start) + 1
    brace = text.index('{', start)
    depth = 1
    end = brace + 1
    while depth:
        depth += (text[end] == '{') - (text[end] == '}')
        end += 1
    return text[start:end] + '\n'

pending = []
for n in [6,9,20,22,24,25,26,27,28,29,30,31,32,33,38,42,43,47,56]:
    lines = hunks[n].splitlines()[1:]
    while lines and not lines[-1].startswith((' ', '+', '-')):
        lines.pop()
    applied = False
    for trim in range(4):
        ls = list(lines)
        for _ in range(trim):
            if ls and ls[0].startswith(' '): ls.pop(0)
            if ls and ls[-1].startswith(' '): ls.pop()
        old = '\n'.join(x[1:] for x in ls if x.startswith((' ', '-'))) + '\n'
        new = '\n'.join(x[1:] for x in ls if x.startswith((' ', '+'))) + '\n'
        if s.count(old) == 1:
            s = s.replace(old, new, 1)
            applied = True
            break
    if not applied: pending.append(n)

fields = ref[ref.index('    /// The paired form ([`with_paired_lanes`]'):ref.index('    /// Linked for one pipeline')]
s = s.replace('    emitted: rings::Emitted,', fields + '    emitted: rings::Emitted,', 1)
state = ref[ref.index('/// What the lowering keeps per console lane'):ref.index('/// Iterations after which')]
s = s.replace('/// Iterations after which', state + '/// Iterations after which', 1)
s = s.replace('            emitted: rings::Emitted::default(),', '            emitted: rings::Emitted::default(),\n            twin: paired.then(Box::default),\n            upper: false,\n            lds_last: None,\n            lane_scalars: if paired { lane_scalars(p, x.res) } else { HashSet::new() },', 1)
s += '\n' + fn(ref, 'lane_scalars')
methods = ''.join(fn(ref, name) for name in ['swap_lanes','both<T>','put_lanes','host_wave_op','join_halves','paired_shape','paired_section_inst'])
methods = methods.replace('        if let Shape::Sum64 { high, lo, hi, mask } = shape {\n            return self.paired_sum64(high, lo, hi, mask);\n        }\n', '')
methods = methods.replace('Shape::Sum64 { .. }', 'Shape::ActiveF64(..)')
s = s.replace('    fn lds_meeting(', methods + '\n    fn lds_meeting(', 1)
joined = ref[ref.index('        // (the paired form: the other lane\'s joins too;'):ref.index('        // A linked stage\'s signatures')]
s = s.replace('        self.fill_phis()?;\n', '        self.fill_phis()?;\n' + joined, 1)
path.write_text(s)
(root / 'runs/state/coolfox-paired-pending.json').write_text(json.dumps(pending))
print('Pending hunks', pending)
