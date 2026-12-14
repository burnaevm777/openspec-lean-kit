# billing — payment spec

## Requirement: BILLING-PAY-001 — Non-negative balance

When a payment is initiated through the billing service, the system MUST deduct the amount from the user's internal balance and create a transaction record.

**Guarantee:** The user's balance can never become negative.

- **Invariant:** `INV-PAY-001` (see `verification/invariants.json`)
- **Lean theorem:** `Billing.balance_nonnegative_after_payment`
- **Criticality:** `critical: true`

## Requirement: BILLING-PAY-002 — Idempotency

Re-processing the same payment request MUST NOT result in a second deduction.

- **Invariant:** `INV-PAY-002`
- **Lean theorem:** `Billing.duplicate_request_unchanged`
- **Criticality:** `critical: true`
