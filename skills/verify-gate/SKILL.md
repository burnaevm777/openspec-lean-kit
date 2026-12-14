---
name: verify-gate
description: Use when completing a task in openspec/changes/*/tasks.md that touches a critical-logic capability. Runs the Lean build + axiom audit and blocks task completion if either fails.
---

# verify-gate — block task completion on Lean failure

## Preconditions

- `verification/` exists and builds once (`lake build` succeeded at least once).
- The current OpenSpec change has `tasks.md`.

## Steps

1. Identify whether the current task touches a `critical` capability. Read the change's `spec.md` and check whether any capability is marked `critical: true` in its metadata (or in `invariants.json` via `productionSurface`). If not critical → the gate is a no-op; skip to step 5.

2. Run the verification:
   ```powershell
   .\scripts\check-lean.ps1
   ```
This runs, in order:
- `lake build` in `verification/`
- a `sorry` scan across `verification/**/*.lean`
- `audit_axioms.py`

3. If `check-lean.ps1` exits non-zero:
    - **Do not mark the task done.**
    - Report the first error verbatim to the human.
    - Common causes and what to tell the human:
        - `lake build` fails → proof syntax or type error; open the cited file.
        - `sorry` found → incomplete proof; either finish it or downgrade `tier` in `invariants.json` with human approval.
        - unexpected axiom → see `master-spec` skill section "Axiom hygiene".

4. If `check-lean.ps1` exits zero → mark the task `[x]` in `tasks.md` and proceed.

5. When the last task in `tasks.md` is done AND the change touches any `critical` capability:
    - Run `scripts/sync_check.py` — must report zero gaps.
    - Only then propose `openspec archive`.

## Output report (when blocked)

```
VERIFY GATE: BLOCKED
task: <task id>
reason: lake build failed in verification/Billing.lean:12
fix hint: omega cannot close goal `balance ≥ 0`; likely missing hypothesis h_suff
```

## Do NOT

- Do not bypass the gate for "small changes" in critical code.
- Do not silently retry with `--sorry` or by commenting out theorems.
