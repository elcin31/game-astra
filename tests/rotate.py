"""Stop our isolated Linux Godot child as it enters three real renames.

Only disposable profiles. Never modify production saves or insert fault hooks in
game code. Require evidence of the exact rename and before/after file contents.
"""
import os
from pathlib import Path
import signal
import subprocess
import sys
import tempfile
from zipfile import ZipFile

here = Path(__file__).resolve().parent
dist = Path(sys.argv[1] if len(sys.argv)>1 else 'build').resolve()


def exercise(pack, mode, point, root):
    data = root / f"{pack.name}-{mode}-{point}"
    data.mkdir()
    env = dict(os.environ, XDG_DATA_HOME=str(data), ROMA_TEST_HOME=str(data))
    command = ["godot", "--headless", "--audio-driver", "Dummy", "--fixed-fps", "60",
               "--main-pack", str(pack), "--script", str(here/"interruption.gd"), "--", mode]

    def run(phase):
        proc = subprocess.run(command+[phase], cwd=root, env=env, timeout=120, check=True,
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        assert not any(b in proc.stdout for b in ["ERROR:", "FAIL ", "leaked at exit"]), proc.stdout
        if phase != "prepare":
            assert "harbour 42 OK true" in proc.stdout, proc.stdout
            print(proc.stdout.strip().splitlines()[-1], flush=True)

    print(pack.name, mode, "rename", point, flush=True)
    run("prepare")
    name = "roma_history_" if mode == "hist" else "roma_alternative_"
    main, = data.rglob(name+"0")
    previous = main.read_bytes()
    manual = main.with_name(name+"1")
    untouched = manual.read_bytes()
    backup = main.with_suffix(".bak")
    staged = main.with_suffix(".new")
    # Trace the main thread only. Save is synchronous on the game thread.
    log = data / "trace"
    cmd = ["strace", "-qq", "-s", "512", "-o", str(log), "-e", "trace=rename",
           "-e", f"inject=rename:signal=SIGKILL:when={point}"]
    child = subprocess.run(cmd+command+["before-commit"], cwd=root, env=env, timeout=120)
    trace = [s for s in log.read_text().splitlines() if s.startswith("rename(")]
    print("primary",main.exists(),"backup",backup.exists(),"new",staged.exists(),flush=True)
    print(" | ".join(trace), flush=True)
    assert child.returncode == -signal.SIGKILL, child.returncode
    assert len(trace) == point, trace
    for i, (src, dst) in enumerate([(main, backup), (staged, main), (main, backup)][:point]):
        line = trace[i]
        assert f'rename("{src}", "{dst}")' in line, line
        assert ("= ?" if i == point - 1 else "= 0") in line, line
    assert staged.stat().st_size > 64 and manual.read_bytes() == untouched
    if point == 1:  # Prior to rotating the previous save.
        assert main.read_bytes() == previous and staged.read_bytes() != previous
    else:
        assert backup.read_bytes() == previous
        if point == 2:  # Old slot rotated, new one not installed yet.
            assert not main.exists()
        else:  # Transfer installed, arrival not yet committed.
            assert main.read_bytes() != previous
    run("before-commit" if point < 3 else "replay")
    run("second-launch")
    assert untouched == manual.read_bytes()
    print("ROTATE OK", pack.name, mode, point, flush=True)


with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    with ZipFile(dist/"ROMA.apk") as apk, ZipFile(root/"android.zip","w") as bundle:
        for name in apk.namelist():
            if name.startswith("assets/") and not name.endswith("/"):
                bundle.writestr(name[7:], apk.read(name))
    with ZipFile(dist/"ROMA-Windows-x64.zip") as archive:
        archive.extract("ROMA.exe",root)
    for pack in ["android.zip","ROMA.exe"]:
        for mode in ["hist","alt"]:
            for point in (1, 2, 3):
                exercise(root/pack, mode, point, root)
