"""Measure an installed ROMA build. Read-only ADB calls, no install or app control.

SurfaceFlinger retains a short rolling window of presentation timestamps.
Use overlap to recognise lost intervals. Never splice missing frames or
interpret a battery reading as the CPU/GPU temperature.
"""
import argparse
import json
import math
import os
from pathlib import Path
import re
import shlex
import statistics
import subprocess
import time

PACKAGE = "org.gameastra.roma"
SENTINEL = 2 ** 63 - 1


def timestamps(text):
    """Actual presentation time (column 2) in ns. Drop pending frames."""
    values = set()
    for line in text.splitlines():
        row = line.split()
        if len(row) == 3 and row[1].isdigit():
            t = int(row[1])
            if 0 < t < SENTINEL:
                values.add(t)
    return sorted(values)


class Windows:
    def __init__(self):
        self.last = None
        self.layer = None
        self.breaks = 0

    def append(self, layer, batch):
        if not batch:
            if self.last is not None:
                self.breaks += 1
            self.last = None
            return []
        # SurfaceFlinger reports frames from before this invocation. Anchor at
        # the newest one on first contact or after losing the selected surface.
        if self.last is None or self.layer != layer:
            if self.last is not None:
                self.breaks += 1
            self.layer, self.last = layer, batch[-1]
            return []
        if batch[-1] <= self.last:
            return []
        if self.last in batch:
            start = batch.index(self.last) + 1
        else:
            # After an overrun count only complete intervals known to be newer.
            self.breaks += 1
            start = next(i for i, t in enumerate(batch) if t > self.last) + 1
        self.last = batch[-1]
        return [(batch[i] - batch[i - 1]) / 1e6 for i in range(start, len(batch))]


def metrics(frames):
    if not frames:
        return None
    data = sorted(frames)
    n = len(data)
    slow = data[-math.ceil(n / 100):]
    return dict(intervals=n, covered_s=sum(data)/1000,
                presented_fps=1000/statistics.mean(data),
                slowest_1pct_fps=1000/statistics.mean(slow),
                p95_ms=data[math.ceil(.95*n)-1],
                p99_ms=data[math.ceil(.99*n)-1], max_ms=data[-1],
                over_33_34_ms=sum(x > 33.34 for x in data))


def presentation(rows):
    """Report contiguous spikes without joining unobserved periods.

    A batch is assigned to the minute of the poll. A repeated window without
    new frames is distinct from a break in the timestamp sequence.
    """
    counts = []
    bins = {}
    streak = longest = 0
    breaks = 0
    for row in rows:
        minute = int(row["elapsed_s"] // 60)
        frames = row["intervals_ms"]
        bucket = bins.setdefault(minute, [])
        bucket.extend(frames)
        counts.extend(frames)
        if row["window_breaks"] != breaks:
            streak = 0
            breaks = row["window_breaks"]
        for interval in frames:
            if interval > 33.34:
                streak += 1
                longest = max(longest, streak)
            else:
                streak = 0
    return dict(observed_only=metrics(counts),
                longest_run_over_33_34_ms=longest if counts else None,
                minutes=[dict(start_s=60 * key, observed_only=metrics(frames))
                         for key, frames in bins.items()])


def number(pattern, data):
    value = re.search(pattern, data, re.MULTILINE)
    return int(value[1]) if value else None


def readings(mem, battery, thermal):
    decic = number(r"^\s*temperature:\s*(-?\d+)\s*$", battery)
    return dict(pss_kib=number(r"TOTAL PSS:\s*(\d+)", mem),
                rss_kib=number(r"TOTAL RSS:\s*(\d+)", mem),
                battery_c=decic / 10 if decic is not None else None,
                battery_level=number(r"^\s*level:\s*(\d+)", battery),
                thermal_status=number(r"Thermal Status:\s*(\d+)", thermal))


def select_layer(listing):
    candidates = [s.strip() for s in listing.splitlines()
                  if PACKAGE in s and "SurfaceView" in s and "Background" not in s]
    if not candidates:
        return None
    return max(candidates, key=lambda s: ("BLAST" in s, s.rpartition("#")[-1].isdigit()))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--adb", default=os.environ.get("ADB", "adb"))
    parser.add_argument("--serial")
    parser.add_argument("--seconds", type=int, default=1800)
    parser.add_argument("--profile", required=True, choices=["Low", "Auto", "Medium", "High", "Ultra"])
    parser.add_argument("--out", type=Path, required=True)
    opt = parser.parse_args()
    if opt.seconds < 1:
        parser.error("--seconds must be positive")
    adb = [opt.adb] + (["-s", opt.serial] if opt.serial else [])

    def shell(*args, optional=False):
        try:
            return subprocess.run(adb+["shell", shlex.join(args)], timeout=8, check=True,
                                  capture_output=True, text=True).stdout.strip()
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired) as exc:
            if optional:
                return ""
            raise SystemExit(exc.stderr or str(exc)) from exc

    if not shell("pidof", PACKAGE, optional=True):
        raise SystemExit("No active ROMA process. Check adb devices and start ROMA on the selected phone.")
    version = shell("dumpsys", "package", PACKAGE)
    info = dict(package=PACKAGE, version_code=number(r"versionCode=(\d+)", version),
                model=shell("getprop", "ro.product.model"),
                android=shell("getprop", "ro.build.version.release"),
                requested_s=opt.seconds, profile_as_reported=opt.profile)
    state, rows = Windows(), []
    opt.out.parent.mkdir(parents=True, exist_ok=True)
    with opt.out.open("x", encoding="utf-8") as out:
        def save(row):
            print(json.dumps(row, ensure_ascii=False), file=out, flush=True)

        save(info)
        layer = None
        started = time.monotonic()
        monitor_at = 0
        while time.monotonic() - started < opt.seconds:
            now = time.monotonic()
            elapsed = now-started
            if layer is None:
                layer = select_layer(shell("dumpsys", "SurfaceFlinger", "--list", optional=True))
            batch = timestamps(shell("dumpsys", "SurfaceFlinger", "--latency", layer,
                                     optional=True)) if layer else []
            delta = state.append(layer, batch)
            row = dict(elapsed_s=elapsed, intervals_ms=delta, window_breaks=state.breaks)
            if not batch:
                layer = None
            if elapsed >= monitor_at:
                row.update(readings(shell("dumpsys", "meminfo", PACKAGE, optional=True),
                                    shell("dumpsys", "battery", optional=True),
                                    shell("dumpsys", "thermalservice", optional=True)))
                monitor_at = elapsed + 15
            rows.append(row)
            save(row)
            time.sleep(max(0., .9 - (time.monotonic()-now)))
        result = dict(elapsed_s=time.monotonic()-started, window_breaks=state.breaks,
                      **presentation(rows))
        save(result)
        print(json.dumps(result))


if __name__ == "__main__":
    main()
