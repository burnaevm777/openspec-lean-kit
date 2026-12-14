---
name: lean-sync
description: Use before archiving an OpenSpec change, or when production code in a critical module changes. Verifies that the invariants registry stays consistent with Lean proofs and OpenSpec specs, and that productionSurface files still exist. Produces a gap report and blocks archive if gaps exist.
---

# lean-sync — verify sync between OpenSpec, code, and Lean

## When to use

- Right before running `openspec archive <change-name>`.
- After modifying any file listed in `invariants.json` under `productionSurface`.
- When a human says "the Lean model may be stale".

## Preconditions

- `verification/invariants.json` exists and is valid JSON.
- `scripts/sync_check.py` is available (from this kit, or vendored into the project).

## Steps

1. **Run the sync checker.**
   ```powershell
   python scripts/sync_check.py --project-root . --json
   ```

2. **Parse the report.** It has these sections:
    - `missing_lean_file` — invariant references a `.lean` file that does not exist.
    - `missing_theorem` — invariant references a theorem name that does not appear in the file.
    - `missing_openspec_ref` — invariant references a spec file that does not exist.
    - `missing_production_surface` — a file listed in an invariant's `productionSurface` does not exist.
    - `orphan_theorem` — a theorem exists in Lean but is neither registered in `invariants.json` nor declared in `gateTheorems`.

3. **Decide:**

   | Report | Action |
      |---|---|
   | All zero | Proceed. Sync is intact. |
   | `orphan_theorem > 0` | If it is a product invariant — register it via `master-spec` skill. If it is a gate artifact (e.g. a `master-spec` incompatibility proof deriving `False`), declare it in `invariants.json` under `gateTheorems` with a `reason`. Then re-run. |
   | `missing_*` > 0 | STOP. Do not archive. Report each gap to the human with the invariant `id` and the missing path. |

4. **If archiving:** after sync passes, also run:
   ```powershell
   python scripts/audit_axioms.py --verification-root verification
   ```
   Only archive if both pass.

## Output report

```
SYNC REPORT
project: <name>
invariants checked: N
gaps: 0
status: OK / BLOCKED

If BLOCKED, list gaps:
- [INV-PAY-001] missing_theorem: Billing.balance_nonnegative_after_payment (file: verification/Billing.lean)
```

## Do NOT

- Do not attempt to auto-generate proofs to "fix" missing theorems. That is `master-spec`'s job, with human review.
- Do not archive the change if sync is blocked.
