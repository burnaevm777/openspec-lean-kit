param(
    [string]$VerificationRoot = "verification"
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path $VerificationRoot).Path

Write-Host "==> lake build in $root"
Push-Location $root
try {
    & lake build
    if ($LASTEXITCODE -ne 0) {
        Write-Error "lake build failed"
        exit 1
    }
} finally {
    Pop-Location
}

Write-Host "==> sorry scan"
$sorryHits = Get-ChildItem -Path $root -Recurse -Filter *.lean |
    Select-String -Pattern '\bsorry\b' -CaseSensitive:$false
if ($sorryHits) {
    Write-Host "Found 'sorry' in:"
    $sorryHits | ForEach-Object { Write-Host ("  {0}:{1}" -f $_.Path, $_.LineNumber) }
    exit 2
}

Write-Host "==> axiom audit"
$audit = Join-Path $root "..\scripts\audit_axioms.py"
if (Test-Path $audit) {
    python $audit --verification-root $root
    if ($LASTEXITCODE -ne 0) {
        Write-Error "axiom audit failed"
        exit 3
    }
} else {
    Write-Warning "audit_axioms.py not found — skipping axiom audit"
}

Write-Host "==> ALL GATES PASSED"
exit 0
