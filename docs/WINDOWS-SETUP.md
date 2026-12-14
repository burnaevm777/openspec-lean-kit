# Windows setup — the painful part

If `elan` cannot reach GitHub (SSL `SEC_E_WRONG_PRINCIPAL`), do **not** try to fix `elan`. Use the manual install that is known to work.

## Manual Lean install (no elan, no network magic)

1. Download the Windows zip for a Lean version, e.g. `lean-4.37.0-rc2-windows.zip` from the Lean releases page.
2. Extract to `D:\Workspace\lean-4.37.0-rc2-windows\`.
3. Add `D:\Workspace\lean-4.37.0-rc2-windows\bin` to your `PATH`.
4. Verify:
   ```powershell
   lean --version
   lake --version
   ```

## If you already have a broken elan

- Remove `C:\Users\<you>\.elan\bin` from `PATH`.
- Rename `C:\Users\<you>\.elan` to `.elan_backup` (so the VS Code extension stops finding it).
- Set an empty user env var `ELAN=` (empty value) so the extension treats elan as disabled.

## VS Code extension

In `settings.json`:

```json
"lean4.toolchainPath": "D:\\Workspace\\lean-4.37.0-rc2-windows\\bin",
"lean4.showSetupWarnings": false,
"lean4.envPathExtensions": ["D:\\Workspace\\lean-4.37.0-rc2-windows\\bin"]
```

Reload window (`Developer: Reload Window`). The Lean 4 server should start using your manual install.

## Removing `lean-toolchain` during debugging

If the extension keeps trying to invoke `elan` despite the above, remove `lean-toolchain` from the project root — the extension will fall back to `lean4.toolchainPath`.
