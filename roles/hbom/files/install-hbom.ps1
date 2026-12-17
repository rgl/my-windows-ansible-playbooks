param(
    [string]$version
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$Ansible.Changed = $false

$archiveUrl = "https://github.com/cdxgen/cdxgen/releases/download/v${version}/hbom-windows-amd64-slim.exe"
$archiveName = Split-Path -Leaf $archiveUrl
$archivePath = "$env:TEMP\$archiveName"
$binaryPath = "$env:ChocolateyInstall\bin\hbom.exe"

# bail when its already installed.
if (Test-Path $binaryPath) {
    # e.g. CycloneDX Generator 13.10.1
    &$binaryPath --version | ForEach-Object {
        if ($_ -match 'CycloneDX Generator ([0-9\.]+)') {
            $actualVersion = $Matches[1]
            if ($actualVersion -eq $version) {
                Exit 0
            }
        }
    }
}

# download and install.
Write-Host "Downloading $archiveUrl..."
$tempPath = "$env:TEMP\hbom-${version}"
$archivePath = "$tempPath\hbom-${version}.exe"
if (Test-Path $tempPath) {
    Remove-Item -Recurse $tempPath
}
mkdir $tempPath | Out-Null
(New-Object System.Net.WebClient).DownloadFile($archiveUrl, $archivePath)
Move-Item -Force $archivePath $binaryPath
Remove-Item -Recurse $tempPath

$Ansible.Changed = $true
