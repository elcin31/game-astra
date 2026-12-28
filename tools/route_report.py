"""Audit continuous II–epilogue logs. Counts refer to playable steps, not large quests."""
from collections import Counter
import json
from pathlib import Path
import re
import sys


def check(log: Path):
    groups, steps, ids = [], [], []
    for line in log.read_text().splitlines():
        if "ERROR:" in line or line.startswith("FAIL") or re.search(r"FAILED [1-9]", line):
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
                    or json.loads(seen) != ids or ids[-1] not in {"procession","treaty","consuls","capitol","wake","arrears"}):
                raise ValueError(f"incomplete tour {log}")
            groups.append(dict(episodes=ids, steps=len(steps), checks=int(checks), by_type=Counter(steps)))
            steps, ids = [], []
    if steps or not groups:
        raise ValueError(f"unfinished log {log}")
    return groups


def audit(folder: Path):
    baseline, packed, variants = (check(folder / name) for name in ("run.final", "packed.log", "variants.log"))
    if len(baseline) != 2 or packed != baseline * 2 or len(variants) not in [4,6,10]:
        raise ValueError("Check package parity, order and number of scenarios")
    labels = ["hist", "alt", "hist-watch-reserve", "alt-admit-water", "alt-reserve", "alt-admit-reserve-water"]
    # Previous (0.9.2) logs had no ballot and only four extra routes.
    modern = "ballot" in baseline[1]["episodes"] or (folder / "extra.log").exists()
    transactions = len(variants) == 10
    if transactions:
        extra = check(folder / "extra.log")
        combinations = check(folder / "combinations.log")
        if extra != variants[-6:]:
            raise ValueError("Check parity for both outcomes of each special ending")
        for log, routes in [("run.final", baseline), ("packed.log",packed),
                            ("variants.log", variants), ("extra.log", extra),
                            ("combinations.log", combinations)]:
            pattern = r"^REENTRY (?:hist|alt) (\d+) steps \d+ FAILED 0$"
            restored = re.findall(pattern, (folder/log).read_text(), re.MULTILINE)
            if list(map(int,restored)) != [r["steps"] for r in routes]:
                raise ValueError(f"{log}: missing cross-process checkpoint test")
        special = ["alt-east","alt-admit-republic","alt-pompey"]
        labels += special + [key + "-relief" for key in special]
    elif modern:
        if len(variants) != 6 or check(folder / "extra.log") != variants[-2:]:
            raise ValueError("Both terminal routes must match on Android and Windows")
        labels += ["alt-east", "alt-admit-republic"]
    if transactions:
        labels += ["alt-water","alt-admit","alt-reserve-water","alt-admit-reserve","alt-admit-east",
                   "alt-republic","alt-republic-reserve","alt-admit-republic-reserve"]
        variants += combinations
    results = dict(zip(labels, baseline + variants, strict=True))
    if transactions:
        actual = {label.split("-")[0]+" "+",".join(r["episodes"]) for label,r in results.items()}
        graphs = [set(json.loads(l.removeprefix("ITINERARIES "))) for l in
                  (folder/"graph.log").read_text().splitlines() if l.startswith("ITINERARIES ")]
        if len(graphs)!=2 or not (graphs[0] == graphs[1] == actual):
            raise ValueError(f"Mismatch with the script graph: {graphs[0] ^ actual if graphs else 'missing'}")
    for label, route in results.items():
        e = route["episodes"]
        if transactions:
            label = label.removesuffix("-relief")
            if label == "alt-pompey":
                if e != ["reserve","wedge","capitol"]:
                    raise ValueError(label)
                continue
            if not all(name in e for name in ("surety", "basin", "harpax")):
                raise ValueError(f"{label} skips a command")
            if "east" in label or "republic" in label:
                last = "wake" if "east" in label else "arrears"
                if e[-1] != last:
                    raise ValueError(last)
                e = e[:-1]
        if ("refuge" in e) != (label.startswith("alt") and "admit" not in label):
            raise ValueError(label)
        if ("asylum" in e) != (label.startswith("alt") and "reserve" not in label and "east" not in label):
            raise ValueError(label)
        final = "treaty" if "east" in label else ("consuls" if "republic" in label else "procession")
        if modern:
            alternative = label.startswith("alt")
            if ("strait" in e) != alternative or ("ballot" in e) != (alternative and final != "treaty"):
                raise ValueError(f"{label} mixes timelines")
            if final == "treaty":
                if e[-4:] != ["strait", "breakout", "pharos", "treaty"] or "actium" in e:
                    raise ValueError("Eastern victory must follow the escape and lighthouse")
            elif final == "consuls":
                if e[-3:] != ["ballot", "urns", "consuls"] or "settlement" in e:
                    raise ValueError("Consular path must defend the election")
            if final == "procession" and e[-3:] != ["causeway", "names", "procession"]:
                raise ValueError(f"{label} skips the memorial")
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
    audit(Path(sys.argv[1]) if len(sys.argv) > 1 else Path("docs/results094"))
