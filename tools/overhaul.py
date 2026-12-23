"""Summarise measured engine logs. No invented values for absent counters."""
import argparse
import json
from pathlib import Path


def history(log):
    lines = Path(log).read_text().splitlines()
    if any("ERROR:" in row for row in lines):
        raise ValueError(f"Engine error in {log}")
    results = [json.loads(row) for row in lines if row.startswith('{"')]
    if not results:
        raise ValueError(f"No measurements in {log}")
    return results


def with_process(log, ps):
    counters = history(log)[-1]
    samples = []
    for line in Path(ps).read_text().splitlines():
        if line.strip():
            elapsed, rss, cpu = line.split()
            # A second launch may append to the same ps file.
            if samples and int(elapsed) < samples[-1][0]:
                samples.clear()
            samples.append([int(elapsed), int(rss), float(cpu)])
    if not samples:
        raise ValueError(f"No ps measurements in {ps}")
    counters["rss_mib"] = max(s[1] for s in samples) / 1024
    counters["cpu_percent"] = samples[-1][2]
    return counters


def series(folder, keys):
    return {key: with_process(folder / (key + ".log"), folder / (key + ".ps"))
            for key in keys}


def table(data):
    print("| Сцена | Фигуры | FPS | 1% Low | P95 мс | P99 мс | RSS MiB | DC | Подготовка мс |")
    print("|---|---:|---:|---:|---:|---:|---:|---:|---:|")
    for key, values in data.items():
        print(("| " + key + " | {actors} | {fps:.2f} | {low_1:.2f} | {p95_ms:.1f} | "
               "{p99_ms:.1f} | {rss_mib:.1f} | {max_draws} | {setup_ms} |").format(**values))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--old", type=Path, help="directory with baseline log and ps files")
    parser.add_argument("--current", type=Path, default=Path("build/ab"))
    parser.add_argument("--mobile", type=Path)
    parser.add_argument("--soak", type=Path, help="battle log")
    parser.add_argument("--samples", type=Path, help="ps from the same battle process")
    parser.add_argument("--out", type=Path, default=Path("build/comparison.json"))
    args = parser.parse_args()
    base = "off one six light shadow forum camp battle battle40".split()
    runs = {}
    if args.old:
        runs["0.1.0"] = series(args.old, base)
    runs["0.2.0"] = series(args.current, base + "low smoke_only smoke light_only editor".split())
    if args.mobile:
        runs["Mobile"] = series(args.mobile, "off legacy_one low one legacy_six six smoke".split())
    if args.soak and args.samples:
        runs["stress"] = {"30 мин": with_process(args.soak, args.samples)}
    for label, measurements in runs.items():
        print("\n### " + label + "\n")
        table(measurements)
    if args.soak:
        runs["stress_cumulative"] = history(args.soak)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(runs, indent=2, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    main()
