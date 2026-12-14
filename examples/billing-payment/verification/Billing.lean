namespace Billing

structure Account where
  balance : Int
  deriving Repr, DecidableEq

structure PaymentRequest where
  requestId : String
  amount    : Int
  deriving Repr

structure State where
  account   : Account
  processed : List String

/-- Pure payment transition. Precondition: amount ≤ balance. -/
def processPayment (a : Account) (amount : Int) : Account :=
  { balance := a.balance - amount }

/-- Invariant INV-PAY-001: balance stays non-negative. -/
theorem balance_nonnegative_after_payment
    (a : Account) (amount : Int)
    (_h_pos : amount > 0) (h_suff : amount ≤ a.balance) :
    (processPayment a amount).balance ≥ 0 := by
  unfold processPayment
  -- omega не сворачивает проекцию structure update, показываем цель явно
  show a.balance - amount ≥ 0
  omega

/-- Idempotent payment processing, keyed by requestId. -/
def processPaymentIdem (s : State) (r : PaymentRequest) : State :=
  if r.requestId ∈ s.processed then
    s
  else
    { account   := processPayment s.account r.amount
    , processed := r.requestId :: s.processed }

/-- Invariant INV-PAY-002: duplicate request does not change state. -/
theorem duplicate_request_unchanged
    (s : State) (r : PaymentRequest)
    (h : r.requestId ∈ s.processed) :
    processPaymentIdem s r = s := by
  unfold processPaymentIdem
  simp [h]

end Billing
