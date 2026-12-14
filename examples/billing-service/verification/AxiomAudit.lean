import Verification

-- Канонические инварианты (INV-PAY-001, INV-PAY-002)
#print axioms Billing.balance_nonnegative_after_payment
#print axioms Billing.duplicate_request_unchanged

-- Артефакты гейта master-spec: противоречия дельта-спеки add-premium-overdraft
#print axioms PremiumConflict.premium_delta_incompatible
#print axioms PremiumConflict.idempotency_vs_audit_incompatible
#print axioms PremiumConflict.overdraft_witness