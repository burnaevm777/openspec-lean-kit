---
name: master-spec
description: Use when adding, changing, or removing a formal invariant, or when a Lean theorem needs to be registered in the invariants registry. Keeps invariants.json as the single source of truth and links it to OpenSpec specs.
---

# master-spec — maintain the invariants registry

## Principles

- `verification/invariants.json` is the **single source of truth** for what is proven.
- Every invariant has **exactly one** OpenSpec requirement it derives from, and **exactly one** Lean theorem it is proven by (or `null` if not yet proven).
- If the registry and reality disagree, the registry wins until a human reconciles.

## Steps

### Adding a new invariant

1. Confirm the requirement exists in `openspec/specs/<capability>/spec.md` (or a pending `changes/<change>/specs/...`). If not, create it first via OpenSpec `propose`.
2. Write (or have written) the Lean theorem in `verification/<Module>.lean`. It MUST compile.
3. Add an entry to `invariants.json`:
   ```json
   {
     "id": "INV-<CAP>-<NNN>",
     "statement": "Human-readable description",
     "tier": "proven",
     "leanFile": "verification/Billing.lean",
     "leanTheorem": "Billing.balance_nonnegative_after_payment",
     "openspecRef": "openspec/specs/billing/spec.md",
     "productionSurface": ["src/billing/payment.ts"],
     "residualAxioms": [],
     "falsifier": "scripts/check-lean.ps1"
   }
   ```

`tier` values (ordered by strength):
- `proven` — compiles, no `sorry`, only allowlisted axioms.
- `proven-modulo-axiom` — proven but uses a non-standard axiom. List it in `residualAxioms`.
- `empirically-validated` — Lean model exists but is not proven against production code (e.g. generated).
- `tested-only` — no Lean proof; tests only. Use sparingly.

4. Run `sync_check.py` — it must report zero gaps.

### Changing an invariant

- If the statement tightens → likely need a new proof. Mark old tier as deprecated in git history; do not silently edit.
- If the statement loosens → this is a **regression**. Flag it in the PR description and get human approval.

### Removing an invariant

- Only remove if the requirement is removed from OpenSpec **and** the production code path is deleted. Otherwise keep the invariant.

## Axiom hygiene

Run `audit_axioms.py` after any change to a proof file. If a new axiom appears that is not in `expected-axioms.txt`, either:
- **Prove it away** (preferred), or
- **Add to allowlist with a comment** in `expected-axioms.txt`:
  ```
  funext  # accepted: required for extensional equality of functions
  ```

## Do NOT

- Do not create an invariant that has no corresponding OpenSpec requirement.
- Do not register a theorem that does not compile.
- Do not silently downgrade `tier`.
