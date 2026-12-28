"""Stop only our own isolated Linux Godot child at a real committed handoff."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time
from zipfile import ZipFile

here = Path(__file__).resolve().parent
dist = Path(sys.argv[1] if len(sys.argv)>1 else 'build').resolve()
with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    with ZipFile(dist/'ROMA.apk') as apk, ZipFile(root/'android.zip','w') as bundle:
        for name in apk.namelist():
            if name.startswith('assets/') and not name.endswith('/'):
                bundle.writestr(name[7:], apk.read(name))
    with ZipFile(dist/'ROMA-Windows-x64.zip') as archive:
        archive.extract('ROMA.exe',root)
    for pack in ['android.zip','ROMA.exe']:
        for mode in ['hist','alt']:
            data = root / (pack+'-'+mode)
            data.mkdir()
            env = dict(os.environ, XDG_DATA_HOME=str(data), ROMA_TEST_HOME=str(data))
            command = ['godot','--headless','--audio-driver','Dummy','--fixed-fps','60',
                       '--main-pack',str(root/pack),'--script',str(here/'interruption.gd'),'--',mode]
            print(pack,mode,flush=True)
            barrier = data/'barrier'
            with subprocess.Popen(command+['write'],env=env,cwd=root) as child:
                try:
                    for tick in range(1200):
                        if child.poll() is not None:
                            raise RuntimeError(f'No transfer, code {child.returncode}')
                        if barrier.exists() and barrier.read_text()=='42':
                            break
                        time.sleep(.05)
                    else:
                        raise TimeoutError('no checkpoint barrier')
                finally:
                    if child.poll() is None:
                        child.kill()
                assert child.wait()==-9
            # Keep the byte-identical handoff produced by the actual writer. All faults
            # below take place only in this temporary profile, with Godot stopped.
            prefix = "roma_history_" if mode == "hist" else "roma_alternative_"
            slot, = data.rglob(prefix + "0")
            backup, pending = slot.with_suffix(".bak"), slot.with_suffix(".new")
            transfer = slot.read_bytes()
            manual = slot.with_name(prefix + "1")
            prior = manual.read_bytes()

            def run(phase):
                subprocess.run(command+[phase],env=env,cwd=root,check=True,timeout=90)
                assert manual.read_bytes() == prior, "manual save changed"

            run("replay")
            run("again")
            # Interrupted rotation of the ARRIVAL save. An incomplete primary,
            # missing primary or a valid but uncommitted .new must leave the
            # destination + reward in the backup readable exactly once.
            for phase in ("missing", "corrupt", "uncommitted"):
                slot.unlink()
                backup.write_bytes(transfer)
                pending.write_bytes(prior if phase == "uncommitted" else b"incomplete")
                if phase == "corrupt":
                    slot.write_bytes(transfer[:-1])
                run(phase)
                run(phase + "-again")
            # Interrupted rotation of the DEPARTURE save. The latest committed
            # record is still Nile step four. Repeating the interaction must
            # make the same award once and leave the manual copy alone.
            slot.unlink()
            backup.write_bytes(prior)
            pending.write_bytes(transfer)
            run("before-commit")
            run("after-retry")
