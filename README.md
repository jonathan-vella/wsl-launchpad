# WSL Launchpad

Set up Azure Linux 4 on WSL with native Linux developer tools: Azure CLI,
GitHub CLI, Bicep, Copilot CLI, and Git. Tested on native x64 and ARM64
Windows machines.

## Get started

Clone this repository or download and extract a ZIP to a local Windows folder,
then read the [setup guide](docs/setup.md).

From that checkout in **PowerShell 7.6 or newer**, replace `devuser` with your
chosen non-root Linux username:

```powershell
pwsh -NoProfile -File .\bootstrap.ps1 -LinuxUser devuser
```

Requires native x64 or ARM64 Windows and WSL 3.0.0 or newer.

The bootstrap installs `AzureLinux-4-GA` if missing, or checks and reuses it.
It installs or updates the Linux tools, enables weekly RPM updates, and creates
your Linux user if needed. It grants standard password-required sudo access;
use `-NoSudo` to skip granting it. Set a Linux password privately before using
sudo; Azure Linux requires at least 14 characters.
**It sets `AzureLinux-4-GA` and that user as the WSL
defaults.** It leaves other distributions untouched and does not sign you in or
apply dotfiles.

## Documentation

Start with the [documentation index](docs/README.md).

| Task | Guide |
|---|---|
| First-time setup, sign-in, and Linux accounts | [Setup](docs/setup.md) |
| Update WSL, packages, and developer tools | [Maintenance](docs/maintenance.md) |
| Diagnose startup and setup failures | [Troubleshooting](docs/troubleshooting.md) |
| Choose project storage and use VS Code | [Performance](docs/performance.md) |
| Run Linux containers (`wslc`) and VS Code Dev Containers | [Containers](docs/containers.md) |
| Apply optional shell and Git configuration | [Dotfiles](docs/dotfiles.md) |
| Configure Microsoft corporate/APEX package feeds | [CFS](docs/cfs.md) |
| Review Defender and managed-device guidance | [Defender](docs/defender.md) |
| Check download verification and run local tests | [Validation](docs/validation.md) |

CFS is an opt-in for Microsoft corporate users. Keep personal settings in local
overrides or your own dotfiles repository.
