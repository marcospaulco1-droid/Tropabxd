"""Adapt the reviewed aaad9ce5 address-table change to coolfox's bindings."""
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parents[1]
tree = root / 'wt-coolfox-rtx'
assert subprocess.check_output(['git', '-C', str(tree), 'rev-parse', '--short=8', 'HEAD'], text=True).strip() == 'f26d5364', 'One-shot adaptation requires reviewed base f26d5364.'
patch = (root / 'runs/state/coolfox-view-address.patch').read_text()
files = {}
for section in patch.split('diff --git ')[1:]:
    name = section.splitlines()[0].split(' b/')[1]
    groups, group = [], []
    for line in section.splitlines()[1:]:
        if line.startswith('+') and not line.startswith('+++'):
            group.append(line[1:])
        elif group:
            groups.append('\n'.join(group) + '\n')
            group = []
    if group:
        groups.append('\n'.join(group) + '\n')
    files[name] = groups

def edit(name, changes):
    path = tree / name
    text = path.read_text()
    for before, after in changes:
        assert text.count(before) == 1, (name, before, text.count(before))
        text = text.replace(before, after, 1)
    path.write_text(text)

name = 'crates/victory-gpu/src/descriptor/host.rs'
g = files[name]
assert len(g) == 6
edit(name, [
    ('    strides: Option<(ID3D12Resource, u64, usize)>,\n', '    strides: Option<(ID3D12Resource, u64, usize)>,\n' + g[0]),
    ('        let h = HostHeap {\n', g[1] + '        let h = HostHeap {\n'),
    ('            strides,\n', '            strides,\n' + g[2]),
    ('    pub(crate) fn strides_gpu(&self)', g[3] + '    pub(crate) fn strides_gpu(&self)'),
    ('        self.write_stride(index, stride.unwrap_or(0) | kind);\n', '        self.write_stride(index, stride.unwrap_or(0) | kind);\n' + g[4].replace('view.map_or(0, view_address)', 'view.and_then(view_address).unwrap_or(0)')),
])
name = 'crates/victory-gpu/src/draw.rs'
anchor = '                    if srv && slot == victory_shader::emit::SLOT_STRIDES {\n'
edit(name, [(anchor, files[name][0].replace('const ONCE: usize = usize::MAX - 0x5f;\n                                if list.first_use(ONCE)', 'if list.first_use(gpu as usize | 3)') + anchor)])
name = 'crates/victory-gpu/src/pipeline/host.rs'
anchor = '                            || slot == victory_shader::emit::SLOT_TABLE_STRIDES\n'
edit(name, [(anchor, anchor + '                            || slot == victory_shader::emit::SLOT_VIEW_ADDRESSES\n')])
name = 'crates/victory-shader/src/emit/lower.rs'
g = files[name]
anchor = '        if rp.root != RootType::Table || a.dynamic.is_some() || a.offset % 32 != 0 {\n'
anchor2 = '    /// `lo`, `hi` plus the instruction\'s byte offset `off`, with the carry.\n'
edit(name, [(anchor, g[0] + anchor), (anchor2, g[1] + anchor2)])
name = 'crates/victory-shader/src/emit/mod.rs'
anchor = '    SLOT_STRIDES_COUNT, SLOT_TABLE_STRIDES,'
edit(name, [(anchor, '    SLOT_VIEW_ADDRESSES, SLOT_STRIDES_COUNT, SLOT_TABLE_STRIDES,')])
name = 'crates/victory-shader/src/emit/shader.rs'
anchor = 'pub const SLOT_TABLE_STRIDES: u8 = 252;\n'
edit(name, [(anchor, anchor + files[name][0].replace('u8 = 252', 'u8 = 251'))])
print('Adapted address table; t252 retained for coolfox table strides, new table t251.')
