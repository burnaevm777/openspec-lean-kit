# Agent Rules — OpenSpec + Lean Hybrid

This project uses **OpenSpec** for specification management and **Lean 4** for formal verification of critical logic.

## Mandatory reading order

1. **This file** (you are here) — routing.
2. `verification/definition_of_done.md` — checklist for any task you complete.
3. `verification/invariants.json` — the single source of truth about which invariants are proven and where.

## Skills — when to activate

| Situation | Skill to activate |
|---|---|
| Project has `openspec/` but no `verification/` | `lean-init` |
| About to `archive` an OpenSpec change | `lean-sync` |
| Adding, changing, or removing a formal invariant | `master-spec` |
| Completing any task touching `openspec/changes/*/tasks.md` | `verify-gate` |

Skills live in `.agents/skills/` (or wherever your agent runtime looks for them). Load the relevant skill BEFORE acting.

## Hard rules

1. **Never mark a task done** if `lake build` in `verification/` fails.
2. **Never leave `sorry`** in a proof marked `status: proven` in `invariants.json`.
3. **Never modify `verification/invariants.json`** without also updating the corresponding `openspec/specs/*/spec.md` (or a `changes/` delta) in the same change.
4. **Never archive an OpenSpec change** that touches a `critical` capability without first running `scripts/sync_check.py` and getting zero gaps.
5. If you add a new `leanTheorem` to `invariants.json`, it MUST already exist in the corresponding `.lean` file.

## Directory conventions

- `openspec/` — OpenSpec artifacts (proposals, specs, changes). Do not rename.
- `verification/` — Lean package. Do not place production code here.
- `verification/invariants.json` — machine-readable registry.
- `verification/expected-axioms.txt` — allowlist of acceptable axioms.

## Reporting

When a gate fails, report **what failed, why, and which file to look at**. Do not silently retry downloads or installations — network/SSL issues must be surfaced to the human.
