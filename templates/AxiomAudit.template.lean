import Verification

-- For every theorem registered in invariants.json, print its axioms.
-- The output of this file is what audit_axioms.py parses.

#print axioms Billing.balance_nonnegative_after_payment
#print axioms Billing.duplicate_request_unchanged
