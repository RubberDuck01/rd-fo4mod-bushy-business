[CmdletBinding()]
param(
    [string]$Workbench = "E:\Workbench\Fallout4-Modding",
    [string]$GameScripts = "",
    [switch]$Release
)

$ErrorActionPreference = "Stop"

# Resolve path overrides before Push-Location changes the working directory.
$Workbench = [System.IO.Path]::GetFullPath($Workbench)
if (-not $GameScripts) { $GameScripts = Join-Path $Workbench "game-scripts" }
$GameScripts = [System.IO.Path]::GetFullPath($GameScripts)

$repo = Split-Path -Parent $PSScriptRoot
$src  = Join-Path $repo "Data\Scripts\Source\User\BushyBusiness"
$out  = Join-Path $repo "Data\Scripts"

$compiler = Join-Path $Workbench "tools\Papyrus Compiler\PapyrusCompiler.exe"
$flags    = Join-Path $GameScripts "Base\Institute_Papyrus_Flags.flg"

foreach ($p in @($compiler, $flags)) {
    if (-not (Test-Path $p)) { throw "Missing toolchain file: $p" }
}
if (-not (Test-Path $src)) { throw "Missing source folder: $src" }

New-Item -ItemType Directory -Force $out | Out-Null

# Base is required. DLC sources are included in case a script imports them.
$imports = @(
    (Join-Path $GameScripts "F4SE"),
    (Join-Path $GameScripts "Base"),
    $src
) + (Get-ChildItem $GameScripts -Directory |
        Where-Object { $_.Name -notin @("Base", "User", "F4SE") } |
        ForEach-Object { $_.FullName })

$importPath = $imports -join ';'
$extra = if ($Release) { @("-op", "-r", "-final") } else { @() }

$scripts = @(Get-ChildItem $src -Filter *.psc -File)
if ($scripts.Count -eq 0) { throw "No .psc files in $src" }

$failed = 0
Push-Location $src
try {
    foreach ($s in $scripts) {
        Write-Host "Compiling $($s.Name)..."
        & $compiler $s.Name -f="$flags" -i="$importPath" -o="$out" @extra
        if ($LASTEXITCODE -ne 0) { $failed++ }
    }
} finally {
    Pop-Location
}

if ($failed -gt 0) { throw "$failed script(s) failed to compile" }
Write-Host "Compiled $($scripts.Count) script(s) to $out"
