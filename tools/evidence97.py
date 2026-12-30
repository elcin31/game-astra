"""Recompute the evidence behind the 0.9.7 report, including both fresh processes."""
import json
from pathlib import Path
import re
import sys

from evidence95 import require, verify
from overhaul import series


def handoffs(log, sums, version="0.9.7"):
    for name, result in (
        ("rations", "PANIS 262"), ("registry", "REGISTRY 391"),
        ("letters", "LETTER 15"), ("touch", "DELIVERY_TOUCH 198"),
        ("bread", "RATIONS_TOUCH 90"), ("graph", "checks 54102"),
    ):
        require(log(name + ".log").count(result + " FAILED 0") == 2, name)
    for name, pattern, count in (("rations", r"^PEG (\S+)$", 2),
                                 ("registry", r"^LID [01] (\S+)$", 8)):
        gaps = [float(x) for x in re.findall(pattern, log(name + ".log"), re.M)]
        require(len(gaps) == count and all(0 <= gap < .003 for gap in gaps), name)
        print(name, "max sampled gap in metres", max(gaps))
    upgrade = log("receipt-upgrade.log")
    for item in ["ROMA.apk", "ROMA-Windows-x64.zip"]:
        require(sums[item] in upgrade, "Mid-delivery migration " + item)
    for phase in ("seed 0.9.6", f"accept {version}", f"resume {version}"):
        for mode in ("hist", "alt"):
            state = "step=1 coins=39" if phase.startswith("seed") else "step=2 coins=41"
            row = f"BASKET {phase} {mode} {state} manual=1"
            require(upgrade.count(row) == 2, row)
    for mode in ("history", "alternative"):
        require(upgrade.count(f"roma_{mode}_3: OK") == 4, mode + " original slot checks")
    for size in ("960, 540", "1280, 720", "1600, 720"):
        for recipient in ("Ворота", "Mill"):
            row = f"RATIONS_TOUCH ({size}) {recipient} errors=0"
            require(log("bread.log").count(row) == 2, row)
    require("PANIS 262 FAILED 0" in log("run.final"), "source test")
    print("Bread handoffs, clerks, controls and saved 0.9.6 baskets OK")
    if version != "0.9.7":
        return
    export = log("export.log")
    require("ROMA 0.9.7 verified" in export
            and "name='org.gameastra.roma' versionCode='16' versionName='0.9.7'" in export,
            "Android identity")
    require("PANIS 74 FAILED 0" in log("film.log"), "movie")
    for marker in ("nb_frames=703", "duration=46.866667", sums["ROMA-0.9.7.mp4"]):
        require(marker in log("video.log"), "video " + marker)


def rendering(folder, log, apk_hash, version="0.9.7"):
    result = series(folder / "mobile", "forum battle forest night sailing travel".split())
    for name, row in result.items():
        require(row["seconds"] >= 30 and row["version"] == version
                and row["renderer"] == "mobile" and row["max_draws"] > 0
                and row["scene"] == f"res://tests/{name}.tscn", name)
    desk = log("desk.log")
    require(apk_hash in desk, "Comparison APK")
    shots = [json.loads(s[5:]) for s in desk.splitlines() if s.startswith("DESK ")]
    old = {"0.9.8": "0.9.7", "0.9.7": "0.9.6"}[version]
    require([s["version"] for s in shots] == [old, version, version, old], "ABBA")
    for s in shots:
        require(s["last"]["profile"] == "Low" and s["frames"] == 60 and s["max_draws"] > 0
                and s["renderer"] == "mobile" and s["max_primitives"] > 0, "counter")
    print("Primitives", [s["max_primitives"] for s in shots])
    print("Draw calls", [s["max_draws"] for s in shots])
    print("Software measurements only. No Android device is certified by this audit.")


if __name__ == "__main__":
    root = Path(__file__).resolve().parents[1]
    verify(root / "dist", Path(sys.argv[1]) if len(sys.argv) > 1 else root / "docs/results097",
           version="0.9.7")
