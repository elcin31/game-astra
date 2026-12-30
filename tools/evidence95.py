"""Cross-check release 0.9.5 evidence. Never parse known failed attempts as successes."""
import hashlib
import io
import json
import re
import sys
import zipfile
from contextlib import redirect_stdout
from pathlib import Path

import check_soak
import measurements
import route_report


def require(condition, label):
    if not condition:
        raise ValueError(label)


def digest(stream):
    h = hashlib.sha256()
    for chunk in iter(lambda: stream.read(1024 * 1024), b""):
        h.update(chunk)
    return h.hexdigest()


def verify(dist, folder, version="0.9.5"):
    newer = version in ("0.9.6", "0.9.7", "0.9.8")
    require(newer or version == "0.9.5", "Unknown release")
    def log(name):
        text = (folder / name).read_text()
        require(not re.search(r"ERROR:|^FAIL[: ]|FAILED [1-9]|signal 11|leaked at exit",
                              text, re.M), f"Failure in {name}")
        return text

    sums = {}
    for line in (dist / "SHA256SUMS").read_text().splitlines():
        expected, asset = line.split()
        require(asset in {"ROMA.apk", "ROMA-Windows-x64.zip", f"ROMA-{version}.mp4"}, asset)
        with (dist / asset).open("rb") as stream:
            sums[asset] = digest(stream)
        require(sums[asset] == expected, asset)
    require(len(sums) == 3, "Incomplete distribution")
    with zipfile.ZipFile(dist / "ROMA-Windows-x64.zip") as archive:
        with archive.open("ROMA.exe") as stream:
            exe_hash = digest(stream)
    repeats = log("repeat.log")
    for value in (sums["ROMA.apk"], exe_hash):
        require(value in repeats.split("RUN audit")[0], "Repeat tests used different code")
    for i in range(1, 5):
        for pack in ["android.zip", "ROMA.exe"]:
            require(repeats.count(f"RUN {i} {pack} alt") == 1, (i, pack))
    require(repeats.count("RELICS 198 FAILED 0") == 2, "geometry / delivery")
    require(repeats.count("COMMANDER CHECKS 146 FAILED 0") == 8, "eight restarts")
    require(log("mixer.log").count("MIXER 20655 FAILED 0") == 2, "mixer")
    require(log("interruptions.log").count("harbour 42 OK true") == 40, "interruptions")
    if version in ("0.9.7", "0.9.8"):
        from evidence97 import handoffs
        handoffs(log, sums, version)
        if version == "0.9.8":
            from evidence98 import harbour
            harbour(log, sums, folder, exe_hash)
    elif newer:
        from evidence96 import receipts
        receipts(log, exe_hash)
    else:
        require("slot 0 hist will step 1 coins 39 treasury 8 invoked true" in log("native-upgrade.log")
                and "roma_history_3: OK" in log("native-upgrade.log"), "native menu")
    identity = log("identity.log")
    require("APK identity and ascending version codes OK" in identity and
            sums["ROMA.apk"] in identity, "APK identity")
    upgrades = log("apk-upgrade.log").split("Android resources ")[1:]
    predecessors = ["0.2.0", "0.9.1", "0.9.2", "0.9.3", "0.9.4"] + (["0.9.5"] if newer else [])
    if version in ("0.9.7", "0.9.8"):
        predecessors.append("0.9.6")
    if version == "0.9.8":
        predecessors.append("0.9.7")
    require(len(upgrades) == len(predecessors), "old builds")
    for block, previous in zip(upgrades, predecessors):
        if version == "0.9.8":
            # Between complete releases only. Keep the final hash and all errors mandatory.
            marker = "\n--- Continued in a fresh process after workspace restart ---"
            if previous != predecessors[-1]:
                block = block.rstrip().removesuffix(marker)
            original = re.search(r"^v" + re.escape(previous) + r"\n([a-f0-9]{64})$", identity, re.M)
            require(original and original[1] + "  old.apk" in block, "APK source " + previous)
            require(": FAILED" not in block and "did NOT match" not in block, "hashes " + previous)
        require(block.startswith("v" + previous + " -> current") and
                sums["ROMA.apk"] in block and "roma_" in block and
                block.rstrip().endswith(": OK"), "upgrade " + previous)
        if previous != "0.2.0":
            require(re.search(r"^UPGRADE .* 614 FAILED 0$", block, re.M), "slots " + previous)
    if version == "0.9.8":
        print("Eight published Android builds, prior APK hashes and preserved save checksums OK")
    film = (("REGISTRY 28 FAILED 0", "COURIER 62 FAILED 0", "nb_frames=384", "duration=25.600000")
            if newer else ("FILM 21 FAILED 0", "nb_frames=578"))
    if version == "0.9.7":
        film = ("PANIS ", "codec_name=h264", "codec_name=aac")
    if version == "0.9.8":
        film = ("PILOTS 24 FAILED 0", "TOW ", "codec_name=h264", "codec_name=aac")
    for result in (*film, "width=1280", "height=720"):
        require(result in log("film.log"), result)
    require("GALLERY FAILED 0" in log("gallery.log") and
            "COMPARISON FAILED 0" in log("layouts.log"), "captures")
    # Both suites enumerate the staged scenes. Chapter VI adds one four-shot hearing.
    tableaux = {"0.9.7": "TABLEAUX 705", "0.9.8": "TABLEAUX 711"}.get(version, "TABLEAUX 677")
    screen = {"0.9.7": "SCREEN 8130", "0.9.8": "SCREEN 8220"}.get(version, "SCREEN 7812")
    for test in ("EXCHANGE 5985", "CONTACTS 193", "RECEIPTS 40", "HELM 10", "COMBAT 47",
                 "FIELD 931", tableaux, "MANDATES 42"):
        require(log("packed.log").count(test + " FAILED 0") == 2, test)
    for test in ("CIVIC_INPUT 162" if newer else "CIVIC_INPUT 156", "NAVAL_BUDGET 23", "CONSEQUENCES 1482", screen):
        require(log("extra.log").count(test + " FAILED 0") == 2, test)
    require(log("packed.log").count("LIFECYCLE pause, resume, close checkpoint OK") == 2,
            "lifecycle")
    print("Release hashes, old APKs, gameplay, interruption, mixer and UI logs OK")
    print("ROMA.exe", exe_hash)

    with redirect_stdout(io.StringIO()) as output:
        route_report.audit(folder)
    routes = json.loads(output.getvalue())
    require(routes == json.loads(log("routes.json")), "route summary")
    paths = {(key.split("-")[0], tuple(row["episodes"])) for key, row in routes.items()}
    episodes = {e for _, path in paths for e in path}
    require((len(episodes), len(paths), len(routes)) == (57, 17, 20), "coverage")
    print("Routes", len(routes), "distinct", len(paths), "episodes", len(episodes),
          "steps", sum(row["steps"] for row in routes.values()))
    actual = check_soak.check(folder / "soak.log", folder / "process.csv")
    require(actual == json.loads(log("soak.json")) and actual[-1]["version"] == version,
            "soak summary")
    require(exe_hash in log("soak-check.log"), "soak executable")
    if version in ("0.9.7", "0.9.8"):
        from evidence97 import rendering
        rendering(folder, log, sums["ROMA.apk"], version)
        return
    if newer:
        from evidence96 import rendering
        rendering(folder, log, sums["ROMA.apk"])
        return
    mobile = measurements.collect(folder / "mobile")
    require(mobile == json.loads(log("measurements.json")), "benchmark summary")
    for name, result in mobile["scenes"].items():
        require(result["seconds"] >= 30 and result["version"] == "0.9.5"
                and result["renderer"] == "mobile" and result["max_draws"] > 0, name)
    parallel = measurements.collect(folder / "mobile-concurrent")
    require(parallel == json.loads(log("concurrent.json")), "concurrent summary")
    print("Six software-rendered Vulkan scenes and four camp approaches, concurrent and alone OK")
    pairs = json.loads(log("pairs/pairs.json"))
    require(len(pairs) == 6, "paired measurements")
    for test, laps in (("forum", (1,)), ("battle", (1, 2))):
        for lap in laps:
            for ref, version in (("v0.9.4", "0.9.4"), ("0f9791d", "0.9.5")):
                key = f"{test}-{lap}-{ref}"
                row, = (json.loads(line) for line in log("pairs/" + key + ".log").splitlines()
                        if line.startswith("{"))
                require(row == pairs[key] and row["scene"] == f"res://tests/{test}.tscn"
                        and row["version"] == version and row["seconds"] >= 30, key)
    print("Paired reference checks OK")
    print("This check cannot certify hardware performance, touch latency or installation.")


if __name__ == "__main__":
    root = Path(__file__).resolve().parents[1]
    verify(root / "dist", Path(sys.argv[1]) if len(sys.argv) > 1 else root / "docs/results095")
