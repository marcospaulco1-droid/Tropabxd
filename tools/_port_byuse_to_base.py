""" Leva para a BASE (worktree wt-coolfox-class-blocks) o que da H12je vale por si:
(1) a linha de diagnostico "memory of the card by use" (+ livres dentro dos blocos, + acessores);
(2) pool::holds e a barreira de aliasing so' para textura que saiu de bloco (fecha defeito latente da base).
Ancoras conferidas por contagem; grava so' no fim. Sem mudanca de comportamento alem da barreira.
"""
import sys

ROOT = r"D:\VIctoryWorkspace\wt-coolfox-class-blocks\crates\victory-gpu\src"


def edit(name, pairs):
    path = ROOT + "\\" + name
    src = open(path, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in src else "\n"
    for old, new in pairs:
        old = old.replace("\n", nl)
        new = new.replace("\n", nl)
        n = src.count(old)
        assert n == 1, (name, old[:80], n)
        src = src.replace(old, new)
    return path, src


done = []

# ---- pool.rs
done.append(edit("pool.rs", [
    (
        "/// For the memory line: blocks of textures and of staging buffers, in MiB.\n"
        "#[cfg(feature = \"diagnostics\")]\n"
        "pub(crate) fn memory() -> [u64; 2] {\n"
        "    [lock(&TEXTURES).blocks() as u64 * (BLOCK >> 20), lock(&STAGING).blocks() as u64 * (BLOCK >> 20)]\n"
        "}\n",
        "/// For the memory line: blocks of textures, the bytes of them no texture\n"
        "/// holds, and blocks of staging buffers, in MiB.\n"
        "#[cfg(feature = \"diagnostics\")]\n"
        "pub(crate) fn memory() -> [u64; 3] {\n"
        "    let textures = lock(&TEXTURES);\n"
        "    [\n"
        "        textures.blocks() as u64 * (BLOCK >> 20),\n"
        "        (textures.blocks() as u64 * BLOCK).saturating_sub(HELD.load(Ordering::Relaxed)) >> 20,\n"
        "        lock(&STAGING).blocks() as u64 * (BLOCK >> 20),\n"
        "    ]\n"
        "}\n",
    ),
    (
        "/// Makes `texture` give `piece` back when the last reference to it goes.\n"
        "fn give_back_with(texture: &ID3D12Resource, piece: Piece) {\n"
        "    const KEY: GUID = GUID::from_u128(0x6f0e2f0c_5a59_4b1e_9a3f_7f4d2c9be713);\n",
        "/// The key a texture cut from a block holds its [`Reclaim`] under.\n"
        "const PIECE: GUID = GUID::from_u128(0x6f0e2f0c_5a59_4b1e_9a3f_7f4d2c9be713);\n"
        "\n"
        "/// Whether `texture` was cut from a block ([`texture`]): it holds the object\n"
        "/// that gives its piece back ([`give_back_with`]). One made as an allocation\n"
        "/// of its own does not, and takes no aliasing barrier: a committed resource\n"
        "/// cannot be aliased, and the card refuses the list that says so (run\n"
        "/// 20261129-074953, the debug layer's message 528).\n"
        "pub(crate) fn holds(texture: &ID3D12Resource) -> bool {\n"
        "    let mut size = 0u32;\n"
        "    // SAFETY: a live texture; only the size of what it holds under the key\n"
        "    // is asked for (nothing is read), which fails when it holds nothing.\n"
        "    unsafe { texture.GetPrivateData(&PIECE, &mut size, None).is_ok() }\n"
        "}\n"
        "\n"
        "/// Makes `texture` give `piece` back when the last reference to it goes.\n"
        "fn give_back_with(texture: &ID3D12Resource, piece: Piece) {\n",
    ),
    ("texture.SetPrivateDataInterface(&KEY, &object)", "texture.SetPrivateDataInterface(&PIECE, &object)"),
]))

# ---- texture.rs
done.append(edit("texture.rs", [
    (
        "    // A texture cut from a block may lie where another did: what the card\n"
        "    // holds of that one is done with before the first upload into this one.\n"
        "    if crate::pool::on() && !staging.uploaded.load(Relaxed) {\n",
        "    // A texture cut from a block may lie where another did: what the card\n"
        "    // holds of that one is done with before the first upload into this one.\n"
        "    // Only such a one: an aliasing barrier on a texture that is an allocation\n"
        "    // of its own is refused (a committed resource cannot be aliased), and\n"
        "    // with it the whole list (run 20261129-074953).\n"
        "    if crate::pool::on() && !staging.uploaded.load(Relaxed) && crate::pool::holds(texture) {\n",
    ),
]))

# ---- shadow.rs
done.append(edit("shadow.rs", [
    (
        "    card_limits().1.min(SEEN).saturating_sub(CARD_BYTES[0].load(Ordering::Relaxed) + CARD_REFUSED[1].load(Ordering::Relaxed))\n"
        "}\n"
        "\n"
        "/// The copies in the card's memory.\n",
        "    card_limits().1.min(SEEN).saturating_sub(CARD_BYTES[0].load(Ordering::Relaxed) + CARD_REFUSED[1].load(Ordering::Relaxed))\n"
        "}\n"
        "\n"
        "/// For the memory line (`crate::copystat`): the bytes the arenas of title\n"
        "/// memory by address take on the card, and those of the card's copies of\n"
        "/// title buffers (both in MiB).\n"
        "#[cfg(feature = \"diagnostics\")]\n"
        "pub(crate) fn card_uses_mib() -> (u64, u64) {\n"
        "    (ARENA_BYTES[0].load(Ordering::Relaxed) >> 20, CARD_BYTES[0].load(Ordering::Relaxed) >> 20)\n"
        "}\n"
        "\n"
        "/// The copies in the card's memory.\n",
    ),
]))

# ---- tiles.rs
done.append(edit("tiles.rs", [
    (
        "pub(crate) fn given_total() -> u64 {\n"
        "    STATS[2].load(Ordering::Relaxed)\n"
        "}\n",
        "pub(crate) fn given_total() -> u64 {\n"
        "    STATS[2].load(Ordering::Relaxed)\n"
        "}\n"
        "\n"
        "/// The bytes of the pool's heaps the card holds now (for the memory line,\n"
        "/// `crate::copystat`): what [`given_total`] is given from.\n"
        "pub(crate) fn pool_bytes() -> u64 {\n"
        "    STATS[3].load(Ordering::Relaxed)\n"
        "}\n",
    ),
]))

# ---- copystat.rs
done.append(edit("copystat.rs", [
    (
        "    {\n"
        "        let [textures, staging] = crate::pool::memory();\n"
        "        tracing::info!(\"memory in blocks (VICTORY_TEXTURE_POOL=0 turns them off): {textures} MB of textures, {staging} MB of their staging buffers\");\n"
        "    }\n"
        "    let targets = crate::resource::targets_census();\n",
        "    {\n"
        "        let [textures, free, staging] = crate::pool::memory();\n"
        "        tracing::info!(\n"
        "            \"memory in blocks (VICTORY_TEXTURE_POOL=0 turns them off): {textures} MB of textures, {free} MB of them free, {staging} MB of their staging buffers\"\n"
        "        );\n"
        "    }\n"
        "    let targets = crate::resource::targets_census();\n"
        "    {\n"
        "        // What the card holds, by use: what is ours and named here, and what\n"
        "        // is left of what the system says is in use (the driver's, the\n"
        "        // pipelines', the heaps of descriptors, and whatever else). Until\n"
        "        // this line nothing said what that was: run 20261128-235259 ended\n"
        "        // with 15,902 MB in use, about 10 GB of it named.\n"
        "        let [blocks, free, _] = crate::pool::memory();\n"
        "        let (arenas, carded) = crate::shadow::card_uses_mib();\n"
        "        let rendered = targets[1] >> 20;\n"
        "        // The heaps texture levels are given from, and the tiles given of them.\n"
        "        let (heaps, given) = (crate::tiles::pool_bytes() >> 20, crate::tiles::given_total() >> 20);\n"
        "        let named = blocks + arenas + carded + rendered + heaps;\n"
        "        let in_use = card[1] >> 20;\n"
        "        tracing::info!(\n"
        "            \"memory of the card by use: {blocks} MB in blocks of textures ({free} MB of them free), {heaps} MB in heaps of texture levels given on demand ({given} MB of their tiles given), {arenas} MB in the arenas title memory by address is taken to, {carded} MB in the card's copies of title buffers, {rendered} MB in host textures the host renders to or writes; {in_use} MB in use in all, {} MB of it other than these\",\n"
        "            in_use.saturating_sub(named)\n"
        "        );\n"
        "    }\n",
    ),
]))

# grava so' no fim, depois de todas as ancoras conferidas
for path, src in done:
    open(path, "w", encoding="utf-8", newline="").write(src)
print("portado:", ", ".join(p.split("\\")[-1] for p, _ in done))
