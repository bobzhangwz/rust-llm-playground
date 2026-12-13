# rust-llm-playground

[![CI](https://github.com/bobzhangwz/rust-llm-playground/actions/workflows/ci.yml/badge.svg)](https://github.com/bobzhangwz/rust-llm-playground/actions/workflows/ci.yml)

A Rust workspace playground for LLM experiments, scaffolded with a reproducible
devbox-based toolchain, `just` task recipes, pre-commit hooks, and GitHub
Actions CI.

## Architecture

Cargo workspace with two crates under `crates/`:

| Crate                 | Kind               | Responsibility                                                     |
| --------------------- | ------------------ | ------------------------------------------------------------------ |
| `llm-playground-core` | library (`lib.rs`) | Domain logic, unit tests. Reusable by every other crate.           |
| `llm-playground-cli`  | binary (`main.rs`) | Thin command-line entry point; integration tests live in `tests/`. |

Future LLM crates (client wrappers, agents, servers) are added as new members
under `crates/` and depend on `llm-playground-core` rather than on the CLI.

## Tooling

| Tool                                                      | Role                                                                                                          |
| --------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| [devbox](https://www.jetify.com/devbox)                   | Pins all development tools (rustup, just, pre-commit, gitleaks, nextest, oxfmt, cargo-deny) via `devbox.json` |
| [direnv](https://direnv.net/)                             | Auto-loads the devbox environment on `cd` (`.envrc`)                                                          |
| [rustup](https://rustup.rs/)                              | Manages the Rust toolchain; channel pinned in `rust-toolchain.toml` (stable, edition 2024)                    |
| [just](https://github.com/casey/just)                     | Task runner — all common commands live in `justfile`                                                          |
| [pre-commit](https://pre-commit.com/)                     | Runs gitleaks, fmt, clippy, nextest and oxfmt on every commit                                                 |
| [gitleaks](https://github.com/gitleaks/gitleaks)          | Secret scanning, both pre-commit and in CI                                                                    |
| [cargo-nextest](https://nexte.st/)                        | Test runner                                                                                                   |
| [oxfmt](https://github.com/oxc-project/oxfmt)             | Formatter for TOML, YAML, Markdown and JSON (`.oxfmtrc.json`)                                                 |
| [EditorConfig](https://editorconfig.org/)                 | Baseline editor settings (`.editorconfig`): charset, EOL, indentation, final newlines                         |
| [cargo-deny](https://github.com/EmbarkStudios/cargo-deny) | Dependency advisories, licenses and sources                                                                   |

## Quick start

Prerequisites: `devbox` and `direnv` installed, with the direnv shell hook
enabled.

```sh
# 1. Load the environment (first time only; direnv will prompt afterwards)
direnv allow

# 2. Install the pre-commit git hooks
just hooks

# 3. Run everything CI runs
just

# 4. Run the playground binary
just run
```

Without direnv, prefix any command with `devbox run --`, e.g.
`devbox run -- just test`.

## Just recipes

| Recipe                            | What it does                                                |
| --------------------------------- | ----------------------------------------------------------- |
| `just` / `just ci`                | All checks: fmt, clippy, tests, oxfmt, cargo-deny, gitleaks |
| `just fmt` / `just fmt-check`     | Format Rust code / verify formatting                        |
| `just fix`                        | Auto-fix clippy suggestions plus Rust and oxfmt formatting  |
| `just lint`                       | Clippy over the whole workspace, warnings as errors         |
| `just test`                       | Nextest tests plus doc tests                                |
| `just oxfmt` / `just oxfmt-check` | Format TOML/YAML/Markdown/JSON / verify formatting          |
| `just deny`                       | Dependency audit against the RustSec advisory DB            |
| `just gitleaks`                   | Scan full git history for secrets                           |
| `just hooks`                      | Install pre-commit hooks                                    |
| `just run`                        | Run the CLI crate                                           |

## CI

`.github/workflows/ci.yml` runs on every push to `main` and every pull
request. It installs devbox and executes the same `just` recipes as local
development, so local and CI checks cannot drift apart.

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE))
- MIT license ([LICENSE-MIT](LICENSE-MIT))

at your option.
