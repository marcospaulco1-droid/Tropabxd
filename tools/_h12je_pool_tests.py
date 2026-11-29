path = r"D:\VIctoryWorkspace\wt-coolfox-texture-room\crates\victory-gpu\src\pool.rs"
src = open(path, encoding="utf-8", newline="").read()
nl = "\r\n" if "\r\n" in src else "\n"
def rep(old, new):
    global src
    assert src.count(old) == 1, (old[:90], src.count(old))
    src = src.replace(old, new)

# 1) a pergunta vira metodo do Pool
rep(nl.join([
"pub(crate) fn free_fits(len: u64) -> bool {",
"    const ALIGN: u64 = 64 << 10;",
"    let ripe = Ripe::now();",
"    lock(&TEXTURES).blocks.iter().flatten().any(|block| ripe.is(block) && block.free.fits(len, ALIGN))",
"}",
]), nl.join([
"pub(crate) fn free_fits(len: u64) -> bool {",
"    lock(&TEXTURES).free_fits(len, 64 << 10, Ripe::now())",
"}",
]))
rep(nl.join([
"    fn blocks(&self) -> usize {",
"        self.blocks.iter().flatten().count()",
]), nl.join([
"    /// Whether [`Self::take_ripe`] would cut `len` bytes at a multiple of",
"    /// `align` from a block the pool holds, of the ripe ones: no block would",
"    /// be made for it (it does not cut it).",
"    fn free_fits(&self, len: u64, align: u64, ripe: Ripe) -> bool {",
"        self.blocks.iter().flatten().any(|block| ripe.is(block) && block.free.fits(len, align))",
"    }",
"",
"    fn blocks(&self) -> usize {",
"        self.blocks.iter().flatten().count()",
]))

# 2) testes
rep(nl.join([
"    #[test]",
"    fn empty_blocks_stay_while_the_card_has_room() {",
]), r'''    /// A piece fits where `take` would cut it, and nowhere else: not past the
    /// end of the free range, and not without what the alignment skips.
    #[test]
    fn a_range_fits_what_take_would_cut_and_no_more() {
        const K: u64 = 1024;
        let mut r = Ranges::new(1024 * K);
        assert!(r.fits(1024 * K, 64 * K));
        assert!(!r.fits(1024 * K + 1, 64 * K));
        assert_eq!(r.take(256 * K, 64 * K), Some(0));
        assert!(r.fits(768 * K, 64 * K));
        assert!(!r.fits(768 * K + 1, 64 * K));
        // A free range from 100 KiB: at a multiple of 64 KiB a piece starts
        // at 128 KiB, so 896 KiB is the most that fits, not 924.
        let mut r = Ranges::new(1024 * K);
        assert_eq!(r.take(100 * K, 4 * K), Some(0));
        assert!(r.fits(896 * K, 64 * K));
        assert!(!r.fits(896 * K + 1, 64 * K));
        assert!(r.fits(924 * K, 4 * K));
        // In two ranges, the larger one alone (not their sum).
        let mut r = Ranges::new(1024 * K);
        assert_eq!(r.take(4 * K, 4 * K), Some(0));
        assert_eq!(r.take(300 * K, 4 * K), Some(300 * K));
        assert!(r.fits(296 * K, 4 * K));
        assert!(!r.fits(297 * K, 4 * K));
    }

    /// With no block to make, a piece is cut only from a block the pool
    /// holds, of the ripe ones, and the question says so beforehand.
    #[test]
    fn with_no_block_to_make_a_piece_comes_only_from_what_the_pool_holds() {
        let mut pool: Pool<u32> = Pool::new(SPARE);
        let none = || None;
        // Nothing held, nothing to make: nothing, and nothing fits.
        assert!(pool.take(4096, 4096, 0, none).is_none());
        assert!(!pool.free_fits(4096, 4096, Ripe::ALL));
        let (piece, _, _) = pool.take(1024 * 1024, 65536, 0, || Some(1)).unwrap();
        assert!(pool.free_fits(1024 * 1024, 65536, Ripe::ALL));
        // The rest of that block, with nothing to make.
        let (rest, _, again) = pool.take(BLOCK - 1024 * 1024, 65536, 0, none).unwrap();
        assert_eq!((rest.block, again), (piece.block, false));
        // Full: not a byte more, and the question says so.
        assert!(!pool.free_fits(1, 65536, Ripe::ALL));
        assert!(pool.take(1, 65536, 0, none).is_none());
        // Given back and rested, it fits again.
        pool.give(rest, 10);
        assert!(!pool.free_fits(65536, 65536, Ripe::ALL));
        let (again, _, _) = pool.take(BLOCK - 1024 * 1024, 65536, 10 + REST, none).unwrap();
        assert_eq!((again.block, again.start, again.len), (rest.block, rest.start, rest.len));
        // A block made at a submission that has not finished is not asked of
        // until it has (a block every submission begun before its making has
        // left behind).
        let unripe = Ripe { started: 7, finished: 0, ahead: 0 };
        let (late, _, _) = pool.take_ripe(1024 * 1024, 65536, 10 + REST, unripe, || Some(2)).unwrap();
        assert_ne!(late.block, piece.block);
        let asking = |finished| pool.free_fits(1024 * 1024, 65536, Ripe { started: 0, finished, ahead: 1 });
        assert!(!asking(6));
        assert!(asking(7));
    }

    #[test]
    fn empty_blocks_stay_while_the_card_has_room() {'''.replace("\n", nl))
open(path, "w", encoding="utf-8", newline="").write(src)
print("pool.rs: free_fits como metodo do Pool + 2 testes")
