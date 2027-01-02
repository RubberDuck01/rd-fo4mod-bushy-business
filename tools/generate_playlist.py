"""Generate BBS_SourceData.psc from the per-package playlists in tools/data."""

import json
from pathlib import Path

repo = Path(__file__).resolve().parents[1]
data_dir = repo / "tools" / "data"
out_path = (
    repo
    / "Data"
    / "Scripts"
    / "Source"
    / "User"
    / "BushyBusiness"
    / "BBS_SourceData.psc"
)

porc = json.loads((data_dir / "porcpubes_playlist.json").read_text(encoding="utf-8"))
forever = json.loads((data_dir / "pubes_forever_playlist.json").read_text(encoding="utf-8"))

COLOR_LABELS = [
    ("blonde", "PorcPubes (Blonde)"),
    ("brunette", "PorcPubes (Brunette)"),
    ("ginger", "PorcPubes (Ginger)"),
]


def plugins_of(src):
    return list(src["plugins"]) if "plugins" in src else [src["plugin"]]


sources = []
for key, label in COLOR_LABELS:
    prefix = porc["color_prefixes"][key]
    sources.append(
        {
            "name": label,
            "plugins": plugins_of(porc),
            "playlist": [f"{prefix}{n}" for n in porc["growth_shortest_to_longest"]],
            # all 25 shapes per tint are known so excluded ones are cleared too
            "known": [f"{prefix}{n}" for n in porc["all_shapes"]],
        }
    )

sources.append(
    {
        "name": forever["source"],
        "plugins": plugins_of(forever),
        "playlist": forever["growth_shortest_to_longest"],
        "known": forever["known"],
    }
)

known_all = []
for src in sources:
    for template in src["known"]:
        if template not in known_all:
            known_all.append(template)

lines = [
    "Scriptname BBS_SourceData extends Quest",
    "",
    "; Generated from tools/data/porcpubes_playlist.json and",
    "; tools/data/pubes_forever_playlist.json. Do not edit by hand.",
    "; Re-run tools/generate_playlist.py.",
    ";",
]
for i, src in enumerate(sources):
    lines.append(f"; {i}: {src['name']} - {len(src['playlist'])} steps - {', '.join(src['plugins'])}")
lines.append("")

lines += [
    "Int Function Count() global",
    f"    Return {len(sources)}",
    "EndFunction",
    "",
]

lines.append("String Function Name(Int i) global")
for i, src in enumerate(sources[:-1]):
    kw = "If" if i == 0 else "ElseIf"
    lines.append(f"    {kw} i == {i}")
    lines.append(f'        Return "{src["name"]}"')
lines.append("    EndIf")
lines.append(f'    Return "{sources[-1]["name"]}"')
lines += ["EndFunction", ""]

lines.append("String[] Function Plugins(Int i) global")
for i, src in enumerate(sources):
    kw = "If" if i == 0 else "ElseIf"
    lines.append(f"    {kw} i == {i}")
    lines.append(f"        String[] p{i} = new String[{len(src['plugins'])}]")
    for j, plugin in enumerate(src["plugins"]):
        lines.append(f'        p{i}[{j}] = "{plugin}"')
    lines.append(f"        Return p{i}")
lines.append("    EndIf")
lines.append("")
lines.append(f"    String[] fallback = new String[{len(sources[0]['plugins'])}]")
for j, plugin in enumerate(sources[0]["plugins"]):
    lines.append(f'    fallback[{j}] = "{plugin}"')
lines.append("    Return fallback")
lines += ["EndFunction", ""]

lines.append("String[] Function Playlist(Int i) global")
for i, src in enumerate(sources):
    kw = "If" if i == 0 else "ElseIf"
    lines.append(f"    {kw} i == {i}")
    lines.append(f"        String[] a{i} = new String[{len(src['playlist'])}]")
    for j, template in enumerate(src["playlist"]):
        lines.append(f'        a{i}[{j}] = "{template}"')
    lines.append(f"        Return a{i}")
lines.append("    EndIf")
lines.append("")
lines.append(f"    String[] fallback = new String[{len(sources[0]['playlist'])}]")
for j, template in enumerate(sources[0]["playlist"]):
    lines.append(f'    fallback[{j}] = "{template}"')
lines.append("    Return fallback")
lines += ["EndFunction", ""]

lines.append("String[] Function KnownAll() global")
lines.append(f"    String[] k = new String[{len(known_all)}]")
for i, template in enumerate(known_all):
    lines.append(f'    k[{i}] = "{template}"')
lines.append("    Return k")
lines.append("EndFunction")
lines.append("")

out_path.write_text("\n".join(lines), encoding="utf-8")
print(out_path)
print(f"{len(sources)} sources, playlists: " + ", ".join(str(len(s['playlist'])) for s in sources))
print(f"{len(known_all)} known templates")
