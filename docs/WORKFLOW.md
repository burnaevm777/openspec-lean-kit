# Workflow — a full change, step by step

Assume you have the kit initialized in `D:\Workspace\my-project`.

## 1. Propose

```
Agent: openspec propose "add payment idempotency"
Agent: (activates master-spec skill)
- creates verification/invariants.json entry INV-PAY-002
- references openspec/changes/add-payment/specs/billing/spec.md
  Agent: (runs sync_check.py) -> 1 gap: missing_theorem
  Agent: reports: "INV-PAY-002 registered but theorem not yet written."
```

## 2. Apply

```
Agent: openspec apply add-payment
Agent: writes code in src/billing/payment.ts
Agent: writes theorem in verification/Billing.lean
Agent: (activates verify-gate skill)
- runs check-lean.ps1
- lake build: OK
- sorry scan: OK
- axiom audit: OK
  Agent: marks task done in tasks.md
```

## 3. Archive

```
Agent: (activates lean-sync skill)
Agent: runs sync_check.py -> 0 gaps
Agent: runs audit_axioms.py -> 0 violations
Agent: openspec archive add-payment
```

## If a gate fails

- `lake build` fails → fix proof, do not archive.
- `sync_check.py` reports gap → either update invariant registration or add missing theorem, then re-run.
- `audit_axioms.py` reports unexpected axiom → either prove it away or add to `expected-axioms.txt` with a justification comment.
