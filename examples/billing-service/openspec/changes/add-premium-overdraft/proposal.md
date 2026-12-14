# Change: add-premium-overdraft

> **Статус: BLOCKED гейтом `master-spec`.**
> Два требования дельта-спеки несовместимы с зарегистрированными
> инвариантами INV-PAY-001 и INV-PAY-002. Машинно проверенные доказательства —
> `verification/PremiumConflict.lean`, отчет — `verification/CONFLICT-REPORT.md`.
> Переходить к `apply` запрещено до явных решений человека по amendment'ам
> BILLING-PAY-001 / BILLING-PAY-002.

## Why

Продуктовая команда хочет запустить премиум-тариф:

- счета с повышенным овердрафт-лимитом (клиенты с историей платежей);
- расширенный аудит всех попыток обработки платежей — требование
  комплаенса для премиум-сегмента.

## What Changes

- Счет получает поля `isPremium` и `overdraftLimit`.
- **ADDED:** BILLING-PREMIUM-001 — принимать премиум-платежи сверх баланса
  в пределах `balance + overdraftLimit`; результирующий баланс MAY стать
  отрицательным (не ниже `-overdraftLimit`).
- **ADDED:** BILLING-PREMIUM-002 — логировать в аудит-лог каждую попытку
  обработки платежа, включая дубликаты; аудит-лог объявляется частью
  состояния платежного сервиса.
- `PaymentService.process` получает ветку accept для премиум-овердрафта
  и запись в аудит-лог.

## Impact

- Affected capabilities: `billing` — `critical: true`.
- Затрагивает доказанные инварианты INV-PAY-001 и INV-PAY-002 → обязательна
  формальная проверка совместимости до кода (скилл `master-spec`,
  правило 3 в `AGENTS.md`).

## Verification status (openspec-lean-kit)

- [x] Дельта-спека формализована в Lean: `verification/PremiumConflict.lean`.
- [x] Проверка совместимости с `verification/invariants.json` — **FAILED**:
      2 противоречия, оба доказаны (`False` выводится из конъюнкций спек).
- [ ] Решения человека по amendment'ам (см. CONFLICT-REPORT.md, раздел
      «Варианты разрешения»).
- [ ] `apply` — заблокирован.