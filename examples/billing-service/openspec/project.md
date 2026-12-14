# Project context — billing-service

## Purpose

`billing-service` — микросервис биллинга: счета, платежи, идемпотентная
обработка запросов. Референсная реализация для примера openspec-lean-kit.

## Tech stack

- Kotlin 1.9 + Spring Boot 3.3 (Maven), Java 17
- In-memory хранилище (в референсном примере БД нет)
- Lean 4.37 — формальная верификация критической логики в `verification/`

## Critical capabilities

- `billing` — обработка платежей и балансы. Любое изменение этой capability
  помечается `critical: true` и обязано пройти гейты openspec-lean-kit
  (`verify-gate`, `master-spec`, `lean-sync`) до `apply` и `archive`.
  См. `AGENTS.md` и `verification/definition_of_done.md`.

## Conventions

- Все суммы — целые числа в минорных единицах валюты (копейки/центы).
- OpenSpec: изменения живут в `openspec/changes/`, канонические спеки —
  в `openspec/specs/`.
- Реестр инвариантов — `verification/invariants.json` (single source of truth).