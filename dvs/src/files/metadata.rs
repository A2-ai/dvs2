use std::io::{BufReader, Write};
use std::path::Path;

use anyhow::{Context, Result, anyhow, bail};
use fs_err as fs;
use serde::{Deserialize, Serialize};
use uuid::Uuid;

use crate::error::{Error, ErrorCode};
use crate::paths::ProjectPath;
use crate::{Backend, Compression, DvsPaths, Hashes, StoreRequest, StoreResult};

/// The dvs metadata for a given file
#[derive(Debug, Serialize, Deserialize, Clone)]
pub struct FileMetadata {
    pub hashes: Hashes,
    pub size: u64,
    pub created_by: String,
    pub add_time: jiff::Timestamp,
    pub compression: Compression,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub message: Option<String>,
}

impl PartialEq for FileMetadata {
    fn eq(&self, other: &Self) -> bool {
        self.hashes == other.hashes && self.size == other.size
    }
}

impl FileMetadata {
    pub fn from_hashes(
        hashes: Hashes,
        size: u64,
        compression: Compression,
        message: Option<String>,
    ) -> Self {
        Self {
            hashes,
            size,
            created_by: whoami::username().unwrap_or_else(|_| "unknown".to_string()),
            add_time: jiff::Timestamp::now(),
            compression,
            message,
        }
    }

    pub fn from_file(
        path: impl AsRef<Path>,
        compression: Compression,
        message: Option<String>,
    ) -> Result<Self> {
        if !path.as_ref().is_file() {
            bail!("Path {} is not a file", path.as_ref().display());
        }

        let (hashes, size) = Hashes::compute_from_path(path.as_ref(), &[])?;
        let created_by = whoami::username()?;
        let add_time = jiff::Timestamp::now();

        Ok(Self {
            hashes,
            size,
            created_by,
            add_time,
            message,
            compression,
        })
    }

    /// Writes the metadata file, creating its directory if needed. Readers never
    /// see a partial one.
    pub fn write(&self, paths: &DvsPaths, relative_path: impl AsRef<Path>) -> Result<()> {
        let dvs_file_path = paths.metadata_path(relative_path.as_ref());
        let dir = dvs_file_path
            .parent()
            .expect("a metadata file is in the metadata folder");
        fs::create_dir_all(dir)?;
        log::debug!("Writing metadata to {}", dvs_file_path.display());
        // Not `tempfile_in`: that makes the file 0600, and others using this clone need to read it
        let mut tmp = tempfile::Builder::new().make_in(dir, |p| fs::File::create_new(p))?;
        tmp.write_all(&serde_json::to_vec_pretty(self).expect("valid json"))?;
        tmp.persist(&dvs_file_path).map_err(|e| e.error)?;
        Ok(())
    }

    /// Whether storage has the content and the metadata file already says
    /// exactly this, so saving would change nothing.
    pub(crate) fn is_saved(
        &self,
        backend: &Backend,
        paths: &DvsPaths,
        relative_path: &Path,
    ) -> Result<bool> {
        let dvs_file_path = paths.metadata_path(relative_path);
        let dvs_file_exists = dvs_file_path.is_file();
        // Only check if file exists on the server if it exists locally
        // Backend will dedup anyway
        let storage_exists = dvs_file_exists && backend.exists(&self.hashes)?;

        log::debug!(
            "Saving {}: metadata_exists={}, storage_exists={}",
            relative_path.display(),
            dvs_file_exists,
            storage_exists
        );

        if dvs_file_exists && storage_exists {
            // we read the file anyway to make sure it's not 2 files having the same hash
            let existing: FileMetadata = serde_json::from_reader(BufReader::new(fs::File::open(
                &dvs_file_path,
            )?))
            .map_err(|e| {
                Error::new(
                    ErrorCode::BadMetadata,
                    format!("cannot read {}: {e}", dvs_file_path.display()),
                )
            })?;
            if existing == *self {
                log::debug!("File {} is already in sync", relative_path.display());
                return Ok(true);
            }
        }
        Ok(false)
    }

    /// Stores the file, then writes the metadata. Returns what storage reported.
    pub fn store_and_write(
        &mut self,
        operation_id: Uuid,
        source_file: impl AsRef<Path>,
        backend: &Backend,
        paths: &DvsPaths,
        relative_path: impl AsRef<Path>,
        on_bytes: Option<&(dyn Fn(u64) + Send + Sync)>,
    ) -> Result<StoreResult> {
        // 1. Store file to backend. The backend records the add in its audit log
        // and dedups the blob internally if it is already present.
        let path = ProjectPath::from_path(relative_path.as_ref()).map_err(|e| anyhow!("{e}"))?;
        let stored = backend.store(StoreRequest {
            hashes: &self.hashes,
            source: source_file.as_ref(),
            compression: self.compression,
            path,
            operation_id,
            message: self.message.as_deref(),
            on_bytes,
        })?;

        // The server compresses with the project's setting, which may not be the one
        // we asked for
        self.compression = stored.compression;

        // 2. Then metadata
        self.write(paths, relative_path.as_ref()).with_context(|| {
            let path = paths.metadata_path(relative_path.as_ref());
            format!("Failed to write metadata file: {path:?}")
        })?;
        Ok(stored)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::testutil::{create_file, create_temp_git_repo};

    #[test]
    fn file_metadata_from_file_creates_hashes_and_message() {
        let (_tmp, root) = create_temp_git_repo();
        let file_path = create_file(&root, "test.txt", b"hello world");

        let metadata = FileMetadata::from_file(
            &file_path,
            Compression::Zstd,
            Some("test message".to_string()),
        )
        .unwrap();

        assert_eq!(metadata.hashes.blake3.len(), 64);
        assert_eq!(metadata.size, 11);
        assert_eq!(metadata.message, Some("test message".to_string()));
    }

    /// Locks in the `.dvs` JSON wire format for `add_time`: RFC 3339 with a `Z`
    /// suffix (UTC). Changing `FileMetadata.add_time` from `String` to
    /// `jiff::Timestamp` must keep the serialized form identical so existing
    /// `.dvs` files round-trip unchanged.
    #[test]
    fn file_metadata_add_time_serde_roundtrip_rfc3339() {
        let blake3 = "a".repeat(64);
        let json = format!(
            r#"{{
                "hashes": {{"blake3": "{blake3}"}},
                "size": 11,
                "created_by": "tester",
                "add_time": "2024-01-02T03:04:05Z",
                "compression": "none"
            }}"#
        );
        let meta: FileMetadata =
            serde_json::from_str(&json).expect("parse FileMetadata with RFC 3339 timestamp");
        assert_eq!(meta.add_time.to_string(), "2024-01-02T03:04:05Z");

        let reserialized = serde_json::to_string(&meta).expect("serialize FileMetadata");
        assert!(
            reserialized.contains("\"add_time\":\"2024-01-02T03:04:05Z\""),
            "add_time must serialize as RFC 3339 string; got: {reserialized}"
        );
    }

    #[test]
    fn file_metadata_from_nonexistent_file_fails() {
        let tmp = tempfile::tempdir().unwrap();
        let result =
            FileMetadata::from_file(tmp.path().join("nonexistent.txt"), Compression::Zstd, None);
        assert!(result.is_err());
    }
}
