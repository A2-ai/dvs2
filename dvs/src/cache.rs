use std::path::{Path, PathBuf};
use std::sync::Mutex;
use std::time::UNIX_EPOCH;

use crate::hashes::Hashes;
use crate::paths::DvsPaths;
use anyhow::Result;
use fs_err as fs;

#[cfg(feature = "cache")]
use crate::gitignore::add_to_gitignore;
#[cfg(feature = "cache")]
use rusqlite::Connection;

/// Bump whenever the cache schema changes; a mismatch drops and rebuilds the table.
#[cfg(feature = "cache")]
const SCHEMA_VERSION: i64 = 1;

/// Filesystem stat used as cache key: mtime + ctime + size.
#[derive(Debug, Clone, PartialEq)]
pub struct FileStat {
    pub mtime_ns: i64,
    pub ctime_ns: i64,
    pub size: u64,
}

impl FileStat {
    pub fn from_path(path: &Path) -> Result<Self> {
        Self::from_metadata(&fs::metadata(path)?)
    }

    pub fn from_metadata(meta: &std::fs::Metadata) -> Result<Self> {
        let mtime = meta
            .modified()?
            .duration_since(UNIX_EPOCH)
            .unwrap_or_default();
        Ok(Self {
            mtime_ns: mtime.as_nanos() as i64,
            ctime_ns: ctime_ns(meta),
            size: meta.len(),
        })
    }
}

#[cfg(unix)]
fn ctime_ns(meta: &std::fs::Metadata) -> i64 {
    use std::os::unix::fs::MetadataExt;
    meta.ctime()
        .saturating_mul(1_000_000_000)
        .saturating_add(meta.ctime_nsec())
}

#[cfg(not(unix))]
fn ctime_ns(_meta: &std::fs::Metadata) -> i64 {
    0
}

/// The hashes only hold while the file still has that stat.
#[derive(Debug, Default)]
pub(crate) struct CachedFile {
    pub hashes: Option<(FileStat, Hashes)>,
    pub baseline: Option<(String, u64)>,
}

/// SQLite-backed hash cache.
/// All errors are non-fatal — callers fall back to re-hashing.
#[cfg(feature = "cache")]
pub struct HashCache {
    conn: Connection,
}

#[cfg(feature = "cache")]
impl HashCache {
    pub fn open(db_path: &Path) -> Result<Self> {
        if let Some(parent) = db_path.parent() {
            fs::create_dir_all(parent)?;
        }
        let conn = Connection::open(db_path)?;
        // Trading durability for speed
        conn.execute_batch(
            "PRAGMA journal_mode=MEMORY;
             PRAGMA synchronous=OFF;
             PRAGMA busy_timeout=5000;",
        )?;

        // The cache is disposable, so on a schema-version mismatch we drop and
        // recreate the table rather than migrate it.
        let version: i64 = conn.query_row("PRAGMA user_version", [], |row| row.get(0))?;
        if version != SCHEMA_VERSION {
            conn.execute_batch(&format!(
                "DROP TABLE IF EXISTS hash_cache; PRAGMA user_version = {SCHEMA_VERSION};"
            ))?;
        }
        conn.execute_batch(
            "CREATE TABLE IF NOT EXISTS hash_cache (
                 path      TEXT PRIMARY KEY,
                 mtime_ns  INTEGER NOT NULL,
                 ctime_ns  INTEGER NOT NULL,
                 size      INTEGER NOT NULL,
                 blake3    TEXT NOT NULL,
                 md5       TEXT
             );",
        )?;
        // What dvs itself last wrote or added at each path in this clone. Unlike
        // hash_cache (a stat -> hash memo that any hashing fills), this only
        // records verified get installs and successful adds, so `get` can tell a
        // file it left behind (safe to replace) from one somebody changed.
        // Kept across hash_cache schema bumps; losing it only makes `get` more
        // careful, never less.
        conn.execute_batch(
            "CREATE TABLE IF NOT EXISTS baseline (
                 path    TEXT PRIMARY KEY,
                 blake3  TEXT NOT NULL,
                 size    INTEGER NOT NULL
             );",
        )?;
        Ok(Self { conn })
    }

    pub fn baseline(&self, relative_path: &str) -> Result<Option<(String, u64)>> {
        let mut stmt = self
            .conn
            .prepare_cached("SELECT blake3, size FROM baseline WHERE path = ?1")?;
        let mut rows = stmt.query(rusqlite::params![relative_path])?;
        match rows.next()? {
            Some(row) => {
                let blake3: String = row.get(0)?;
                let size: i64 = row.get(1)?;
                Ok(Some((blake3, size as u64)))
            }
            None => Ok(None),
        }
    }

    pub fn set_baseline(&self, relative_path: &str, blake3: &str, size: u64) -> Result<()> {
        let mut stmt = self.conn.prepare_cached(
            "INSERT INTO baseline (path, blake3, size) VALUES (?1, ?2, ?3)
             ON CONFLICT(path) DO UPDATE SET blake3=?2, size=?3",
        )?;
        stmt.execute(rusqlite::params![relative_path, blake3, size as i64])?;
        Ok(())
    }

    pub fn lookup(&self, relative_path: &str, stat: &FileStat) -> Result<Option<Hashes>> {
        let cached = self.hashes(relative_path)?;
        Ok(cached.filter(|(s, _)| s == stat).map(|(_, hashes)| hashes))
    }

    /// The last known hashes, and the stat the file had then.
    fn hashes(&self, relative_path: &str) -> Result<Option<(FileStat, Hashes)>> {
        let mut stmt = self.conn.prepare_cached(
            "SELECT mtime_ns, ctime_ns, size, blake3, md5 FROM hash_cache WHERE path = ?1",
        )?;
        let mut rows = stmt.query([relative_path])?;
        let Some(row) = rows.next()? else {
            return Ok(None);
        };
        let stat = FileStat {
            mtime_ns: row.get(0)?,
            ctime_ns: row.get(1)?,
            size: row.get::<_, i64>(2)? as u64,
        };
        let hashes = Hashes {
            blake3: row.get(3)?,
            md5: row.get(4)?,
        };
        Ok(Some((stat, hashes)))
    }

    /// In one transaction: otherwise every query locks the DB and stats its journals.
    /// A failed query reads as nothing cached for that file.
    fn load(&self, paths: &[PathBuf]) -> Result<Vec<CachedFile>> {
        let _tx = self.conn.unchecked_transaction()?;
        let load_one = |path: &PathBuf| {
            let path = path.to_string_lossy();
            CachedFile {
                hashes: self.hashes(&path).unwrap_or_else(|e| {
                    log::warn!("Cache lookup failed for {path}: {e}");
                    None
                }),
                baseline: self.baseline(&path).unwrap_or_else(|e| {
                    log::warn!("Baseline lookup failed for {path}: {e}");
                    None
                }),
            }
        };
        Ok(paths.iter().map(load_one).collect())
    }

    pub fn insert(&self, relative_path: &str, stat: &FileStat, hashes: &Hashes) -> Result<()> {
        let mut stmt = self.conn.prepare_cached(
            "INSERT INTO hash_cache (path, mtime_ns, ctime_ns, size, blake3, md5)
             VALUES (?1, ?2, ?3, ?4, ?5, ?6)
             ON CONFLICT(path) DO UPDATE SET mtime_ns=?2, ctime_ns=?3, size=?4, blake3=?5, md5=?6",
        )?;
        stmt.execute(rusqlite::params![
            relative_path,
            stat.mtime_ns,
            stat.ctime_ns,
            stat.size as i64,
            &hashes.blake3,
            hashes.md5,
        ])?;
        Ok(())
    }
}

/// No-op hash cache used when the `cache` feature is disabled (e.g. the server).
/// Every lookup misses and every insert is dropped, so callers transparently
/// fall back to hashing without pulling in rusqlite/libsqlite3-sys.
#[cfg(not(feature = "cache"))]
pub struct HashCache;

#[cfg(not(feature = "cache"))]
impl HashCache {
    pub fn lookup(&self, _relative_path: &str, _stat: &FileStat) -> Result<Option<Hashes>> {
        Ok(None)
    }

    fn load(&self, _paths: &[PathBuf]) -> Result<Vec<CachedFile>> {
        Ok(Vec::new())
    }

    pub fn insert(&self, _relative_path: &str, _stat: &FileStat, _hashes: &Hashes) -> Result<()> {
        Ok(())
    }

    pub fn baseline(&self, _relative_path: &str) -> Result<Option<(String, u64)>> {
        Ok(None)
    }

    pub fn set_baseline(&self, _relative_path: &str, _blake3: &str, _size: u64) -> Result<()> {
        Ok(())
    }
}

/// The baseline recorded for `relative_path`, if any. Any failure reads as
/// "no baseline", which makes `get` treat a differing file as unknown.
pub(crate) fn baseline_for(
    cache: Option<&Mutex<HashCache>>,
    relative_path: &str,
) -> Option<(String, u64)> {
    let mtx = cache?;
    match mtx.lock().unwrap().baseline(relative_path) {
        Ok(b) => b,
        Err(e) => {
            log::warn!("Baseline lookup failed for {relative_path}: {e}");
            None
        }
    }
}

/// What the cache has on each of `paths`, in the same order. Any failure reads
/// as nothing cached.
pub(crate) fn load_cached(cache: Option<&Mutex<HashCache>>, paths: &[PathBuf]) -> Vec<CachedFile> {
    let loaded = cache.map_or(Ok(Vec::new()), |mtx| mtx.lock().unwrap().load(paths));
    let mut files = loaded.unwrap_or_else(|e| {
        log::warn!("Cache load failed: {e}");
        Vec::new()
    });
    files.resize_with(paths.len(), CachedFile::default);
    files
}

/// Record that dvs wrote or added exactly these bytes at `relative_path`.
pub(crate) fn record_baseline(
    cache: Option<&Mutex<HashCache>>,
    relative_path: &str,
    blake3: &str,
    size: u64,
) {
    if let Some(mtx) = cache {
        if let Err(e) = mtx
            .lock()
            .unwrap()
            .set_baseline(relative_path, blake3, size)
        {
            log::warn!("Baseline store failed for {relative_path}: {e}");
        }
    }
}

/// Compute hashes for a file, using the cache when possible.
///
/// Returns `(Hashes, file_size)`.
pub fn hashes_for_file(
    full_path: &Path,
    relative_path: &str,
    cache: Option<&Mutex<HashCache>>,
) -> Result<(Hashes, u64)> {
    let stat = FileStat::from_path(full_path)?;

    // Try cache lookup (brief lock)
    if let Some(mtx) = cache {
        match mtx.lock().unwrap().lookup(relative_path, &stat) {
            Ok(Some(hashes)) => {
                log::debug!("Cache hit for {relative_path}");
                return Ok((hashes, stat.size));
            }
            Ok(None) => {
                log::debug!("Cache miss for {relative_path}");
            }
            Err(e) => {
                log::warn!("Cache lookup failed for {relative_path}: {e}");
            }
        }
    }

    // Cache miss or no cache — stream-hash the file
    let (hashes, size) = Hashes::compute_from_path(full_path, &[])?;

    // Store in cache (brief lock)
    if let Some(mtx) = cache {
        if let Err(e) = mtx.lock().unwrap().insert(relative_path, &stat, &hashes) {
            log::warn!("Cache store failed for {relative_path}: {e}");
        }
    }

    Ok((hashes, size))
}

#[cfg(feature = "cache")]
fn is_corrupt(error: &anyhow::Error) -> bool {
    use rusqlite::ErrorCode::{DatabaseCorrupt, NotADatabase};
    let code = error
        .downcast_ref::<rusqlite::Error>()
        .and_then(|e| e.sqlite_error_code());
    matches!(code, Some(DatabaseCorrupt | NotADatabase))
}

/// Open the hash cache, recreating the DB if it is corrupt. Any other failure
/// (eg busy or not writable) leaves it alone: it holds the baselines.
///
/// Also ensures the cache directory is gitignored.
#[cfg(feature = "cache")]
pub fn open_cache(paths: &DvsPaths) -> Result<HashCache> {
    let cache_dir = paths.cache_folder();
    let db_path = cache_dir.join("dvs.db");
    let is_new = !cache_dir.exists();

    let cache = match HashCache::open(&db_path) {
        Err(e) if is_corrupt(&e) => {
            log::warn!("The hash cache is corrupt: {e}; recreating it");
            fs::remove_file(&db_path)?;
            HashCache::open(&db_path)?
        }
        opened => opened?,
    };

    if is_new {
        let relative = cache_dir
            .strip_prefix(paths.repo_root())
            .unwrap_or(&cache_dir)
            .to_path_buf();
        add_to_gitignore(paths.repo_root(), &[relative])?;
    }

    Ok(cache)
}

/// Open a thread safe cache, ignoring errors when it encounters them since
/// the cache is optional and shouldn't block actual operation
pub(crate) fn try_open_cache(paths: &DvsPaths) -> Option<Mutex<HashCache>> {
    #[cfg(feature = "cache")]
    {
        match open_cache(paths) {
            Ok(c) => Some(Mutex::new(c)),
            Err(e) => {
                log::warn!("Failed to open hash cache: {e}");
                None
            }
        }
    }
    // No cache
    #[cfg(not(feature = "cache"))]
    {
        let _ = paths;
        None
    }
}

#[cfg(all(test, feature = "cache"))]
mod tests {
    use super::*;
    use tempfile::TempDir;

    fn setup_cache() -> (TempDir, HashCache) {
        let tmp = tempfile::tempdir().unwrap();
        let db_path = tmp.path().join("cache.db");
        let cache = HashCache::open(&db_path).unwrap();
        (tmp, cache)
    }

    fn sample_hashes() -> Hashes {
        Hashes {
            blake3: "abc123".to_string(),
            md5: None,
        }
    }

    fn sample_stat() -> FileStat {
        FileStat {
            mtime_ns: 1_700_000_000_000_000_000,
            ctime_ns: 1_700_000_000_000_000_000,
            size: 1024,
        }
    }

    #[test]
    fn roundtrip_store_and_lookup() {
        let (_tmp, cache) = setup_cache();
        let stat = sample_stat();
        let hashes = sample_hashes();

        cache.insert("file.txt", &stat, &hashes).unwrap();
        let result = cache.lookup("file.txt", &stat).unwrap();
        assert_eq!(result, Some(hashes));
    }

    #[test]
    fn lookup_returns_none_on_mtime_change() {
        let (_tmp, cache) = setup_cache();
        let stat = sample_stat();
        let hashes = sample_hashes();

        cache.insert("file.txt", &stat, &hashes).unwrap();

        let changed_stat = FileStat {
            mtime_ns: stat.mtime_ns + 1,
            ..stat
        };
        let result = cache.lookup("file.txt", &changed_stat).unwrap();
        assert_eq!(result, None);
    }

    #[test]
    fn lookup_returns_none_on_size_change() {
        let (_tmp, cache) = setup_cache();
        let stat = sample_stat();
        let hashes = sample_hashes();

        cache.insert("file.txt", &stat, &hashes).unwrap();

        let changed_stat = FileStat {
            size: stat.size + 1,
            ..stat
        };
        let result = cache.lookup("file.txt", &changed_stat).unwrap();
        assert_eq!(result, None);
    }

    #[test]
    fn store_overwrites_existing_entry() {
        let (_tmp, cache) = setup_cache();
        let stat = sample_stat();
        let hashes1 = sample_hashes();
        let hashes2 = Hashes {
            blake3: "new_blake3".to_string(),
            md5: None,
        };

        cache.insert("file.txt", &stat, &hashes1).unwrap();
        cache.insert("file.txt", &stat, &hashes2).unwrap();

        let result = cache.lookup("file.txt", &stat).unwrap();
        assert_eq!(result, Some(hashes2));
    }

    /// A cache with a baseline for `a.txt`, and the path of its DB.
    fn project_cache() -> (TempDir, DvsPaths, PathBuf) {
        let (tmp, root) = crate::testutil::create_temp_git_repo();
        let paths = DvsPaths::new(root.clone(), root, ".dvs").unwrap();
        let cache = open_cache(&paths).unwrap();
        cache.set_baseline("a.txt", "abc", 1).unwrap();
        let db_path = paths.cache_folder().join("dvs.db");
        (tmp, paths, db_path)
    }

    #[test]
    fn a_corrupt_db_is_recreated_and_nothing_else_is_deleted() {
        let (_tmp, paths, db_path) = project_cache();
        // The record of a tracked file in a folder named .cache
        let record = paths.metadata_path(Path::new(".cache/x.csv"));
        fs::write(&record, "record").unwrap();

        for corrupt in [&b"not a database"[..], &fs::read(&db_path).unwrap()[..4096]] {
            fs::write(&db_path, corrupt).unwrap();
            let cache = open_cache(&paths).unwrap();
            assert_eq!(cache.baseline("a.txt").unwrap(), None);
        }
        assert!(record.exists());
    }

    #[cfg(unix)]
    #[test]
    fn a_db_that_cannot_be_opened_is_left_alone() {
        use std::os::unix::fs::PermissionsExt;

        let (_tmp, paths, db_path) = project_cache();
        let set_mode = |mode| {
            fs::set_permissions(&db_path, std::fs::Permissions::from_mode(mode)).unwrap();
        };
        set_mode(0o000);
        // Root can still open it
        let _ = open_cache(&paths);

        set_mode(0o600);
        let cache = open_cache(&paths).unwrap();
        assert!(cache.baseline("a.txt").unwrap().is_some());
    }

    #[test]
    fn lookup_missing_path_returns_none() {
        let (_tmp, cache) = setup_cache();
        let stat = sample_stat();

        let result = cache.lookup("nonexistent.txt", &stat).unwrap();
        assert_eq!(result, None);
    }
}
