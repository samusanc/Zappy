#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER_DIR="$ROOT_DIR/zappy"

if [[ ! -f "$SERVER_DIR/Makefile" ]]; then
	printf 'Missing zappy submodule. Run: git submodule update --init --recursive\n' >&2
	exit 1
fi

make -C "$SERVER_DIR"
cp -f "$SERVER_DIR/server" "$ROOT_DIR/server"
chmod +x "$ROOT_DIR/server"
printf 'Built server: %s\n' "$ROOT_DIR/server"
