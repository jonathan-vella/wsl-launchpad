# Set up Azure Linux 4 on WSL

Launchpad runs in Windows PowerShell 7 and installs native Linux tools inside
`AzureLinux-4-GA`. You do not need to install Azure Linux or create its user
beforehand. Tested on native x64 and ARM64 Windows machines.

## Before you start

- Windows on native x64 or ARM64 with hardware virtualization and WSL 2.
- PowerShell 7.6 or newer (`pwsh`), not Windows PowerShell 5.1.
- WSL 3.0.0 or newer.
- Internet access to Microsoft's Azure Linux and WSL services, Azure Linux
  package repositories, GitHub's release API and release assets, and GitHub CLI
  packages.
- Enough disk space for the distribution and packages.
- Git for Windows if cloning.

On a managed device, follow your organization's installation and security
policies. Launchpad does not change Defender, firewall, or Intune settings.
Microsoft CFS feeds are an [optional corporate configuration](cfs.md).

Open PowerShell 7 and check your prerequisites:

```powershell
$PSVersionTable.PSVersion
wsl --version
wsl --status
```

If PowerShell is missing, follow the
[Windows installation guide](https://learn.microsoft.com/powershell/scripting/install/installing-powershell-on-windows).
For Git, install [Git for Windows](https://gitforwindows.org/).

If WSL is missing, open an elevated Windows terminal and run:

```powershell
wsl --install --no-distribution
```

If WSL is installed but older than 3.0.0:

```powershell
wsl --update
```

Complete any elevation or reboot prompts, then reopen PowerShell 7. Launchpad
does not self-elevate, install WSL, or reboot Windows; a pending Windows
servicing reboot stops setup.

## What the bootstrap changes

The bootstrap installs `AzureLinux-4` from the WSL distribution catalog as
`AzureLinux-4-GA` if missing (WSL verifies the image against its manifest
SHA-256), or checks and reuses the existing one. It verifies Azure Linux 4.0
production feeds, installs or updates the Linux tools, enables
weekly RPM updates, and creates your chosen Linux user if needed. By default,
it adds that user to `wheel` for standard password-required sudo access.
**`AzureLinux-4-GA` becomes the default WSL distribution, and your chosen user
becomes its default account.**

It leaves other distributions untouched and does not sign you in, copy Windows
credentials, or apply dotfiles. Non-production or beta/preview feeds stop
provisioning before any packages or accounts are changed.

## 1. Get a local copy

In Windows PowerShell 7, from the folder where you want to keep Launchpad:

```powershell
git clone https://github.com/jonathan-vella/wsl-launchpad.git
Set-Location .\wsl-launchpad
```

Alternatively, download and extract a ZIP from GitHub and open PowerShell 7 in
the folder containing `bootstrap.ps1` and `provision.sh`. Never put tokens in
clone URLs or scripts.

## 2. Choose a username and run setup

Replace `devuser` with your chosen non-root Linux username. It does not need to
match your Windows username. Start with a lowercase letter or underscore,
followed by lowercase letters, digits, underscores, or hyphens, up to 32
characters. Do not use `root`.

From the Launchpad folder in Windows PowerShell 7:

```powershell
pwsh -NoProfile -File .\bootstrap.ps1 -LinuxUser devuser
```

To skip granting sudo access, add `-NoSudo`. This leaves any existing sudo
privileges unchanged; it does not revoke them.

The bootstrap checks prerequisites, installs `AzureLinux-4` from the WSL
distribution catalog as `AzureLinux-4-GA` if needed (WSL verifies the image
against its manifest SHA-256), checks WSL 2, native architecture, and systemd,
and provisions the tools. See
[download verification](validation.md#download-verification).

Successful setup ends with:

```text
Core setup verified. Sign-ins and optional dotfiles remain separate human steps.
Open: wsl -d AzureLinux-4-GA -u devuser
```

If setup fails, fix the reported problem and rerun with the same username.
The distribution and user are reused, not reset. See
[troubleshooting](troubleshooting.md).

## 3. Verify and open Linux

In Windows PowerShell 7:

```powershell
wsl --list --verbose
wsl -d AzureLinux-4-GA --exec whoami
```

Expect an asterisk beside `AzureLinux-4-GA`, `2` in the `VERSION` column (the
WSL version), and your chosen username from `whoami`.

Open a Linux shell in your home directory:

```powershell
wsl -d AzureLinux-4-GA -u devuser --cd "~"
```

If the first interactive launch prompts for an account and then prints
"User account already exists, skipping creation", the bootstrap already created
it. You do not need another account.

Run these checks inside Linux:

```bash
cat /etc/os-release
uname -m
command -v az gh bicep copilot
az --version
gh --version
bicep --version
az bicep version
copilot --version
systemctl is-enabled dnf5-automatic.timer
systemctl is-active dnf5-automatic.timer
```

Expect Azure Linux 4.0, `x86_64` or `aarch64`, Linux paths rather than Windows
`.exe` paths, tool versions, and `enabled` / `active` for the timer.

## 4. Sign in inside Linux

As your non-root Linux user:

```bash
gh auth login --hostname github.com
az login
copilot
```

Follow each tool's prompts. Linux sign-ins are separate from Windows sign-ins;
Launchpad does not copy credential caches or tokens.

## Linux passwords and administrator access

A new account gets a home directory, `/bin/bash`, and a locked password. WSL
opens it without a password. Existing accounts are reused without rewriting
their metadata.

By default, Launchpad installs sudo and adds your selected user to `wheel`,
including on reruns with an existing account. It checks the sudoers syntax and
the user's sudo permissions. It does not configure passwordless sudo or change
the distribution's password policy. Use `-NoSudo` to skip granting access
without removing any existing privileges.

Before using sudo, set or reset your Linux password privately from Windows
PowerShell. Azure Linux requires at least **14 characters**, including when
root resets it. Other password-quality checks can also reject a password.
Nothing appears while typing, and this password is separate from Windows:

```powershell
wsl -d AzureLinux-4-GA -u root -- passwd devuser
```

Exit and reopen any existing Linux shells so they pick up the new group
membership, then run `sudo whoami` and enter your Linux password. It should
print `root`.

If you opted out of sudo, open a root shell from Windows PowerShell for
administrative tasks and run `exit` when done:

```powershell
wsl -d AzureLinux-4-GA -u root --cd "~"
```

## Next steps

- Keep Linux projects under `~/src`. See [performance and VS Code](performance.md).
- See [maintenance](maintenance.md) for updates and backups.
- [Dotfiles](dotfiles.md) and [Microsoft corporate CFS feeds](cfs.md) are
  separate opt-ins.
