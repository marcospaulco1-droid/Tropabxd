//! Decoded requests kept on disk (`VICTORY_DSTORAGE_CACHE=all|bcpack`).
//!
//! On the console a decompression unit inflates zlib and unpacks BCPack as
//! the data streams in; here the workers do it on the CPU. In a heavy stretch
//! of the world that was about three of twelve logical processors (run of
//! 29/11: BCPack ~1.6, zlib ~1.7), with a request's wait from submit to status
//! at ~0.5 s. The title's files do not change while it runs, so a request's
//! output is a function of where it reads and how it decodes: the first time
//! it is decoded as usual and its output appended to a pack file in the cache
//! folder; afterwards it is read back from there, and neither the file read
//! nor the decoding happens.
//!
//! - Key: BLAKE3 of the file's identity (the title's path, the host file's
//!   length and last write), the offset, the three sizes and the decode
//!   options. A memory source is keyed by its bytes.
//! - Each entry carries a BLAKE3 sum of its bytes, checked at every read; an
//!   entry that does not match is dropped and its request decoded as usual.
//! - `VICTORY_DSTORAGE_CACHE=bcpack` keeps only requests with BCPack (little
//!   disk: BCPack is ~6 % of the bytes and about half of the decoding time);
//!   `all` keeps every compressed request.
//! - `VICTORY_DSTORAGE_CACHE_GB` caps the pack file (default 150): past it
//!   nothing new is stored, and what is there keeps being read.
//! - `VICTORY_DSTORAGE_CACHE_VERIFY=1`: every hit is decoded as well and
//!   compared with what the pack holds (a test of the cache, not a mode to
//!   play in: it saves nothing).
//! - Writing is a thread of its own with a bounded queue
//!   (`VICTORY_DSTORAGE_CACHE_QUEUE_MB`, default 256): a worker never waits
//!   for the disk to store; when the queue is full the entry is not stored.
//!
//! What it holds is derived game data: it lives in the cache folder only
//! (`VICTORY_CACHE_DIR`, `<cache>\dstorage`), never in the repository.

use std::cell::RefCell;
use std::collections::HashMap;
use std::fs::{File, OpenOptions};
use std::io::{Read, Seek, SeekFrom, Write};
use std::os::windows::fs::FileExt;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering::Relaxed};
use std::sync::mpsc::{Receiver, SyncSender, TrySendError, sync_channel};
use std::sync::{Arc, OnceLock, RwLock};

use super::{HRESULT, INVALID_DATA};

const PACK_MAGIC: &[u8; 8] = b"VDSPACK1";
const INDEX_MAGIC: &[u8; 8] = b"VDSIDX01";
/// key 16, offset 8, length 4, sum 8.
const RECORD: usize = 36;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Mode {
    Bcpack,
    All,
}

#[derive(Clone, Copy, Debug)]
pub(super) struct Entry {
    offset: u64,
    len: u32,
    sum: u64,
}

impl Entry {
    pub(super) fn len(&self) -> usize {
        self.len as usize
    }
}

struct Job {
    key: u128,
    bytes: Vec<u8>,
}

#[derive(Default)]
struct Counters {
    hits: AtomicU64,
    hit_bytes: AtomicU64,
    hit_ns: AtomicU64,
    misses: AtomicU64,
    stored: AtomicU64,
    stored_bytes: AtomicU64,
    skipped: AtomicU64,
    bad: AtomicU64,
    checked: AtomicU64,
    differed: AtomicU64,
}

/// What the workers and the writer thread share.
struct State {
    index: RwLock<HashMap<u128, Entry>>,
    /// Bytes handed to the writer and not yet taken by it.
    queued: AtomicU64,
    /// The pack's length, and its cap.
    size: AtomicU64,
    limit: u64,
    full: AtomicBool,
    counters: Counters,
}

pub(super) struct Cache {
    mode: Mode,
    verify: bool,
    /// The pack. Each reading thread opens a handle of its own
    /// ([`Cache::read`]): the host does the reads of one synchronous handle
    /// one after the other, and twelve workers through one handle stood in
    /// line for it (first run in the title: 2.7 ms a hit, ten workers busy
    /// reading). The writer thread has its own handle too.
    pack_path: PathBuf,
    /// Which cache a thread's handle belongs to (tests open several).
    instance: u64,
    sender: SyncSender<Job>,
    queue_most: u64,
    state: Arc<State>,
}

/// `FILE_FLAG_RANDOM_ACCESS`: the pack is read here and there, not in order.
const RANDOM_ACCESS: u32 = 0x1000_0000;

/// Numbers [`Cache::instance`].
static INSTANCES: AtomicU64 = AtomicU64::new(1);

/// The cache, if `VICTORY_DSTORAGE_CACHE` asks for one and its files open.
pub(super) fn get() -> Option<&'static Cache> {
    static CACHE: OnceLock<Option<Cache>> = OnceLock::new();
    CACHE
        .get_or_init(|| {
            let mode = match std::env::var("VICTORY_DSTORAGE_CACHE").as_deref() {
                Ok("all" | "1") => Mode::All,
                Ok("bcpack") => Mode::Bcpack,
                _ => return None,
            };
            let number = |name: &str, default: u64| {
                std::env::var(name).ok().and_then(|v| v.trim().parse::<u64>().ok()).unwrap_or(default)
            };
            let limit = number("VICTORY_DSTORAGE_CACHE_GB", 150).max(1) << 30;
            let queue_most = number("VICTORY_DSTORAGE_CACHE_QUEUE_MB", 256).max(16) << 20;
            let verify = std::env::var_os("VICTORY_DSTORAGE_CACHE_VERIFY").is_some_and(|v| v == "1");
            let Some(dir) = folder() else {
                tracing::warn!("dstorage cache: no cache folder (VICTORY_CACHE_DIR, LOCALAPPDATA); off");
                return None;
            };
            let started = std::time::Instant::now();
            match Cache::open(&dir, mode, limit, queue_most, verify) {
                Ok(cache) => {
                    tracing::info!(
                        folder = %dir.display(),
                        ?mode,
                        entries = cache.entries(),
                        pack_gb = format_args!("{:.2}", cache.state.size.load(Relaxed) as f64 / (1u64 << 30) as f64),
                        limit_gb = limit >> 30,
                        verify,
                        load_ms = started.elapsed().as_millis() as u64,
                        "dstorage cache: on (VICTORY_DSTORAGE_CACHE)"
                    );
                    Some(cache)
                }
                Err(error) => {
                    tracing::warn!(folder = %dir.display(), %error, "dstorage cache: cannot open its files; off");
                    None
                }
            }
        })
        .as_ref()
}

fn folder() -> Option<PathBuf> {
    let base = std::env::var_os("VICTORY_CACHE_DIR")
        .filter(|v| !v.is_empty())
        .map(PathBuf::from)
        .or_else(|| std::env::var_os("LOCALAPPDATA").map(|l| PathBuf::from(l).join("victory").join("cache")))?;
    Some(base.join("dstorage"))
}

fn sum_of(bytes: &[u8]) -> u64 {
    u64::from_le_bytes(blake3::hash(bytes).as_bytes()[..8].try_into().unwrap_or_default())
}

impl Cache {
    fn open(dir: &Path, mode: Mode, limit: u64, queue_most: u64, verify: bool) -> std::io::Result<Cache> {
        std::fs::create_dir_all(dir)?;
        let pack_path = dir.join("pack.bin");
        let index_path = dir.join("index.bin");
        let mut pack_w = OpenOptions::new().read(true).write(true).create(true).truncate(false).open(&pack_path)?;
        let mut index_w = OpenOptions::new().read(true).write(true).create(true).truncate(false).open(&index_path)?;
        let has = |file: &mut File, magic: &[u8; 8]| -> std::io::Result<bool> {
            let mut head = [0u8; 8];
            file.seek(SeekFrom::Start(0))?;
            Ok(file.read_exact(&mut head).is_ok() && &head == magic)
        };
        if !has(&mut pack_w, PACK_MAGIC)? || !has(&mut index_w, INDEX_MAGIC)? {
            // New, or not ours: begin again.
            pack_w.set_len(0)?;
            index_w.set_len(0)?;
            pack_w.seek(SeekFrom::Start(0))?;
            index_w.seek(SeekFrom::Start(0))?;
            pack_w.write_all(PACK_MAGIC)?;
            index_w.write_all(INDEX_MAGIC)?;
        }
        let pack_len = pack_w.metadata()?.len();
        let mut raw = Vec::new();
        index_w.seek(SeekFrom::Start(0))?;
        index_w.read_to_end(&mut raw)?;
        let records = raw.len().saturating_sub(8) / RECORD;
        let mut index = HashMap::with_capacity(records + 1024);
        for record in raw[8..8 + records * RECORD].chunks_exact(RECORD) {
            let key = u128::from_le_bytes(record[0..16].try_into().unwrap_or_default());
            let offset = u64::from_le_bytes(record[16..24].try_into().unwrap_or_default());
            let len = u32::from_le_bytes(record[24..28].try_into().unwrap_or_default());
            let sum = u64::from_le_bytes(record[28..36].try_into().unwrap_or_default());
            // A record whose bytes did not all reach the pack (the process ended
            // while writing) is left out.
            if len > 0 && offset >= 8 && offset + u64::from(len) <= pack_len {
                index.insert(key, Entry { offset, len, sum });
            }
        }
        // A record cut short at the end of the index file goes.
        let whole = (8 + records * RECORD) as u64;
        if whole != raw.len() as u64 {
            index_w.set_len(whole)?;
        }
        index_w.seek(SeekFrom::End(0))?;
        pack_w.seek(SeekFrom::End(0))?;
        let state = Arc::new(State {
            index: RwLock::new(index),
            queued: AtomicU64::new(0),
            size: AtomicU64::new(pack_len),
            limit,
            full: AtomicBool::new(pack_len >= limit),
            counters: Counters::default(),
        });
        let (sender, receiver) = sync_channel::<Job>(4096);
        let shared = Arc::clone(&state);
        std::thread::Builder::new()
            .name("dstorage-cache-writer".into())
            .spawn(move || writer(receiver, pack_w, index_w, pack_len, shared))?;
        let instance = INSTANCES.fetch_add(1, Relaxed);
        Ok(Cache { mode, verify, pack_path, instance, sender, queue_most, state })
    }

    /// Runs `with` on this thread's read handle of the pack, opening it the
    /// first time; `None` if it cannot be opened.
    fn with_handle<R>(&self, with: impl FnOnce(&File) -> R) -> Option<R> {
        use std::os::windows::fs::OpenOptionsExt;
        thread_local! {
            static HANDLE: RefCell<Option<(u64, File)>> = const { RefCell::new(None) };
        }
        HANDLE.with_borrow_mut(|handle| {
            if handle.as_ref().is_none_or(|(instance, _)| *instance != self.instance) {
                let file = OpenOptions::new().read(true).custom_flags(RANDOM_ACCESS).open(&self.pack_path).ok()?;
                *handle = Some((self.instance, file));
            }
            handle.as_ref().map(|(_, file)| with(file))
        })
    }

    fn entries(&self) -> usize {
        self.state.index.read().map(|i| i.len()).unwrap_or(0)
    }

    /// Whether requests decoded this way are kept.
    pub(super) fn wants(&self, bcpack: bool) -> bool {
        bcpack || self.mode == Mode::All
    }

    pub(super) fn verify(&self) -> bool {
        self.verify
    }

    pub(super) fn lookup(&self, key: u128) -> Option<Entry> {
        let found = self.state.index.read().ok()?.get(&key).copied();
        if found.is_none() {
            self.state.counters.misses.fetch_add(1, Relaxed);
        }
        found
    }

    /// Reads an entry into `out` (at least its length), checking its sum.
    /// Returns the length, or an error after dropping the entry.
    pub(super) fn read(&self, key: u128, entry: Entry, out: &mut [u8]) -> Result<usize, HRESULT> {
        let started = std::time::Instant::now();
        let len = entry.len as usize;
        if out.len() < len {
            return Err(self.drop_entry(key, "longer than the destination"));
        }
        thread_local! {
            static BUFFER: RefCell<Vec<u8>> = const { RefCell::new(Vec::new()) };
        }
        let ok = BUFFER.with_borrow_mut(|buffer| {
            buffer.resize(len, 0);
            let read = self.with_handle(|pack| {
                let mut done = 0;
                while done < len {
                    match pack.seek_read(&mut buffer[done..], entry.offset + done as u64) {
                        Ok(0) | Err(_) => return false,
                        Ok(n) => done += n,
                    }
                }
                true
            });
            if read != Some(true) || sum_of(buffer) != entry.sum {
                return false;
            }
            out[..len].copy_from_slice(buffer);
            true
        });
        if !ok {
            return Err(self.drop_entry(key, "unreadable or its sum differs"));
        }
        let c = &self.state.counters;
        c.hits.fetch_add(1, Relaxed);
        c.hit_bytes.fetch_add(len as u64, Relaxed);
        c.hit_ns.fetch_add(started.elapsed().as_nanos() as u64, Relaxed);
        Ok(len)
    }

    fn drop_entry(&self, key: u128, why: &str) -> HRESULT {
        if let Ok(mut index) = self.state.index.write() {
            index.remove(&key);
        }
        if self.state.counters.bad.fetch_add(1, Relaxed) < 8 {
            tracing::warn!(key = format_args!("{key:032x}"), "dstorage cache: an entry was dropped: {why}");
        }
        INVALID_DATA
    }

    /// After a request was decoded as usual: keeps its output, or with
    /// `verify` compares it with what is kept.
    pub(super) fn decoded(&self, key: u128, bytes: &[u8]) {
        let state = &self.state;
        if self.verify {
            let kept = state.index.read().ok().and_then(|i| i.get(&key).copied());
            if let Some(entry) = kept {
                let mut copy = vec![0; entry.len as usize];
                let same = self.read(key, entry, &mut copy).is_ok() && copy == bytes;
                state.counters.checked.fetch_add(1, Relaxed);
                if !same && state.counters.differed.fetch_add(1, Relaxed) < 8 {
                    tracing::warn!(
                        key = format_args!("{key:032x}"),
                        kept = entry.len,
                        decoded = bytes.len(),
                        "dstorage cache: VERIFY: a kept entry differs from the decoded request"
                    );
                }
                return;
            }
        }
        if bytes.is_empty() || bytes.len() > u32::MAX as usize || state.full.load(Relaxed) {
            state.counters.skipped.fetch_add(1, Relaxed);
            return;
        }
        let len = bytes.len() as u64;
        if state.queued.fetch_add(len, Relaxed) + len > self.queue_most {
            state.queued.fetch_sub(len, Relaxed);
            state.counters.skipped.fetch_add(1, Relaxed);
            return;
        }
        match self.sender.try_send(Job { key, bytes: bytes.to_vec() }) {
            Ok(()) => {}
            Err(TrySendError::Full(job) | TrySendError::Disconnected(job)) => {
                state.queued.fetch_sub(job.bytes.len() as u64, Relaxed);
                state.counters.skipped.fetch_add(1, Relaxed);
            }
        }
    }

    /// One line beside the storage summary, for the same window.
    pub(super) fn log(&self, secs: f64) {
        let state = &self.state;
        let c = &state.counters;
        let hits = c.hits.swap(0, Relaxed);
        let hit_bytes = c.hit_bytes.swap(0, Relaxed);
        let hit_ns = c.hit_ns.swap(0, Relaxed);
        let misses = c.misses.swap(0, Relaxed);
        let stored = c.stored.swap(0, Relaxed);
        let stored_bytes = c.stored_bytes.swap(0, Relaxed);
        let skipped = c.skipped.swap(0, Relaxed);
        let checked = c.checked.swap(0, Relaxed);
        let asked = hits + misses;
        tracing::info!(
            "dstorage cache, the last {:.1} s: {} hits of {} asked ({:.0} %), {:.1} MB read back in {:.0} worker ms; \
             {} stored ({:.1} MB), {} not stored (queue or cap); {} entries, pack {:.2} GB of {} GB{}; bad entries so far {}{} \
             (VICTORY_DSTORAGE_CACHE)",
            secs,
            hits,
            asked,
            if asked > 0 { hits as f64 * 100.0 / asked as f64 } else { 0.0 },
            hit_bytes as f64 / 1e6,
            hit_ns as f64 / 1e6,
            stored,
            stored_bytes as f64 / 1e6,
            skipped,
            self.entries(),
            state.size.load(Relaxed) as f64 / (1u64 << 30) as f64,
            state.limit >> 30,
            if state.full.load(Relaxed) { " (full)" } else { "" },
            c.bad.load(Relaxed),
            if self.verify {
                format!("; verify: {} compared, {} differed so far", checked, c.differed.load(Relaxed))
            } else {
                String::new()
            },
        );
    }
}

/// The writer thread: appends entries to the pack, then their records to the
/// index, then makes them visible to readers. Ends when the cache is dropped.
fn writer(receiver: Receiver<Job>, mut pack: File, index_file: File, mut end: u64, state: Arc<State>) {
    let mut index = std::io::BufWriter::with_capacity(64 * 1024, index_file);
    let mut warned = false;
    loop {
        let job = match receiver.try_recv() {
            Ok(job) => job,
            Err(_) => {
                // Nothing waiting: what is written so far reaches the index
                // file, so a process that ends now loses nothing stored.
                let _ = index.flush();
                match receiver.recv() {
                    Ok(job) => job,
                    Err(_) => return,
                }
            }
        };
        let len = job.bytes.len() as u64;
        state.queued.fetch_sub(len, Relaxed);
        if state.index.read().is_ok_and(|i| i.contains_key(&job.key)) {
            continue;
        }
        if end + len > state.limit {
            if !state.full.swap(true, Relaxed) {
                tracing::info!(limit_gb = state.limit >> 30, "dstorage cache: the pack reached its cap; nothing new is stored");
            }
            continue;
        }
        let sum = sum_of(&job.bytes);
        if let Err(error) = pack.write_all(&job.bytes) {
            if !warned {
                warned = true;
                tracing::warn!(%error, "dstorage cache: writing the pack failed; nothing new is stored");
            }
            state.full.store(true, Relaxed);
            continue;
        }
        let entry = Entry { offset: end, len: len as u32, sum };
        let mut record = [0u8; RECORD];
        record[0..16].copy_from_slice(&job.key.to_le_bytes());
        record[16..24].copy_from_slice(&entry.offset.to_le_bytes());
        record[24..28].copy_from_slice(&entry.len.to_le_bytes());
        record[28..36].copy_from_slice(&sum.to_le_bytes());
        let _ = index.write_all(&record);
        end += len;
        state.size.store(end, Relaxed);
        if let Ok(mut map) = state.index.write() {
            map.insert(job.key, entry);
        }
        state.counters.stored.fetch_add(1, Relaxed);
        state.counters.stored_bytes.fetch_add(len, Relaxed);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn open(dir: &Path) -> Cache {
        Cache::open(dir, Mode::All, 1 << 30, 64 << 20, false).expect("open the cache")
    }

    /// Waits until the writer made `key` visible.
    fn stored(cache: &Cache, key: u128) -> Entry {
        for _ in 0..500 {
            if let Some(entry) = cache.state.index.read().unwrap().get(&key).copied() {
                return entry;
            }
            std::thread::sleep(std::time::Duration::from_millis(2));
        }
        panic!("the writer did not store the entry");
    }

    fn bytes(n: usize, seed: u8) -> Vec<u8> {
        (0..n).map(|i| (i as u8).wrapping_mul(31).wrapping_add(seed)).collect()
    }

    #[test]
    fn a_decoded_request_is_read_back_whole() {
        let dir = tempfile::tempdir().unwrap();
        let cache = open(dir.path());
        let data = bytes(70_000, 7);
        assert!(cache.lookup(1).is_none());
        cache.decoded(1, &data);
        let entry = stored(&cache, 1);
        assert_eq!(entry.len(), data.len());
        let mut out = vec![0u8; 80_000];
        assert_eq!(cache.read(1, entry, &mut out), Ok(data.len()));
        assert_eq!(&out[..data.len()], &data[..]);
        // The rest of a longer destination is left as it was.
        assert!(out[data.len()..].iter().all(|&b| b == 0));
    }

    #[test]
    fn entries_survive_a_restart_and_a_cut_index() {
        let dir = tempfile::tempdir().unwrap();
        let (a, b) = (bytes(5_000, 1), bytes(9_000, 2));
        {
            let cache = open(dir.path());
            cache.decoded(10, &a);
            cache.decoded(11, &b);
            stored(&cache, 10);
            stored(&cache, 11);
            // Give the writer the moment to flush the index once idle.
            std::thread::sleep(std::time::Duration::from_millis(100));
        }
        // A half-written record at the end (the process ended mid-write).
        let index = dir.path().join("index.bin");
        let mut raw = std::fs::read(&index).unwrap();
        raw.extend_from_slice(&[0xAB; 20]);
        std::fs::write(&index, &raw).unwrap();
        let cache = open(dir.path());
        assert_eq!(cache.entries(), 2);
        for (key, data) in [(10u128, &a), (11, &b)] {
            let entry = cache.lookup(key).expect("kept across the restart");
            let mut out = vec![0u8; data.len()];
            assert_eq!(cache.read(key, entry, &mut out), Ok(data.len()));
            assert_eq!(&out, data);
        }
        assert_eq!(std::fs::metadata(&index).unwrap().len(), (8 + 2 * RECORD) as u64);
    }

    #[test]
    fn a_damaged_entry_is_dropped_not_served() {
        let dir = tempfile::tempdir().unwrap();
        let data = bytes(4_096, 3);
        let entry = {
            let cache = open(dir.path());
            cache.decoded(20, &data);
            let entry = stored(&cache, 20);
            std::thread::sleep(std::time::Duration::from_millis(100));
            entry
        };
        // One byte of the pack changes under the entry.
        let pack = dir.path().join("pack.bin");
        let mut raw = std::fs::read(&pack).unwrap();
        raw[entry.offset as usize + 100] ^= 0xFF;
        std::fs::write(&pack, &raw).unwrap();
        let cache = open(dir.path());
        let entry = cache.lookup(20).expect("still indexed");
        let mut out = vec![0u8; data.len()];
        assert_eq!(cache.read(20, entry, &mut out), Err(INVALID_DATA));
        assert!(cache.lookup(20).is_none(), "dropped after the failed check");
    }

    #[test]
    fn nothing_is_stored_past_the_cap_and_the_same_key_once() {
        let dir = tempfile::tempdir().unwrap();
        let cache = Cache::open(dir.path(), Mode::All, 8 + 10_000, 64 << 20, false).unwrap();
        cache.decoded(30, &bytes(6_000, 4));
        cache.decoded(30, &bytes(6_000, 4));
        stored(&cache, 30);
        cache.decoded(31, &bytes(6_000, 5));
        std::thread::sleep(std::time::Duration::from_millis(100));
        assert!(cache.state.index.read().unwrap().get(&31).is_none());
        assert!(cache.state.full.load(Relaxed));
        assert_eq!(cache.state.size.load(Relaxed), 8 + 6_000);
    }

    #[test]
    fn bcpack_mode_keeps_only_bcpack() {
        let dir = tempfile::tempdir().unwrap();
        let cache = Cache::open(dir.path(), Mode::Bcpack, 1 << 30, 64 << 20, false).unwrap();
        assert!(cache.wants(true));
        assert!(!cache.wants(false));
    }
}
