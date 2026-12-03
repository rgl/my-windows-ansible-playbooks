param(
    [string]$version
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$Ansible.Changed = $false

$archiveUrl = "https://github.com/superradcompany/microsandbox/releases/download/v${version}/microsandbox-windows-x86_64.zip"
$installPath = "$env:ProgramFiles\microsandbox"
$binaryPath = "$installPath\msb.exe"
$binaryShimPath = "$env:ChocolateyInstall\bin\msb.exe"

# bail when its already installed.
# e.g. msb 0.8.4
if ((Test-Path $binaryShimPath) -and ((&$binaryShimPath --version) -match '^msb ([^ ]+)')) {
    $actualVersionValue = $Matches[1]
    if ($actualVersionValue -eq $version) {
        Exit 0
    }
}

# download and install.
Write-Host "Downloading $archiveUrl..."
$archivePath = "$env:TEMP\microsandbox-${version}.zip"
if (Test-Path $installPath) {
    Remove-Item -Recurse $installPath
}
mkdir $installPath | Out-Null
(New-Object System.Net.WebClient).DownloadFile($archiveUrl, $archivePath)
Expand-Archive $archivePath $installPath
if (Test-Path $binaryShimPath) {
    Remove-Item $binaryShimPath
}
Import-Module "$env:ChocolateyInstall\helpers\chocolateyInstaller.psm1"
Install-BinFile `
    -Name ([System.IO.Path]::GetFileNameWithoutExtension($binaryShimPath)) `
    -Path $binaryPath

$Ansible.Changed = $true
