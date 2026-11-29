path = r"D:\VIctoryWorkspace\wt-coolfox-texture-room\crates\victory-gpu\src\draw.rs"
src = open(path, encoding="utf-8", newline="").read()
nl = "\r\n" if "\r\n" in src else "\n"
def rep(old, new):
    global src
    assert src.count(old) == 1, (old[:90], src.count(old))
    src = src.replace(old, new)

# 1) contador novo ao lado dos outros
rep(nl.join([
"/// Uploads of textures already on the card made while it had no room for",
"/// new ones, since the start.",
"pub(crate) static HEAP_TEXTURES_REUPLOADED_FULL: AtomicU64 = AtomicU64::new(0);",
]), nl.join([
"/// Uploads of textures already on the card made while it had no room for",
"/// new ones, since the start.",
"pub(crate) static HEAP_TEXTURES_REUPLOADED_FULL: AtomicU64 = AtomicU64::new(0);",
"",
"/// Host copies made while the card had no room for new ones because a block",
"/// the pool holds had a free range for them, since the start.",
"pub(crate) static HEAP_TEXTURES_FREE_RANGE: AtomicU64 = AtomicU64::new(0);",
]))

# 2) o intento do passe e o inicio do laco
rep(nl.join([
"        let began = std::time::Instant::now();",
"        if sync.is_none() {",
"            BAKE_SERVED.store(0, Ordering::Relaxed);",
"        }",
"        let mut served = true;",
"        for (index, write) in due {",
"            if SPENT.load(Ordering::Relaxed) >= effective_bytes_at_most || began.elapsed() > span {",
]), nl.join([
"        // While the card has no room for a block of texture memory, a host",
"        // copy is cut only from a block the pool holds (`crate::resource::OnlyFree`):",
"        // it takes no memory that was not taken. One that would take a block",
"        // of its own is declined, and waits as before. A bake samples its",
"        // inputs at once and goes on as it did.",
"        let only_free = sync.is_none().then(crate::resource::OnlyFree::new);",
"        let began = std::time::Instant::now();",
"        if sync.is_none() {",
"            BAKE_SERVED.store(0, Ordering::Relaxed);",
"        }",
"        let mut served = true;",
"        for (index, write) in due {",
"            // A host copy declined for want of room: the slot stays due and is",
"            // looked at again later, as when its upload could not be staged.",
"            macro_rules! declined_for_room {",
"                () => {",
"                    if crate::resource::declined_for_room() {",
"                        refused += 1;",
"                        host.texture_slot_held(index, write, frame + most);",
"                        if refused > 1024 {",
"                            break;",
"                        }",
"                        continue;",
"                    }",
"                };",
"            }",
"            // (What was asked of another slot before is not this slot's.)",
"            let _ = crate::resource::declined_for_room();",
"            if SPENT.load(Ordering::Relaxed) >= effective_bytes_at_most || began.elapsed() > span {",
]))

# 3) o tamanho da textura vista, para perguntar se cabe
rep(nl.join([
"            let mut partly = None;",
"            let mut there = None;",
"            if let Some(View::Placed(false, resource, desc)) = heap.handle(index).and_then(crate::descriptor::view) {",
"                let address = u64::from(desc[10]) | u64::from(desc[11]) << 32;",
"                let first = crate::resource::first_mip(&desc);",
"                let len = crate::resource::placed_bytes_from(&resource, first).unwrap_or(1);",
"                let mapped = crate::texture::mapped_bytes(address as *const u8, len as usize);",
]), nl.join([
"            let mut partly = None;",
"            let mut there = None;",
"            // The bytes of the placed texture the slot views (the most: a view of",
"            // a texture object), to ask whether a block the pool holds has a",
"            // free range for it.",
"            let mut size = u64::MAX;",
"            if let Some(View::Placed(false, resource, desc)) = heap.handle(index).and_then(crate::descriptor::view) {",
"                let address = u64::from(desc[10]) | u64::from(desc[11]) << 32;",
"                let first = crate::resource::first_mip(&desc);",
"                let len = crate::resource::placed_bytes_from(&resource, first).unwrap_or(1);",
"                size = len;",
"                let mapped = crate::texture::mapped_bytes(address as *const u8, len as usize);",
]))

# 4) o portao de sala
rep(nl.join([
"            if !room {",
"                let has_its_texture = reupload_when_full()",
"                    && heap.handle(index).is_some_and(|handle| host.texture_slot_made_from(index, handle));",
"                if !has_its_texture {",
"                    refused += 1;",
]), nl.join([
"            if !room {",
"                let has_its_texture = reupload_when_full()",
"                    && heap.handle(index).is_some_and(|handle| host.texture_slot_made_from(index, handle));",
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
]))
rep(nl.join([
"                    continue;",
"                }",
"                let n = HEAP_TEXTURES_REUPLOADED_FULL.fetch_add(1, Ordering::Relaxed) + 1;",
"                if n == 1 || n.is_multiple_of(500) {",
"                    tracing::info!(",
"                        so_far = n,",
"                        slot = index,",
"                        \"a texture already on the card is brought up to date although the card has no room for new ones\"",
"                    );",
"                }",
"            }",
]), nl.join([
"                    continue;",
"                }",
"                if has_its_texture {",
"                    let n = HEAP_TEXTURES_REUPLOADED_FULL.fetch_add(1, Ordering::Relaxed) + 1;",
"                    if n == 1 || n.is_multiple_of(500) {",
"                        tracing::info!(",
"                            so_far = n,",
"                            slot = index,",
"                            \"a texture already on the card is brought up to date although the card has no room for new ones\"",
"                        );",
"                    }",
"                } else {",
"                    let n = HEAP_TEXTURES_FREE_RANGE.fetch_add(1, Ordering::Relaxed) + 1;",
"                    if n == 1 || n.is_multiple_of(1000) {",
"                        tracing::info!(",
"                            so_far = n,",
"                            slot = index,",
"                            bytes = size,",
"                            \"a texture is cut from a free range of a block the pool holds although the card has no room for new ones\"",
"                        );",
"                    }",
"                }",
"            }",
]))

# 5) recusa dentro do mirror ou ao pedir a copia
rep(nl.join([
"                (view, None)",
"            };",
"            let at_once = || {",
]), nl.join([
"                (view, None)",
"            };",
"            declined_for_room!();",
"            let at_once = || {",
]))
rep(nl.join([
"            let texture = crate::resource::host_resource(resource);",
"            if crate::residency::upload_refused() {",
"                served = false;",
"                break;",
"            }",
"            let title_fills = texture.is_some_and(crate::texture::title_written);",
]), nl.join([
"            let texture = crate::resource::host_resource(resource);",
"            declined_for_room!();",
"            if crate::residency::upload_refused() {",
"                served = false;",
"                break;",
"            }",
"            let title_fills = texture.is_some_and(crate::texture::title_written);",
]))
open(path, "w", encoding="utf-8", newline="").write(src)
print("draw.rs: intento, portao com intervalo livre, recusa deixa o slot vencido")
