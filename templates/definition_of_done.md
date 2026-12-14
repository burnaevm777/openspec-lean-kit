# Definition of Done — task checklist

## Any task
- [ ] Code compiles / tests pass
- [ ] No leftover `TODO` that changes behavior

## Task touching a `critical` capability
- [ ] `lake build` in `verification/` exits 0
- [ ] `python scripts/audit_axioms.py` exits 0
- [ ] No `sorry` in `verification/**/*.lean` under `proven` tier
- [ ] `python scripts/sync_check.py` reports 0 gaps
- [ ] `openspec/changes/<change>/tasks.md` has all boxes checked

## Task adding/modifying an invariant
- [ ] Entry added/updated in `verification/invariants.json`
- [ ] Corresponding requirement exists in `openspec/specs/*/spec.md` (or change delta)
- [ ] PR description notes tier change if any

## Archiving a change
- [ ] All above complete for every task in the change
- [ ] `openspec archive <change-name>` run only after sync passes
