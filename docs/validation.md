# Validation and verification

WSL Launchpad is tested on both native x64 and ARM64 Windows machines.
Automated unit and regression tests also run in CI on Windows and Ubuntu.

## Download verification

For a fresh install, `bootstrap.ps1` runs
`wsl --install AzureLinux-4 --name AzureLinux-4-GA --no-launch`, and WSL
verifies the downloaded image against the SHA-256 checksum in Microsoft's WSL
distribution manifest.

Bicep and Copilot CLI downloads require official release URLs and SHA-256
digests from the GitHub release API without authentication headers. Never
bypass checksum checks to get past a failure.

## Local automated tests

Run these commands from the repository root. They use temporary fixtures and
mock WSL, network, and environment writes, so they do not modify your machine.

In Windows PowerShell 7.6 or newer:

```powershell
pwsh -NoProfile -File .\tests\test-bootstrap.ps1
pwsh -NoProfile -File .\tests\test-cfs.ps1
pwsh -NoProfile -File .\dotfiles\tests\Install.Tests.ps1
```

Inside Linux:

```bash
bash -n provision.sh tests/test-provision.sh
bash tests/test-provision.sh
bash -n dotfiles/install.sh dotfiles/tests/install.sh dotfiles/shell/.profile dotfiles/shell/.bashrc
bash dotfiles/tests/install.sh
```

The Bash dotfiles tests require symlink support and skip on Git Bash if
symlinks are unavailable.

## Upstream references

- [Azure Linux on WSL](https://learn.microsoft.com/azure/azure-linux/windows-subsystem-for-linux-overview)
- [Azure Linux 4 upstream README](https://github.com/microsoft/azurelinux/blob/4.0/README.md)
- [Azure Linux production base feed](https://github.com/microsoft/azurelinux/blob/4.0/base/comps/azurelinux-repos/azurelinux.repo) and [Microsoft feed](https://github.com/microsoft/azurelinux/blob/4.0/base/comps/azurelinux-repos/microsoft.repo)
