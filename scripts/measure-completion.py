#!/usr/bin/env python3
"""Run tests/completion-cases.txt through the real on-device model and report time and accuracy.

Usage: python3 scripts/measure-completion.py [--runs N] [--verbose]
Needs the built model helper (swift build -c release --scratch-path build/swift)."""
import argparse
import collections
import importlib.machinery
import importlib.util
import json
from pathlib import Path
import re
import statistics
import subprocess
import tempfile
import time

ROOT = Path(__file__).resolve().parent.parent
loader = importlib.machinery.SourceFileLoader("terminal_session", str(ROOT / "terminal-session"))
session = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
loader.exec_module(session)
MODEL = ROOT / "build/swift/release/apple-fm-terminal-model"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--runs", type=int, default=3)
    parser.add_argument("--verbose", action="store_true")
    args = parser.parse_args()
    cases, group = [], ""
    for line in (ROOT / "tests/completion-cases.txt").read_text().splitlines():
        if line.startswith("# ") and "\t" not in line:
            group = line[2:]
        elif "\t" in line:
            cases.append((group, *line.split("\t", 1)))
    with tempfile.TemporaryDirectory() as scratch:
        for name in ("Documents", "Downloads", "src"):
            (Path(scratch) / name).mkdir()
        for name in ("README.md", "package.json", "backup.tar.gz", "notes.txt"):
            (Path(scratch) / name).touch()
        names = sorted(p.name for p in Path(scratch).iterdir())
        times, raw, sources, shown = [], collections.Counter(), collections.Counter(), collections.defaultdict(collections.Counter)
        for group, before, expected in cases:
            for _ in range(args.runs):
                asked = []
                def ask_model():
                    payload = {"instructions": session.COMPLETE_INSTRUCTIONS,
                               "prompt": session.completion_prompt(before, scratch, names, [])}
                    started = time.monotonic()
                    out = subprocess.run([MODEL, "--complete"], input=json.dumps(payload).encode(), capture_output=True).stdout
                    times.append(time.monotonic() - started)
                    asked.append(json.loads(out).get("text", "") if out else "")
                    return asked[0]
                suffix, source = session.complete_line(before, scratch, ask_model)
                right = lambda line: expected != "-" and re.fullmatch(expected, line) is not None
                # The unfiltered comparison asks the model for every case, including those answered without it.
                reply = asked[0] if asked else ask_model()
                raw["good" if right(reply.strip()) else "other"] += 1
                sources[source or "nothing"] += 1
                verdict = "nothing" if not suffix else "good" if right(before + suffix) else "wrong"
                shown[group][verdict] += 1
                if args.verbose or verdict == "wrong":
                    print(f"{verdict:8}{before!r} -> model {reply!r}, shown {suffix!r} {source}")
    times.sort()
    print(f"\n{len(times)} model requests: median {statistics.median(times):.2f} s, p90 {times[int(len(times) * 0.9)]:.2f} s, slowest {times[-1]:.2f} s")
    print("Shown from: " + ", ".join(f"{k} {v}" for k, v in sources.items()))
    print(f"Unfiltered model replies matching the expected line: {raw['good']} of {len(times)}")
    total = collections.Counter()
    for group, counts in shown.items():
        total.update(counts)
        print(f"{group:55} good {counts['good']:3}  nothing {counts['nothing']:3}  wrong {counts['wrong']:3}")
    print(f"{'all, after filters':55} good {total['good']:3}  nothing {total['nothing']:3}  wrong {total['wrong']:3}")


if __name__ == "__main__":
    main()
