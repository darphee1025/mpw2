"""Collect bins only from completed passing cases of the current full run."""
import json
from pathlib import Path

channels = ("ih1", "ih2", "ih3", "il1", "il2", "il3")
configs = ("0x00", "0x01", "0x0e", "0x52", "0xa5", "0xa6", "0xff")
records = {}
for channel in channels:
    path = Path("results/coverage_cases") / f"{channel}.json"
    records[channel] = json.loads(path.read_text())["configs"] if path.exists() else []
bins = {channel: {config: config in records[channel] for config in configs} for channel in channels}
hit = sum(sum(values.values()) for values in bins.values())
report = {"description": "gate_path directed channel x configuration bins", "hit": hit,
          "total": len(channels) * len(configs), "bins": bins}
Path("results/coverage.json").write_text(json.dumps(report, indent=2) + "\n")
lines = [f"# Gate-path directed functional coverage: {hit}/{report['total']}", "",
         "Each bin requires a completed case checking all blocking edges and the release edge.", "",
         "| Channel | " + " | ".join(configs) + " |", "| --- | " + " | ".join(["---"] * len(configs)) + " |"]
for channel, values in bins.items():
    lines.append("| " + channel + " | " + " | ".join("PASS" if values[c] else "MISS" for c in configs) + " |")
Path("results/coverage.md").write_text("\n".join(lines) + "\n")
print(f"Directed channel/configuration coverage: {hit}/{report['total']}; results/coverage.json and results/coverage.md")
if hit != report["total"]:
    raise SystemExit(1)
