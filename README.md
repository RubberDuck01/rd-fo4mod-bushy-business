# Rubber Duck's Bushy Business

![Rubber Duck's Bushy Business banner](docs/images/banner.jpg)

A configurable, standalone pubic-hair growth mod for **Fallout 4 1.10.163 (OG)**. Female player characters only. NSFW.

> Glory to the bush!

## Status

- Version: **1.1.0**
- Plugin: `RD_BushyBusiness.esp` (ESL-flagged light plugin; master `Fallout4.esm` only)
- Game version: **Fallout 4 1.10.163 (OG)** — developed and tested on OG; NG/AE versions are not supported.
- Sources: **PorcPubes** (Blonde / Brunette / Ginger) and **Pubes Forever**
- Release pages: [Nexus Mods](https://www.nexusmods.com/fallout4/mods/112897) and [LoversLab](https://www.loverslab.com/files/file/54089-bushy-business/) (see `docs/nexus.html` and `docs/loverslab.html`)

## Requirements

- Fallout 4 1.10.163 (OG)
- [F4SE](https://f4se.silverlock.org/)
- MCM (Mod Configuration Menu)
- LooksMenu
- At least one supported source plugin:
  - **PorcPubes** v3.0 (CBBE `porcPubes.esp`, CBBE ESL `porcPubes.esl`, or Fusion Girl `porcPubes.esl`)
  - **Pubes Forever** (`lnrLMFO4AllInOne-PubesForeverOverlays.esl`)

The mod will not do anything without one of these source plugins installed and enabled.

## Features

### Growth

- New game: no pubic overlay (step 0).
- Every X in-game hours (MCM, 1–168, default 24): advance one step through the selected source's deterministic playlist. No random growth.
- **PorcPubes v3.0** — CBBE (`porcPubes.esp`), CBBE ESL (`porcPubes.esl`) and Fusion Girl (`porcPubes.esl`) variants are supported (identical overlay templates). Three entries (Blonde, Brunette, Ginger), 19 styles each. Growth order (shortest → longest):
  `20, 10, 08, 14, 07, 13, 06, 18, 12, 11, 21, 22, 09, 16, 19, 04, 05, 02, 01`
  Excluded shapes: `03, 15, 17, 23, 24, 25`.
- **Pubes Forever** — 15 styles (`AncientKane_Trimmed*`, `Classic*`, `SuperHairy*`).
- Before applying a style, clears any existing overlay whose template is in the supported pubic set (does not use `Overlays.RemoveAll`, so tattoos survive).
- Changing source maps progress by percentage to the nearest step; 0% stays 0.
- **Grow Now** advances one step; **Quick Start** adopts a recognised existing style by percentage (or picks a random style if none is found); **Reset Growth** removes the current overlay and returns to step 0.
- First-person flavour notifications with percentages (toggleable), plus **Show Current Status**.

### OneTrimmer

- MISC item `(RD) OneTrimmer` using the base-game Tri tool model; not auto-given.
- Obtain by crafting at a chemistry station under **Utility** — Aluminum ×4, Circuitry ×4, Fiber optics ×2, Nuclear material ×2, Screws ×4, Springs ×3 — or via MCM → Trimmer → **(Cheat) Give OneTrimmer**. Scrap returns Aluminum ×2, Circuitry ×2, Fiber optics ×1, Nuclear material ×1, Screws ×4.
- Use ritual: **drop it on the ground, then pick it up** to open the prompt (`Time for a shave?` → `Yes, power on!` / `Not yet`). Container transfers do not trigger it.
- Menu (`How much should I shave off?`):
  - `Just tidy it up` — 1 level (floors at style 1)
  - `Take a bit off` — random 2–4 levels on Pubes Forever (15 steps) / 2–5 on PorcPubes (19 steps); never 1 level, floors at style 1
  - `Take a lot off` — random 5–7 levels on Pubes Forever / 6–9 on PorcPubes; always stronger than Bit, floors at style 1
  - `Clean shave (take it all off)` — to step 0; requires 1 Cooking oil when enabled
  - `I changed my mind - let it grow!`
- Bit/Lot amounts scale with the selected pack's playlist length (max 25% / 45%) and roll when the option is chosen; the rolled target is saved if you save during the shaving delay.
- Trims floor at style 1; clean shave is the only route to 0. No partial charge: you pay for levels actually removed.
- Costs fusion cells per level removed (MCM 0–5, default 1; 0 = free) + optional Cooking oil for clean shave. Cancelling costs nothing.
- Configurable real-time shaving delay (MCM 0–10 s, default 5), random start/end lines, and one of four per-choice sound clips played when the style is applied; the end line appears after the clip finishes.

### Radiation shedding

- Optional MCM page **Radiation**, off by default. Shedding threshold 1–95%, default 10% (10 rads = 1% max HP; 100% is lethal, hence the cap).
- When enabled, growth ticks at or above the threshold shed hair instead of growing it. Drop size scales with radiation severity (base 25% up to the 95% cap), always drops at least 1 and is proportional to the current style.
- At style 0 with rads still high, each tick shows a random bald line. With radiation enabled the growth timer keeps running at max style so rising rads are caught on the next tick.
- Read once per growth tick from the `Rads` actor value (`0x000002E1`); no persistent rad state and no plugin changes.

### MCM pages

- **Growth**: Enable Pubic Hair Growth, Pubic Hair Source Mod, Hours per growth (style), Grow Now, Quick Start, Reset Growth
- **Trimmer**: (Cheat) Give OneTrimmer, Fusion Cells consumed per Style, Require (Cooking) oil for Clean shaving, Shaving delay (seconds)
- **Radiation**: Radiation causes hair loss, Shedding threshold (%)
- **Debug**: Immersive notifications, Previous/Next Style, Show Current Status, Refresh Data, Uninstall

Defaults live in `Data/MCM/Config/BushyBusiness/settings.ini` under `[Growth]`, `[Trimmer]`, `[Radiation]` and `[Debug]`.

## Installation

1. Install F4SE, MCM, LooksMenu and at least one supported source plugin (PorcPubes and/or Pubes Forever).
2. Install `RD_BushyBusiness_1.1.0.zip` with MO2 (FOMOD installer). The installer has a Welcome step and an Install step:
   - `Install Bushy Business` (required)
   - `Also install .psc source files (for modders)` (optional, unchecked by default)
3. Enable `RD_BushyBusiness.esp`, start the game, and configure the mod in the MCM.
4. For a clean removal, use **Debug → Prepare for mod removal (Uninstall)**, save the game, then remove `RD_BushyBusiness.esp` from your load order.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for release history.

## Repository layout

```
Data/
  RD_BushyBusiness.esp
  MCM/Config/BushyBusiness/{config.json,settings.ini}
  Scripts/{BBS_MainQuest.pex,BBS_PlayerEventsScript.pex,BBS_SourceData.pex}
  Scripts/Source/User/BushyBusiness/*.psc
  Sound/FX/BushyBusiness/OneTrimmer_{Tidy,Bit,Lot,Clean}.wav
  fomod/{Info.xml,ModuleConfig.xml,images/banner.jpg}
docs/
  mcm-preview.html        MCM mockup
  strings-preview.html    In-game string sheet
  fomod-preview.html      Installer mockup
  nexus.html              Nexus release description
  loverslab.html          LoversLab release description
  images/                 Preview images for the release descriptions
tools/
  build.ps1               CK-free Papyrus compile script
  generate_playlist.py    Generates BBS_SourceData.psc from tools/data/*.json
  data/                   Playlist sources of truth
  rank_styles.py          Style ordering helper (textures / screenshots)
```

- `BBS_SourceData.psc` is generated — do not hand-edit; update `tools/data/*.json` and rerun `tools/generate_playlist.py`.
- Plugin records (ESL light plugin, `Fallout4.esm` master only): QUST `BBS_MainQuest` `0x01000800`, MESG `BBS_OneTrimmerMenu` `0x01000801`, MESG `BBS_OneTrimmerPrompt` `0x01000802`, QUST `BBS_PlayerEvents` `0x01000803`, MISC `BBS_OneTrimmer` `0x01000804`, COBJ `BBS_OneTrimmerRecipe` `0x01000805`, SNDR `BBS_SND_OneTrimmerTidy/Bit/Lot/Clean` `0x01000806`–`0x01000809`; HEDR next object ID `0x80A`.

## Building

Compile with the CK-free Papyrus toolchain in the workbench at `E:\Workbench\Fallout4-Modding` (override with `-Workbench` / `-GameScripts`):

```powershell
.\tools\build.ps1
```

Use `-Release` for `-op -r -final` compiler flags.

Regenerate the source registry after playlist changes:

```powershell
python .\tools\generate_playlist.py
.\tools\build.ps1
```

The FOMOD release zip and preview images are built with the workbench scripts under `E:\Workbench\Fallout4-Modding\_my_mods\BushyBusiness\agent_scripts\` (kept outside the repo).

`tools/rank_styles.py` needs Pillow and ranks styles from texture alpha coverage or screenshot ROI darkness:

```powershell
# Textures
python tools\rank_styles.py textures "<texture folder>" --match "Pubic_*.dds" --crop 1570 3450 2526 4096

# Screenshots (labels in sorted-filename order)
python tools\rank_styles.py screenshots "<screenshot folder>" --roi 1180 830 1360 935 --order "20,10,08,..."
```

## Release checklist

- Update `MOD_VERSION_TEXT` (and `MOD_VERSION` only when a save reconcile is needed).
- Update `Data/fomod/Info.xml` `<Version>` and the MCM header version.
- Build with `tools\build.ps1 -Release`, rebuild the release zip, and name it `RD_BushyBusiness_<version>.zip`.
- Update `CHANGELOG.md` and both release pages (`docs/nexus.html`, `docs/loverslab.html`): changelog, version header, and installation ZIP filename.
- Update README version/links, open and merge the PR, tag `v<version>`, and upload the new zip and release notes.

## Development notes and gotchas

- Fallout 4 **1.10.163 (OG)** only; newer NG/AE versions are unsupported.
- `MOD_VERSION = 1` drives save-upgrade reconciliation; `MOD_VERSION_TEXT = "1.1.0"` is display-only. Bump `MOD_VERSION` only when a release needs a save reconcile, and always update `MOD_VERSION_TEXT` on release.
- Changing a playlist shifts what a saved step number means; use Reset Growth or Quick Start after updating.
- `Pubic4blond/brun/ginger` share the same 25 textures; the colour is in the `.BGEM`. `BodyHair_*` is full-body hair and is excluded.
- The mod only affects the female player character (`ActorBase.GetSex() == 1`).
- FO4 delivers player `OnItemAdded` / `OnItemRemoved` events only after `AddInventoryEventFilter`; the filter is re-armed on alias init/reset and on player load.
- Never use `Overlays.RemoveAll` — it removes tattoos too. Known overlays are cleared by template instead.
- FOMOD: MO2 ignores `moduleImage`, so the banner is set as a per-plugin `<image>`; `<file>` destinations must be full target file paths (e.g. `Scripts\BBS_MainQuest.pex`); the Welcome group uses `SelectAll` to avoid MO2's single-plugin `SelectExactlyOne` warning.
- Missing or unbound sound properties are null-guarded: the trimmer is simply silent and the end line shows immediately.
- Real-time timers do not survive a save; a pending trim completes on load. Growth uses a persisted real-time-in-game deadline.

## Credits and permissions

- Created by **Rubber Duck**.
- **Jeffey67** — Porcupine's PubicHairs (overlay source pack, not included; install separately and support the author).
- **LunaEversor** — Pubes Forever (overlay source pack, not included; install separately and support the author).
- **Assimilation by louisthird** — original inspiration and base for the OneTrimmer sound clips derived from `Sound\FX\Assimilation\ElectricTrimmer16bit.wav`. Permission has been requested; full credit to the author(s) — the clips will be replaced if permission is not granted.
- Fallout 4 and Creation Engine are trademarks/works of Bethesda Softworks / ZeniMax Media.
- Code in this repository is MIT-licensed (see `LICENSE`).

<p align="center">
  <img src="docs/images/red_star.png" alt="Red star" width="120">
</p>
