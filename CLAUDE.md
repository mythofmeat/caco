# caco

A Doom WAD library manager: Rust, egui, SQLite.

- Commit working changes as you go, with Conventional Commits, once this passes: `cargo fmt --all -- --check && cargo clippy --workspace --all-targets -- -D warnings && cargo test --workspace`
- When behaviour changes, change `README.md` and `features/` with it.
- Read `docs/ui.md` before changing the GUI.
- Don't run caco to try something: it opens the real library. In `crates/caco/tests/`, `interaction.rs` uses the app and `screenshots.rs` renders it, without touching that.
- In tests, pass every path in. One looked up from config is the real library's.
- Say "sourceport", never "port".
- Don't bump versions. The release workflow does.
- Don't add to this file unless asked.
