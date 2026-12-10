#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GFX_DIR="$ROOT_DIR/ZAPPY_GC"
EXPORT_PRESET="${EXPORT_PRESET:-Linux/X11}"

if [[ ! -f "$GFX_DIR/project.godot" ]]; then
	printf 'Missing ZAPPY_GC submodule. Run: git submodule update --init --recursive\n' >&2
	exit 1
fi

GODOT_EXEC="$("$ROOT_DIR/scripts/find_godot.sh")"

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
exec env ZAPPY_REPO_ROOT="$ROOT_DIR" "$GODOT_EXEC" --path "$GFX_DIR" "\$@"
EOF
	chmod +x "$ROOT_DIR/gfx"
	printf 'Created gfx launcher (no export_presets.cfg found): %s\n' "$ROOT_DIR/gfx"
fi
