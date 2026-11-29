""" Porta a ma~o para o fork (local/nvidia-rt) a sala das arenas do RT na placa, de CoolFox cc169377b + 424bae66d.
 (1) uma arena e' admitida na placa enquanto o que esta' em uso, com ela, deixa 256 MB sob o orc,amento
     (resource::arena_fits) - antes: so' ate' a linha da fila de texturas (card_copy_fits);
 (2) a fila de texturas conta como usado o que as arenas ainda podem pedir (shadow::arena_room_kept): um oitavo
     do orc,amento, no maximo arena_card_most, menos o que ja' esta'o na placa; so' com o builder ligado.
 Ancoras conferidas por contagem; grava so' no fim.
"""
ROOT = r"D:\VIctoryWorkspace\wt-nvidia-fork\crates\victory-gpu\src"


def load(name):
    path = ROOT + "\\" + name
    src = open(path, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in src else "\n"
    return path, src, nl


def rep(src, nl, old, new, n=1):
    old = old.replace("\n", nl)
    new = new.replace("\n", nl)
    got = src.count(old)
    assert got == n, (old[:90], got, n)
    return src.replace(old, new)


# ---------------- shadow.rs
p_shadow, s, nl = load("shadow.rs")
s = rep(s, nl,
    "/// Adds `len` to `counter` if the sum stays within `most`; otherwise leaves it as it was.\n"
    "fn take_under(",
    "/// The bytes of the card's memory the texture queue leaves free for arenas\n"
    "/// of title memory by address that are not made yet: what they may come\n"
    "/// to, less what they hold on the card now ([`ARENA_CARD_BYTES`]).\n"
    "///\n"
    "/// An arena is where the title's ray-tracing structures live once its\n"
    "/// builder has written them, and what its trace dispatches read with\n"
    "/// every step of every ray ([`by_address`]). Here an arena went to the\n"
    "/// card only while what was in use with it stayed under the texture\n"
    "/// queue's line ([`crate::resource::card_copy_fits`]): the queue filled\n"
    "/// the line while the world loaded, and the arenas asked for afterwards\n"
    "/// were spilled into the PC's memory, where each node a ray reads\n"
    "/// crosses the bus. (Hand port of CoolFox's cc169377b and 424bae66d,\n"
    "/// measured there on an RTX 5070 Ti: 26 arenas, 60.7 pages turned down\n"
    "/// and 614 without a copy every frame, the card at 15,878 MB of a\n"
    "/// 14,732 MB budget, the title's trace dispatches taking 0.5-2 s of the\n"
    "/// card in some frames; with room for the arenas 28 ms of the card a\n"
    "/// frame against 76.)\n"
    "///\n"
    "/// An eighth of the budget (`VICTORY_MEMORY_ARENA_ROOM_MB` says another\n"
    "/// number; 0: none), at most [`arena_card_most`], and only while the\n"
    "/// builder may run ([`crate::pipeline::builder_allowed`]): without it\n"
    "/// there is one arena of a few pages. The prologue came to 1.2-1.5 GB of\n"
    "/// arenas, 22-26 of 64 MiB; the room is part of what the texture queue\n"
    "/// goes without, so it is no wider than the arenas have been seen to\n"
    "/// need. An arena on the card takes its room out of what is kept (the\n"
    "/// card's `used` has it in place of this), and one that goes gives it\n"
    "/// back to the ones not made yet. One spilled takes none of it: its bytes\n"
    "/// are not on the card.\n"
    "pub(crate) fn arena_room_kept() -> u64 {\n"
    "    static MOST: std::sync::OnceLock<u64> = std::sync::OnceLock::new();\n"
    "    let most = *MOST.get_or_init(|| {\n"
    "        let budget = host().and_then(|h| h.video_memory()).map_or(0, |[budget, ..]| budget);\n"
    "        let asked = std::env::var(\"VICTORY_MEMORY_ARENA_ROOM_MB\").ok().and_then(|v| v.trim().parse::<u64>().ok());\n"
    "        arena_room_asked(budget, asked, arena_card_most())\n"
    "    });\n"
    "    if most == 0 || !cards() || !crate::pipeline::builder_allowed() {\n"
    "        return 0;\n"
    "    }\n"
    "    arena_room(most, ARENA_CARD_BYTES.load(Ordering::Relaxed))\n"
    "}\n"
    "\n"
    "/// [`arena_room_kept`]'s `most` for a card's `budget` and the MiB\n"
    "/// `VICTORY_MEMORY_ARENA_ROOM_MB` gives (`asked`): those, else an eighth of\n"
    "/// the budget, and at most what may lie on the card at all (`card_most`).\n"
    "fn arena_room_asked(budget: u64, asked: Option<u64>, card_most: u64) -> u64 {\n"
    "    asked.map_or(budget / 8, |mb| mb << 20).min(card_most)\n"
    "}\n"
    "\n"
    "/// What [`arena_room_kept`] keeps for `most` bytes of arenas, `held` of\n"
    "/// them on the card now: the whole of `most` less `held`.\n"
    "fn arena_room(most: u64, held: u64) -> u64 {\n"
    "    most.saturating_sub(held)\n"
    "}\n"
    "\n"
    "/// Adds `len` to `counter` if the sum stays within `most`; otherwise leaves it as it was.\n"
    "fn take_under(")
s = rep(s, nl,
    "    // At most `arena_card_most` on the card's own memory, and while the card has room for it\n"
    "    // ([`crate::resource::card_copy_fits`]); past that the side shaders see is in the PC's memory.\n"
    "    let room = host.video_memory().is_none_or(|[budget, used, ..]| crate::resource::card_copy_fits(budget, used, len));\n",
    "    // At most `arena_card_most` on the card's own memory, and while the card has room for it\n"
    "    // ([`crate::resource::arena_fits`]: what is in use, with it, stays 256 MB short of the\n"
    "    // budget, above the texture queue's line, which keeps room for these in\n"
    "    // [`arena_room_kept`]); past that the side shaders see is in the PC's memory.\n"
    "    let room = host.video_memory().is_none_or(|[budget, used, ..]| crate::resource::arena_fits(budget, used, len));\n")
# testes (no modulo de testes do shadow.rs, se existir; senao cria)
s = rep(s, nl,
    "/// Whether `[address, address + len)` lies in one title buffer.\n"
    "pub(crate) fn in_buffer(",
    "#[cfg(all(test, windows))]\n"
    "mod arena_room_tests {\n"
    "    use super::*;\n"
    "\n"
    "    /// An eighth of the budget unless asked, and never more than may lie on the card.\n"
    "    #[test]\n"
    "    fn arena_room_asked_is_an_eighth_of_the_budget_capped_by_the_card() {\n"
    "        const MIB: u64 = 1 << 20;\n"
    "        assert_eq!(arena_room_asked(16 * 4096 * MIB, None, 4096 * MIB), 2048 * MIB);\n"
    "        assert_eq!(arena_room_asked(16 * 4096 * MIB, Some(4096), 4096 * MIB), 4096 * MIB);\n"
    "        assert_eq!(arena_room_asked(64 * 1024 * MIB, None, 4096 * MIB), 4096 * MIB);\n"
    "        assert_eq!(arena_room_asked(16 * 4096 * MIB, Some(0), 4096 * MIB), 0);\n"
    "    }\n"
    "\n"
    "    /// The room kept is what the arenas not made yet take: the most less those on the card.\n"
    "    #[test]\n"
    "    fn arena_room_is_what_the_arenas_not_made_yet_take() {\n"
    "        assert_eq!(arena_room(2048, 0), 2048);\n"
    "        assert_eq!(arena_room(2048, 1536), 512);\n"
    "        assert_eq!(arena_room(2048, 4096), 0);\n"
    "    }\n"
    "}\n"
    "\n"
    "/// Whether `[address, address + len)` lies in one title buffer.\n"
    "pub(crate) fn in_buffer(")
open(p_shadow, "w", encoding="utf-8", newline="").write(s)

# ---------------- resource.rs
p_res, s, nl = load("resource.rs")
s = rep(s, nl,
    "#[cfg(any(windows, test))]\n"
    "const REAL_MARGIN: u64 = 256 << 20;\n",
    "#[cfg(any(windows, test))]\n"
    "const REAL_MARGIN: u64 = 256 << 20;\n"
    "\n"
    "/// Whether an arena of title memory by address of `len` bytes has room on\n"
    "/// the card ([`crate::shadow::by_address`]): what is in use, with the arena,\n"
    "/// stays [`REAL_MARGIN`] short of the budget. It asked for the texture\n"
    "/// queue's line before ([`card_copy_fits`]) and the queue filled the line\n"
    "/// first; the queue now keeps room for the arenas not made yet\n"
    "/// ([`crate::shadow::arena_room_kept`]). (CoolFox's 424bae66d.)\n"
    "#[cfg(any(windows, test))]\n"
    "pub(crate) fn arena_fits(budget: u64, used: u64, len: u64) -> bool {\n"
    "    used.saturating_add(len).saturating_add(REAL_MARGIN) <= budget\n"
    "}\n")
s = rep(s, nl,
    "            let credited = used.saturating_sub(crate::pool::texture_room())\n"
    "                + crate::shadow::card_room_kept()\n"
    "                + targets_room_kept(memory)\n"
    "                < line;",
    "            let credited = used.saturating_sub(crate::pool::texture_room())\n"
    "                + crate::shadow::card_room_kept()\n"
    "                + crate::shadow::arena_room_kept()\n"
    "                + targets_room_kept(memory)\n"
    "                < line;")
s = rep(s, nl,
    "        used.saturating_sub(free_blocks) + crate::shadow::card_room_kept() + targets_room_kept(memory)",
    "        used.saturating_sub(free_blocks)\n"
    "            + crate::shadow::card_room_kept()\n"
    "            + crate::shadow::arena_room_kept()\n"
    "            + targets_room_kept(memory)", 2)
s = rep(s, nl,
    "            let used = used.saturating_sub(crate::pool::texture_room())\n"
    "                + crate::shadow::card_room_kept()\n"
    "                + targets_room_kept(memory);\n"
    "            let line = room_line(budget).saturating_sub(face_headroom_bytes());",
    "            let used = used.saturating_sub(crate::pool::texture_room())\n"
    "                + crate::shadow::card_room_kept()\n"
    "                + crate::shadow::arena_room_kept()\n"
    "                + targets_room_kept(memory);\n"
    "            let line = room_line(budget).saturating_sub(face_headroom_bytes());")
s = rep(s, nl,
    "    fn room_line_follows_the_budget() {",
    "    /// An arena has room while what is in use, with it, leaves the margin\n"
    "    /// under the budget: an arena more than that has none.\n"
    "    #[test]\n"
    "    fn no_room_for_an_arena_within_the_margin_of_the_card_s_budget() {\n"
    "        const MIB: u64 = 1 << 20;\n"
    "        let (budget, arena) = (16_384 * MIB, 64 * MIB);\n"
    "        assert!(arena_fits(budget, budget - REAL_MARGIN - arena, arena));\n"
    "        assert!(!arena_fits(budget, budget - REAL_MARGIN - arena + 1, arena));\n"
    "        assert!(!arena_fits(budget, budget, arena));\n"
    "    }\n"
    "\n"
    "    #[test]\n"
    "    fn room_line_follows_the_budget() {")
open(p_res, "w", encoding="utf-8", newline="").write(s)
print("porte aplicado: shadow.rs (arena_room_kept, arena_fits em by_address, testes) e resource.rs (arena_fits, 4 somas, teste)")
