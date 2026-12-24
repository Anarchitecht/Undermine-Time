//! Files of saved matches: automatic ones, of which only the newest stay, and finished ones.

use std::path::{Path, PathBuf};
use std::time::{SystemTime, UNIX_EPOCH};

/// Automatic saves that are kept, and finished matches that are kept.
pub const KEEP: usize = 3;
pub const KEEP_FINISHED: usize = 10;
/// The ends of the names of files that the program wrote by itself. It deletes no other file.
pub const AUTOMATIC: &str = "  automatic.match";
pub const FINISHED: &str = "  finished.match";

/// The folder of the saved matches, and the difference of the local time from UTC in minutes.
#[derive(Clone, Debug)]
pub struct Store {
    pub dir: PathBuf,
    pub zone: i32,
}

/// Year, month, day, hour, minute, second of a time in seconds since 1970.
pub fn date(t: i64) -> [i64; 6] {
    let (d, s) = (t.div_euclid(86_400), t.rem_euclid(86_400));
    // Days since 1 March of the year 0; a year of this count ends with the leap day.
    let z = d + 719_468;
    let era = z.div_euclid(146_097);
    let e = z.rem_euclid(146_097);
    let y = (e - e / 1460 + e / 36_524 - e / 146_096) / 365;
    let k = e - (365 * y + y / 4 - y / 100);
    let m = (5 * k + 2) / 153;
    let month = if m < 10 { m + 3 } else { m - 9 };
    let year = y + era * 400 + i64::from(month <= 2);
    [year, month, k - (153 * m + 2) / 5 + 1, s / 3600, s / 60 % 60, s % 60]
}

impl Store {
    /// Writes a match under a name of date and map number. The old file of a name is replaced
    /// only when the new one is complete, so that a stop of the machine leaves no half file.
    pub fn keep(&self, bytes: &[u8], number: u32, end: &str, most: usize) -> std::io::Result<PathBuf> {
        std::fs::create_dir_all(&self.dir)?;
        let now = SystemTime::now().duration_since(UNIX_EPOCH).map_or(0, |d| d.as_secs() as i64);
        let [y, m, d, h, i, s] = date(now + i64::from(self.zone) * 60);
        let name = format!("{y:04}-{m:02}-{d:02} {h:02}-{i:02}-{s:02}  map {number}{end}");
        let to = self.dir.join(name);
        let part = self.dir.join("writing.part");
        std::fs::write(&part, bytes)?;
        std::fs::rename(&part, &to)?;
        prune(&self.dir, end, most)?;
        Ok(to)
    }
}

/// Deletes all but the newest files whose name has the given end. Names start with the date.
fn prune(dir: &Path, end: &str, most: usize) -> std::io::Result<()> {
    let mut v: Vec<PathBuf> = std::fs::read_dir(dir)?
        .filter_map(|f| f.ok().map(|f| f.path()))
        .filter(|f| f.file_name().is_some_and(|n| n.to_string_lossy().ends_with(end)))
        .collect();
    v.sort();
    for f in v.iter().take(v.len().saturating_sub(most)) {
        std::fs::remove_file(f)?;
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn dates() {
        assert_eq!(date(0), [1970, 1, 1, 0, 0, 0]);
        assert_eq!(date(951_782_399), [2000, 2, 28, 23, 59, 59]);
        assert_eq!(date(951_782_400), [2000, 2, 29, 0, 0, 0]);
        assert_eq!(date(1_798_761_599), [2026, 12, 31, 23, 59, 59]);
    }

    /// Three automatic files stay, and no file of the player is deleted.
    #[test]
    fn only_automatic_files_are_deleted() {
        let dir = std::env::temp_dir().join(format!("ut-store-{}", std::process::id()));
        drop(std::fs::remove_dir_all(&dir));
        std::fs::create_dir_all(&dir).unwrap();
        for i in 0..5 {
            std::fs::write(dir.join(format!("2020-01-0{} 00-00-00  map 1{AUTOMATIC}", i + 1)), "x").unwrap();
            std::fs::write(dir.join(format!("2020-01-0{} 00-00-00  map 1.match", i + 1)), "x").unwrap();
        }
        let s = Store { dir: dir.clone(), zone: 0 };
        let new = s.keep(b"abc", 7, AUTOMATIC, KEEP).unwrap();
        let names: Vec<String> = std::fs::read_dir(&dir)
            .unwrap()
            .map(|f| f.unwrap().file_name().to_string_lossy().into_owned())
            .collect();
        assert_eq!(names.iter().filter(|n| n.ends_with(AUTOMATIC)).count(), KEEP);
        assert_eq!(names.len(), KEEP + 5);
        assert_eq!(std::fs::read(new).unwrap(), b"abc");
        std::fs::remove_dir_all(dir).unwrap();
    }
}
