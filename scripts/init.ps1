param(
    [Parameter(Mandatory=$true)][string]$ProjectPath,
    [string]$KitRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = "Stop"

$ProjectPath = (Resolve-Path $ProjectPath).Path
Write-Host "Initializing OpenSpec+Lean kit in: $ProjectPath"

# 1. Preconditions
if (-not (Test-Path (Join-Path $ProjectPath "openspec"))) {
    Write-Error "No openspec/ directory found. This does not look like an OpenSpec project."
    exit 1
}

$lean = Get-Command lean -ErrorAction SilentlyContinue
if (-not $lean) {
    Write-Error "lean is not on PATH. See docs/WINDOWS-SETUP.md."
    exit 1
}

# 2. Create verification/
$v = Join-Path $ProjectPath "verification"
if (Test-Path $v) {
    Write-Host "verification/ already exists — skipping file copies that would overwrite."
} else {
    New-Item -ItemType Directory -Path $v | Out-Null
}

# 3. Detect Lean version
$raw = (& lean --version) -join "`n"
if ($raw -match "version\s+([0-9]+\.[0-9]+\.[0-9]+[^\s,]*)") {
    $ver = $Matches[1]
} else {
    Write-Error "Could not parse Lean version from: $raw"
    exit 1
}
Write-Host "Detected Lean $ver"

# 4. Copy templates (without overwriting)
function Copy-IfMissing($src, $dst) {
    if (-not (Test-Path $dst)) {
        Copy-Item $src $dst
        Write-Host "  + $dst"
    } else {
        Write-Host "  = $dst (exists, skipped)"
    }
}

$tpl = Join-Path $KitRoot "templates"
Copy-IfMissing (Join-Path $tpl "lakefile.template.toml")      (Join-Path $v "lakefile.toml")
Copy-IfMissing (Join-Path $tpl "invariants.template.json")    (Join-Path $v "invariants.json")
Copy-IfMissing (Join-Path $tpl "expected-axioms.template.txt")(Join-Path $v "expected-axioms.txt")
Copy-IfMissing (Join-Path $tpl "AxiomAudit.template.lean")    (Join-Path $v "AxiomAudit.lean")
Copy-IfMissing (Join-Path $tpl "definition_of_done.md")       (Join-Path $v "definition_of_done.md")

Set-Content -Path (Join-Path $v "lean-toolchain") -Value "leanprover/lean4:v$ver" -Encoding UTF8

# 5. Root module
$rootLean = Join-Path $v "Verification.lean"
if (-not (Test-Path $rootLean)) {
    Set-Content -Path $rootLean -Value "-- Root module. Import proof files here." -Encoding UTF8
    Write-Host "  + $rootLean"
}

# 6. Copy scripts into project (so project is self-contained)
$scriptsDst = Join-Path $ProjectPath "scripts"
New-Item -ItemType Directory -Force -Path $scriptsDst | Out-Null
foreach ($s in @("check-lean.ps1","sync_check.py","audit_axioms.py")) {
    $src = Join-Path $KitRoot "scripts\$s"
    if (Test-Path $src) {
        Copy-Item $src (Join-Path $scriptsDst $s) -Force
        Write-Host "  + scripts\$s"
    }
}

# 7. Copy skills
$skillsDst = Join-Path $ProjectPath ".agents\skills"
New-Item -ItemType Directory -Force -Path $skillsDst | Out-Null
$skillsSrc = Join-Path $KitRoot "skills"
if (Test-Path $skillsSrc) {
    Copy-Item $skillsSrc "$skillsDst\" -Recurse -Force
    Write-Host "  + .agents/skills/*"
}

Write-Host ""
Write-Host "Done. Next:"
Write-Host "  cd $v"
Write-Host "  lake build"
Write-Host "If lake build fails because dependencies cannot be downloaded, see docs/WINDOWS-SETUP.md."
