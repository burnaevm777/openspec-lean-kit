# billing — delta spec (change: add-premium-overdraft)

> **Статус: BLOCKED.** Требования BILLING-PREMIUM-001 и BILLING-PREMIUM-002
> несовместимы с каноническими BILLING-PAY-001 и BILLING-PAY-002.
> Доказательства: `verification/PremiumConflict.lean`
> (`PremiumConflict.premium_delta_incompatible`,
> `PremiumConflict.idempotency_vs_audit_incompatible`).
> Отчет гейта: `verification/CONFLICT-REPORT.md`.

## ADDED Requirements

### Requirement: BILLING-PREMIUM-001 — Premium overdraft

Система MUST принимать платеж премиум-пользователя, превышающий баланс счета,
если сумма не превышает `balance + overdraftLimit`. Результирующий баланс
MAY стать отрицательным, но не ниже `-overdraftLimit`.

- **Invariant:** `INV-PREMIUM-001` (proposed, НЕ зарегистрирован — change blocked)
- **Criticality:** `critical: true`
- **Conflict:** противоречит доказанному INV-PAY-001 —
  `PremiumConflict.premium_delta_incompatible`

#### Scenario: Premium user with zero balance

- **WHEN** премиум-пользователь с балансом 0 и `overdraftLimit` 100
  проводит платеж на 50
- **THEN** система принимает платеж, баланс становится −50

### Requirement: BILLING-PREMIUM-002 — Attempt audit log

Система MUST записывать в аудит-лог каждую попытку обработки платежа,
**включая дубликаты** с уже известным `requestId`. Аудит-лог является частью
состояния платежного сервиса.

- **Invariant:** `INV-PREMIUM-002` (proposed, НЕ зарегистрирован — change blocked)
- **Criticality:** `critical: true`
- **Conflict:** противоречит доказанному INV-PAY-002 —
  `PremiumConflict.idempotency_vs_audit_incompatible`

#### Scenario: Duplicate request is logged

- **WHEN** приходит запрос с уже обработанным `requestId`
- **THEN** система возвращает прежний результат И дописывает запись в
  аудит-лог (состояние при этом обязано остаться неизменным по
  BILLING-PAY-002 — прямое противоречие)