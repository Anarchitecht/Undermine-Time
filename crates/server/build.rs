//! Computes the number of the version from the source text of the rules and of the messages. Two
//! programs play together only if these numbers are equal: a frame of another version could be
//! read wrongly.
use std::fs;
use std::path::PathBuf;

fn main() {
    let mut files: Vec<PathBuf> = Vec::new();
    for d in ["src", "../sim/src/game"] {
        println!("cargo:rerun-if-changed={d}");
        files.extend(fs::read_dir(d).unwrap().map(|f| f.unwrap().path()));
    }
    files.retain(|f| f.extension().is_some_and(|e| e == "rs"));
    // Sorted by name, so that the order of the directory does not count.
    files.sort_by_key(|f| f.file_name().map(|n| n.to_string_lossy().into_owned()));
    let mut h = 0x811C_9DC5u32;
    for f in &files {
        // Line ends differ between systems and do not count.
        for b in fs::read(f).unwrap().into_iter().filter(|b| *b != b'\r') {
            h = (h ^ u32::from(b)).wrapping_mul(0x0100_0193);
        }
    }
    println!("cargo:rustc-env=UT_VERSION={}", h >> 1);
}
