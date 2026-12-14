# billing-payment — компактный пример

Минимальный example openspec-lean-kit: только спека + Lean-доказательства,
без production-кода. Годится как первый знакомство с китом (скилл
`lean-init`), в отличие от `examples/billing-service/` — полного цикла
с дельта-спекой, заблокированной гейтом `master-spec`.

## Что внутри

- `openspec/changes/add-payment/specs/billing/spec.md` — дельта-спека
  с требованиями BILLING-PAY-001 (баланс не уходит в минус) и
  BILLING-PAY-002 (идемпотентность по `requestId`).
- `verification/Billing.lean` — модель и оба доказательства.
- `verification/invariants.json` — реестр: оба инварианта tier `proven`.
  `productionSurface` пуст намеренно: production-кода в примере нет.

## Гейты

Из корня `openspec-lean-kit/` (Lean 4.37 в PATH, Python 3):

```bash
cd examples/billing-payment/verification && lake build && cd -
python scripts/sync_check.py --project-root examples/billing-payment
```

Фактический результат (Lean 4.37.0-rc2): `Build completed successfully`,
`gaps total: 0`.