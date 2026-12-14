/-
Billing — каноническая модель микросервиса billing-service.

Отражает `PaymentService` (src/main/kotlin/com/example/billing/service/PaymentService.kt):
- платеж с `amount > balance` отклоняется, состояние не меняется (BILLING-PAY-001);
- повторный запрос с тем же `requestId` не меняет состояние (BILLING-PAY-002).

Модель намеренно упрощена: один счет, без конкурентной обработки,
суммы — `Int` в минорных единицах валюты (копейки/центы).
-/

namespace Billing

structure Account where
  balance : Int

structure PaymentRequest where
  requestId : String
  amount    : Int

structure State where
  account   : Account
  processed : List String

/-- Переход биллингового сервиса, отражает `PaymentService.process`. -/
def processPayment (s : State) (r : PaymentRequest) : State :=
  if r.requestId ∈ s.processed then
    s                                    -- идемпотентность: дубликат, состояние не меняется
  else if r.amount > s.account.balance then
    s                                    -- BILLING-PAY-001: отказ, состояние не меняется
  else
    { s with
      account   := { s.account with balance := s.account.balance - r.amount }
      processed := r.requestId :: s.processed }

/-- INV-PAY-001 (BILLING-PAY-001): из неотрицательного баланса никакой платеж
    не может увести баланс в минус. -/
theorem balance_nonnegative_after_payment
    (s : State) (r : PaymentRequest) (h0 : 0 ≤ s.account.balance) :
    0 ≤ (processPayment s r).account.balance := by
  unfold processPayment
  split
  · exact h0
  · split
    · exact h0
    · show 0 ≤ s.account.balance - r.amount
      omega

/-- INV-PAY-002 (BILLING-PAY-002): повторный запрос с тем же `requestId`
    оставляет состояние полностью неизменным. -/
theorem duplicate_request_unchanged
    (s : State) (r : PaymentRequest) (h : r.requestId ∈ s.processed) :
    processPayment s r = s := by
  unfold processPayment
  simp [h]

end Billing