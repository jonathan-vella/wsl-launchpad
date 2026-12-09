# Optional Microsoft CFS device setup

This is an **opt-in setting for Microsoft corporate devices**. Skip it unless
you need Microsoft's Central Feed Services (CFS) package feeds. The core
bootstrap never runs it.

[`configure-cfs.ps1`](../configure-cfs.ps1) saves APEX feed variables in your
**Windows user environment** and forwards them into future WSL sessions. Add
`-ConfigureClients` for native Windows npm, PyPI (pip/uv), NuGet, PowerShell
Gallery, and Cargo defaults. Add `-WslDistribution <name>` to configure native
clients for the default user in one WSL distribution as well.

These proxy defaults are for interactive corporate laptops and dev boxes, not
automated CI builds.

## What changes

The script sets these Windows user variables:

| Variable | Value |
|---|---|
| `APEX_NPM_REGISTRY_HOST_PATH` | `packagefeedproxy.microsoft.io/npm/` |
| `APEX_PIP_INDEX_HOST_PATH` | `packagefeedproxy.microsoft.io/pypi/simple/` |
| `APEX_POWERSHELL_REPOSITORY_URL` | `https://packagefeedproxy.microsoft.io/powershell/v2` |

It adds these names to user-level `WSLENV` for bidirectional forwarding without
path translation, keeping unrelated entries intact (including existing
machine-level `WSLENV` entries if user-level `WSLENV` is unset). Machine-level
settings are never changed.

No administrator access, package installs, TLS overrides, or restarts are
performed. Corporate network or VPN access is still required when enforced by
your organization. Rerunning is safe.

## Native client configuration

With `-ConfigureClients`, the script also sets:

| Client | User setting |
|---|---|
| npm | `NPM_CONFIG_REGISTRY=https://packagefeedproxy.microsoft.io/npm/` |
| pip | `PIP_INDEX_URL=https://packagefeedproxy.microsoft.io/pypi/simple/` |
| uv | `UV_DEFAULT_INDEX=https://packagefeedproxy.microsoft.io/pypi/simple/` |
| NuGet | Redirects public `nuget.org` sources to `https://packagefeedproxy.microsoft.io/nuget/v3/index.json`; adds `CFS` if none exists |
| Cargo | Replaces `crates.io` with `sparse+https://packagefeedproxy.microsoft.io/cargo/index/` |
| PowerShellGet | Sets `PSGallery` to `https://packagefeedproxy.microsoft.io/powershell/v2` |
| PSResourceGet | Sets `PSGallery` to `https://packagefeedproxy.microsoft.io/powershell/v3/index.json` |

The three native environment variables are persisted and forwarded through
`WSLENV`. Existing extra indexes, scoped registries, private feeds, source
mappings, and project overrides are preserved. If a new NuGet `CFS` source is
added while package source mappings are active, map your packages to it
explicitly.

- **Windows files:** updates `%APPDATA%\NuGet\NuGet.Config` and
  `%CARGO_HOME%` (or `$HOME\.cargo`, preferring legacy `config` over
  `config.toml`). Existing files are backed up once to `<filename>.cfs.bak`.
  Existing Cargo source declarations or multiline strings stop for a manual
  merge instead of rewriting TOML unsafely.
- **PowerShell galleries:** configures installed PowerShellGet and
  PSResourceGet clients in the running PowerShell without elevating trust.
  Missing clients or a missing NuGet provider are skipped with a warning.
- **WSL distribution (`-WslDistribution`):** targets only the named
  distribution's default user. Updates `.nuget/NuGet/NuGet.Config` (and
  `.config/NuGet/NuGet.Config` if present), Cargo config, and Linux `pwsh`
  repositories if `pwsh` is installed.
- **Devcontainers:** APEX npm, Python, and PowerShell variables are forwarded,
  but NuGet and Cargo inside containers still need container-side configuration.

## Run from Windows

Use **PowerShell 7.6 or newer** from a local Windows checkout (not a WSL or
network path):

```powershell
pwsh -NoProfile -File .\configure-cfs.ps1 -WhatIf
pwsh -NoProfile -File .\configure-cfs.ps1
```

Include native Windows clients:

```powershell
pwsh -NoProfile -File .\configure-cfs.ps1 -ConfigureClients -WhatIf
pwsh -NoProfile -File .\configure-cfs.ps1 -ConfigureClients
```

Include Windows and one WSL distribution (replace `AzureLinux-4-GA` with the
exact name from `wsl.exe --list --quiet`):

```powershell
pwsh -NoProfile -File .\configure-cfs.ps1 -ConfigureClients -WslDistribution AzureLinux-4-GA -WhatIf
pwsh -NoProfile -File .\configure-cfs.ps1 -ConfigureClients -WslDistribution AzureLinux-4-GA
```

`-WhatIf` makes no WSL calls or configuration writes.

## Run from WSL

Invoke the Windows-hosted checkout from an external WSL terminal (adjust the
path if your Windows checkout is elsewhere):

```bash
pwsh.exe -NoProfile -Command '& "$HOME\src\wsl-launchpad\configure-cfs.ps1" -WhatIf'
pwsh.exe -NoProfile -Command '& "$HOME\src\wsl-launchpad\configure-cfs.ps1"'
```

Append `-ConfigureClients` and `-WslDistribution <name>` inside the quoted
command as needed.

## Activate and verify

1. Save your work and close VS Code.
2. **Sign out of Windows and sign back in** so new applications pick up the
   updated user environment.
3. Restart WSL from a new Windows terminal:

   ```powershell
   wsl.exe --shutdown
   ```

4. Reopen your project. For existing APEX devcontainers, run
   **Dev Containers: Rebuild Container** once.

Verify in a fresh Windows PowerShell terminal:

```powershell
$env:APEX_NPM_REGISTRY_HOST_PATH
$env:APEX_PIP_INDEX_HOST_PATH
$env:APEX_POWERSHELL_REPOSITORY_URL
$env:WSLENV
```

Verify in a fresh WSL terminal:

```bash
printenv APEX_NPM_REGISTRY_HOST_PATH APEX_PIP_INDEX_HOST_PATH APEX_POWERSHELL_REPOSITORY_URL WSLENV
```

If you used `-ConfigureClients`, also check `NPM_CONFIG_REGISTRY`,
`PIP_INDEX_URL`, `UV_DEFAULT_INDEX`, your NuGet and Cargo config files, and
`Get-PSRepository` / `Get-PSResourceRepository`.

## Remove the opt-in

Open **Edit environment variables for your account** in Windows, delete (or
restore) the CFS variables, and remove only their entries from user-level
`WSLENV`. Sign out and back in, run `wsl.exe --shutdown`, and rebuild affected
containers.

If you used `-ConfigureClients`, restore edited NuGet and Cargo files from
their `.cfs.bak` backups (or remove the managed CFS block/source from newly
created files) and restore `PSGallery` with `Set-PSRepository` /
`Set-PSResourceRepository` (or unregister `CFS` if the script created it).

Reference: [Finding Packages in the Default Proxy](https://eng.ms/docs/coreai/devdiv/one-engineering-system-1es/1es-docs/secure-supply-chain/central-feed-services-cfs/finding-packages-in-default-proxy.html).
