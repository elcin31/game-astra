"""Audit continuous II–epilogue logs. Counts refer to playable steps, not large quests."""
from collections import Counter
import json
from pathlib import Path
import re
import sys


def check(log: Path):
    groups, steps, ids = [], [], []
    for line in log.read_text().splitlines():
        if "ERROR:" in line or line.startswith("FAIL"):
            raise ValueError(f"{log}: {line}")
        data = re.match(r"^(\w+) (\d+) (\w+) hp (\d+) (\w+)$", line)
        if data:
            place, step, task, health, screen = data.groups()
            if step == "0":
                if place in ids:
                    raise ValueError(f"duplicate episode {place}")
                ids.append(place)
                index = 0
            if not ids or place != ids[-1] or int(step) != index:
                raise ValueError(f"missing step before {line}")
            index += 1
            steps.append(task)
        if line.startswith("TOUR "):
            final = re.fullmatch(r"TOUR (\d+) tasks (\d+) councils (\[.*\]) (\d+) FAILED 0", line)
            if not final:
                raise ValueError(line)
            count, votes, seen, checks = final.groups()
            if (int(count) != len(steps) or int(votes) != steps.count("talk")
                    or json.loads(seen) != ids or ids[-1] not in {"procession","treaty","consuls"}):
                raise ValueError(f"incomplete tour {log}")
            groups.append(dict(episodes=ids, steps=len(steps), checks=int(checks), by_type=Counter(steps)))
            steps, ids = [], []
    if steps or not groups:
        raise ValueError(f"unfinished log {log}")
    return groups


def audit(folder: Path):
    baseline, packed, variants = (check(folder / name) for name in ("run.final", "packed.log", "variants.log"))
    if len(baseline) != 2 or packed != baseline * 2 or len(variants) not in [4,6]:
        raise ValueError("Check package parity, order and number of scenarios")
    labels = ["hist", "alt", "hist-watch-reserve", "alt-admit-water", "alt-reserve", "alt-admit-reserve-water"]
    if len(variants)==6:
        labels += ["alt-east","alt-admit-republic"]
    results = dict(zip(labels, baseline + variants, strict=True))
    for label, route in results.items():
        e = route["episodes"]
        if ("refuge" in e) != (label.startswith("alt") and "admit" not in label):
            raise ValueError(label)
        if ("asylum" in e) != (label.startswith("alt") and "reserve" not in label and label!="alt-east"):
            raise ValueError(label)
        final = {"alt-east":"treaty","alt-admit-republic":"consuls"}.get(label,"procession")
        if e[-1] != final:
            raise ValueError(f"{label} ended at {e[-1]}")
        if final != "procession":
            if "procession" in e or "marble" in e:
                raise ValueError(label)
            continue
        if ("aqueduct" in e) == ("watchfire" in e):
            raise ValueError(label)
    print(json.dumps(results, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    audit(Path(sys.argv[1]) if len(sys.argv) > 1 else Path("docs/results093"))
