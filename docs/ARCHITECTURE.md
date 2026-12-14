# Architecture

## Three layers

```
┌─────────────────────────────────────────────────────────┐
│  OpenSpec layer     openspec/specs/, openspec/changes/  │
│  "what should the system do"                            │
├─────────────────────────────────────────────────────────┤
│  Registry layer     verification/invariants.json        │
│  "which guarantees exist, and where are the proofs"     │
├─────────────────────────────────────────────────────────┤
│  Lean layer         verification/*.lean, AxiomAudit.lean│
│  "mathematical proofs that invariants hold"             │
└─────────────────────────────────────────────────────────┘
```

## Lifecycle

| OpenSpec phase | What happens | Gate |
|---|---|---|
| `propose` | Write `proposal.md` / `spec.md`. Register new invariants via `master-spec`. | `sync_check.py` must be 0 gaps after registration |
| `apply` | Implement code. Add/update proofs. | `check-lean.ps1` on every task touching critical capability |
| `archive` | Freeze change into `openspec/specs/` | `sync_check.py` + `audit_axioms.py` must both pass |

## Who enforces what

- **Agents** read `AGENTS.md` + skills and follow the gates.
- **Humans** follow `verification/definition_of_done.md`.
- **CI** (optional, later) runs `check-lean.ps1` + `sync_check.py` on PRs.

## Why no git hooks / CI yet

The team runs OpenSpec locally with git. Requiring hooks is friction nobody asked for. Instead, **skills are the enforcement** — the agent will not mark a task complete without the gate passing. CI can be added later; the scripts are CI-ready by exit code.
