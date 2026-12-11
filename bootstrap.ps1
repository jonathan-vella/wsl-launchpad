#Requires -Version 7.6
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[a-z_][a-z0-9_-]{0,31}$')]
    [string]$LinuxUser,
    [switch]$NoSudo
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$Distro = 'AzureLinux-4-GA'
$Wsl = "$env:WINDIR\System32\wsl.exe"

function Invoke-Wsl {
    param([string[]]$Arguments, [string]$InputText)
    if ($PSBoundParameters.ContainsKey('InputText')) {
        # Write exact UTF-8/LF bytes; PowerShell's text pipeline appends CRLF on Windows.
        $start = [Diagnostics.ProcessStartInfo]::new($Wsl)
        $start.UseShellExecute = $false
        $start.RedirectStandardInput = $true
        $start.StandardInputEncoding = [Text.UTF8Encoding]::new($false)
        foreach ($argument in $Arguments) { $start.ArgumentList.Add($argument) }
        $process = [Diagnostics.Process]::Start($start)
        try {
            $process.StandardInput.Write($InputText.Replace("`r`n", "`n"))
            $process.StandardInput.Close()
            $process.WaitForExit()
            $exitCode = $process.ExitCode
        } finally {
            $process.Dispose()
        }
    } else {
        & $Wsl @Arguments
        $exitCode = $LASTEXITCODE
    }
    if ($exitCode -ne 0) {
        throw "WSL failed (exit $exitCode): $($Arguments -join ' '). Resolve the error and rerun."
    }
}

function Assert-Prerequisites {
    if (-not $IsWindows) { throw 'Run this entry point in Windows PowerShell 7.6 or newer.' }
    if (-not (Test-Path $Wsl)) {
        throw 'WSL is missing. In an elevated Windows terminal run: wsl --install --no-distribution. Reboot when requested, then rerun.'
    }
    foreach ($key in @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending',
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
    )) {
        if (Test-Path $key) { throw 'Windows reports a pending reboot. Reboot explicitly, then rerun.' }
    }
    try {
        $versionOutput = ((Invoke-Wsl -Arguments @('--version')) -join "`n") -replace "`0", ''
    } catch {
        throw "Modern WSL is unavailable. Run wsl --update yourself (or elevated wsl --install --no-distribution if missing), reboot if requested, then rerun. $_"
    }
    if ($versionOutput -notmatch '(\d+\.\d+\.\d+)(?:\.\d+)?' -or [version]$Matches[1] -lt [version]'3.0.0') {
        throw 'WSL 3.0.0+ is required. Run wsl --update yourself, reboot if requested, then rerun.'
    }
    try {
        Invoke-Wsl -Arguments @('--status') | Out-Host
    } catch {
        throw "WSL is not ready. Resolve its prerequisite/virtualization error above and any requested elevation or reboot, then rerun. $_"
    }
}

function Get-HostArchitecture {
    switch ([System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()) {
        'X64' { return 'x64' }
        'Arm64' { return 'arm64' }
        default { throw 'Only native Windows x64 and ARM64 are supported.' }
    }
}

function Get-StableRelease {
    param([string]$Repository, [string]$AssetName)
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repository/releases/latest"
    if ($release.prerelease -or $release.draft -or $release.tag_name -cnotmatch '^v\d+\.\d+\.\d+$') {
        throw "Expected a stable release from $Repository."
    }
    $assets = @($release.assets | Where-Object { $_.name -ceq $AssetName })
    if ($assets.Count -ne 1 -or $assets[0].digest -cnotmatch '^sha256:([a-f0-9]{64})$') {
        throw "Missing unique official SHA-256 asset digest: $Repository/$AssetName."
    }
    $hash = $Matches[1]
    $expectedUrl = "https://github.com/$Repository/releases/download/$($release.tag_name)/$AssetName"
    if ($assets[0].browser_download_url -cne $expectedUrl) { throw 'Unexpected official release asset URL.' }
    return [pscustomobject]@{ Version = $release.tag_name.Substring(1); Hash = $hash }
}

function Invoke-Bootstrap {
    if ($LinuxUser -eq 'root') { throw 'Choose a non-root Linux user explicitly.' }
    $sudoAccess = if ($NoSudo) { 'none' } else { 'standard' }
    if ($NoSudo) {
        Write-Host 'Sudo access will not be granted. Existing privileges are left unchanged.'
    } else {
        Write-Host "Standard password-required sudo access will be granted to $LinuxUser. Use -NoSudo to skip."
    }
    Assert-Prerequisites
    $arch = Get-HostArchitecture
    $bicep = Get-StableRelease 'Azure/bicep' "bicep-linux-$arch"
    $copilot = Get-StableRelease 'github/copilot-cli' "copilot-linux-$arch.tar.gz"
    Write-Host "Resolved latest stable Bicep $($bicep.Version), Copilot $($copilot.Version)."
    $helper = Get-Content (Join-Path $PSScriptRoot 'provision.sh') -Raw
    $installed = @((Invoke-Wsl -Arguments @('--list', '--quiet')) |
        ForEach-Object { ($_ -replace "`0", '').Trim() })
    if ($Distro -notin $installed) {
        Invoke-Wsl -Arguments @('--install', 'AzureLinux-4', '--name', $Distro, '--no-launch') | Out-Host
    }
    $list = ((Invoke-Wsl -Arguments @('--list', '--verbose')) -join "`n") -replace "`0", ''
    if ($list -notmatch "(?m)^\s*\*?\s*$([regex]::Escape($Distro))\s+.+?\s+2\s*$") {
        throw "$Distro is not WSL 2. Convert it explicitly with wsl --set-version $Distro 2, then rerun."
    }
    Invoke-Wsl -Arguments @('-d', $Distro, '-u', 'root', '--exec', '/usr/bin/env', '-i',
        'PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin', '/bin/bash', '-s', '--',
        'system', $LinuxUser, $arch, $bicep.Version, $bicep.Hash, $copilot.Version, $copilot.Hash,
        $sudoAccess) -InputText $helper | Out-Host
    Invoke-Wsl -Arguments @('--manage', $Distro, '--set-default-user', $LinuxUser) | Out-Host
    Invoke-Wsl -Arguments @('--set-default', $Distro) | Out-Host
    Write-Host 'Core setup verified. Sign-ins and optional dotfiles remain separate human steps.'
    if (-not $NoSudo) {
        Write-Host 'Before using sudo, set a Linux password if needed. New accounts have a locked password.'
        Write-Host 'Azure Linux requires at least 14 characters. Its password policy is unchanged.'
        Write-Host "Set or reset privately: wsl -d $Distro -u root -- passwd $LinuxUser"
        Write-Host 'Exit and reopen any existing Linux shells to activate the wheel group membership.'
    }
    Write-Host "Open: wsl -d $Distro -u $LinuxUser"
    Write-Host 'Sign in inside Linux: gh auth login --hostname github.com; az login; copilot'
    Write-Host 'No cloud sign-in or dotfiles installer was run.'
}

if ($MyInvocation.InvocationName -ne '.') { Invoke-Bootstrap }
