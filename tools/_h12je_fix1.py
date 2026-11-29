path = r"D:\VIctoryWorkspace\wt-coolfox-texture-room\crates\victory-gpu\src\resource.rs"
src = open(path, encoding="utf-8", newline="").read()
nl = "\r\n" if "\r\n" in src else "\n"
def rep(old, new):
    global src
    assert src.count(old) == 1, (old[:90], src.count(old))
    src = src.replace(old, new)

# 1) o guardiao: o passe diz se ha' sala; hosted so' espia o sinal
rep(nl.join([
"/// While it lives, a host texture the thread makes is cut only from a block",
"/// the pool holds when the card has no room for another ([`room_lately`]):",
"/// one that would take a block of its own is declined ([`declined_for_room`]),",
"/// not refused for good. The pass that brings textures picked by index up to",
"/// date asks so (`crate::draw`): a piece of a block already made takes no",
"/// memory that was not taken, and with the card full it refused every",
"/// texture that had no host copy while the pool stood part empty (run",
"/// 20261128-235259: 10,987 slots waiting, 2,968 passes that made none for",
"/// lack of room, 6,144 MB in blocks for 2,608 MB of textures).",
"#[cfg(windows)]",
"pub(crate) struct OnlyFree;",
"",
"#[cfg(windows)]",
"impl OnlyFree {",
"    #[cfg(windows)]",
"    pub(crate) fn new() -> Self {",
"        ONLY_FREE.with(|on| on.set(true));",
"        Self",
"    }",
"}",
]), nl.join([
"/// While it lives, host textures the thread makes are cut only from blocks",
"/// the pool holds whenever it says the card has no room for another",
"/// ([`OnlyFree::set`]): one that would take a block of its own is declined",
"/// ([`declined_for_room`]), not refused for good. The pass that brings",
"/// textures picked by index up to date asks so (`crate::draw`): a piece of a",
"/// block already made takes no memory that was not taken, and with the card",
"/// full it refused every texture that had no host copy while the pool stood",
"/// part empty (run 20261128-235259: 10,987 slots waiting, 2,968 passes that",
"/// made none for lack of room, 6,144 MB in blocks for 2,608 MB of textures).",
"/// It says so by its own asking of the card at the time ([`room`]), not by",
"/// [`room_lately`]: that is asked of many textures a frame and answers for",
"/// a tenth of a second, in which the pool grew 1.4 GB on a card without room",
"/// (run 20261129-003421, 6,144 MB in blocks before, 7,616 MB after).",
"#[cfg(windows)]",
"pub(crate) struct OnlyFree;",
"",
"#[cfg(windows)]",
"impl OnlyFree {",
"    #[cfg(windows)]",
"    pub(crate) fn new() -> Self {",
"        Self",
"    }",
"",
"    /// Whether from now on the card has no room for a block (the textures",
"    /// are cut only from blocks the pool holds) or has (as before).",
"    #[cfg(windows)]",
"    pub(crate) fn set(&self, no_room: bool) {",
"        ONLY_FREE.with(|on| on.set(no_room));",
"    }",
"}",
]))
rep(nl.join([
"/// Whether a host texture asked for since the last asking was declined for",
"/// want of room ([`OnlyFree`]); asked, it is forgotten.",
"#[cfg(windows)]",
"pub(crate) fn declined_for_room() -> bool {",
"    DECLINED.with(|declined| declined.replace(false))",
"}",
]), nl.join([
"/// Whether a host texture asked for since the last asking was declined for",
"/// want of room ([`OnlyFree`]); asked by the pass, it is forgotten.",
"#[cfg(windows)]",
"pub(crate) fn declined_for_room() -> bool {",
"    DECLINED.with(|declined| declined.replace(false))",
"}",
"",
"/// [`declined_for_room`] without forgetting it: a host copy that is not made",
"/// because the card had no room is not one the host refuses for good.",
"#[cfg(windows)]",
"fn declined() -> bool {",
"    DECLINED.with(|declined| declined.get())",
"}",
]))
rep(nl.join([
"            // Declined for want of room this time ([`declined_for_room`]): it is",
"            // asked for again when something uses the texture.",
"            if !declined_for_room() {",
"                r.host.refused.store(true, Relaxed);",
"            }",
]), nl.join([
"            // Declined for want of room this time ([`declined`]): it is asked for",
"            // again when something uses the texture.",
"            if !declined() {",
"                r.host.refused.store(true, Relaxed);",
"            }",
]))
# 2) host_texture_as: a decisao e' a do passe, sem o cache de room_lately
rep(nl.join([
"    // A texture the title fills, whose every subresource is uploaded before",
"    // anything reads it: cut from a block (what the piece held before shows",
"    // in no texel). Asked while the card has no room for a block",
"    // ([`OnlyFree`]): only from a block the pool holds, and one that would",
"    // take a block of its own is declined ([`declined_for_room`]).",
]), nl.join([
"    // A texture the title fills, whose every subresource is uploaded before",
"    // anything reads it: cut from a block (what the piece held before shows",
"    // in no texel). Asked while the pass has no room for a block ([`OnlyFree`]):",
"    // only from a block the pool holds, and one that would take a block of its",
"    // own is declined ([`declined_for_room`]).",
]))
rep(nl.join([
"        let only_free = ONLY_FREE.with(|on| on.get());",
"        let grow = !only_free || room_lately();",
]), nl.join([
"        let only_free = ONLY_FREE.with(|on| on.get());",
"        let grow = !only_free;",
]))
rep(nl.join([
"        if only_free && !grow {",
"            DECLINED.with(|declined| declined.set(true));",
"            return None;",
"        }",
]), nl.join([
"        if only_free {",
"            DECLINED.with(|declined| declined.set(true));",
"            return None;",
"        }",
]))
# 3) teste: o guardiao nasce desligado e segue o passe
rep(nl.join([
"        assert!(!ONLY_FREE.with(|on| on.get()));",
"        assert!(!declined_for_room());",
"        let guard = OnlyFree::new();",
"        assert!(ONLY_FREE.with(|on| on.get()));",
"        DECLINED.with(|declined| declined.set(true));",
"        assert!(declined_for_room());",
"        assert!(!declined_for_room());",
"        drop(guard);",
"        assert!(!ONLY_FREE.with(|on| on.get()));",
]), nl.join([
"        assert!(!ONLY_FREE.with(|on| on.get()));",
"        assert!(!declined_for_room());",
"        let guard = OnlyFree::new();",
"        assert!(!ONLY_FREE.with(|on| on.get()), \"made, it says nothing until the pass asks\");",
"        guard.set(true);",
"        assert!(ONLY_FREE.with(|on| on.get()));",
"        guard.set(false);",
"        assert!(!ONLY_FREE.with(|on| on.get()));",
"        guard.set(true);",
"        DECLINED.with(|declined| declined.set(true));",
"        assert!(declined());",
"        assert!(declined_for_room());",
"        assert!(!declined_for_room());",
"        drop(guard);",
"        assert!(!ONLY_FREE.with(|on| on.get()));",
]))
open(path, "w", encoding="utf-8", newline="").write(src)
print("resource.rs: intento exato (set), hosted espia, sem room_lately")
