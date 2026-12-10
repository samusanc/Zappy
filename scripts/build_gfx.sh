#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GFX_DIR="$ROOT_DIR/ZAPPY_GC"
EXPORT_PRESET="${EXPORT_PRESET:-Linux/X11}"

if [[ ! -f "$GFX_DIR/project.godot" ]]; then
	printf 'Missing ZAPPY_GC submodule. Run: git submodule update --init --recursive\n' >&2
	exit 1
fi

find_godot() {
	if [[ -n "${GODOT_BIN:-}" ]]; then
		if [[ -x "$GODOT_BIN" ]]; then
			printf '%s\n' "$GODOT_BIN"
			return 0
		fi
		printf 'Configured GODOT_BIN is not executable: %s\n' "$GODOT_BIN" >&2
		return 1
	fi

	local candidate
	for candidate in "$(command -v godot4 2>/dev/null || true)" "$(command -v godot 2>/dev/null || true)"; do
		if [[ -n "$candidate" && -x "$candidate" ]]; then
			printf '%s\n' "$candidate"
			return 0
		fi
	done

	if [[ -d "$HOME/Godot" ]]; then
		candidate="$(find "$HOME/Godot" -maxdepth 2 -type f -name 'Godot*' -perm -u+x 2>/dev/null | sort | head -n 1 || true)"
		if [[ -n "$candidate" ]]; then
			printf '%s\n' "$candidate"
			return 0
		fi
	fi

	printf 'Godot executable not found. Install godot4/godot or set GODOT_BIN.\n' >&2
	return 1
}

GODOT_EXEC="$(find_godot)"

if [[ -f "$GFX_DIR/export_presets.cfg" ]]; then
	mkdir -p "$GFX_DIR/build"
	"$GODOT_EXEC" --headless --path "$GFX_DIR" --export-release "$EXPORT_PRESET" "$GFX_DIR/build/gfx"
	cp -f "$GFX_DIR/build/gfx" "$ROOT_DIR/gfx"
	if [[ -f "$GFX_DIR/build/gfx.pck" ]]; then
		cp -f "$GFX_DIR/build/gfx.pck" "$ROOT_DIR/gfx.pck"
	fi
	chmod +x "$ROOT_DIR/gfx"
	printf 'Exported gfx: %s\n' "$ROOT_DIR/gfx"
else
	cat > "$ROOT_DIR/gfx" <<EOF
#!/usr/bin/env bash
set -euo pipefail
exec "$GODOT_EXEC" --path "$GFX_DIR" "\$@"
EOF
	chmod +x "$ROOT_DIR/gfx"
	printf 'Created gfx launcher (no export_presets.cfg found): %s\n' "$ROOT_DIR/gfx"
fi
