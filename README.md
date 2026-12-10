# Zappy

Umbrella repository for the 42 Zappy project, combining the C++17 game server, Python AI client, and Godot 4 graphic client as Git submodules with unified build and run tooling.

## Submodules

| Directory | Repository | Branch | Role | Stack |
| --- | --- | --- | --- | --- |
| `zappy` | https://github.com/PepeSegura/zappy.git | `main` | Game server | C++17, GNU Make |
| `zappy_ai` | https://github.com/samusanc/zappy_ai.git | `main` | Autonomous AI client | Python 3, NumPy, setuptools |
| `ZAPPY_GC` | https://github.com/samusanc/ZAPPY_GC.git | `main` | Graphic client (GUI) | Godot 4.4 (GDScript) |

## Cloning

Clone with all submodules initialized:

```bash
git clone --recurse-submodules https://github.com/samusanc/Zappy.git
cd Zappy
```

If already cloned without submodules:

```bash
make submodules
```

To pull the latest commits from tracked submodule branches:

```bash
git submodule update --remote --merge
```

## Prerequisites

- **Server (`zappy`)**: C++17 compiler (`c++` / `g++` / `clang++`), GNU Make
- **AI Client (`zappy_ai`)**: Python >= 3.10 with `venv` and `pip`
- **Graphic Client (`ZAPPY_GC`)**: Godot 4.4+ (`godot4` or `godot` in `PATH`, or `GODOT_BIN=/path/to/godot`)

## Building

Build all components (`server`, `client`, `gfx`) into the repository root:

```bash
make
```

Or build individual targets:

```bash
make server
make client
make gfx
```

Direct script equivalents:

```bash
./scripts/build_all.sh
./scripts/build_all.sh server client
./scripts/build_server.sh
./scripts/build_client.sh
./scripts/build_gfx.sh
```

### Notes

- `make client` automatically uses `VENV` if provided, `.venv/` if present, `$HOME/py312` on 42 machines, or creates a local `.venv/`, installs `numpy` and `zappy_ai`, and packages `./client` as an executable Python zipapp. Set `REINSTALL=1` to force dependency reinstallation.
- `make gfx` exports a standalone binary when `ZAPPY_GC/export_presets.cfg` is present (using `EXPORT_PRESET`, default `Linux/X11`). When no export preset file exists, it generates an executable `./gfx` launcher wrapper pointing to Godot and `ZAPPY_GC`.

## Running

Start the server:

```bash
make run-server PORT=4242 WIDTH=10 HEIGHT=10 TEAMS="pollo alpha" SLOTS=6 TICK=100
```

Start one or more AI clients:

```bash
make run-client HOST=127.0.0.1 PORT=4242 TEAM=pollo
make run-clients HOST=127.0.0.1 PORT=4242 TEAM=pollo N=6
```

Start the graphic client:

```bash
make run-gfx
```

Or invoke the generated binaries directly:

```bash
./server -p 4242 -x 10 -y 10 -n pollo alpha -c 6 -t 100
./client -h 127.0.0.1 -p 4242 -n pollo
./gfx
```

## Testing

Run the server unit and integration test suites:

```bash
make test
```

## Cleaning

```bash
make clean
make fclean
make re
```

Per-component clean targets are also available: `server-clean`, `server-fclean`, `client-clean`, `client-fclean`, `gfx-clean`, `gfx-fclean`.

## Repository Layout

```text
.
├── Makefile
├── README.md
├── scripts/
│   ├── build_all.sh
│   ├── build_client.sh
│   ├── build_gfx.sh
│   ├── build_server.sh
│   ├── clean.sh
│   └── run.sh
├── zappy/
├── zappy_ai/
└── ZAPPY_GC/
```
