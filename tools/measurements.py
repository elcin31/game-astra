"""Publish measured Mobile and soak reports from tests/mobile_profile.sh."""
import argparse
import json
from pathlib import Path

from overhaul import history, series


def collect(directory):
    scenes = series(directory, "forum battle forest night sailing travel".split())
    paths = {}
    for tier in ("low", "auto"):
        for fire in ("on", "off"):
            key = f"{tier}-{fire}"
            source = (directory / (key + ".log")).read_text().splitlines()
            laps = [json.loads(row[10:]) for row in source if row.startswith("FIRE_PATH ")]
            if (any("ERROR:" in row for row in source)
                    or [lap["lap"] for lap in laps] != [1, 2]
                    or any(lap["frames"] != 96 or lap["preset"].lower() != tier
                           or lap["fire"] != (fire == "on") for lap in laps)):
                raise ValueError(f"Incomplete or inconsistent camera test {key}")
            paths[key] = laps
    return {"scenes": scenes, "paths": paths}


def save(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--out", type=Path, default=Path("build/results"))
    parser.add_argument("--soak", type=Path)
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    save(args.out / "measurements.json", collect(args.directory))
    if args.soak:
        save(args.out / "soak.json", history(args.soak))
