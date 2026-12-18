$ErrorActionPreference = 'Stop'

$sourceBinary = Join-Path $PSScriptRoot 'backupx.exe'
if (-not (Test-Path -LiteralPath $sourceBinary -PathType Leaf)) {
    throw "Could not find backupx.exe beside this installer: $sourceBinary"
}

$installDir = Join-Path $env:LOCALAPPDATA 'Programs\backupx'
New-Item -ItemType Directory -Path $installDir -Force | Out-Null
Copy-Item -LiteralPath $sourceBinary -Destination (Join-Path $installDir 'backupx.exe') -Force

$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$pathEntries = @()
if ($userPath) {
    $pathEntries = @($userPath -split ';' | Where-Object { $_ })
}

$pathEntryExists = $false
foreach ($entry in $pathEntries) {
    if ($entry.TrimEnd('\') -ieq $installDir.TrimEnd('\')) {
        $pathEntryExists = $true
        break
    }
}

if (-not $pathEntryExists) {
    $pathEntries += $installDir
    [Environment]::SetEnvironmentVariable('Path', ($pathEntries -join ';'), 'User')
}

if (($env:Path -split ';') -notcontains $installDir) {
    $env:Path = "$installDir;$env:Path"
}

Write-Host "Installed backupx to $installDir"
Write-Host 'You can now run: backupx <file path>'
