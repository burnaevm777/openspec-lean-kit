# Tasks: add-premium-overdraft

- [x] Формализовать дельта-спеку в Lean (скилл `master-spec`)
- [x] Проверить совместимость с зарегистрированными инвариантами —
      **BLOCKED**: 2 противоречия, см. `verification/CONFLICT-REPORT.md`
- [ ] Принять решения человека: amendment BILLING-PAY-001 (овердрафт для
      премиума) и amendment BILLING-PAY-002 (аудит вне состояния платежа)
- [ ] Обновить каноническую спеку и Lean-модель, зарегистрировать новые
      инварианты, гейт `master-spec` — заново
- [ ] Реализовать `overdraftLimit` в `PaymentService`
- [ ] Реализовать аудит-лог (по решению гейта — вне состояния платежа)
- [ ] Тесты: овердрафт в пределах/сверх лимита, дубликаты, аудит
- [ ] `verify-gate`: `lake build` + audit аксиом — green
- [ ] `lean-sync`: `sync_check.py` — 0 gaps, затем `openspec archive`