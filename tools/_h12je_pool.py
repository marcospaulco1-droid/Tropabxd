path = r"D:\VIctoryWorkspace\wt-coolfox-texture-room\crates\victory-gpu\src\pool.rs"
src = open(path, encoding="utf-8", newline="").read()
nl = "\r\n" if "\r\n" in src else "\n"
def rep(old, new):
    global src
    assert src.count(old) == 1, (old[:80], src.count(old))
    src = src.replace(old, new)

# 1) Ranges::fits
rep(nl.join([
"    fn give(&mut self, mut start: u64, mut len: u64) {",
"        if let Some((&before, &size)) = self.0.range(..start).next_back()",
"            && before + size == start",
]), nl.join([
"    /// Whether `take` would find a place for `len` bytes at a multiple of",
"    /// `align` (it does not take it).",
"    fn fits(&self, len: u64, align: u64) -> bool {",
"        self.0.values().zip(self.0.keys()).any(|(&size, &start)| {",
"            start.next_multiple_of(align) + len <= start + size",
"        })",
"    }",
"",
"    fn give(&mut self, mut start: u64, mut len: u64) {",
"        if let Some((&before, &size)) = self.0.range(..start).next_back()",
"            && before + size == start",
]))

# 2) free_fits + memory with free
rep(nl.join([
"/// For the memory line: blocks of textures and of staging buffers, in MiB.",
"#[cfg(feature = \"diagnostics\")]",
"pub(crate) fn memory() -> [u64; 2] {",
"    [lock(&TEXTURES).blocks() as u64 * (BLOCK >> 20), lock(&STAGING).blocks() as u64 * (BLOCK >> 20)]",
"}",
]), nl.join([
"/// For the memory line: blocks of textures, the bytes of them no texture",
"/// holds, and blocks of staging buffers, in MiB.",
"#[cfg(feature = \"diagnostics\")]",
"pub(crate) fn memory() -> [u64; 3] {",
"    let textures = lock(&TEXTURES);",
"    [",
"        textures.blocks() as u64 * (BLOCK >> 20),",
"        (textures.blocks() as u64 * BLOCK).saturating_sub(HELD.load(Ordering::Relaxed)) >> 20,",
"        lock(&STAGING).blocks() as u64 * (BLOCK >> 20),",
"    ]",
"}",
"",
"/// Whether a texture of `len` bytes would be cut from a block the pool holds",
"/// now, at the alignment small textures take: no block would be made for it.",
"/// Asked by the pass that brings textures picked by index up to date when",
"/// the card has no room for a new block ([`crate::resource::OnlyFree`]);",
"/// the cut itself decides under the pool's lock ([`texture`]).",
"pub(crate) fn free_fits(len: u64) -> bool {",
"    const ALIGN: u64 = 64 << 10;",
"    let ripe = Ripe::now();",
"    lock(&TEXTURES).blocks.iter().flatten().any(|block| ripe.is(block) && block.free.fits(len, ALIGN))",
"}",
]))

# 3) texture(..., grow)
rep(nl.join([
"/// A texture of `desc` (no target, depth or unordered access) in a block;",
"/// `None`: not pooled, or the host refused.",
"///",
"/// # Safety",
"/// `desc` is a valid description.",
"pub(crate) unsafe fn texture(",
"    device: &ID3D12Device,",
"    desc: *const D3D12_RESOURCE_DESC,",
"    state: D3D12_RESOURCE_STATES,",
") -> Option<ID3D12Resource> {",
]), nl.join([
"/// A texture of `desc` (no target, depth or unordered access) in a block;",
"/// `None`: not pooled, or the host refused. A piece of a block the pool",
"/// holds is always cut: it takes no memory that was not taken. A block",
"/// made for it is another 64 MiB of the card's memory, so it is made only",
"/// when `grow` says the card has room (`None` otherwise, and the pool asks",
"/// no more for a while: its free ranges stay usable).",
"///",
"/// # Safety",
"/// `desc` is a valid description.",
"pub(crate) unsafe fn texture(",
"    device: &ID3D12Device,",
"    desc: *const D3D12_RESOURCE_DESC,",
"    state: D3D12_RESOURCE_STATES,",
"    grow: bool,",
") -> Option<ID3D12Resource> {",
]))
rep(nl.join([
"    let (piece, heap, again) = lock(&TEXTURES).take_ripe(info.SizeInBytes, info.Alignment.max(1), now(), Ripe::now(), || {",
"        let desc = D3D12_HEAP_DESC {",
]), nl.join([
"    let (piece, heap, again) = lock(&TEXTURES).take_ripe(info.SizeInBytes, info.Alignment.max(1), now(), Ripe::now(), || {",
"        if !grow {",
"            return None;",
"        }",
"        let desc = D3D12_HEAP_DESC {",
]))
open(path, "w", encoding="utf-8", newline="").write(src)
print("pool.rs: fits, free_fits, memory com livres, texture(grow)")
