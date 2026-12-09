# Maintain an existing installation

Windows, WSL, Linux RPM packages, and standalone developer tools update
separately. On a managed device, follow your organization's maintenance
policies.

## Back up before changes

Save work and check your distributions in Windows PowerShell:

```powershell
wsl --list --verbose
```

Export `AzureLinux-4-GA` before major upgrades or conversions:

```powershell
wsl --export AzureLinux-4-GA C:\backups\AzureLinux-4-GA.tar
```

Create the destination folder first and protect the archive like the original
environment because it can contain credentials and private files. For a quiet
backup, close apps and stop only `AzureLinux-4-GA` with
`wsl --terminate AzureLinux-4-GA`. See
[Microsoft's WSL command reference](https://learn.microsoft.com/windows/wsl/basic-commands)
for export and import options.

## Windows and WSL updates

Use Windows Update for Windows servicing. Update WSL in Windows PowerShell:

```powershell
wsl --update
wsl --version
```

Complete any requested reboot yourself.

## Update developer tools

Update your Launchpad checkout (for Git, check `git status --short` then run
`git pull --ff-only`; for a ZIP download, extract a fresh copy).

From that Windows checkout in PowerShell 7.6 or newer, rerun with the same
Linux username:

```powershell
pwsh -NoProfile -File .\bootstrap.ps1 -LinuxUser devuser
```

This reuses `AzureLinux-4-GA` and your user, reconciles managed configuration,
and installs the latest stable Bicep and Copilot CLI releases. Rerunning may
replace custom or prerelease standalone binaries. Never bypass
[download verification](validation.md#download-verification) on temporary
network or API failures.

Azure CLI comes from Azure Linux's Microsoft RPM repository, GitHub CLI from
GitHub's official RPM repository, and Git, `jq`, `curl`, `unzip`, `tar`,
`gzip`, `libicu`, and account utilities from Azure Linux RPM packages.

## Linux package updates

To review and apply all available RPM upgrades, run from Windows PowerShell:

```powershell
wsl -d AzureLinux-4-GA -u root --exec dnf5 --refresh --setopt=gpgcheck=1 upgrade
```

Launchpad enables `dnf5-automatic.timer` for weekly RPM updates (Sundays at
06:00 local time with up to a one-hour random delay). WSL must be running for
the timer to fire; missed runs catch up on startup, and updates do not reboot
automatically.

DNF does not update standalone Bicep or Copilot CLI. Rerun `bootstrap.ps1` for
those. Inspect the timer inside Linux:

```bash
systemctl is-enabled dnf5-automatic.timer
systemctl is-active dnf5-automatic.timer
systemctl status dnf5-automatic.service --no-pager
journalctl -u dnf5-automatic.service --no-pager -n 50
systemctl cat dnf5-automatic.timer --no-pager
```

## Configuration and recovery

Rerunning `bootstrap.ps1` does not apply [dotfiles](dotfiles.md), refresh
sign-ins, or configure [CFS](cfs.md). Inspect the first-run backups in
[recovery boundaries](troubleshooting.md#recovery-boundaries) before restoring
configuration files. Restoring a configuration file does not roll back package
upgrades.

Use [setup verification](setup.md#3-verify-and-open-linux) to confirm tool
paths, versions, and timer state after updates.
