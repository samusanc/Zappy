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

.PHONY: all server client gfx submodules test run-server run-client run-clients run-gfx clean fclean server-clean server-fclean client-clean client-fclean gfx-clean gfx-fclean re
