#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $# -eq 0 ]]; then
	TARGETS=(server client gfx)
else
	TARGETS=("$@")
fi

for target in "${TARGETS[@]}"; do
	case "$target" in
		server)
			"$SCRIPT_DIR/build_server.sh"
			;;
		client)
			"$SCRIPT_DIR/build_client.sh"
			;;
		gfx)
			"$SCRIPT_DIR/build_gfx.sh"
			;;
		*)
			printf 'Unknown target: %s (expected: server, client, gfx)\n' "$target" >&2
			exit 1
			;;
	esac
done
