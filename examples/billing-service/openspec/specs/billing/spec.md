# billing

## Purpose

Обработка платежей и состояние счетов. Capability критическая: каждый
инвариант формально верифицирован в Lean и зарегистрирован в
`verification/invariants.json`.

## Requirements

### Requirement: BILLING-PAY-001 — Non-negative balance

При обработке платежа система MUST отклонить платеж, сумма которого превышает
баланс счета, не изменяя состояние. Баланс пользователя MUST NOT стать
отрицательным — ни после одного платежа, ни после последовательности платежей.

- **Invariant:** `INV-PAY-001` (`verification/invariants.json`)
- **Lean theorem:** `Billing.balance_nonnegative_after_payment`
- **Criticality:** `critical: true`

#### Scenario: Payment exceeding balance is rejected

- **WHEN** приходит платеж с `amount` больше баланса счета
- **THEN** система возвращает `REJECTED_INSUFFICIENT_FUNDS`, баланс и
  история обработки не изменяются

### Requirement: BILLING-PAY-002 — Idempotency

Повторный запрос с тем же `requestId` MUST NOT приводить ко второму
списанию: система возвращает результат первой обработки, состояние сервиса
остается полностью неизменным.

- **Invariant:** `INV-PAY-002` (`verification/invariants.json`)
- **Lean theorem:** `Billing.duplicate_request_unchanged`
- **Criticality:** `critical: true`

#### Scenario: Duplicate requestId

- **WHEN** приходит запрос с уже обработанным `requestId`
- **THEN** система возвращает прежний результат, состояние не меняется

### Requirement: BILLING-PAY-003 — Positive amount

Система MUST отклонять платежи с неотрицательной суммой (`amount <= 0`).

- **Criticality:** not critical
- **Covered by:** unit-тест `PaymentServiceTest`