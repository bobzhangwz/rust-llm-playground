# AGENTS.md

Guidance for AI coding agents (and humans) working in this repository.

## Project shape

Cargo workspace, Rust **stable**, **edition 2024** (pinned in
`rust-toolchain.toml`). Two crates:

- `crates/llm-playground-core` — library crate; all reusable/domain logic and
  unit tests go here (`#[cfg(test)]` modules next to the code).
- `crates/llm-playground-cli` — binary crate; keep `main.rs` thin, logic
  belongs in the core crate. End-to-end tests go in `tests/` and exercise the
  built binary via `CARGO_BIN_EXE_*`.

Add new functionality as additional workspace members under `crates/`, never
as logic inside the CLI.

## Environment

All tools come from devbox (`devbox.json`): rustup, just, pre-commit,
gitleaks, cargo-nextest, cargo-deny, oxfmt. direnv (`.envrc`) loads the
devbox shell automatically. When running commands in a non-interactive
context, use `devbox run -- <command>` so the correct toolchain is on PATH.
Do not assume a system-wide Rust install exists.

First-time setup: `direnv allow` then `just hooks`.

## Commands

Use the `justfile` recipes instead of calling tools ad hoc:

- `just ci` — the full check suite (what GitHub Actions runs)
- `just fmt`, `just lint` (clippy `-D warnings`), `just test` (nextest + doc
  tests), `just oxfmt-check`, `just deny`, `just gitleaks`
- `just fix` — best-effort auto-remediation: `cargo clippy --fix` (only
  machine-applicable lints), then `cargo fmt`, then `oxfmt --write`. It never
  fails on lints it cannot fix; run `just ci` afterwards to see what remains.

## Conventions

- Run `just fmt` and `just lint` before considering a change done; CI treats
  warnings as errors.
- Workspace-wide lints are declared in the root `Cargo.toml`
  (`[workspace.lints]`, currently `clippy::all = "deny"` — clippy findings are
  hard errors, not warnings); each crate opts in with
  `[lints] workspace = true`.
- Keep `Cargo.lock` committed (the workspace ships a binary).
- Format TOML, YAML, Markdown and JSON with oxfmt (`just oxfmt`, config in
  `.oxfmtrc.json`); do not hand-format files the formatter owns. Rust stays
  under rustfmt.
- `.editorconfig` defines the baseline editor settings (charset, LF endings,
  final newline, indentation). Language formatters take precedence where they
  apply.
- Never commit secrets or `.env` files. Gitleaks runs pre-commit on staged
  changes and in CI over full history.
- Dependency changes must keep `cargo deny check` green (advisories,
  licenses, sources).
- Pre-commit hooks use `language: system` and wrap every entry in
  `devbox run --`, so they pick up the pinned toolchain themselves; only
  `devbox` needs to be on PATH and an active direnv shell is not required
  (this keeps commits launched from a GUI working).

## CI

Single workflow: `.github/workflows/ci.yml` on `ubuntu-latest`, triggered on
push to `main` and pull requests. It provisions devbox and runs the same
`just` recipes as local. A green local `just ci` means a green pipeline.

## License

Dual MIT OR Apache-2.0. New files should not carry a different license.
