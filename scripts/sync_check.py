#!/usr/bin/env python3
"""Verify that invariants.json references real Lean files/theorems and real OpenSpec specs.

Exit codes:
  0 = no gaps
  1 = gaps found
  2 = configuration error
"""
import argparse
import json
import re
import sys
from pathlib import Path

THEOREM_RE = re.compile(r"\btheorem\s+([A-Za-z_][A-Za-z0-9_'.]*)")

def parse_args():
    p = argparse.ArgumentParser()
    p.add_argument("--project-root", default=".")
    p.add_argument("--json", action="store_true", help="output JSON instead of text")
    return p.parse_args()

def load_invariants(root: Path) -> dict:
    p = root / "verification" / "invariants.json"
    if not p.exists():
        print(f"ERROR: {p} not found", file=sys.stderr)
        sys.exit(2)
    with p.open(encoding="utf-8") as f:
        return json.load(f)

def scan_theorems(path: Path) -> set:
    if not path.exists():
        return set()
    text = path.read_text(encoding="utf-8")
    return set(THEOREM_RE.findall(text))

def check(root: Path, data: dict) -> dict:
    gaps = {
        "missing_lean_file": [],
        "missing_theorem": [],
        "missing_openspec_ref": [],
        "missing_production_surface": [],
        "orphan_theorem": [],
    }
    registered_theorems = set()

    for inv in data.get("invariants", []):
        iid = inv.get("id", "<no-id>")
        lf = inv.get("leanFile")
        lt = inv.get("leanTheorem")
        orf = inv.get("openspecRef")

        if lf:
            lean_path = root / lf
            if not lean_path.exists():
                gaps["missing_lean_file"].append({"id": iid, "path": lf})
            elif lt:
                short_name = lt.split(".")[-1]
                if short_name not in scan_theorems(lean_path):
                    gaps["missing_theorem"].append({
                        "id": iid, "theorem": lt, "file": lf,
                    })
                else:
                    registered_theorems.add((str(lean_path), short_name))

        if orf and not (root / orf).exists():
            gaps["missing_openspec_ref"].append({"id": iid, "path": orf})

        for ps in inv.get("productionSurface", []):
            if not (root / ps).exists():
                gaps["missing_production_surface"].append({"id": iid, "path": ps})

    # gate theorems: proofs of incompatibility produced by the master-spec
    # gate (they derive False from old+new specs, they are not product
    # invariants and must not be registered as such)
    gate_exempt = {
        (str(root / g["file"]), g["theorem"])
        for g in data.get("gateTheorems", [])
    }

    # orphan theorems: exist in verification/**/*.lean but not registered
    vroot = root / "verification"
    if vroot.exists():
        for lean_file in vroot.rglob("*.lean"):
            for thm in scan_theorems(lean_file):
                key = (str(lean_file), thm)
                if key not in registered_theorems and key not in gate_exempt:
                    gaps["orphan_theorem"].append({
                        "theorem": thm, "file": str(lean_file.relative_to(root)),
                    })

    return gaps

def main():
    args = parse_args()
    root = Path(args.project_root).resolve()
    data = load_invariants(root)
    gaps = check(root, data)
    total = sum(len(v) for v in gaps.values())

    if args.json:
        print(json.dumps({
            "invariants_checked": len(data.get("invariants", [])),
            "gaps_total": total,
            "gaps": gaps,
        }, indent=2, ensure_ascii=False))
    else:
        print(f"invariants checked: {len(data.get('invariants', []))}")
        print(f"gaps total: {total}")
        for k, v in gaps.items():
            if v:
                print(f"\n[{k}] ({len(v)})")
                for item in v:
                    print(f"  - {item}")

    sys.exit(0 if total == 0 else 1)

if __name__ == "__main__":
    main()
