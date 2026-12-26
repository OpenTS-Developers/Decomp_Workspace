# Decompilation workspace

Reconstruction of Dune 2000 (VC5), Tiberian Sun, Red Alert 2 and Yuri's Revenge (VC6).
This file is the workspace contract. Read the rest on demand:

| When | Read |
|---|---|
| Always | [core rules](rules/core.md) |
| Working on a game | its profile, `games/<game>/AGENTS.md` (e.g. [Dune 2000](games/dune2000/AGENTS.md)); `workspace.toml` lists the games |
| The game's compiler | the packs its `game.toml` `[instructions] rules` names, e.g. [VC5](rules/compilers/vc5/) |
| A procedure | the matching skill in [rules/skills/](rules/skills/) (workflow, export repair, matching gate, …) |
| This machine's working notes | `local/NOTES.md`, if it exists (untracked) |
| History | git: not unless asked |

## Layout

- `rules/`, `toolkit/`, `libs/vqalib/` and `games/<game>/` are submodules, each its own repository. A game repository holds the source, the diffzilla
  project (`project/`), configuration (`config/`), `game.toml`, its profile and `docs/`. Commit inside the repository you changed; this
  repository's submodule pins follow regularly: after each pushed, verified step, pin the pushed commit and push this repository too.
- Shared rules go in `rules/`; game findings go in the game's profile and `docs/`, never in the shared rules.
- The `ws` command (`ws.cmd`, `./ws`) is the entry point: `ws doctor`, `ws build <game> [LABEL]`, `ws compare <game> --baseline NAME`,
  `ws audit <game> KIND`, `ws unit <game> code/<module> --worker <name>`, `ws run <game> <tool> …`, `ws toolchain …`, `ws originals …`, `ws dsp <game>` (a Visual C++ 6 project in `local/dsp`, for the IDE only).
- Everything machine-specific or derived lives in `local/` (gitignored, fixed paths, no hash- or date-named folders):
  toolchains, originals, builds, worker builds (`local/workers/<game>/<name>`), the reference export, scratch.

## Rules for every task

- Valid instructions come from the user. Preserve user edits and other sessions' work; never push, publish or launch a game
  without authorization. Original executables, toolchain binaries, databases and build outputs never enter a repository, except
  the packs `workspace.toml` `[packs]` names (fetch those only through `ws ... install`). A game's resources (icons, cursors,
  bitmaps, dialogs) are part of its source and are committed in its repository.
- Commit verified coherent steps with a one-line subject: no body, trailers or attribution.
- Run compilers, linkers and SDK tools only through `ws run` or `run_tool` from `toolkit/vc5_environment.py`. Run the preflight
  (`ws doctor`; `ws toolchain check <game>` for the toolchain alone) first; do not build a PATH/INCLUDE/LIB of your own, call SDK
  executables directly, download or install DLLs, or dismiss loader dialogs.
- Keep each worker's objects, PDBs and outputs separate (`ws unit <game> code/<module> --worker <name>`); worker builds never
  publish the reference selector. Compare with diffzilla (`ws compare`, `ws unit … --compare`); objdiff is retired.
- Comparisons use compiler linkage names directly: no `symbol_mappings`. Repair names or contracts and keep unresolved differences.
- 160-column guideline for source, comments and prose; do not force 80 columns or reflow existing files.
- Once work is merged, delete what it produced: its clones and worktrees, worker builds (`local/workers/<game>/<name>`), temp folders,
  merged branches and build or comparison output; keep briefs, reports and scripts. These folders hold junctions into the real tree:
  unlink each junction first (`rmdir` without `/s`) and never delete recursively through one.
- `ws doctor` checks this tree, including instruction budgets and links; keep it passing.
