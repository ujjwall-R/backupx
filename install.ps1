$ErrorActionPreference = 'Stop'
$repository = 'ujjwall-R/backupx'

$sourceBinary = $null
if ($PSScriptRoot) {
    $localBinary = Join-Path $PSScriptRoot 'backupx.exe'
    if (Test-Path -LiteralPath $localBinary -PathType Leaf) {
        $sourceBinary = $localBinary
    }
}

$tempDir = $null
try {
    if (-not $sourceBinary) {
        $archiveName = 'backupx-windows-X64.zip'
        $tempDir = Join-Path ([IO.Path]::GetTempPath()) ("backupx-install-" + [guid]::NewGuid().ToString('N'))
        $extractDir = Join-Path $tempDir 'package'
        $archivePath = Join-Path $tempDir $archiveName
        New-Item -ItemType Directory -Path $extractDir -Force | Out-Null

        $releaseUrl = "https://github.com/$repository/releases/latest/download/$archiveName"
        Invoke-WebRequest -UseBasicParsing -Uri $releaseUrl -OutFile $archivePath
        Expand-Archive -LiteralPath $archivePath -DestinationPath $extractDir -Force
        $sourceBinary = Join-Path $extractDir 'backupx.exe'
    }

    if (-not (Test-Path -LiteralPath $sourceBinary -PathType Leaf)) {
        throw "Could not find backupx.exe in the downloaded release package."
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
}
finally {
    if ($tempDir -and (Test-Path -LiteralPath $tempDir)) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force
    }
}
