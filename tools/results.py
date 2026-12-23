"""Aggregate Godot wall-clock counters and Linux ps samples, excluding warm-up for FPS only."""
from pathlib import Path
import json
folder=Path('build/bench')
results=[]
for scene in ['forum','battle','forest','night','sailing','travel','soak']:
    logfile=folder/(scene+'.log')
    if not logfile.exists():continue
    values=[json.loads(line) for line in logfile.read_text().splitlines() if line.startswith('{')]
    assert values and 'ERROR:' not in logfile.read_text()
    row=values[-1]
    samples=[[float(v) for v in x.split()] for x in (folder/(scene+'.ps')).read_text().splitlines() if x.strip()]
    row.update(test=scene,peak_rss_mib=max(m[1] for m in samples)/1024,ps_cpu_percent=samples[-1][2])
    if scene=='soak':
        Path('docs/results/stress.json').write_text(json.dumps(values,indent=2)+'\n')
    results.append(row)
    print('| {test} | {seconds:.1f} | {frames} | {fps:.2f} | {low_1:.2f} | {p95_ms:.1f} | {p99_ms:.1f} | {max_ms:.1f} | {peak_rss_mib:.1f} | {ps_cpu_percent:.1f} | {max_draws} | {nodes} |'.format(**row))
Path('docs/results/metrics.json').write_text(json.dumps(results,indent=2)+'\n')
