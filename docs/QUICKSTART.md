# Quick start

## 1. Clone the kit

```powershell
git clone https://github.com/burnaevm777/openspec-lean-kit
cd openspec-lean-kit
```

## 2. Make sure Lean is on PATH

```powershell
lean --version
lake --version
```

If either fails, see [`WINDOWS-SETUP.md`](WINDOWS-SETUP.md).

## 3. Initialize a project

```powershell
.\scripts\init.ps1 -ProjectPath D:\Workspace\my-openspec-project
```

This copies templates, scripts, and skills into the project. It does **not** modify `openspec/`.

## 4. Build the empty verification package

```powershell
cd D:\Workspace\my-openspec-project\verification
lake build
```

## 5. Try the worked example

Copy `examples/billing-payment/verification/*` into your `verification/` folder, then:

```powershell
cd D:\Workspace\my-openspec-project\verification
lake build
python ..\scripts\audit_axioms.py --verification-root .
python ..\scripts\sync_check.py --project-root .. --json
```

You should see zero gaps and all gates green.
