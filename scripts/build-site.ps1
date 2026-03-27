param(
    [switch]$SkipSetup
)

$ErrorActionPreference = 'Stop'

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$setupScript = Join-Path $PSScriptRoot 'setup-mdbook-tools.ps1'
$mdbookExePath = Join-Path $projectRoot '.tools\bin\mdbook.exe'

if (-not $SkipSetup)
{
    & $setupScript
}

if (-not (Test-Path $mdbookExePath))
{
    throw "mdbook not found at $mdbookExePath"
}

$env:PATH = "$($projectRoot)\.tools\bin;$($env:PATH)"

Push-Location $projectRoot
try
{
    & $mdbookExePath build
} finally
{
    Pop-Location
}

Write-Host 'Build completed. Open book/index.html to view the site.'
