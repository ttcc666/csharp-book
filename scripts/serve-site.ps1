param(
    [int]$Port = 3000,
    [string]$Hostname = '127.0.0.1',
    [switch]$NoOpen
)

$ErrorActionPreference = 'Stop'

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$setupScript = Join-Path $PSScriptRoot 'setup-mdbook-tools.ps1'
$mdbookExePath = Join-Path $projectRoot '.tools\bin\mdbook.exe'

& $setupScript

if (-not (Test-Path $mdbookExePath))
{
    throw "mdbook not found at $mdbookExePath"
}

$env:PATH = "$($projectRoot)\.tools\bin;$($env:PATH)"

$args = @(
    'serve'
    '--hostname'
    $Hostname
    '--port'
    $Port.ToString()
)

if (-not $NoOpen)
{
    $args += '--open'
}

Push-Location $projectRoot
try
{
    & $mdbookExePath @args
} finally
{
    Pop-Location
}
