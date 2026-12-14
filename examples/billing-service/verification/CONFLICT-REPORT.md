# CONFLICT REPORT — change `add-premium-overdraft`

**Гейт:** `master-spec` (формальная проверка совместимости дельта-спеки с
зарегистрированными инвариантами, скилл `master-spec` / правило 3 `AGENTS.md`)
**Вердикт: BLOCKED — переход к `apply` запрещен.**

Delta-спека `openspec/changes/add-premium-overdraft/specs/billing/spec.md`
выдвигает два новых требования к критической capability `billing`. Оба
несовместимы с инвариантами, уже доказанными в Lean и зарегистрированными в
`verification/invariants.json`. Каждое противоречие — теорема, из конъюнкции
старого и нового требований которой выводится `False`
(`verification/PremiumConflict.lean`).

---

## Конфликт 1. BILLING-PREMIUM-001 vs INV-PAY-001

| | Требование | Источник | Статус |
|---|---|---|---|
| Старое | BILLING-PAY-001: баланс никогда не уходит в минус | `openspec/specs/billing/spec.md` | доказан: `Billing.balance_nonnegative_after_payment` (tier: proven) |
| Новое | BILLING-PREMIUM-001: премиум-платеж сверх баланса в пределах `overdraftLimit` ДОЛЖЕН быть принят | delta-спека | противоречит |

**Доказательство:**

```lean
theorem premium_delta_incompatible :
    ∀ post, SatisfiesPay001 post → SatisfiesPremium001 post → False
```

**Контрпример-сценарий (выполним сам по себе — проблема только в совместимости
со старым требованием):** премиум-пользователь, баланс 0, `overdraftLimit` 100,
платеж 50. Теорема `PremiumConflict.overdraft_witness` подтверждает, что
условие овердрафта достижимо (`decide`), а `premium_delta_incompatible` —
что при принятии такого платежа баланс `0 − 50 = −50 < 0` нарушает
INV-PAY-001.

## Конфликт 2. BILLING-PREMIUM-002 vs INV-PAY-002

| | Требование | Источник | Статус |
|---|---|---|---|
| Старое | BILLING-PAY-002: дубликат запроса оставляет состояние полностью неизменным | `openspec/specs/billing/spec.md` | доказан: `Billing.duplicate_request_unchanged` (tier: proven) |
| Новое | BILLING-PREMIUM-002: каждая попытка обработки, включая дубликаты, пишет запись в аудит-лог, **являющийся частью состояния** | delta-спека | противоречит |

**Доказательство:**

```lean
theorem idempotency_vs_audit_incompatible :
    ∀ handle, SatisfiesIdempotency handle → SatisfiesAttemptAudit handle → False
```

Сценарий: `req-1` уже в `processed`; дельта-спека требует
`auditLog.length + 1` — то есть состояние изменилось, — а BILLING-PAY-002
требует `handle s e = s`. Длина лога не может одновременно остаться и вырасти.

**Корень ошибки** — не «аудит» как таковой, а формулировка «аудит-лог является
частью состояния платежного сервиса». Аудит — побочный эффект, а не состояние,
подчиненное идемпотентности.

---

## Вывод гейтов (фактический, Lean 4.37.0-rc2)

```
> lake build
Build completed successfully (9 jobs).

> python scripts/audit_axioms.py --verification-root examples/billing-service/verification
theorems audited: 4
allowlist size: 3
violations: 0
```

Оба доказательства компилируются и используют только стандартные аксиомы
Lean (`propext`, `Classical.choice`, `Quot.sound`) — вердикт не зависит от
экзотических допущений.

**Справка о `sync_check.py`:** гейт `lean-sync` (`sync_check.py`) сообщает
`gaps total: 0`. Три теоремы `PremiumConflict.lean`
(`premium_delta_incompatible`, `overdraft_witness`,
`idempotency_vs_audit_incompatible`) объявлены в `invariants.json` в секции
`gateTheorems` и исключены из orphan-проверки: это артефакты гейта, а не
продуктовые инварианты, поэтому регистрировать их как инварианты запрещено
правилом `master-spec` («Do not create an invariant that has no
corresponding OpenSpec requirement» — теорема доказывает *несовместимость*
требования, а не выполнение).

---

## Варианты разрешения (решение человека)

1. **Amendment BILLING-PAY-001 (овердрафт):** официально ослабить инвариант —
   «для премиум-счетов баланс MAY опускаться до `-overdraftLimit`». Требует:
   новой Lean-модели с полем `overdraftLimit`, переопределения теоремы,
   изменения `tier` старого инварианта (по правилам `master-spec` — ослабление
  _statement_ помечается как regression в PR и требует явного одобрения).
   Дельта-спека после amendment'а совместима и проходит гейт.
2. **Amendment BILLING-PREMIUM-002 (аудит):** переформулировать требование —
   аудит-лог выносится ИЗ состояния платежного сервиса (отдельный
   side-effect/аудит-сервис, идемпотентный по `requestId`). Конфликт 2
   исчезает по построению: `handle` больше не обязан сохранять аудит-лог.
3. **Отклонить change** — инварианты остаются, премиум-овердрафт не
   вводится.

Пока не принято ни одно из решений, `tasks.md` изменения остается
заблокированным, `apply` запрещен (`AGENTS.md`, правило 3;
`verification/definition_of_done.md`).