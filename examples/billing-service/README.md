# billing-service — SDD-пример с формальной верификацией (openspec-lean-kit)

Референсный пример: микросервис биллинга на Kotlin + Spring Boot, developed
через OpenSpec (SDD), с критической логикой, верифицированной в Lean 4.
Ключевой сценарий примера — **ошибка найдена в дельта-спеке до `apply`**:
две машинно проверенные теоремы доказывают, что новое требование
несовместимо с уже доказанными инвариантами, и гейт `master-spec` блокирует
переход к коду.

Соответствие разделам статьи (`habr.md`): «Овердрафт против
неотрицательности» и «Идемпотентность против аудита» — это буквально два
конфликта из этого примера.

## Структура

```
billing-service/
├── pom.xml                                  # Kotlin 1.9 + Spring Boot 3.3, Java 17
├── src/main/kotlin/com/example/billing/
│   ├── BillingServiceApplication.kt
│   ├── model/Payment.kt                     # PaymentRequest, PaymentResult
│   ├── service/PaymentService.kt            # зеркало Billing.processPayment
│   └── controller/AccountController.kt      # REST
├── src/test/kotlin/.../PaymentServiceTest.kt
├── openspec/
│   ├── project.md                           # контекст проекта, critical capability
│   ├── specs/billing/spec.md                # КАНОНИЧЕСКАЯ спека: BILLING-PAY-001..003
│   └── changes/add-premium-overdraft/       # ИЗМЕНЕНИЕ со статусом BLOCKED
│       ├── proposal.md
│       ├── tasks.md
│       └── specs/billing/spec.md            # дельта-спека: BILLING-PREMIUM-001..002
└── verification/
    ├── lakefile.toml, lean-toolchain
    ├── Billing.lean                         # каноническая модель + 2 доказательства
    ├── PremiumConflict.lean                 # 2 доказательства несовместимости дельта-спеки
    ├── Verification.lean, AxiomAudit.lean
    ├── invariants.json                      # реестр: INV-PAY-001, INV-PAY-002 (tier: proven)
    ├── expected-axioms.txt
    ├── definition_of_done.md
    └── CONFLICT-REPORT.md                   # отчет гейта master-spec: BLOCKED
```

## Сюжет

1. **Canon.** Микросервис принимает платежи с двумя доказанными
   инвариантами: баланс никогда не уходит в минус
   (`Billing.balance_nonnegative_after_payment`) и дубликат запроса не меняет
   состояние (`Billing.duplicate_request_unchanged`). Оба — tier `proven` в
   `verification/invariants.json`.
2. **Change.** Продукт просит премиум-овердрафт и аудит всех попыток
   обработки → `openspec/changes/add-premium-overdraft/` с дельта-спекой
   (BILLING-PREMIUM-001, BILLING-PREMIUM-002). Capability `billing`
   помечена `critical: true` — по правилу 3 `AGENTS.md` формальная проверка
   обязательна до кода.
3. **Гейт `master-spec`.** Дельта-спека формализована в
   `verification/PremiumConflict.lean`. Lean доказывает:
   - `premium_delta_incompatible`: ∀ сервис, (BILLING-PAY-001 ∧ BILLING-PREMIUM-001) → `False`;
   - `idempotency_vs_audit_incompatible`: ∀ обработчик, (BILLING-PAY-002 ∧ BILLING-PREMIUM-002) → `False`.
4. **Вердикт: BLOCKED.** `apply` запрещен; `tasks.md` и `proposal.md`
   помечены, отчет — `verification/CONFLICT-REPORT.md` с вариантами
   разрешения (amendment старых инвариантов либо переформулировка дельты).

Код Kotlin при этом уже написан и отражает **каноническую** спеку — Premium-
функции намеренно не реализованы: гейт не пропустил change.

## Как прогнать гейты

Из корня `openspec-lean-kit/` (Lean 4.37 в PATH, Python 3):

```bash
# 1. Компиляция всех доказательств
cd examples/billing-service/verification && lake build && cd -

# 2. Гигиена аксиом: только propext / Classical.choice / Quot.sound
python scripts/audit_axioms.py --verification-root examples/billing-service/verification

# 3. Консистентность реестра (инварианты, спеки, gate-теоремы)
python scripts/sync_check.py --project-root examples/billing-service

# 4. Тесты микросервиса
mvn -f examples/billing-service/pom.xml test
```

Фактический результат (Lean 4.37.0-rc2):

```
> lake build
Build completed successfully (9 jobs).

> python scripts/audit_axioms.py --verification-root examples/billing-service/verification
theorems audited: 4
allowlist size: 3
violations: 0
```

### Про `sync_check.py` в этом примере

`sync_check.py` сообщает `gaps total: 0`. Три теоремы
`PremiumConflict.lean` объявлены в `invariants.json` в секции
`gateTheorems` — это артефакты гейта `master-spec` (доказательства
*несовместимости* требований), а не продуктовые инварианты, поэтому они
исключены из orphan-проверки, но не зарегистрированы как инварианты
(правило скилла `master-spec`: инвариант обязан происходить от требования,
которое должно *выполняться*).

## Связь Lean-модели и кода

`Billing.lean` — прямое отражение `PaymentService.process`: та же
последовательность веток (идемпотентность → контроль суммы → списание), те
же требования BILLING-PAY-001/002. Изменение порядка веток или условия
отказа требует обновления модели и повторного прохода гейтов
(см. `verification/definition_of_done.md`).