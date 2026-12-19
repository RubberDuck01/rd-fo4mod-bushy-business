# Bushy Business

A configurable pubic-hair growth mod for Fallout 4 1.10.163. NSFW.

## Status
Early development. The first implemented source is **PorcPubes**; other sources will follow.

## Behaviour
- New game: no pubic overlay.
- Every X in-game hours: advance one step through the selected source's playlist.
- Playlist-for-all sources; no random selection.
- MCM: source dropdown, hours per step, Grow Now, Reset Growth.

## Layout
- `Data/Scripts/Source/User/BushyBusiness/` - Papyrus sources.
- `Data/Scripts/` - compiled `.pex` output.
- `Data/MCM/Config/BushyBusiness/` - MCM `config.json` + defaults.
- `Data/RD_BushyBusiness.esp` - ESL-flagged ESP plugin (light plugin; created in xEdit).
- `tools/build.ps1` - compiles against the CK-free workbench.
- `tools/data/porcpubes_playlist.json` - PorcPubes source-of-truth playlist.
- `tools/rank_styles.py` - scores texture alpha coverage or in-game screenshot ROI darkness to rank styles (needs Pillow).

## Build
Compile against the workbench at `E:\Workbench\Fallout4-Modding` (override with `-Workbench`):

```powershell
.\tools\build.ps1
```

## Requirements
- Fallout 4 1.10.163
- F4SE
- MCM
- LooksMenu
- PorcPubes (`porcPubes.esp`) for the first source
