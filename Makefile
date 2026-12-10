HOST ?= 127.0.0.1
PORT ?= 4242
WIDTH ?= 10
HEIGHT ?= 10
TEAMS ?= pollo
TEAM ?= pollo
SLOTS ?= 6
TICK ?= 100
N ?= 6
EXPORT_PRESET ?= Linux/X11

DEMO_HOST ?= $(HOST)
DEMO_PORT ?= $(PORT)
DEMO_TEAM ?= $(TEAM)
DEMO_WIDTH ?= $(WIDTH)
DEMO_HEIGHT ?= $(HEIGHT)
DEMO_SLOTS ?= 4
DEMO_AGENTS ?= 16
DEMO_TICK ?= $(TICK)
DEMO_LOG_DIR ?= $(CURDIR)/.local/demo
GODOT_ARGS ?=
DEMO_VIDEO_SECONDS ?= 20
DEMO_VIDEO_WARMUP ?= 8
DEMO_VIDEO_FPS ?= 30
DEMO_VIDEO_OUT ?=
DEMO_MODE ?=
DEMO_RECORD_PROTOCOL ?=
DEMO_REPLAY_FILE ?=
DEMO_MONTAGE_OUT ?=
DEMO_MONTAGE_RECORD_SECONDS ?= 150
DEMO_MONTAGE_AUDIO_FILES ?=
PYTHON_BIN ?= $(shell if [ -x "$(CURDIR)/.venv/bin/python" ]; then echo "$(CURDIR)/.venv/bin/python"; else command -v python3 || command -v python; fi)

SCRIPTS_DIR := scripts

all: server client gfx

server:
	@$(SCRIPTS_DIR)/build_server.sh

client:
	@$(SCRIPTS_DIR)/build_client.sh

gfx:
	@EXPORT_PRESET="$(EXPORT_PRESET)" $(SCRIPTS_DIR)/build_gfx.sh

submodules:
	@git submodule update --init --recursive

test:
	@$(MAKE) -C zappy test

run-server: server
	@PORT="$(PORT)" WIDTH="$(WIDTH)" HEIGHT="$(HEIGHT)" TEAMS="$(TEAMS)" SLOTS="$(SLOTS)" TICK="$(TICK)" $(SCRIPTS_DIR)/run.sh server

run-client: client
	@HOST="$(HOST)" PORT="$(PORT)" TEAM="$(TEAM)" N="1" $(SCRIPTS_DIR)/run.sh client

run-clients: client
	@HOST="$(HOST)" PORT="$(PORT)" TEAM="$(TEAM)" N="$(N)" $(SCRIPTS_DIR)/run.sh client

run-gfx: gfx
	@$(SCRIPTS_DIR)/run.sh gfx

demo-preflight: server client
	@test -x "$(CURDIR)/server"
	@test -x "$(CURDIR)/client"
	@"$(PYTHON_BIN)" --version
	@GODOT_BIN="$$($(SCRIPTS_DIR)/find_godot.sh)"; echo "Godot: $$GODOT_BIN"; "$$GODOT_BIN" --version

demo-full:
	@DEMO_HOST="$(DEMO_HOST)" \
		DEMO_PORT="$(DEMO_PORT)" \
		DEMO_TEAM="$(DEMO_TEAM)" \
		DEMO_WIDTH="$(DEMO_WIDTH)" \
		DEMO_HEIGHT="$(DEMO_HEIGHT)" \
		DEMO_AGENTS="$(DEMO_AGENTS)" \
		DEMO_SLOTS="$(DEMO_SLOTS)" \
		DEMO_TICK="$(DEMO_TICK)" \
		DEMO_LOG_DIR="$(DEMO_LOG_DIR)" \
		DEMO_MODE="$(DEMO_MODE)" \
		DEMO_RECORD_PROTOCOL="$(DEMO_RECORD_PROTOCOL)" \
		DEMO_REPLAY_FILE="$(DEMO_REPLAY_FILE)" \
		GODOT_ARGS="$(GODOT_ARGS)" \
		$(SCRIPTS_DIR)/demo_full.sh

demo-video:
	@DEMO_HOST="$(DEMO_HOST)" \
		DEMO_PORT="$(DEMO_PORT)" \
		DEMO_TEAM="$(DEMO_TEAM)" \
		DEMO_WIDTH="$(DEMO_WIDTH)" \
		DEMO_HEIGHT="$(DEMO_HEIGHT)" \
		DEMO_AGENTS="$(DEMO_AGENTS)" \
		DEMO_SLOTS="$(DEMO_SLOTS)" \
		DEMO_TICK="$(DEMO_TICK)" \
		DEMO_LOG_DIR="$(DEMO_LOG_DIR)" \
		DEMO_MODE="1" \
		DEMO_RECORD_PROTOCOL="$(DEMO_RECORD_PROTOCOL)" \
		DEMO_REPLAY_FILE="" \
		DEMO_VIDEO_SECONDS="$(DEMO_VIDEO_SECONDS)" \
		DEMO_VIDEO_WARMUP="$(DEMO_VIDEO_WARMUP)" \
		DEMO_VIDEO_FPS="$(DEMO_VIDEO_FPS)" \
		DEMO_VIDEO_OUT="$(DEMO_VIDEO_OUT)" \
		GODOT_ARGS="$(GODOT_ARGS)" \
		$(SCRIPTS_DIR)/demo_video.sh

demo-replay-video:
	@DEMO_HOST="$(DEMO_HOST)" \
		DEMO_PORT="$(DEMO_PORT)" \
		DEMO_TEAM="$(DEMO_TEAM)" \
		DEMO_WIDTH="$(DEMO_WIDTH)" \
		DEMO_HEIGHT="$(DEMO_HEIGHT)" \
		DEMO_AGENTS="$(DEMO_AGENTS)" \
		DEMO_SLOTS="$(DEMO_SLOTS)" \
		DEMO_TICK="$(DEMO_TICK)" \
		DEMO_LOG_DIR="$(DEMO_LOG_DIR)" \
		DEMO_MODE="1" \
		DEMO_RECORD_PROTOCOL="" \
		DEMO_REPLAY_FILE="$(DEMO_REPLAY_FILE)" \
		DEMO_VIDEO_SECONDS="$(DEMO_VIDEO_SECONDS)" \
		DEMO_VIDEO_WARMUP="$(DEMO_VIDEO_WARMUP)" \
		DEMO_VIDEO_FPS="$(DEMO_VIDEO_FPS)" \
		DEMO_VIDEO_OUT="$(DEMO_VIDEO_OUT)" \
		GODOT_ARGS="$(GODOT_ARGS)" \
		$(SCRIPTS_DIR)/demo_video.sh

demo-ai-video:
	@DEMO_HOST="$(DEMO_HOST)" \
		DEMO_PORT="$(DEMO_PORT)" \
		DEMO_TEAM="$(DEMO_TEAM)" \
		DEMO_WIDTH="$(DEMO_WIDTH)" \
		DEMO_HEIGHT="$(DEMO_HEIGHT)" \
		DEMO_AGENTS="$(DEMO_AGENTS)" \
		DEMO_SLOTS="$(DEMO_SLOTS)" \
		DEMO_TICK="$(DEMO_TICK)" \
		DEMO_LOG_DIR="$(DEMO_LOG_DIR)" \
		DEMO_REPLAY_FILE="$(DEMO_REPLAY_FILE)" \
		DEMO_MONTAGE_OUT="$(DEMO_MONTAGE_OUT)" \
		DEMO_MONTAGE_RECORD_SECONDS="$(DEMO_MONTAGE_RECORD_SECONDS)" \
		DEMO_MONTAGE_AUDIO_FILES="$(DEMO_MONTAGE_AUDIO_FILES)" \
		"$(PYTHON_BIN)" $(SCRIPTS_DIR)/render_zappy_ai_video.py

clean:
	@$(SCRIPTS_DIR)/clean.sh clean all

fclean:
	@$(SCRIPTS_DIR)/clean.sh fclean all

server-clean:
	@$(SCRIPTS_DIR)/clean.sh clean server

server-fclean:
	@$(SCRIPTS_DIR)/clean.sh fclean server

client-clean:
	@$(SCRIPTS_DIR)/clean.sh clean client

client-fclean:
	@$(SCRIPTS_DIR)/clean.sh fclean client

gfx-clean:
	@$(SCRIPTS_DIR)/clean.sh clean gfx

gfx-fclean:
	@$(SCRIPTS_DIR)/clean.sh fclean gfx

re: fclean all

.PHONY: all server client gfx submodules test run-server run-client run-clients run-gfx demo-preflight demo-full demo-video demo-replay-video demo-ai-video clean fclean server-clean server-fclean client-clean client-fclean gfx-clean gfx-fclean re
