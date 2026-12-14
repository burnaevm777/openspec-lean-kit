# openspec-lean-kit

Bridge between **OpenSpec** (specification-driven development) and **Lean 4** (formal verification).

Designed for fintech and other domains where Proof-Driven Development with OpenSpec and Lean is needed for mathematical guarantees on critical logic (payments, balances, permissions, idempotency).

## What it does

- **Skills for AI agents** — three focused skills that make the agent initialize, sync, and gate Lean verification automatically as part of the OpenSpec workflow.
- **Templates** — ready-made invariants registry, definition-of-done checklist, axiom audit harness.
- **Scripts** — cross-platform verification runners (`init`, `check-lean`, `sync_check`, `audit_axioms`).
- **Worked example** — a billing payment module with two proven invariants (non-negative balance, idempotency).

## Quick start (Windows)

```powershell
git clone https://github.com/burnaevm777/openspec-lean-kit
cd openspec-lean-kit
.\scripts\init.ps1 -ProjectPath D:\Workspace\my-project
```

On Unix:

```bash
./scripts/init.sh /path/to/my-project
```

Then install Lean 4 manually if `elan` cannot reach GitHub from your network — see [`docs/WINDOWS-SETUP.md`](docs/WINDOWS-SETUP.md).

## Who this is for

Teams already using OpenSpec who want **formal verification without a separate process**. The kit enforces rules via agent skills and context files, so nobody has to remember to run `lake build` or update a registry by hand.

## Not a silver bullet

- Formal verification is a **pilot-first** activity. Start with 1–2 critical invariants, not the whole codebase.
- Lean is a real programming language; proofs take effort. The kit reduces friction, not the math.
- Skills assume an AI coding agent (Claude Code / Cursor / Roo / Ollama). Humans can follow the docs manually if needed.

## Status

| Component | Status |
|---|---|
| `skills/*` | ready |
| `scripts/*` | ready, tested on Windows 10/11 + PowerShell 5.1 |
| `examples/billing-payment` | compiles with Lean 4.37.0-rc2 |
| CI workflow | example only — copy and adapt |

## License

MIT. See [LICENSE](LICENSE).
