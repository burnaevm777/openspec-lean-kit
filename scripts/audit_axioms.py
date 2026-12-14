#!/usr/bin/env python3
"""Parse `#print axioms` output and compare against expected-axioms.txt.

Usage:
  python audit_axioms.py --verification-root verification

Exit codes:
  0 = all axioms allowlisted
  1 = unexpected axiom found
  2 = configuration / build error
"""
import argparse
import re
import subprocess
import sys
from pathlib import Path

AXIOM_LINE_RE = re.compile(r"'(.+?)' depends on axioms: \[(.*?)\]", re.DOTALL)

def parse_args():
    p = argparse.ArgumentParser()
    p.add_argument("--verification-root", default="verification")
    return p.parse_args()

def load_allowlist(vroot: Path) -> set:
    p = vroot / "expected-axioms.txt"
    if not p.exists():
        print(f"ERROR: {p} not found", file=sys.stderr)
        sys.exit(2)
    allowed = set()
    for line in p.read_text(encoding="utf-8").splitlines():
        line = line.split("#", 1)[0].strip()
        if line:
            allowed.add(line)
    return allowed

def run_audit(vroot: Path) -> str:
    audit = vroot / "AxiomAudit.lean"
    if not audit.exists():
        print(f"ERROR: {audit} not found", file=sys.stderr)
        sys.exit(2)
    proc = subprocess.run(
        ["lake", "env", "lean", "AxiomAudit.lean"],
        cwd=str(vroot), capture_output=True, text=True,
    )
    if proc.returncode != 0:
        print("lake env lean AxiomAudit.lean failed:", file=sys.stderr)
        print(proc.stdout, file=sys.stderr)
        print(proc.stderr, file=sys.stderr)
        sys.exit(2)
    return proc.stdout

def main():
    args = parse_args()
    vroot = Path(args.verification_root).resolve()
    allowed = load_allowlist(vroot)
    out = run_audit(vroot)

    violations = []
    checked = 0
    for m in AXIOM_LINE_RE.finditer(out):
        checked += 1
        thm = m.group(1)
        axioms = [a.strip() for a in m.group(2).split(",") if a.strip()]
        for a in axioms:
            if a not in allowed:
                violations.append((thm, a))

    print(f"theorems audited: {checked}")
    print(f"allowlist size: {len(allowed)}")
    print(f"violations: {len(violations)}")

    if violations:
        print("\nUnexpected axioms:")
        for thm, ax in violations:
            print(f"  - {thm} uses '{ax}'")
        sys.exit(1)

    sys.exit(0)

if __name__ == "__main__":
    main()
