"""Rank pubic-hair styles from textures or in-game screenshots.

Two modes, both sorted shortest -> longest (lowest hair score first):

  textures
    Sums the texture alpha channel inside a crop region. Works on RGBA
    textures such as PorcPubes' 4096x4096 BC7 DDS files (Pillow reads BC7).
    Score = sum(alpha) / 255, i.e. effectively "how much opaque hair area"
    sits in the crop. Independent of pose and lighting.

  screenshots
    Scores a crop region (ROI) in grayscale screenshots. Each pixel is
    normalized against the 95th-percentile brightness in the ROI (local skin
    reference), then:
      mass += max(0, mass_threshold - value / ref)   when ratio < mass_threshold
      area += 1                                      when ratio < area_threshold
    This tolerates the pose/lighting changes between in-game shots better
    than a raw pixel diff. Files are mapped to style labels in sorted filename
    order via --order.

Examples:
  # PorcPubes textures (shortest -> longest)
  python tools/rank_styles.py textures ^
      "E:\\Workbench\\Fallout4-Modding\\vendor\\PorcPubes\\extracted\\Textures\\overlays\\Jeffey67" ^
      --match "Pubic_*.dds" --crop 1570 3450 2526 4096

  # In-game screenshots; --order labels must follow sorted filename order
  # (this example matches the 19 PorcPubes shots taken in the old order)
  python tools/rank_styles.py screenshots ^
      "E:\\Workbench\\Fallout4-Modding\\_my_mods\\BushyBusiness\\in-game_screens" ^
      --roi 1180 830 1360 935 --order "20,10,08,07,21,14,13,06,18,19,11,12,22,09,04,16,05,02,01"

Pillow is required (use the PorcPubes venv or `pip install Pillow`).
"""

import argparse
import json
import sys
from pathlib import Path

try:
    from PIL import Image, ImageStat
except ImportError:  # pragma: no cover - depends on the local Python
    sys.exit(
        "Pillow is required. Use the PorcPubes venv or run: pip install Pillow"
    )


def parse_box(values):
    """Parse X0 Y0 X1 Y1 into a Pillow crop box (x0, y0, x1, y1)."""
    if values is None:
        return None
    if len(values) != 4:
        raise SystemExit("Expected four integers: X0 Y0 X1 Y1")
    x0, y0, x1, y1 = values
    if x1 <= x0 or y1 <= y0:
        raise SystemExit(f"Invalid box ({x0}, {y0}, {x1}, {y1})")
    return (x0, y0, x1, y1)


def open_cropped(path, box, mode):
    im = Image.open(path)
    if mode is not None:
        im = im.convert(mode)
    if box is not None:
        im = im.crop(box)
    return im


def rank_textures(args):
    directory = Path(args.directory)
    files = sorted(directory.glob(args.match))
    if not files:
        raise SystemExit(f"No files matching {args.match!r} in {directory}")

    crop = parse_box(args.crop)
    results = []
    for path in files:
        im = open_cropped(path, crop, "RGBA")
        alpha = im.getchannel("A")
        mass = ImageStat.Stat(alpha).sum[0] / 255.0
        results.append({"name": path.stem, "alpha_mass": round(mass, 2)})

    results.sort(key=lambda r: (r["alpha_mass"], r["name"]))
    return {
        "mode": "textures",
        "directory": str(directory),
        "match": args.match,
        "crop": crop,
        "results": results,
        "order": [r["name"] for r in results],
    }


def rank_screenshots(args):
    directory = Path(args.directory)
    files = sorted(directory.glob(args.match))
    if not files:
        raise SystemExit(f"No files matching {args.match!r} in {directory}")

    labels = None
    if args.order:
        labels = [s.strip() for s in args.order.split(",") if s.strip()]
        if len(labels) != len(files):
            raise SystemExit(
                f"--order has {len(labels)} labels but {len(files)} screenshots matched"
            )

    roi = parse_box(args.roi)
    results = []
    for i, path in enumerate(files):
        im = open_cropped(path, roi, "L")
        values = im.tobytes()
        ordered = sorted(values)
        idx = min(len(ordered) - 1, int(len(ordered) * args.percentile / 100.0))
        ref = ordered[idx]
        mass = 0.0
        area = 0
        for v in values:
            ratio = v / max(1, ref)
            if ratio < args.mass_threshold:
                mass += args.mass_threshold - ratio
            if ratio < args.area_threshold:
                area += 1
        label = labels[i] if labels else path.stem
        results.append(
            {
                "file": path.name,
                "label": label,
                "mass": round(mass, 1),
                "area": area,
            }
        )

    key = "mass" if args.sort == "mass" else "area"
    results.sort(key=lambda r: (r[key], r["label"]))
    return {
        "mode": "screenshots",
        "directory": str(directory),
        "match": args.match,
        "roi": roi,
        "percentile": args.percentile,
        "mass_threshold": args.mass_threshold,
        "area_threshold": args.area_threshold,
        "sort": args.sort,
        "results": results,
        "order": [r["label"] for r in results],
    }


def print_textures(payload):
    print(f"{'Rank':<5} {'Style':<28} {'Alpha mass':>10}")
    for rank, row in enumerate(payload["results"], 1):
        print(f"{rank:<5} {row['name']:<28} {row['alpha_mass']:>10.1f}")
    print("\nOrder (shortest -> longest):")
    print(", ".join(payload["order"]))


def print_screenshots(payload):
    print(f"{'Rank':<5} {'Label':<24} {'Mass':>10} {'Area':>10}  File")
    for rank, row in enumerate(payload["results"], 1):
        print(
            f"{rank:<5} {row['label']:<24} {row['mass']:>10.1f} "
            f"{row['area']:>10}  {row['file']}"
        )
    print("\nOrder (shortest -> longest, by {}):".format(payload["sort"]))
    print(", ".join(payload["order"]))


def main():
    parser = argparse.ArgumentParser(
        description="Rank pubic-hair styles from textures or in-game screenshots.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    sub = parser.add_subparsers(dest="mode", required=True)

    tex = sub.add_parser("textures", help="score RGBA textures by alpha coverage")
    tex.add_argument("directory", help="folder containing the texture files")
    tex.add_argument("--match", default="*.dds", help="filename glob (default: *.dds)")
    tex.add_argument(
        "--crop",
        nargs=4,
        type=int,
        metavar=("X0", "Y0", "X1", "Y1"),
        help="crop region (default: full image)",
    )
    tex.add_argument("--json", metavar="OUT", help="write results as JSON")
    tex.set_defaults(func=rank_textures, printer=print_textures)

    shots = sub.add_parser("screenshots", help="score in-game screenshots by ROI darkness")
    shots.add_argument("directory", help="folder containing the screenshots")
    shots.add_argument("--match", default="*.jpg", help="filename glob (default: *.jpg)")
    shots.add_argument(
        "--roi",
        nargs=4,
        type=int,
        metavar=("X0", "Y0", "X1", "Y1"),
        help="region of interest (default: full image)",
    )
    shots.add_argument(
        "--order",
        help="comma-separated style labels matching sorted filenames",
    )
    shots.add_argument(
        "--percentile",
        type=float,
        default=95.0,
        help="local skin reference percentile within the ROI (default: 95)",
    )
    shots.add_argument(
        "--area-threshold",
        type=float,
        default=0.65,
        help="ratio below which a pixel counts as hair area (default: 0.65)",
    )
    shots.add_argument(
        "--mass-threshold",
        type=float,
        default=0.80,
        help="ratio below which a pixel adds to hair mass (default: 0.80)",
    )
    shots.add_argument(
        "--sort",
        choices=("mass", "area"),
        default="mass",
        help="score to sort by (default: mass)",
    )
    shots.add_argument("--json", metavar="OUT", help="write results as JSON")
    shots.set_defaults(func=rank_screenshots, printer=print_screenshots)

    args = parser.parse_args()
    payload = args.func(args)
    args.printer(payload)
    if args.json:
        out = Path(args.json)
        out.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
        print(f"\nSaved JSON: {out}")


if __name__ == "__main__":
    main()
