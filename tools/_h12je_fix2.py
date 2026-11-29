path = r"D:\VIctoryWorkspace\wt-coolfox-texture-room\crates\victory-gpu\src\draw.rs"
src = open(path, encoding="utf-8", newline="").read()
nl = "\r\n" if "\r\n" in src else "\n"
def rep(old, new):
    global src
    assert src.count(old) == 1, (old[:90], src.count(old))
    src = src.replace(old, new)

# 1) contador de recusas por falta de sala
rep(nl.join([
"/// Host copies made while the card had no room for new ones because a block",
"/// the pool holds had a free range for them, since the start.",
"pub(crate) static HEAP_TEXTURES_FREE_RANGE: AtomicU64 = AtomicU64::new(0);",
]), nl.join([
"/// Host copies made while the card had no room for new ones because a block",
"/// the pool holds had a free range for them, since the start.",
"pub(crate) static HEAP_TEXTURES_FREE_RANGE: AtomicU64 = AtomicU64::new(0);",
"",
"/// Host copies the pass asked for with the card without room for a block and",
"/// that no block the pool holds had a free range for (declined, the slot",
"/// waits), since the start.",
"pub(crate) static HEAP_TEXTURES_DECLINED: AtomicU64 = AtomicU64::new(0);",
]))

# 2) o intento segue a decisao de sala do passe
rep(nl.join([
"        let only_free = sync.is_none().then(crate::resource::OnlyFree::new);",
"        let began = std::time::Instant::now();",
]), nl.join([
"        let only_free = sync.is_none().then(crate::resource::OnlyFree::new);",
"        if let Some(ask) = &only_free {",
"            ask.set(!room);",
"        }",
"        let began = std::time::Instant::now();",
]))
rep(nl.join([
"            if room && since_asked >= 32 << 20 {",
"                since_asked = 0;",
"                room = crate::resource::room(crate::host::host().and_then(|h| h.video_memory()));",
"            }",
]), nl.join([
"            if room && since_asked >= 32 << 20 {",
"                since_asked = 0;",
"                room = crate::resource::room(crate::host::host().and_then(|h| h.video_memory()));",
"                if let Some(ask) = &only_free {",
"                    ask.set(!room);",
"                }",
"            }",
]))

# 3) o portao: criar agora, antes de qualquer gravac,a'o
rep(nl.join([
"                // And without room for a block of its own, a texture that a block",
"                // the pool holds has a free range for is made all the same: that",
"                // takes no memory that was not taken (the cut itself decides; one",
"                // that does not fit after all is declined below and waits). The",
"                // host's copy may lie a little past the title's bytes (alignment).",
"                let in_a_free_range = !has_its_texture",
"                    && only_free.is_some()",
"                    && crate::pool::free_fits(size.saturating_add(64 << 10));",
"                if !has_its_texture && !in_a_free_range {",
"                    refused += 1;",
]), nl.join([
"                // And without room for a block of its own, a texture that a block",
"                // the pool holds has a free range for is made all the same: that",
"                // takes no memory that was not taken. Its host copy is made here,",
"                // before anything is recorded for the slot (`Self::prime_host_texture`):",
"                // one that does not fit after all is declined there and waits as the",
"                // others do. (The host's copy may lie a little past the title's bytes.)",
"                let cut_free = !has_its_texture",
"                    && only_free.is_some()",
"                    && crate::pool::free_fits(size.saturating_add(64 << 10))",
"                    && Self::prime_host_texture(heap, index);",
"                let declined = crate::resource::declined_for_room();",
"                if declined {",
"                    let n = HEAP_TEXTURES_DECLINED.fetch_add(1, Ordering::Relaxed) + 1;",
"                    if n == 1 || n.is_multiple_of(1000) {",
"                        tracing::info!(",
"                            so_far = n,",
"                            slot = index,",
"                            bytes = size,",
"                            \"no block the pool holds has a free range for a texture, and the card has no room for another: it waits\"",
"                        );",
"                    }",
"                }",
"                if !has_its_texture && !cut_free {",
"                    refused += 1;",
]))
open(path, "w", encoding="utf-8", newline="").write(src)
print("draw.rs: intento segue a sala; portao cria antes de gravar")
