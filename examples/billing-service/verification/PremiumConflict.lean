/-
PremiumConflict — формальная проверка дельта-спеки
`openspec/changes/add-premium-overdraft` (гейт: скилл `master-spec`).

Дельта-спека выдвигает два требования:
1. BILLING-PREMIUM-001 — премиум-овердрафт: платеж сверх баланса в пределах
   overdraftLimit должен быть принят;
2. BILLING-PREMIUM-002 — аудит всех попыток обработки, включая дубликаты
   (аудит-лог объявлен частью состояния платежного сервиса).

Ниже — машинно проверенные доказательства того, что каждое из этих требований
несовместимо с каноническим инвариантом, уже зарегистрированным в
`verification/invariants.json` (INV-PAY-001 и INV-PAY-002, оба tier: proven).

Вердикт гейта `master-spec`: BLOCKED, `apply` запрещен до явного решения человека.
Подробный отчет: `verification/CONFLICT-REPORT.md`.
-/

import Billing

namespace PremiumConflict

open Billing

/-! ### Ошибка 1. Овердрафт (BILLING-PREMIUM-001) vs INV-PAY-001 -/

structure PremiumAccount where
  balance        : Int
  isPremium      : Bool
  overdraftLimit : Int

/-- Функция «баланс после платежа» — что сервис вернет в качестве нового баланса. -/
abbrev PostBalance := PremiumAccount → Int → Int

/-- Каноническое требование BILLING-PAY-001 (INV-PAY-001, доказан:
    `Billing.balance_nonnegative_after_payment`): после любого платежа
    из корректного (неотрицательного) состояния баланс остается неотрицательным. -/
def SatisfiesPay001 (post : PostBalance) : Prop :=
  ∀ a amount, 0 ≤ a.balance → 0 ≤ post a amount

/-- Условие «премиум-платеж сверх баланса, но в пределах овердрафт-лимита»
    из дельта-спеки BILLING-PREMIUM-001. -/
def OverdraftRequested (a : PremiumAccount) (amount : Int) : Prop :=
  0 ≤ a.balance ∧
  a.isPremium = true ∧
  a.balance < amount ∧
  amount ≤ a.balance + a.overdraftLimit

/-- Требование дельта-спеки BILLING-PREMIUM-001: такой платеж ДОЛЖЕН быть принят,
    т.е. баланс списывается: `post a amount = a.balance - amount`. -/
def SatisfiesPremium001 (post : PostBalance) : Prop :=
  ∃ a amount, OverdraftRequested a amount ∧ post a amount = a.balance - amount

/-- **Машинно проверенное доказательство несовместимости.**
    Ни один сервис не может одновременно удовлетворять BILLING-PAY-001
    и BILLING-PREMIUM-001: из конъюкции двух спек следует `False`. -/
theorem premium_delta_incompatible :
    ∀ post, SatisfiesPay001 post → SatisfiesPremium001 post → False := by
  intro post hPay hPrem
  obtain ⟨a, amount, ⟨h0, _, hOver, _⟩, hPost⟩ := hPrem
  have h1 : 0 ≤ post a amount := hPay a amount h0
  rw [hPost] at h1
  omega

/-- Конкретный сценарий из дельта-спеки: премиум-пользователь, баланс 0,
    лимит 100, платеж 50. Сценарий сам по себе выполним —
    проблема именно в его совместимости с BILLING-PAY-001. -/
def demoAccount : PremiumAccount := { balance := 0, isPremium := true, overdraftLimit := 100 }

theorem overdraft_witness : OverdraftRequested demoAccount 50 := by
  unfold OverdraftRequested demoAccount
  decide

/-! ### Ошибка 2. Аудит попыток (BILLING-PREMIUM-002) vs INV-PAY-002 -/

structure AuditEntry where
  requestId : String
  amount    : Int

/-- Дельта-спека помещает аудит-лог **внутрь** состояния платежного сервиса —
    в этом корень противоречия. -/
structure AuditState where
  balance   : Int
  processed : List String
  auditLog  : List AuditEntry

/-- Обработчик запроса — сигнатура, общую для обоих требований. -/
abbrev Handler := AuditState → AuditEntry → AuditState

/-- Каноническое требование BILLING-PAY-002 (INV-PAY-002, доказан:
    `Billing.duplicate_request_unchanged`): дубликат запроса оставляет состояние
    полностью неизменным — включая аудит-лог. -/
def SatisfiesIdempotency (handle : Handler) : Prop :=
  ∀ s e, e.requestId ∈ s.processed → handle s e = s

/-- Требование дельта-спеки BILLING-PREMIUM-002: каждая попытка обработки,
    включая дубликаты, пишет запись в аудит-лог. -/
def SatisfiesAttemptAudit (handle : Handler) : Prop :=
  ∀ s e, e.requestId ∈ s.processed → (handle s e).auditLog.length = s.auditLog.length + 1

def demoEntry : AuditEntry := { requestId := "req-1", amount := 42 }

def demoState : AuditState :=
  { balance   := 100
    processed := ["req-1"]
    auditLog  := [demoEntry] }

/-- **Машинно проверенное доказательство несовместимости.**
    BILLING-PAY-002 и BILLING-PREMIUM-002 не могут выполняться одним
    обработчиком одновременно: из конъюкции двух спек следует `False`. -/
theorem idempotency_vs_audit_incompatible :
    ∀ handle, SatisfiesIdempotency handle → SatisfiesAttemptAudit handle → False := by
  intro handle hIdem hAudit
  have hMem : demoEntry.requestId ∈ demoState.processed := by
    simp [demoState, demoEntry]
  have h1 := hIdem demoState demoEntry hMem
  have h2 := hAudit demoState demoEntry hMem
  rw [h1] at h2
  -- simp упрощает `1 = 1 + 1` до `False` и закрывает цель
  simp [demoState] at h2

end PremiumConflict