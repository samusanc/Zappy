#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AI_DIR="$ROOT_DIR/zappy_ai"

if [[ ! -f "$AI_DIR/pyproject.toml" ]]; then
	printf 'Missing zappy_ai submodule. Run: git submodule update --init --recursive\n' >&2
	exit 1
fi

if [[ -n "${VENV:-}" ]]; then
	TARGET_VENV="$VENV"
elif [[ -x "$ROOT_DIR/.venv/bin/python" ]]; then
	TARGET_VENV="$ROOT_DIR/.venv"
elif [[ -x "$HOME/py312/bin/python" ]]; then
	TARGET_VENV="$HOME/py312"
else
	TARGET_VENV="$ROOT_DIR/.venv"
fi

if [[ ! -x "$TARGET_VENV/bin/python" ]]; then
	BASE_PY="${BASE_PY:-$(command -v python3 || command -v python || true)}"
	if [[ -z "$BASE_PY" ]]; then
		printf 'Python 3 executable not found.\n' >&2
		exit 1
	fi
	"$BASE_PY" -m venv "$TARGET_VENV"
fi

PYTHON_BIN="${PYTHON_BIN:-$TARGET_VENV/bin/python}"
PIP_BIN="${PIP_BIN:-$TARGET_VENV/bin/pip}"

if [[ "${REINSTALL:-0}" == "1" ]] || ! "$PYTHON_BIN" -c 'import numpy, zappy_ai' >/dev/null 2>&1; then
	"$PIP_BIN" install --quiet numpy
	"$PIP_BIN" install --quiet -e "$AI_DIR"
fi

"$PYTHON_BIN" -m zipapp "$AI_DIR/src" -m 'zappy_ai.client:main' -p "$PYTHON_BIN" -o "$ROOT_DIR/client"
chmod +x "$ROOT_DIR/client"
printf 'Built client: %s\n' "$ROOT_DIR/client"
