"""Audit 0.9.6 raw data including manual saves, packaged game and actual desk."""
import json
from pathlib import Path
import sys

from evidence95 import require, verify
from overhaul import series


def receipts(log, exe_hash):
    native = log("native-upgrade.log")
    require(exe_hash in native and "LETTER 15 FAILED 0" in native, "Wine process")
    for key in ("hist step=2 coins=41 people=1 senate=2", "alt step=2 coins=41 people=0 senate=3"):
        require(key in native and log("letters.log").count(key) == 2, key)
    require(log("reopen.log").count("LETTER 15 FAILED 0") == 2, "Wine cross-read")
    require(log("registry.log").count("REGISTRY 383 FAILED 0") == 2, "desk choices")
    require(log("delivery-touch.log").count("DELIVERY_TOUCH 198 FAILED 0") == 2, "touch")
    for name in ("roma_alternative_3", "roma_history_3"):
        require(name + ": OK" in native and log("letters.log").count(name + ": OK") == 2, name)
    require("LIFECYCLE pause, resume, close checkpoint OK" in log("run.final"), "source")
    require("ROMA 0.9.6 verified" in log("export.log") and "versionCode='15'" in log("export.log"),
            "version and export")
    print("Physical handoffs, bilingual captions, native EXE slots and menu resumption OK")


def rendering(folder, log, apk_hash):
    result = series(folder / "mobile", "forum battle forest night sailing travel".split())
    for name, row in result.items():
        require(row["seconds"] >= 30 and row["version"] == "0.9.6"
                and row["renderer"] == "mobile" and row["max_draws"] > 0
                and row["scene"] == f"res://tests/{name}.tscn", name)
    desk = log("desk.log")
    require(apk_hash in desk, "Wrong pack in comparison")
    shots = [json.loads(s[5:]) for s in desk.splitlines() if s.startswith("DESK ")]
    require([s["version"] for s in shots] == ["0.9.5", "0.9.6", "0.9.6", "0.9.5"], "paired run")
    for s in shots:
        require(s["last"]["profile"] == "Low" and s["frames"] == 60 and s["max_draws"] > 0
                and s["renderer"] == "mobile", "counter benchmark")
    result["counter"] = shots
    print("Six scenes and two pairs of camera runs on the software Vulkan driver OK")
    print("No physical Android device is certified by this audit.")
    return result


if __name__ == "__main__":
    root = Path(__file__).resolve().parents[1]
    verify(root / "dist", Path(sys.argv[1]) if len(sys.argv) > 1 else root / "docs/results096",
           version="0.9.6")
