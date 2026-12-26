"""Validate the exported battle benchmark before describing a completed soak."""
import argparse
import csv
import json
from pathlib import Path
from statistics import median


def check(log, samples):
    text = log.read_text()
    if "ERROR:" in text or "leaked at exit" in text:
        raise ValueError("Engine reported an error")
    data = [json.loads(row) for row in text.splitlines() if row.startswith('{"')]
    if len(data) < 30 or data[-1]["seconds"] < 1800:
        raise ValueError("Full 30 minute run required")
    version = data[-1]["version"]
    for row in data:
        if not (row["exported"] and row["scene"] == "res://game/diagnostics/battle.tscn"
                and row["version"] == version and row["actors"] == 20
                and row["rendered_max"] > 0 and row["max_draws"] > 0):
            raise ValueError("Expected one continuous rendered session from an exported game")
        if abs(row["frames"] / row["seconds"] - row["fps"]) > 0.001:
            raise ValueError("Frame rate does not match duration")
    for a, b in zip(data, data[1:]):
        if not (a["frames"] < b["frames"] and a["rounds"] <= b["rounds"]
                and 0 < b["seconds"] - a["seconds"] < 70):
            raise ValueError("Missing or non-monotone measurement")
    if data[-1]["rounds"] <= 1:
        raise ValueError("Battle did not restart")
    print(f'{version} {len(data)} samples, {data[-1]["seconds"]:.3f}s, '
          f'{data[-1]["frames"]} frames, {data[-1]["rounds"]} rounds')
    if samples:
        with samples.open() as file:
            readings = list(csv.DictReader(file))
        times = [float(r["elapsed_s"]) for r in readings]
        if times[0] > 15 or times[-1] < 1800 or any(not 0 < b-a < 15 for a,b in zip(times,times[1:])):
            raise ValueError("Process log appears incomplete")
        rss = [int(r["rss_KiB"]) / 1024 for r in readings]
        early = median(r for t,r in zip(times,rss) if t <= 120)
        late = median(r for t,r in zip(times,rss) if t > 1680)
        print(f"RSS {len(readings)} samples, peak {max(rss):.2f} MiB, "
              f"first and last two minute medians {early:.2f} / {late:.2f} MiB")
    return data


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("log", type=Path)
    parser.add_argument("--process", type=Path)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    readings = check(args.log, args.process)
    if args.output:
        args.output.write_text(json.dumps(readings, indent=2, ensure_ascii=False) + "\n")
