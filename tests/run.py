#!/usr/bin/env python3
"""
Run the in-game library tests against dist/SlimeUI2.lua (or --dist <file>).
Roblox must be attached in Potassium; any game works.

    python build/build.py
    python tests/run.py
"""
import argparse
import os
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SLIME = ROOT.parent / "tools" / "slime.py"
WORKSPACE = pathlib.Path(os.environ.get("SLIME_WORKSPACE") or pathlib.Path(os.environ.get("LOCALAPPDATA", str(pathlib.Path.home()))) / "Potassium" / "workspace")


def main() -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser()
    ap.add_argument("--dist", default=str(ROOT / "dist" / "SlimeUI2.lua"))
    args = ap.parse_args()

    target = WORKSPACE / "SlimeHub" / "_dev" / "libtest" / "SlimeUI2.lua"
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(args.dist, target)

    failed, total = 0, 0
    for test in sorted((ROOT / "tests").glob("*.lua")):
        done = subprocess.run(
            [sys.executable, str(SLIME), "exec", "--file", str(test), "--timeout", "120"],
            capture_output=True, text=True, encoding="utf-8", errors="replace",
            env={**os.environ, "PYTHONIOENCODING": "utf-8"},
        )
        print(done.stdout.rstrip())
        results = re.findall(r"\[TEST\] \S+ (PASS|FAIL)", done.stdout)
        if done.returncode != 0 or not results:
            print(f"FAIL  {test.name}: {done.stderr.strip() or 'không có kết quả'}")
            failed += 1
            total += 1
        failed += results.count("FAIL")
        total += len(results)

    print(f"\n=== SlimeUI V2 {total - failed}/{total} PASS")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
