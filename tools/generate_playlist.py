"""Generate BBS_PorcPubesData.psc from tools/data/porcpubes_playlist.json."""

import json
from pathlib import Path

repo = Path(__file__).resolve().parents[1]
data_path = repo / "tools" / "data" / "porcpubes_playlist.json"
out_path = (
    repo
    / "Data"
    / "Scripts"
    / "Source"
    / "User"
    / "BushyBusiness"
    / "BBS_PorcPubesData.psc"
)

data = json.loads(data_path.read_text(encoding="utf-8"))
order = data["growth_shortest_to_longest"]
prefixes = data["color_prefixes"]

lines = [
    "Scriptname BBS_PorcPubesData extends Quest",
    "",
    "; Generated from tools/data/porcpubes_playlist.json. Do not edit by hand.",
    "; Growth order (shortest -> longest): " + ", ".join(order),
    "",
]

for func, key in (("Blonde", "blonde"), ("Brunette", "brunette"), ("Ginger", "ginger")):
    lines.append(f"String[] Function {func}() global")
    lines.append(f"    String[] a = new String[{len(order)}]")
    for i, num in enumerate(order):
        lines.append(f'    a[{i}] = "{prefixes[key]}{num}"')
    lines.append("    Return a")
    lines.append("EndFunction")
    lines.append("")

out_path.write_text("\n".join(lines), encoding="utf-8")
print(out_path)
