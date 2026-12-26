"""Reproduce the parsed-row proofs and three deliberately failed verifications."""

import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
from datetime import datetime, timezone


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
GENERATED = ROOT / ".artifacts/lab-05/dafny"
EVIDENCE = ROOT / "evidence/lab-05/dafny"
GENERATED.mkdir(parents=True, exist_ok=True)
EVIDENCE.mkdir(parents=True, exist_ok=True)
DAFNY = shutil.which(os.environ.get("DAFNY", "dafny"))
Z3 = Path(os.environ.get("Z3", str(ROOT / ".tools/z3-4.12.1-x64-glibc-2.35/bin/z3"))).resolve()
if DAFNY is None or not Z3.is_file():
    sys.exit("Tool error: make Dafny available and set Z3 to the solver executable.")

source = HERE / "CSVRows.dfy"
original = source.read_text()
mutations = json.loads((HERE / "mutations.json").read_text())
if original.count(mutations["original"]) != 1:
    sys.exit("Mutation setup error: expected exactly one processing guard.")

checks = [("core", source, 0), ("examples", HERE / "Examples.dfy", 0)]
for name, replacement in mutations["variants"].items():
    path = GENERATED / f"{name}.dfy"
    path.write_text(original.replace(mutations["original"], replacement, 1))
    checks.append((name, path, 4))

report = {
    "date_utc": datetime.now(timezone.utc).isoformat(),
    "dafny": subprocess.check_output([DAFNY, "--version"], text=True).strip(),
    "z3": subprocess.check_output([str(Z3), "--version"], text=True).strip(),
    "inputs_sha256": {
        str(path.relative_to(ROOT)): hashlib.sha256(path.read_bytes()).hexdigest()
        for path in (source, HERE / "Examples.dfy", HERE / "mutations.json", Path(__file__).resolve())
    },
    "runs": [],
}
success = True
for name, path, expected_exit in checks:
    command = [DAFNY, "verify", "--solver-path", str(Z3), str(path.relative_to(ROOT))]
    try:
        run = subprocess.run(command, cwd=ROOT, text=True, stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT, timeout=120)
        output, actual_exit = run.stdout, run.returncode
    except subprocess.TimeoutExpired as error:
        output = (error.stdout or b"").decode() + "\nHarness timeout after 120 seconds.\n"
        actual_exit = None
    passed = actual_exit == expected_exit
    if expected_exit == 4:
        passed = passed and "loop invariant violation" in output
    (EVIDENCE / f"{name}.log").write_text(output)
    report["runs"].append({
        "name": name, "command": command, "expected_exit": expected_exit,
        "actual_exit": actual_exit, "expected_outcome_observed": passed,
        "source_sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
    })
    success = success and passed
    print(f"{name}: exit={actual_exit}, expected outcome observed={passed}", flush=True)

(EVIDENCE / "runs.json").write_text(json.dumps(report, indent=2) + "\n")
sys.exit(0 if success else 1)
