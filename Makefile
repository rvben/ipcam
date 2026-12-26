.PHONY: build release run test lint fmt check clean install completions ci release-patch release-minor release-major msrv ci-deps ci-tools

# Minimum supported Rust version, read from Cargo.toml.
MSRV := $(shell sed -n 's/^rust-version = "\(.*\)"/\1/p' Cargo.toml)

build:
	cargo build

release:
	cargo build --release

run:
	cargo run -- $(ARGS)

test:
	cargo nextest run 2>/dev/null || cargo test

lint:
	cargo clippy -- -D warnings

fmt:
	cargo fmt

check: fmt lint test

clean:
	cargo clean

install:
	cargo install --path .

completions:
	mkdir -p completions
	cargo run -- completions bash > completions/ipcam.bash
	cargo run -- completions zsh > completions/_ipcam
	cargo run -- completions fish > completions/ipcam.fish

ci: lint test release

release-patch:
	vership bump patch

release-minor:
	vership bump minor

release-major:
	vership bump major

# Check that the crate builds with the declared minimum supported Rust version.
msrv:
	cargo +$(MSRV) check --locked --all-targets

# Install the system packages the CI runner (Ubuntu) needs for the tests.
ci-deps:
	sudo apt-get update && sudo apt-get install -y ffmpeg

# Install the pinned Rust toolchain and test runner on a fresh runner.
ci-tools:
	rustup toolchain install
	cargo install cargo-nextest --version 0.9.143 --locked
