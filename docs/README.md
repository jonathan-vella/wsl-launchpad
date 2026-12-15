# Launchpad documentation

WSL Launchpad sets up Azure Linux 4 on WSL on native x64 and ARM64 Windows
machines.

## Guides

Follow [setup](setup.md) to prepare Windows, install or reuse `AzureLinux-4-GA`,
verify the tools, and sign in from Linux. Commands are labeled by the
environment where they run.

| Task | Guide |
|---|---|
| Install and verify the core environment | [Setup](setup.md) |
| Update an existing installation and take backups | [Maintenance](maintenance.md) |
| Diagnose prerequisites, startup, and recovery | [Troubleshooting](troubleshooting.md) |
| Keep projects and tools in the right filesystem | [Performance and VS Code](performance.md) |
| Run Linux containers (`wslc`) and VS Code Dev Containers | [WSL containers](containers.md) |
| Apply the neutral starter or your own configuration | [Optional dotfiles](dotfiles.md) |
| Review Windows and WSL security guidance | [Defender](defender.md) |
| Check download verification and run local tests | [Validation](validation.md) |

## Microsoft corporate and APEX users

[CFS setup](cfs.md) is an opt-in helper for Microsoft corporate package feeds.
It configures APEX environment variables and can also configure native Windows
and WSL package clients. The core bootstrap and dotfiles installers never run
it. Skip it unless your environment requires Microsoft CFS feeds.
