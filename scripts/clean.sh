#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:-clean}"
TARGET="${2:-all}"

clean_server() {
	if [[ -f "$ROOT_DIR/zappy/Makefile" ]]; then
		make -C "$ROOT_DIR/zappy" "$1"
	fi
	if [[ "$1" == "fclean" ]]; then
		rm -f "$ROOT_DIR/server"
	fi
}

clean_client() {
	rm -rf "$ROOT_DIR/zappy_ai/build" "$ROOT_DIR/zappy_ai/dist" "$ROOT_DIR/zappy_ai/src/"*.egg-info "$ROOT_DIR/zappy_ai/"*.egg-info
	if [[ "$1" == "fclean" ]]; then
		rm -f "$ROOT_DIR/client" "$ROOT_DIR/zappy_ai/client"
	fi
}

clean_gfx() {
	rm -rf "$ROOT_DIR/ZAPPY_GC/build"
	if [[ "$1" == "fclean" ]]; then
		rm -f "$ROOT_DIR/gfx" "$ROOT_DIR/gfx.pck"
	fi
}

case "$MODE" in
	clean|fclean)
		;;
	*)
		printf 'Unknown mode: %s (expected: clean, fclean)\n' "$MODE" >&2
		exit 1
		;;
esac

case "$TARGET" in
	all)
		clean_server "$MODE"
		clean_client "$MODE"
		clean_gfx "$MODE"
		;;
	server)
		clean_server "$MODE"
		;;
	client)
		clean_client "$MODE"
		;;
	gfx)
		clean_gfx "$MODE"
		;;
	*)
		printf 'Unknown target: %s (expected: all, server, client, gfx)\n' "$TARGET" >&2
		exit 1
		;;
esac
