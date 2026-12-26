# Decomp_Workspace

Matching decompilations of *Dune 2000*, *Tiberian Sun*, *Red Alert 2* and *Yuri's Revenge*. The aim is source code that the original compilers turn back
into the original executables, so that the games can be read, studied and preserved as they were built.

This repository brings the parts together and sets up everything needed to build and compare a game:

| Repository | What |
|---|---|
| [Dune2000_Decomp](https://github.com/OpenTS-Developers/Dune2000_Decomp) | *Dune 2000* |
| [TibSun_Decomp](https://github.com/OpenTS-Developers/TibSun_Decomp) | *Tiberian Sun* |
| [RedAlert2_Decomp](https://github.com/OpenTS-Developers/RedAlert2_Decomp) | *Red Alert 2* |
| [YurisRevenge_Decomp](https://github.com/OpenTS-Developers/YurisRevenge_Decomp) | *Yuri's Revenge* |
| [VQALib_Decomp](https://github.com/OpenTS-Developers/VQALib_Decomp) | the movie player that all four games use |
| [Decomp_Toolkit](https://github.com/OpenTS-Developers/Decomp_Toolkit) | the build, comparison and diagnosis tools behind the `ws` command |
| [Decomp_Rules](https://github.com/OpenTS-Developers/Decomp_Rules) | how the reconstruction is done |

To read the code, go to a game's repository. To build or change it, start here.

## Quick start

- 64-bit Windows 10 or later with `%SystemRoot%\System32\tar.exe` and about 3 GB free.
- Git and x86-64 CPython 3.13 on `PATH`. Include the Python `venv` module. Check that `python --version` reports 3.13.
- A short clone path such as `C:\src\Decomp_Workspace`. Build TEMP paths must fit in 48 characters.

Run these commands in PowerShell from a short parent directory. Setup downloads the compilers, diffzilla and original executables.
You need no other compiler, SDK or game installation. Stop if a checkout fails or doctor reports any failures.

```powershell
git clone --recurse-submodules https://github.com/OpenTS-Developers/Decomp_Workspace.git
if ($LASTEXITCODE) { throw 'Clone failed' }
cd Decomp_Workspace
powershell -NoProfile -ExecutionPolicy Bypass -File setup.ps1 -NoReference
if ($LASTEXITCODE) { throw 'Setup failed' }
.\ws.cmd build dune2000
if ($LASTEXITCODE) { throw 'Build failed' }
.\ws.cmd compare dune2000
```

Rerun setup after pulling; it skips what is already installed. `.\ws.cmd doctor` checks the installation: `FAIL` marks a fault and `note` an open step.

## Working on a game

Each folder under `games/` is a repository of its own. To contribute, fork the game's repository, commit in its folder and open a pull request there.

```powershell
.\ws.cmd build GAME
.\ws.cmd unit GAME MODULE --into-build
.\ws.cmd compare GAME
```

`ws build` compiles only what changed and relinks; `--full` rebuilds everything. `ws unit` compiles one module into that build.

[diffzilla](https://github.com/OpenTS-Developers/diffzilla) shows the original and the rebuilt code side by side. Open a game's `project/` folder in it; it is ready to
compare. Setup installs it in `local\tools\diffzilla\`.

Agents start at [AGENTS.md](AGENTS.md).

## Setup options

- **One game only:** run `.\ws.cmd toolchain install vc5-crt` after cloning if it is a Visual C++ 6 game, whose linker needs that component's `QSORT.C`. Then
  use `powershell -NoProfile -ExecutionPolicy Bypass -File setup.ps1 -NoReference -Games tibsun`.
- **Reference objects:** without `-NoReference`, setup also exports each game's reference objects, which takes several minutes per game. Building and comparing
  do not need them. `.\ws.cmd ref GAME --keep-selector` exports them later; without `--keep-selector` it also updates the tracked selection.
- **Your own copies:** setup downloads the compilers and executables as packs and checks every file's hash. `ws toolchain install COMPONENT --from PATH` and
  `ws originals install GAME --from PATH` take them from your own discs, installations or archives instead, if the hashes agree.
- **Pack folder:** packs are kept in `local\packs\`; `-Packs DIR` chooses another folder, where setup may add missing packs and replace outdated ones.
- **Your own diffzilla:** set `WS_DIFFZILLA` to its `diffzilla.exe`.
- **Machine settings** (diffzilla port, IDA MCP, extra roots) go in `local\workspace.local.json`; rerun `toolkit\render-mcp-config.py` after changing it. To
  shorten TEMP, set `"temp": "C:/wstmp"` there.

## License

MIT; see [LICENSE](LICENSE). Each submodule carries its own license.
