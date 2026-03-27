param(
    [switch]$ForceRefresh
)

$ErrorActionPreference = 'Stop'

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$toolsRoot = Join-Path $projectRoot '.tools'
$binDir = Join-Path $toolsRoot 'bin'
$tmpDir = Join-Path $toolsRoot 'tmp'

New-Item -ItemType Directory -Path $binDir -Force | Out-Null
New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null

$mdbookExePath = Join-Path $binDir 'mdbook.exe'
$mermaidExePath = Join-Path $binDir 'mdbook-mermaid.exe'

if ((-not $ForceRefresh) -and (Test-Path $mdbookExePath) -and (Test-Path $mermaidExePath))
{
    Write-Host 'Tools already installed in .tools/bin'
    & $mdbookExePath --version
    & $mermaidExePath --version
    exit 0
}

function Get-LatestWindowsZipAsset
{
    param(
        [Parameter(Mandatory = $true)]
        [string]$Repo
    )

    $headers = @{
        'User-Agent' = 'csharp-book-mdbook-bootstrap'
        'Accept' = 'application/vnd.github+json'
    }

    $uri = "https://api.github.com/repos/$Repo/releases/latest"
    $release = Invoke-RestMethod -Uri $uri -Headers $headers -Method Get

    $asset = $release.assets |
        Where-Object { $_.name -like '*x86_64-pc-windows-msvc*.zip' } |
        Select-Object -First 1

    if (-not $asset)
    {
        throw "No Windows zip asset found for $Repo"
    }

    return @{
        Repo = $Repo
        Tag = $release.tag_name
        AssetName = $asset.name
        AssetUrl = $asset.browser_download_url
    }
}

function Install-ToolFromRelease
{
    param(
        [Parameter(Mandatory = $true)]
        [string]$Repo,
        [Parameter(Mandatory = $true)]
        [string]$ExeName
    )

    $asset = Get-LatestWindowsZipAsset -Repo $Repo
    $zipPath = Join-Path $tmpDir $asset.AssetName
    $extractDir = Join-Path $tmpDir ([System.IO.Path]::GetFileNameWithoutExtension($asset.AssetName))

    Write-Host "Downloading $Repo $($asset.Tag) ..."

    if (Test-Path $zipPath)
    {
        Remove-Item -Path $zipPath -Force
    }

    if (Get-Command 'curl.exe' -ErrorAction SilentlyContinue)
    {
        & curl.exe `
            '-L' `
            '--fail' `
            '--retry' '3' `
            '--retry-all-errors' `
            '--connect-timeout' '15' `
            '--max-time' '300' `
            '-o' $zipPath `
            $asset.AssetUrl

        if ($LASTEXITCODE -ne 0)
        {
            throw "Download failed for $Repo (curl exit code: $LASTEXITCODE)"
        }
    } else
    {
        Invoke-WebRequest -Uri $asset.AssetUrl -OutFile $zipPath -TimeoutSec 300
    }

    if (Test-Path $extractDir)
    {
        Remove-Item -Path $extractDir -Recurse -Force
    }
    Expand-Archive -Path $zipPath -DestinationPath $extractDir -Force

    $exe = Get-ChildItem -Path $extractDir -Recurse -File |
        Where-Object { $_.Name -ieq "$ExeName.exe" } |
        Select-Object -First 1

    if (-not $exe)
    {
        throw "Executable $ExeName.exe not found in $($asset.AssetName)"
    }

    Copy-Item -Path $exe.FullName -Destination (Join-Path $binDir "$ExeName.exe") -Force
}

Install-ToolFromRelease -Repo 'rust-lang/mdBook' -ExeName 'mdbook'
Install-ToolFromRelease -Repo 'badboy/mdbook-mermaid' -ExeName 'mdbook-mermaid'

Write-Host 'Installed tools:'
& $mdbookExePath --version
& $mermaidExePath --version
