//! The simulation of Undermine Time: every rule that decides an outcome (GDD §19.3).
//!
//! The library is written without the standard library of Rust (A-CI.021, N-PROTO.001): it
//! uses the core language and memory allocation, and the program that embeds it supplies the
//! allocator. The build script `build.rs` rejects floating-point types and literals
//! (A-CI.022), hash maps (A-CI.023) and changeable values that live as long as the program
//! (A-CI.024) in the source text of the simulation before the compiler reads it.

#![no_std]

extern crate alloc;

// The parameters of the game: the base values that the build makes from the parameter file, the
// macros `param!` and `formula!` through which a rule cites an entry, the parameter set of a
// match and the value checks (F-PARAM). Task PP1-12. The module stands first, so that the
// macros can be used in every later module.
#[macro_use]
pub mod params;

// Whole numbers, fixed-point numbers and the routines of the exponential, the natural logarithm
// and the square root (F-FIX). Task PP1-07.
pub mod num;

// The tick loop: ticks and their steps, the commands of the players in their fixed order, the
// random generator, and the conversions of durations and rates (F-TICK). Task PP1-08.
pub mod tick;

// Parallel jobs: the regions of the map, the jobs of a parallel rule, and the merge of their
// results in a fixed order, the same for every thread count (F-JOBS). Task PP1-11.
pub mod jobs;

// The world state: the reversible state and the ledger, the state registry, ordered collections,
// things, declarations of rules and the event list of the tick (F-STATE). Task PP1-09.
pub mod state;

// Snapshots of the reversible state, the commands that a rewind discards, and the rewind with its
// replay to a tick (F-SNAP). Task PP1-10.
pub mod snapshot;

// The probe files that a test build names (A-CI.006, A-CI.008). The build script writes this
// file; it declares no module in every build that is no test build.
include!(concat!(env!("OUT_DIR"), "/probes.rs"));

/// The rules of the playable game
/// (`docs/decisions/2026-12-22-playable-game-first.md`).
pub mod game;
