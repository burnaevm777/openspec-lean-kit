---
name: lean-init
description: Use when a project has an openspec/ directory but no Lean verification infrastructure. Initializes a formal verification layer (Lean 4 + lake) inside an OpenSpec-managed project without disrupting existing specs or code.
---

# lean-init — bootstrap Lean in an OpenSpec project

## Preconditions (verify before acting)

1. `openspec/` exists at the project root.
2. `verification/` does NOT exist yet (or is empty).
3. `lean` and `lake` are available on `PATH`. Check with `lean --version` and `lake --version`.

If any precondition fails:
- `openspec/` missing → STOP. Tell the human this is not an OpenSpec project.
- `lean` not on PATH → STOP. Point to `docs/WINDOWS-SETUP.md` (or equivalent). Do NOT attempt to install Lean automatically (previous attempts have failed on SSL-pinned networks).

## Steps

1. **Create the verification skeleton.**
   ```
verification/
lakefile.toml
lean-toolchain
invariants.json
expected-axioms.txt
AxiomAudit.lean
definition_of_done.md
   ```

   Copy from `templates/` in this kit, or generate inline (see below).

2. **Detect the installed Lean version and pin it.**
   Run `lean --version`, parse the version (e.g. `4.37.0-rc2`), write `verification/lean-toolchain`:
   ```
leanprover/lean4:v4.37.0-rc2
   ```
   Do NOT invent a version. If `lean --version` fails, STOP.

3. **Write a minimal `lakefile.toml`:**
   ```toml
   name = "verification"
   version = "0.1.0"
   defaultTargets = ["Verification"]

   [[lean_lib]]
   name = "Verification"
   ```

4. **Create an empty library file** `verification/Verification.lean`:
   ```lean
   -- Root module. Import individual proof files here as they are added.
   ```

5. **Create `verification/invariants.json`** as an empty registry:
   ```json
   {
     "version": 1,
     "invariants": []
   }
   ```

6. **Create `verification/expected-axioms.txt`** with the standard allowlist:
   ```
   propext
   Classical.choice
   Quot.sound
   ```

7. **Create `verification/AxiomAudit.lean`** (see template).

8. **Create `verification/definition_of_done.md`** (see template).

9. **Update `AGENTS.md`** (if it exists): add a section pointing to `verification/` and the `verify-gate` skill.

10. **Verify by building.**
    ```powershell
    cd verification
    lake build
    ```
    Expect exit code 0. If build fails, report the exact error and STOP — do not silently retry with network workarounds.

## Output report

At the end, output a short summary:
- Lean version pinned: `X.Y.Z`
- Files created: list
- Build status: pass/fail

## Do NOT

- Do not touch `openspec/` contents.
- Do not run `elan toolchain install` — if the network cannot reach GitHub, the human must resolve it.
- Do not modify existing production code.
