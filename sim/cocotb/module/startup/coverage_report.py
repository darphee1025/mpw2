import json
from pathlib import Path

cases = ("skip_and_repeat_por", "lbist_pass", "lbist_fail", "lbist_timeout", "scan_override")
bins = {case: (Path("results/cases") / (case + ".json")).exists() for case in cases}
data = {"scope": "startup directed scenarios", "hit": sum(bins.values()), "total": len(bins), "bins": bins}
Path("results/coverage.json").write_text(json.dumps(data, indent=2) + "\n")
lines = [f"# Startup directed coverage: {data['hit']}/{data['total']}", "", "| Scenario | Result |", "| --- | --- |"]
lines += [f"| {name} | {'PASS' if hit else 'MISS'} |" for name, hit in bins.items()]
Path("results/coverage.md").write_text("\n".join(lines) + "\n")
print(f"Startup directed coverage: {data['hit']}/{data['total']}")
if data["hit"] != data["total"]:
    raise SystemExit(1)
