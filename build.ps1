<#
.SYNOPSIS
    Builds a standalone Windows executable of plinko.

.DESCRIPTION
    Imports, rebuilds the credits (if the repo makes them), runs the headless checks (stops on a
    failure), then exports the "Windows Desktop" preset to build\windows\Plinko.<yyyyMMddHHmmss>.exe,
    with CREDITS.txt beside it if there is one. Old builds are kept.
    Made by the godot-repo-setup skill; edit freely.

.EXAMPLE
    .\build.ps1              # release build
    .\build.ps1 -SkipTests   # skip the checks
#>
param([switch]$SkipTests)

$ErrorActionPreference = "Stop"
$ProjectDir = $PSScriptRoot
$Version = "4.7.2"
$Tests = "" -split " " | Where-Object { $_ }
$Godot = Join-Path $ProjectDir "Godot_v$Version-stable_win64_console.exe"
if (-not (Test-Path $Godot)) { throw "Godot console exe not found: $Godot" }
$templates = Join-Path $env:APPDATA "Godot\export_templates\$Version.stable\windows_release_x86_64.exe"
if (-not (Test-Path $templates)) { throw "Export templates for $Version aren't installed ($templates)." }

Push-Location $ProjectDir
try {
    & $Godot --headless --path . --import | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "The import failed (exit $LASTEXITCODE)" }
    foreach ($s in "tools/make_credits.gd", "tests/make_credits.gd") {
        if (Test-Path $s) {
            & $Godot --headless --path . -s $s
            if ($LASTEXITCODE -ne 0) { throw "$s failed" }
        }
    }
    if (-not $SkipTests) {
        foreach ($t in $Tests) {
            $out = & $Godot --headless --path . -s $t 2>&1 | Out-String
            if ($LASTEXITCODE -ne 0 -or $out -match "SCRIPT ERROR") {
                $out -split "`n" | Where-Object { $_ -match "FAIL|ERROR" } | ForEach-Object { Write-Host $_ }
                throw "$t failed; not building."
            }
            Write-Host "$t passed"
        }
    }
    $outDir = Join-Path $ProjectDir "build\windows"
    New-Item -ItemType Directory -Force $outDir | Out-Null
    # a new name each time (to the second, and a count if that's taken): a failed export never replaces a good build
    $stamp = Get-Date -Format "yyyyMMddHHmmss"
    $exe = Join-Path $outDir ("Plinko.{0}.exe" -f $stamp)
    for ($n = 2; Test-Path $exe; $n++) { $exe = Join-Path $outDir ("Plinko.{0}-{1}.exe" -f $stamp, $n) }
    & $Godot --headless --path . --export-release "Windows Desktop" $exe
    if ($LASTEXITCODE -ne 0) { throw "Export failed (exit $LASTEXITCODE)" }
    if (-not (Test-Path $exe) -or (Get-Item $exe).Length -eq 0) { throw "Export failed: no exe" }
    $credits = Join-Path $ProjectDir "CREDITS.txt"
    if (Test-Path $credits) { Copy-Item $credits (Join-Path $outDir "CREDITS.txt") -Force }
    Write-Host "Built $exe"
} finally {
    Pop-Location
}
