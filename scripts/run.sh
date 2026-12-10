#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMPONENT="${1:-}"

HOST="${HOST:-127.0.0.1}"
PORT="${PORT:-4242}"
WIDTH="${WIDTH:-10}"
HEIGHT="${HEIGHT:-10}"
TEAMS="${TEAMS:-pollo}"
TEAM="${TEAM:-pollo}"
SLOTS="${SLOTS:-6}"
TICK="${TICK:-100}"
N="${N:-1}"

case "$COMPONENT" in
	server)
		if [[ ! -x "$ROOT_DIR/server" ]]; then
			"$ROOT_DIR/scripts/build_server.sh"
		fi
		read -r -a TEAM_LIST <<< "$TEAMS"
		exec "$ROOT_DIR/server" -p "$PORT" -x "$WIDTH" -y "$HEIGHT" -n "${TEAM_LIST[@]}" -c "$SLOTS" -t "$TICK"
		;;
	client)
		if [[ ! -x "$ROOT_DIR/client" ]]; then
			"$ROOT_DIR/scripts/build_client.sh"
		fi
		if [[ "$N" -le 1 ]]; then
			exec "$ROOT_DIR/client" -h "$HOST" -p "$PORT" -n "$TEAM"
		fi
		seq "$N" | xargs -n1 -P "$N" -I{} "$ROOT_DIR/client" -h "$HOST" -p "$PORT" -n "$TEAM"
		;;
	gfx)
		if [[ ! -x "$ROOT_DIR/gfx" ]]; then
			"$ROOT_DIR/scripts/build_gfx.sh"
		fi
		exec "$ROOT_DIR/gfx"
		;;
	*)
		printf 'Usage: %s <server|client|gfx>\n' "$0" >&2
		exit 1
		;;
esac
