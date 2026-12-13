# Run every check the way CI does
default: fmt-check lint test oxfmt-check deny gitleaks

# Same as default, explicit name for CI
ci: default

# Format all Rust code
fmt:
	cargo fmt --all

# Check Rust formatting without writing
fmt-check:
	cargo fmt --all -- --check

# Auto-fix everything safely fixable: clippy suggestions, then Rust and
# TOML/YAML/Markdown/JSON formatting. Best-effort — the leading "-" lets the
# recipe continue when clippy denies lints it cannot auto-fix; run `just ci`
# afterwards to see what remains.
fix:
	-cargo clippy --fix --workspace --all-targets --allow-dirty --allow-staged
	cargo fmt --all
	oxfmt --write .

# Clippy lints, warnings are errors
lint:
	cargo clippy --workspace --all-targets -- -D warnings

# Run tests (nextest) plus doc tests
test:
	cargo nextest run
	cargo test --doc

# Format TOML/YAML/Markdown/JSON files in place
oxfmt:
	oxfmt --write .

# Check TOML/YAML/Markdown/JSON formatting
oxfmt-check:
	oxfmt --check .

# Audit dependencies (advisories, licenses, bans, sources)
deny:
	cargo deny check

# Scan full git history for secrets
gitleaks:
	gitleaks git --verbose --redact

# Install the pre-commit hooks into .git/hooks
hooks:
	pre-commit install

# Run the CLI binary
run:
	cargo run -p llm-playground-cli
