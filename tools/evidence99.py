"""Recompute the checks for the untagged post-0.9.8 build. No network or player data."""
from collections import Counter
import itertools
import json
from pathlib import Path
import re
import sys
import zipfile

from evidence95 import digest, require
from mesh_report import inspect
from route_report import check as verify_routes

BASE = Path(__file__).resolve().parents[1]
RESULTS = BASE / "docs/results099"
VERSION = "0.9.9-dev"
SIGNER = "af6f1ea434e69e7f120e399b2a78bf75ceb4e99d6db9838949d420198ededc39"


def log(name):
    data = (RESULTS / (name + ".log")).read_text()
    require(not re.search(r"ERROR:|^FAIL[: ]|FAILED [1-9]|Traceback |signal 11|leaked at exit",
                          data, re.M), name)
    return data


def checksums(file, root):
    files = {}
    for entry in file.read_text().splitlines():
        checksum, name = entry.split()
        with (root/name).open("rb") as fp:
            require(digest(fp) == checksum, name)
        files[name] = checksum
    return files


def geometry():
    bodies = checksums(RESULTS / "body.sha256", BASE)
    require(len(bodies) == 14, "seven field rigs and seven portrait sources")
    for path in bodies:
        mesh = inspect(BASE/path)
        require(not mesh["degenerate"], path)
        if "regalia" in path:
            require(not mesh["skins"] and not mesh["animations"], "portrait status changed")
        if path in ("art/lucius.glb", "art/regalia/caesar.glb"):
            print(path, mesh["triangles"], "triangles", mesh["sha256"])
    ab = log("bindings")
    require(ab.count("skeletons=28 skins=7 FAILED 0") == 4, "skin sharing")
    for tag in ("STEERING", "SLEEVE"):
        rows = [json.loads(row.split(" ", 1)[1]) for row in ab.splitlines()
                if row.startswith(tag+" {")]
        for ver in ("0.9.8", VERSION):
            samples = [row for row in rows if row["version"] == ver]
            peak = max(row["max_cm"] for row in samples)
            if tag == "STEERING":
                cases = list(itertools.product([20, 30, 60], ["left","right","deck","slow"]))
                require(Counter((s["hz"], s["mode"]) for s in samples) == Counter(cases*2), tag)
                if ver == VERSION:
                    require(peak < 1 and max(s["lift_cm"] for s in samples) < 1, tag)
            else:
                require(len(samples) == 14 and len({r["body"] for r in samples}) == 7, tag)
                require(all(s["poses"] == 50 and s["rigid"] > 0 for s in samples), "poses")
                if ver == VERSION:
                    require(peak < 6.4 and all(s["blended"] == s["cap"] > 0 for s in samples), tag)
            print(tag, ver, "peak cm", round(peak, 4))


def recovery():
    require(log("identity").count(SIGNER) == 10, "certificates")
    migration = log("apk-upgrade")
    require(migration.count("Android resources v") == 9, "old builds")
    require(migration.count("UPGRADE schema") == 8 and
            "SERVICE read CHECKS 4 FAILED 0" in migration, "slot migration")
    print("Pre-existing APK fixtures, files matching SHA-256", migration.count(": OK\n"))
    roles = log("career")
    for phase in ("seed 12", "visit 90", "resume 33"):
        require(roles.count("CAREER "+phase+" FAILED 0") == 2, phase)
    require(roles.count(": OK\n") == 24, "prior manual files")
    rotation = log("rotate")
    for pack, mode, point in itertools.product(("android.zip", "ROMA.exe"), ("hist","alt"), (1,2,3)):
        require(rotation.count(f"ROTATE OK {pack} {mode} {point}\n") == 1, "rotation")
    require(rotation.count("harbour 42 OK true") == 24, "rotation recovery")
    require(log("interruption").count("harbour 42 OK true") == 40, "stop/replay")
    print("Six identities, three rotation boundaries, both chronicles on both packs OK")


def routes():
    for source in ("packaged", "routes"):
        trace = log(source)
        shell_errors = [s for s in trace.splitlines() if s.startswith("tests/")]
        for line in shell_errors:
            print("INCOMPLETE wrapper", line)
    main = log("packaged")
    for label in ("HELM 10", "COMBAT 47", "TRADE 24", "CONTACTS 193", "EXCHANGE 5985",
                  "RECEIPTS 40", "MECHANICS CHECKS 54", "FIELD 931", "TABLEAUX 711",
                  "MANDATES 42", "PILOTS 52", "GALLEY 19", "TOW 568", "MARKERS 24138"):
        require(main.count(label + " FAILED 0") == 2, label)
    require(main.count("LIFECYCLE pause, resume, close checkpoint OK") == 2, "resume")
    for label in ("SCREEN 8220", "CONSEQUENCES 1482", "NAVAL_BUDGET 23", "CIVIC_INPUT 162"):
        require(log("routes").count(label + " FAILED 0") == 2, label)
    points = []
    for src, expected in (("packaged",4),("routes",6)):
        runs = verify_routes(RESULTS/(src+".log"))
        replay = re.findall(r"^REENTRY (?:hist|alt) (\d+) steps \d+ FAILED 0$", log(src), re.M)
        counts = [run["steps"] for run in runs]
        require(len(runs) == expected and counts == list(map(int, replay)), src+" coverage")
        if src == "packaged":
            require(counts == [137,136]*2 and runs[:2] == runs[2:], "pack parity")
        print(src, [(r["episodes"][-1], r["steps"]) for r in runs])
        points.extend(counts)
    offices = log("offices")
    seen = re.findall(r"^OFFICE (?:hist|alt) (\w+) (\w+)$", offices, re.M)
    verification = re.findall(r"^AUDIT (?:hist|alt) (\d+) points ", offices, re.M)
    require(Counter(map(int, verification)) == Counter(points), "checkpoint coverage")
    require(len(set(seen)) == 20 and len(set(dict(seen).values())) == 6, "role coverage")
    print(sum(points), "archived steps including repeats, 20 office assignments")


def builds(dist):
    hashes = checksums(dist/"SHA256SUMS", dist)
    require(set(hashes) == {"ROMA.apk", "ROMA-Windows-x64.zip", "ROMA-roles.mp4"}, "files")
    for name in hashes:
        require("Identical "+name in log("downloads"), name)
    require(hashes["ROMA.apk"] in log("mobile"), "mobile build")
    for asset in ["ROMA.apk","ROMA-Windows-x64.zip"]:
        for run in ["career","bindings"]:
            require(hashes[asset] in log(run), asset+" "+run)
    with zipfile.ZipFile(dist/"ROMA-Windows-x64.zip") as windows:
        with windows.open("ROMA.exe") as exe:
            require(digest(exe) in log("launch"), "Wine EXE")
    export = log("export")
    for marker in (SIGNER, "ROMA "+VERSION+" verified", "native-code: 'arm64-v8a'",
                   "name='org.gameastra.roma' versionCode='18' versionName='"+VERSION+"'"):
        require(marker in export, marker)
    checksums(RESULTS / "media.sha256", BASE)
    for marker in ("ROLES_FILM 30 FAILED 0", "nb_frames=380", "codec_name=h264"):
        require(marker in log("film"), marker)
    checksums(RESULTS / "wine.sha256", RESULTS / "wine")
    require("WINE99 31 FAILED 0" in log("readback"), "saved Windows profiles")
    require(log("launch").count(": OK") == 24, "old Windows slots")
    print("Sideload APK, Windows archive, diagnostic film and downloads OK")


def performance():
    mobile = log("mobile")
    measurements = [json.loads(row) for row in mobile.splitlines() if row.startswith('{"')]
    scenes = re.findall(r"^SCENE (\w+)$", mobile, re.M)
    require(scenes == "forum battle forest night sailing travel".split(), "scenes")
    require(len(measurements) == len(scenes), "missing scene")
    for name, data in zip(scenes, measurements):
        require(data["version"] == VERSION and data["renderer"] == "mobile"
                and data["seconds"] >= 20 and data["frames"] > 1 and data["max_draws"] > 0, name)
        print(name, data["frames"], "frames", data["max_draws"], "peak draws")
    for folder in ["stopped", "stopped/retry"]:
        samples = [json.loads(row) for row in log(folder+"/runner").splitlines()
                   if row.startswith('{"')]
        require(samples and samples[-1]["version"] == VERSION, folder)
        print("INCOMPLETE stress", folder, len(samples), "samples",
              round(samples[-1]["seconds"], 3), "seconds; do not aggregate")


def visibility_report():
    text = log("hero-acceptance")
    body = {line.split()[1]: json.loads(line.split(" ", 2)[2])
            for line in text.splitlines() if line.startswith("BODY ")}
    require(set(body)=={"enter", "idle", "walk", "run", "turn", "restore", "after_interaction"},
            "missing player observations")
    statuses = re.findall(r"^ACCEPTANCE (\w+) discrepancies=(\[.*?\]) input_errors=0$", text, re.M)
    require([phase for phase, _ in statuses] == ["enter", "restore"], "two processes")
    for phase, failures in statuses:
        print(phase, len(json.loads(failures)), "unmet assertions")
    for phase, record in body.items():
        require(record["role"] == "caesar", phase)
        if record["subjective"] or not record["visible"] or record["same_mesh_as_lucius"]:
            print("BLOCKED section 12", phase, record["asset"])


if __name__ == "__main__":
    geometry()
    recovery()
    routes()
    builds(Path(sys.argv[1]) if len(sys.argv)>1 else BASE/"dist")
    performance()
    visibility_report()
    print("End of evidence audit only. No 1.0 or device acceptance.")
