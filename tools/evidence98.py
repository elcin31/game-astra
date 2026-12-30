"""Recompute the evidence in docs/results098 and compare it to shipped binaries."""
import json
from pathlib import Path
import re
import sys

from evidence95 import digest, require, verify
from mesh_report import audit


def harbour(log, sums, folder, exe_hash):
    export = log("export.log")
    for marker in ("ROMA 0.9.8 verified", "name='org.gameastra.roma' versionCode='17' versionName='0.9.8'",
                   "native-code: 'arm64-v8a'", "v2 scheme (APK Signature Scheme v2): true",
                   "v3 scheme (APK Signature Scheme v3): true",
                   "af6f1ea434e69e7f120e399b2a78bf75ceb4e99d6db9838949d420198ededc39"):
        require(marker in export, marker)
    downloads = log("downloads.log")
    for item in ["SHA256SUMS", *sums]:
        require("Identical " + item in downloads, item + " download")
    require("ROMA 0.9.8 verified" in downloads, "downloaded APK")
    meshes = audit()
    require(meshes == json.loads(log("geometry.json")), "GLB summary")
    require(all(mesh["degenerate"] == 0 for mesh in meshes.values()), "degenerate faces")
    require(all(not meshes[name]["skins"] and not meshes[name]["animations"]
                for name in meshes if name.startswith("regalia/")), "portrait status changed")
    dock = log("dock.log")
    require("DOCK 7 FAILED 0" in dock and sums["ROMA.apk"] in dock, "dock capture")
    for label in ["oven", "watch", "flight", "alongside"]:
        require("PICTURE " + label + " (1280, 720)" in dock, label)
    print("Public downloads, APK certificate, original indexed meshes and four dock captures OK")
    turns = log("port.log")
    require("5fc2186fee3a440220f7809df79321c95d653fbdda8b166a6fb6a942b743515d" in turns
            and sums["ROMA.apk"] in turns, "harbour APKs")
    samples = [json.loads(line[5:]) for line in turns.splitlines() if line.startswith("PORT ")]
    require([row["version"] for row in samples] == ["0.9.7", "0.9.8", "0.9.8", "0.9.7"],
            "ABBA sequence")
    for row in samples:
        screen = row["last"]
        require(row["episode"] == "basin" and row["start_point"] == "(0.0, 0.0, 7.0)"
                and row["frames"] == 60 and row["renderer"] == "mobile"
                and screen["window"] == "(640, 360)" and screen["profile"] == "Low"
                and screen["pixels"] == "(448, 252)" and screen["actors"] == 7, "port setup")
        expected = (87992, 78, 287) if row["version"] == "0.9.7" else (63141, 86, 295)
        require(tuple(row[k] for k in ("max_primitives", "max_draws", "max_objects")) == expected,
                "port peaks")
    print("Portus Iulius and old waterfront, same start, Low, four 60-frame camera turns OK")
    game = log("port-wine.log")
    require(exe_hash in game and sums["ROMA-Windows-x64.zip"] in game, "Windows game")
    entries = dict(row.split()[::-1] for row in log("wine.sha256").splitlines())
    for name, ids in (("history", "[0]"), ("alternative", "[1, 2]")):
        line = f"PORT EXE {name} readings={ids} tracking=vigilia denarii=39"
        require(any(s.startswith(line) and s.endswith(" ok=true") for s in game.splitlines()),
                "wine reload " + name)
        for index in (0, 2, 3):
            key = f"roma_{name}_{index}"
            with (folder / "wine" / key).open("rb") as f:
                require(digest(f) == entries[key] and key + ": OK" in game, key)
    print("Both chronicles, six Windows save files, pre-upgrade and new slots OK")
    cold = log("menu.log")
    move = log("sound-upgrade.log")
    controls = log("lead.log")
    bindings = log("binds.log")
    for filename in ("ROMA.apk", "ROMA-Windows-x64.zip"):
        for sample in (cold, move, bindings):
            require(sums[filename] in sample, filename + " mismatch")
    for mode, old, full, touch in (("hist", "[0]", "[0, 1, 2]", "[0, 1, 2]"),
                                    ("alt", "[1, 2]", "[1, 2, 0]", "[2, 0, 1]")):
        for phase in ("seed 0.9.7", "accept 0.9.8", "resume 0.9.8"):
            state = "step=1 coins=39 saved=" + old if phase.startswith("seed") else "step=2 coins=41 saved=" + full
            line = f"SOUNDING {phase} {mode} {state} old={old}"
            require(move.count(line) == 2, line)
        for phase in ("take", "serve", "check"):
            reward, job = (39, 1) if phase == "take" else (46, 2)
            line = f"COLD {mode} {phase} coins={reward} step=1 job={job}"
            require(cold.count(line) == 2, line)
        for size in ("960, 540", "1280, 720", "1600, 720"):
            line = f"LEAD_TOUCH ({size}) {mode} {touch} errors=0"
            require(controls.count(line) == 2, line)
    for mode in ("history", "alternative"):
        require(move.count(f"roma_{mode}_3: OK") == 4, mode + " main")
        require(cold.count(f"roma_{mode}_3: OK") == 6, mode + " bread")
    require(cold.count("CLICK chronicles ") == 12, "resumes")
    require(cold.count("CLICK tasks ") == 4, "tracking")
    for label, source, count in (("HARBOUR_MENU", cold, 6), ("SOUNDING", move, 6),
                                 ("LEAD_TOUCH", controls, 2)):
        require(len(re.findall(rf"^{label} \d+ FAILED 0$", source, re.M)) == count, label)
    for version, total in (("0.9.7", 28), ("0.9.8", 7)):
        line = f"BINDINGS {version} skeletons=28 skins={total} FAILED 0"
        require(bindings.count(line) == 2, line)
    meshes = [line for line in bindings.splitlines() if line.startswith("SKIN ")]
    require(len(meshes) == 28 and meshes == meshes[:7] * 4, "different body statistics")
    for name, count in (("packed.log", 2), ("run.final", 1)):
        packed = log(name)
        for marker in ("PILOTS 52", "GALLEY 19", "MARKERS 24138", "TOW 568"):
            require(packed.count(marker + " FAILED 0") == count, name + " " + marker)
        casts = re.findall(r"^LEAD (hist|alt) (\d) depth=(\S+) saved=", packed, re.M)
        require(len(casts) == 6 * count, "lead trials")
        for mode, idx, depth in casts:
            require(abs(float(depth) - .444 * [3, 5, 7][int(idx)]) < .001, mode)
        rows = re.findall(r"^SUPPLY (hist|alt) stamina=(\S+) stock=(\d+)$", packed, re.M)
        require([(m, round(float(s)), int(n)) for m, s, n in rows] ==
                [("hist", 57, 9), ("alt", 56, 7)] * count, name + " delivery outcomes")
    print("Station identity, 12 cold resumes, two stock outcomes, touch input and independent poses OK")
    movie = log("film.log")
    video = log("video.log")
    require(sums["ROMA-0.9.8.mp4"] in video and "nb_frames=802" in video
            and "Decoded all video and audio streams" in video, "different movie")
    require(re.search(r"^TOW \d+ FAILED 0$", movie, re.M), "missing tow in movie")
    for key in ("nb_frames", "duration"):
        matched = re.search(rf"^{key}=([0-9.]+)$", movie, re.M)
        require(matched and matched[0] in video, key)
    rows = [json.loads(line[6:]) for line in log("soak.log").splitlines() if line.startswith("ROUND ")]
    final = json.loads(log("soak.json"))[-1]
    require([row["finished"] for row in rows] == list(range(1, final["rounds"])), "rounds")
    for key in ("nodes", "objects", "resources", "orphans", "buffer_bytes"):
        samples = [row[key] for row in rows]
        print("At round boundary", key, "min", min(samples), "max", max(samples))


if __name__ == "__main__":
    root = Path(__file__).resolve().parents[1]
    verify(root / "dist", Path(sys.argv[1]) if len(sys.argv) > 1 else root / "docs/results098",
           version="0.9.8")
